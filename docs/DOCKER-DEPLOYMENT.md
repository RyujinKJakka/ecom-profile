# Deploiement Docker — conteneur unique de gestion

Objectif : faire de `hermes-team` le **seul centre de gestion** du projet Vela Market.
Le profil `ecom-builder` y est importe avec tout son historique et sa memoire ; il devient
l'orchestrateur unique. L'installation Hermes de l'hote (`/home/s/.hermes`) reste
**intacte** et n'est plus utilisee.

## Architecture

```text
Hote (nixos-server, user s, UID 1000)
├── /home/s/.hermes/                  <-- install Hermes hote, INTACTE, non utilisee
├── /home/s/store-ops/                <-- volume partage (roster, chat, donnees)
├── /home/s/projects/ecom-builder/    <-- depot site (monte en ecriture)
└── /home/s/docker/hermes/
    ├── docker-compose.yml
    ├── Dockerfile                    <-- Node 24, gh, ssh, wrangler via projet
    ├── config/                       <-- home Hermes isole du conteneur
    │   ├── config.yaml
    │   ├── .env                      <-- cle DeepSeek (600)
    │   └── profiles/
    │       ├── ecom-builder/         <-- orchestrateur importe (historique + memoire)
    │       └── 01..11/               <-- profils specialises
    ├── local/                        <-- lanceur/caches Hermes
    ├── secrets/                      <-- secrets Cloudflare/CJ/site-auth (600, ro)
    ├── ssh/                          <-- cle SSH GitHub (600, ro)
    ├── node_modules/                 <-- dependances du conteneur (pas celles de l'hote)
    └── cache/                        <-- npm, .astro, .wrangler, XDG
```

## Isolation stricte

- Aucun montage de `/home/s/.hermes` dans le conteneur.
- Configuration Hermes du conteneur : `/home/s/docker/hermes/config` ->
  `/home/hermes/.hermes`.
- Lanceur et caches : `/home/s/docker/hermes/local` -> `/home/hermes/.local`.
- Seuls partages : `/home/s/store-ops` (donnees/chat) et le depot site (ecriture).
- Aucun token Telegram/Slack/Discord dans le `.env` du conteneur : pas de second bot.
- Les secrets metier et la cle SSH sont copies hors depot, en `600`, montes en
  lecture seule.

## Prerequis

- Docker + Docker Compose.
- Le depot `ecom-profile` clone sur `/home/s/ecom-profile`.
- Le depot site sur `/home/s/projects/ecom-builder`.
- Les secrets hote existants :
  - `/home/s/.config/ecom-builder/cloudflare.env`
  - `/home/s/.config/ecom-builder/cjdropshipping.env`
  - `/home/s/.config/ecom-builder/site-auth.txt`
- Une cle SSH GitHub : `/home/s/.ssh/id_ed25519` + `known_hosts`.

## Construction et demarrage

```bash
mkdir -p /home/s/docker/hermes/{config,local,secrets,ssh,backups}
mkdir -p /home/s/docker/hermes/{node_modules,cache/astro,cache/wrangler,cache/npm,cache/config,cache/xdg}
chown -R 1000:100 /home/s/docker/hermes

cp /home/s/ecom-profile/deploy/Dockerfile /home/s/docker/hermes/
cp /home/s/ecom-profile/deploy/.dockerignore /home/s/docker/hermes/
cp /home/s/ecom-profile/deploy/docker-compose.yml /home/s/docker/hermes/
cp /home/s/ecom-profile/deploy/.env.example /home/s/docker/hermes/.env

cd /home/s/docker/hermes
docker compose build
docker compose up -d
```

Le `.dockerignore` exclut `config/` (plusieurs Go) du contexte de build. Sans lui, le
build enverrait tout le home Hermes au daemon Docker.

## Secrets et cle SSH

