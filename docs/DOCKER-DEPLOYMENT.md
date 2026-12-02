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

## Isolation stricte des configurations

Les deux Hermes ne partagent **aucun fichier de configuration** :

- L'hote garde `/home/s/.hermes` (config, `.env`, profils, `state.db`).
- Le conteneur utilise uniquement `/home/s/docker/hermes/config`, monte sur
  `/home/hermes/.hermes` (config, `.env`, profils, `state.db`).
- Le lanceur et les caches du conteneur vivent dans `/home/s/docker/hermes/local`,
  monte sur `/home/hermes/.local`.
- Le compose ne monte **jamais** `/home/s/.hermes` ni un fichier de config de l'hote.
- Le seul partage est `/home/s/store-ops` (donnees et fil de discussion) et le depot
  du site en lecture seule. Ce sont des donnees de projet, pas la configuration Hermes.
- Aucun port publie, aucun token Telegram/Slack : pas de conflit de gateway ni de bot.

## Creation du conteneur (docker compose)

Le compose vit dans `/home/s/docker/hermes/` (template : `deploy/docker-compose.yml`
du depot). La configuration Hermes du conteneur est stockee dans le sous-dossier
`config/` ; le lanceur dans `local/`.

```bash
mkdir -p /home/s/docker/hermes/config /home/s/docker/hermes/local
cp /home/s/ecom-profile/deploy/docker-compose.yml /home/s/docker/hermes/docker-compose.yml
cp /home/s/ecom-profile/deploy/.env.example /home/s/docker/hermes/.env
mkdir -p /home/s/store-ops
cp -r /home/s/ecom-profile/shared/store-ops/. /home/s/store-ops/

cd /home/s/docker/hermes
docker compose up -d
```

Le compose ne supprime jamais `config/`. Aucun port n'est publie. Le gateway tourne
comme processus principal du conteneur.

Migration depuis un volume nomme existant (le volume est conserve comme sauvegarde) :

```bash
mkdir -p /home/s/docker/hermes/config
docker run --rm -v hermes-team-home:/from -v /home/s/docker/hermes/config:/to \
  python:3.14-slim sh -c 'cp -a /from/. /to/ && chown -R 1000:100 /to'
mkdir -p /home/s/docker/hermes/local/bin
ln -sfn /home/hermes/.hermes/hermes-agent/.hermes/bin/hermes \
  /home/s/docker/hermes/local/bin/hermes
cd /home/s/docker/hermes && docker compose up -d
```

Installer Hermes dans le conteneur une seule fois (suivre la methode officielle,
version >= 0.21.0), puis verifier :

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
