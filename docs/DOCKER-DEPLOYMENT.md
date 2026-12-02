# Deploiement Docker — lead hote + equipe conteneur

Objectif : garder `ecom-builder` sur l'hote et faire tourner les profils specialises
dans un **nouveau** Hermes isole, sans conflit avec l'installation existante.

## Architecture

```text
Hote (nixos-server, user s, UID 1000)
├── Hermes existant : profil ecom-builder (gateway, board local)
├── /home/s/store-ops/            <-- volume partage (roster, chat, donnees)
├── /home/s/projects/ecom-builder <-- depot du site (lecture pour le conteneur)
└── Docker
    └── hermes-team (nouveau Hermes, UID 1000:100)
        ├── /home/hermes/.hermes        <-- volume dedie (isole)
        ├── /home/hermes/store-ops      <-- montage du volume partage
        └── profils 01-05, 08-11 (gateway + dispatcher Kanban internes)
```

## Regles anti-conflit

- Nom de conteneur : `hermes-team`.
- Volume Hermes dedie : `hermes-team-home` monte sur `/home/hermes/.hermes`.
- **Aucun port publie** : pas de `-p`. Le gateway interne n'est pas expose ; le lead
  passe par `docker exec` pour le Kanban.
- **Aucun token Telegram/Slack** dans le conteneur : pas de second bot.
- UID/GID `1000:100` (utilisateur `s`) pour que le volume partage reste accessible aux
  deux Hermes.
- Timezone `Europe/Brussels`.
- Ne pas monter `~/.hermes` de l'hote dans le conteneur.
- Le depot du site peut etre monte en lecture seule ; l'ecriture reste au lead hote.

## Creation du conteneur

Exemple de base (adapter a l'image Hermes officielle si disponible) :

```bash
docker volume create hermes-team-home
mkdir -p /home/s/store-ops
cp -r /home/s/ecom-profile/shared/store-ops/. /home/s/store-ops/

docker run -d --name hermes-team \
  --restart unless-stopped \
  --user 1000:100 \
  -e TZ=Europe/Brussels \
  -e HERMES_HOME=/home/hermes/.hermes \
  -v hermes-team-home:/home/hermes/.hermes \
  -v /home/s/store-ops:/home/hermes/store-ops \
  -v /home/s/projects/ecom-builder:/home/hermes/ecom-builder:ro \
  python:3.14-slim sleep infinity
```

Installer Hermes dans le conteneur (suivre la methode officielle, version >= 0.21.0),
puis verifier :

```bash
docker exec -u 1000:100 hermes-team hermes --version
docker exec -u 1000:100 hermes-team hermes doctor
```

## Cles et provider

Le profil lead et les profils utilisent DeepSeek. Copier la cle sans l'afficher :

```bash
grep '^DEEPSEEK_API_KEY=' /home/s/.hermes/.env > /tmp/deepseek.env
docker cp /tmp/deepseek.env hermes-team:/home/hermes/.hermes/.env
rm -f /tmp/deepseek.env
docker exec -u 1000:100 hermes-team chmod 600 /home/hermes/.hermes/.env
```

Ne jamais coller la cle dans le chat ni dans un fichier du depot.

## Installation des profils

```bash
docker cp /home/s/ecom-profile hermes-team:/tmp/ecom-profile
docker exec -u 1000:100 hermes-team \
  bash /tmp/ecom-profile/scripts/adapt-server.sh /tmp/ecom-profile \
  --site-repo /home/hermes/ecom-builder --timezone Europe/Brussels

for p in 01-product-scout 02-supplier-scout 03-compliance-officer \
         04-pricing-strategist 05-catalog-manager 08-ops-controller \
         09-customer-care 10-growth-marketer 11-finance-controller; do
  docker exec -u 1000:100 hermes-team \
    hermes profile install "/tmp/ecom-profile/profiles/$p" --name "${p#*-}" --alias
done
```

Installer `00`, `06` et `07` seulement si le volume de code le justifie ; par defaut
`ecom-builder` couvre ces roles.

## Gateway et Kanban dans le conteneur

Le dispatcher Kanban tourne dans le gateway du conteneur :

```bash
docker exec -u 1000:100 hermes-team hermes gateway run   # ou service interne
docker exec -u 1000:100 hermes-team hermes kanban boards create vela-market
```

Configurer `kanban.dispatch_in_gateway: true`, `orchestrator_profile: default`,
`default_assignee: default`, `max_in_progress_per_profile: 1`.

## Pont Kanban depuis l'hote

Le fichier `shared/store-ops/agents/kanban-remote.sh` est copie dans
`/home/s/store-ops/agents/` :

```bash
#!/usr/bin/env bash
set -euo pipefail
exec docker exec -u 1000:100 -i hermes-team hermes "$@"
```

Le lead cree les cartes ainsi :

```bash
~/store-ops/agents/kanban-remote.sh kanban create "Titre" \
  --assignee product-scout --workspace dir \
  --body-file /tmp/brief.md --max-retries 1
```

## Verification

```bash
docker ps --filter name=hermes-team
docker exec -u 1000:100 hermes-team hermes profile list
docker exec -u 1000:100 hermes-team hermes kanban list
~/store-ops/agents/kanban-remote.sh kanban create "Test" --assignee product-scout --workspace scratch
```

Verifier que le worker ecrit bien dans `/home/s/store-ops/agents/CHAT.md` (meme
fichier que celui lu par le lead) et qu'aucun port de l'hote n'a ete ouvert.