```bash
install -m 600 -o 1000 -g 100 \
  /home/s/.config/ecom-builder/cloudflare.env \
  /home/s/docker/hermes/secrets/cloudflare.env
install -m 600 -o 1000 -g 100 \
  /home/s/.config/ecom-builder/cjdropshipping.env \
  /home/s/docker/hermes/secrets/cjdropshipping.env
install -m 600 -o 1000 -g 100 \
  /home/s/.config/ecom-builder/site-auth.txt \
  /home/s/docker/hermes/secrets/site-auth.txt

install -m 600 -o 1000 -g 100 /home/s/.ssh/id_ed25519 /home/s/docker/hermes/ssh/id_ed25519
install -m 644 -o 1000 -g 100 /home/s/.ssh/id_ed25519.pub /home/s/docker/hermes/ssh/id_ed25519.pub
install -m 644 -o 1000 -g 100 /home/s/.ssh/known_hosts /home/s/docker/hermes/ssh/known_hosts
```

Dans le conteneur, les chemins sont `/home/hermes/secrets` et `/home/hermes/.ssh`.
Ils sont en lecture seule.

## Importer `ecom-builder` avec son historique

Le script officiel `hermes profile export` peut echouer sur des fichiers de skills en
lecture seule (le scrub tente de les reecrire). Le script d'installation utilise donc
`tar` en lecture, avec exclusion explicite des credentials et caches.

```bash
cd /home/s/ecom-profile
bash scripts/install-container-orchestrator.sh \
  --compose-dir /home/s/docker/hermes
```

Le script :

1. exporte le profil hote (lecture seule ; `.env`, `auth.json`, caches et logs exclus) ;
2. verifie que `state.db` est present (historique complet) ;
3. importe le profil dans le conteneur sous le nom `ecom-builder` ;
4. applique `SOUL.md`, `config.overrides.yaml` et le skill conteneur ;
5. fusionne `MEMORY.md`, la memoire globale de l'hote (`MEMORY.md` + `USER.md`) et
   ajuste les limites memoire ;
6. cree le `.env` du profil avec la cle DeepSeek du conteneur ;
7. retire le plugin `advanced-delegation` de la copie conteneur ;
8. copie le `dashboard.basic_auth` existant dans la config du profil (dashboard
   `--isolated`) ;
9. configure le board Kanban dans la config **globale** (`-p default`) et dans le profil ;
10. redemarre le conteneur et verifie le profil.

Options :

- `--archive FILE` : reutiliser une archive deja creee.
- `--replace` : remplacer un profil conteneur existant (backup automatique dans
  `/home/s/docker/hermes/backups/`).
- `--no-test` : ne pas lancer le test de reponse du modele.

## Profils specialises

```bash
docker cp /home/s/ecom-profile/. hermes-team:/tmp/ecom-profile/
docker exec -u 1000:100 hermes-team \
  bash /tmp/ecom-profile/scripts/adapt-server.sh /tmp/ecom-profile \
  --site-repo /home/hermes/ecom-builder --timezone Europe/Brussels

for spec in "01-product-scout product-scout" \
            "02-supplier-scout supplier-scout" \
            "03-compliance-officer compliance-officer" \
            "04-pricing-strategist pricing-strategist" \
            "05-catalog-manager catalog-manager" \
            "08-ops-controller ops-controller" \
            "09-customer-care customer-care" \
            "10-growth-marketer growth-marketer" \
            "11-finance-controller finance-controller"; do
  set -- $spec
  docker exec -u 1000:100 hermes-team \
    hermes profile install "/tmp/ecom-profile/profiles/$1" --name "$2" --alias --yes
done
```

## Kanban

Le gateway tourne avec `-p default` ; c'est donc la config globale qui porte les
reglages du dispatcher. L'orchestrateur est `ecom-builder` :

```bash
for kv in \
  "kanban.dispatch_in_gateway true" \
  "kanban.review_dispatch true" \
  "kanban.auto_decompose true" \
  "kanban.orchestrator_profile ecom-builder" \
  "kanban.default_assignee ecom-builder" \
  "kanban.max_in_progress_per_profile 1" \
  "kanban.dispatch_interval_seconds 30"; do
  docker exec -u 1000:100 hermes-team hermes -p default config set $kv
done
```

Important : `hermes profile use ecom-builder` change le profil actif du CLI et du
dashboard, mais **pas** la config lue par le gateway `default`. Les reglages
`kanban.*` doivent etre ecrits avec `-p default`. Le script le fait.

## Dashboard

Le dashboard du conteneur ecoute sur `9121`, publie sur `19120` :

- `http://<serveur>:19120` -> redirection 302 vers l'authentification.
- L'authentification est le `dashboard.basic_auth` existant, copie automatiquement
  par le script depuis la config globale du conteneur dans la config du profil
  `ecom-builder` (le dashboard tourne en mode `--isolated`).
- Le port `19119` mappe `9120` (webapp du gateway) ; il peut retourner 503 tant que la
  webapp n'est pas active. Le dashboard d'administration est `19120`.

## Verification

```bash
cd /home/s/docker/hermes
docker compose ps
docker exec -u 1000:100 hermes-team hermes profile list
docker exec -u 1000:100 hermes-team hermes -p default config get kanban.orchestrator_profile
docker exec -u 1000:100 hermes-team hermes -p ecom-builder tools list | grep -E "kanban|delegation"
docker exec -u 1000:100 hermes-team hermes -p ecom-builder -z "Rappelle le Worker Cloudflare et la source catalogue."
```

Build et qualite depuis le conteneur :

```bash
docker exec -u 1000:100 -w /home/hermes/ecom-builder hermes-team \
  sh -lc 'npm ci && npm run lint && npm run typecheck && npm test && npm run build'
docker exec -u 1000:100 -w /home/hermes/ecom-builder hermes-team \
  npx wrangler --version
docker exec -u 1000:100 -w /home/hermes/ecom-builder hermes-team \
  npm run deploy:dry
docker exec -u 1000:100 -w /home/hermes/ecom-builder hermes-team \
  git ls-remote origin HEAD
```

Isolation :

```bash
docker inspect hermes-team --format '{{range .Mounts}}{{.Source}} -> {{.Destination}}{{println}}{{end}}'
# doit ne jamais afficher /home/s/.hermes
```

## Mise a jour du profil orchestrateur

```bash
cd /home/s/ecom-profile
git pull --ff-only
bash scripts/install-container-orchestrator.sh --replace
```

L'ancien profil conteneur est sauvegarde dans
`/home/s/docker/hermes/backups/ecom-builder-profile-<timestamp>/`.

## Depannage

- **Astro exige Node >= 22.23.4** : l'image utilise Node 24.23.0. Ne pas revenir a
  Node 22.14.
- **`npm ci` : EACCES `/home/hermes/.npm`** : le cache npm est monte depuis
  `./cache/npm` (1000:100). Sinon, un ancien cache root de l'image bloque l'ecriture.
- **Astro : EACCES `/home/hermes/.config/astro`** : `./cache/config` et `./cache/xdg`
  sont montes pour les fichiers XDG.
- **`git ls-remote` : No user exists for uid 1000** : l'image doit creer l'utilisateur
  `hermes` UID 1000 / GID 100 (le Dockerfile le fait).
- **Dashboard : no auth providers** : le script copie normalement
  `dashboard.basic_auth` (username, password_hash, secret) depuis la config globale
  vers le profil `ecom-builder`. Si le bloc manque, le copier manuellement ; le
  dashboard tourne en `--isolated`.
- **Second bot Telegram** : supprimer les lignes `TELEGRAM_*` du `.env` du conteneur
  et desactiver `platforms.telegram.enabled`. Le gateway doit demarrer sans plateforme
  de messagerie.
- **Le gateway ne voit pas les changements `kanban.*`** : ils sont lus au demarrage ;
  recreer le conteneur (`docker compose up -d --force-recreate`).

## Retour arriere

- Le profil hote n'est jamais modifie. Il suffit d'arreter le conteneur pour revenir
  a l'ancien Hermes hote.
- Le volume/ancienne config `hermes-team-home` et les backups de profils sont conserves.
- Les secrets et la cle SSH copies peuvent etre supprimes de
  `/home/s/docker/hermes/{secrets,ssh}` sans impact sur l'hote.
