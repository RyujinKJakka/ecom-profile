# ecom-profile

Profils Hermes complets pour piloter une boutique e-commerce en dropshipping :
recherche produit, sourcing, conformite UE, pricing, catalogue, code, QA,
exploitation, support, croissance et finance.

Chaque dossier de `profiles/` est un **profil complet**, pas un sous-agent :
`SOUL.md`, `config.yaml`, `distribution.yaml`, `.env.example`, `skills/` et `cron/`.
Il s'installe independamment avec `hermes profile install`.

## Profils

| Dossier | Profil | Role | Phase |
|---|---|---|---|
| `12-ecom-builder` | ecom-builder | Orchestrateur unique (conteneur) : build Astro/Cloudflare, deploiement, revue, Kanban | 0 |
| `00-orchestrator` | orchestrator | Chef d'orchestre, cartes Kanban, arbitrage | 1 |
| `01-product-scout` | product-scout | Recherche et scoring produit | 1 |
| `02-supplier-scout` | supplier-scout | Sourcing, cout rendu, documents | 1 |
| `03-compliance-officer` | compliance-officer | GPSR, restrictions, allegations, veto | 1 |
| `04-pricing-strategist` | pricing-strategist | Cout rendu, marge, prix, garde-fous | 1 |
| `05-catalog-manager` | catalog-manager | Fiches produit, SEO, medias, publication | 1 |
| `06-storefront-engineer` | storefront-engineer | Code Astro, checkout, performance | 2 |
| `07-storefront-qa` | storefront-qa | Revue, e2e, a11y, validation | 2 |
| `08-ops-controller` | ops-controller | Monitoring, incidents, digest | 2 |
| `09-customer-care` | customer-care | SAV, retours, WISMO, escalade | 2 |
| `10-growth-marketer` | growth-marketer | Ads, UGC, email, AOV | 3 |
| `11-finance-controller` | finance-controller | TVA, marges, tresorerie | 3 |

## Ordre d'installation

1. Construire le conteneur `hermes-team` : `deploy/Dockerfile` + `deploy/docker-compose.yml`.
2. Importer `12-ecom-builder` dans le conteneur avec tout son historique et sa memoire :
   `scripts/install-container-orchestrator.sh`. C'est l'orchestrateur unique.
3. Installer `01` a `05` dans le conteneur : le pipeline produit.
4. Installer `08` et `09` : l'exploitation et le support.
5. Installer `10` et `11` : la croissance et la finance.
6. `06` et `07` : optionnels, maintenant que le depot site est inscriptible dans le
   conteneur. `00-orchestrator` n'est pas installe : `ecom-builder` tient ce role.

```bash
# Depuis le serveur, apres avoir construit le conteneur
bash scripts/install-container-orchestrator.sh --compose-dir /home/s/docker/hermes

# Puis les profils specialises
docker exec -u 1000:100 hermes-team \
  hermes profile install /tmp/ecom-profile/profiles/01-product-scout --name product-scout --alias
# ...
docker exec -u 1000:100 hermes-team hermes profile list
```

## Architecture recommandee : conteneur unique

- `hermes-team` est le **seul centre de gestion** : orchestration, build, tests,
  deploiement Cloudflare (sur demande), PR et espace partage.
- `ecom-builder` (12) est importe dans le conteneur avec **tout son historique et sa
  memoire**. Il devient l'orchestrateur unique (`kanban.orchestrator_profile`).
- Les profils `01`–`05` et `08`–`11` tournent dans le meme conteneur et recoivent
  leurs cartes via Kanban. Aucun sous-agent.
- Le depot du site est monte en **ecriture** dans le conteneur
  (`/home/s/projects/ecom-builder` -> `/home/hermes/ecom-builder`). Les dependances
  Node et les caches sont dans des volumes separes pour ne pas toucher a l'hote.
- Les secrets metier (`cloudflare.env`, `cjdropshipping.env`, `site-auth.txt`) et la
  cle SSH sont copies dans `/home/s/docker/hermes/{secrets,ssh}` (chmod 600, hors git)
  et montes en lecture seule.
- L'installation Hermes de l'hote (`/home/s/.hermes`) est **conservee intacte** mais
  n'est plus utilisee. Le pont `~/store-ops/agents/kanban-remote.sh` devient un outil
  d'inspection/secours.
- Dashboard du conteneur : `http://<serveur>:19120` (authentification).
- **Aucun sous-agent** : `delegate_task`, le toolset `delegation` et le plugin
  `advanced-delegation` sont retires. La hierarchie est plate :
  orchestrateur -> cartes Kanban -> profils.

Voir `docs/DOCKER-DEPLOYMENT.md` pour le montage, l'import du profil, les secrets,
la cle SSH et les tests.

## Collaboration inter-profils

Le dossier `shared/store-ops/` contient les templates a deployer dans `~/store-ops/` :

- `agents/ROSTER.md` : liste des agents, roles, assignee Kanban.
- `agents/PROJECT-STATE.md` : etat partage (phase, version, blocages, prochaines etapes).
- `agents/CHAT.md` : fil de discussion append-only (contexte, decision, preuve, suite).
- `agents/README.md` : protocole et format des entrees.
- `agents/kanban-remote.sh` : pont d'inspection/secours hote -> conteneur (pas le
  chemin normal ; l'orchestrateur utilise les outils `kanban_*` natifs).

Chaque SOUL contient une section « Collaboration inter-profils » qui impose de lire
`PROJECT-STATE.md` et `CHAT.md` avant une tache, et d'y poster apres un livrable.

## Modeles

Les modeles des `config.yaml` sont des valeurs de depart (`openrouter/...` pour la
plupart, `deepseek-flash` pour `ecom-builder`). Ajuste-les selon les providers
reellement configures dans ton Hermes :

```bash
hermes -p <profil> config set model.default <provider>/<modele>
```

Les profils de raisonnement (ecom-builder, compliance, pricing, code, QA, finance)
meritent un modele fort ; la recherche, le catalogue et le support peuvent tourner
sur un modele rapide et moins cher. Dans le conteneur, `ecom-builder` utilise
`deepseek-flash` et les profils de conformite/pricing/finance utilisent
`deepseek-v4-pro`.

## Prerequis

- Docker + Docker Compose sur le serveur.
- Un dossier partage `/home/s/store-ops` avec les templates de `shared/store-ops/` :
  c'est la source de verite partagee (agents, catalogue, recherche, devis, conformite,
  pricing, decisions).
- Le depot du site clone sur `/home/s/projects/ecom-builder` :
  Astro + `@astrojs/cloudflare` + Tailwind, catalogue CJ (ADR-011), WooCommerce prevu
  pour les commandes, paiement Stripe Checkout. Il est monte en ecriture dans le
  conteneur.
- Les secrets metier dans `/home/s/docker/hermes/secrets` (chmod 600, hors git) :
  `cloudflare.env`, `cjdropshipping.env`, `site-auth.txt`.
- Une cle SSH GitHub dans `/home/s/docker/hermes/ssh` (chmod 600, hors git) pour
  `git push` depuis le conteneur.
- Node 24, npm, wrangler (via le projet), `gh`, `git`, `ssh` dans l'image du conteneur.
- Un MCP `store` local exposant l'API de la boutique (WooCommerce ou snapshot CJ).
- Un MCP `supplier` local en lecture seule, multi-source (CJ, DSers, AutoDS via
  WooCommerce, toute source ajoutee ensuite).
- Les URLs des MCP dans le `.env` de chaque profil (`STORE_MCP_URL`, `SUPPLIER_MCP_URL`,
  `ANALYTICS_MCP_URL`, `PAYMENTS_MCP_URL`, `EMAIL_MCP_URL`, `ADS_MCP_URL`).
- Les cles dans le `.env` de chaque profil, jamais dans `config.yaml`.
- **Aucun sous-agent** : `delegate_task` et le toolset `delegation` sont retires.
  L'orchestration passe par Kanban.

## Deploiement sur le serveur Hermes

**Mode recommande : conteneur unique.**

1. Construire et demarrer `hermes-team` avec `deploy/Dockerfile` et
   `deploy/docker-compose.yml`.
2. Importer `ecom-builder` avec tout son historique et sa memoire via
   `scripts/install-container-orchestrator.sh`.
3. Installer les profils `01`–`05` et `08`–`11` dans le conteneur.
4. Utiliser le dashboard `http://<serveur>:19120` ou
   `docker exec -u 1000:100 hermes-team hermes -p ecom-builder chat`.

L'installation Hermes de l'hote (`/home/s/.hermes`) n'est **pas** modifiee. Elle peut
rester comme secours, mais l'orchestrateur et les profils vivent dans le conteneur.

**Mode legacy** : tout installer dans le meme `~/.hermes/profiles` de l'hote. Plus
simple, mais le depot site, les secrets et le build restent sur l'hote.

Conventions :

- `/home/s/store-ops` : copier `shared/store-ops/` (agents, research, suppliers,
  compliance, pricing, catalog, reports, support, marketing, finance, decisions).
- Site hote : `/home/s/projects/ecom-builder` ; dans le conteneur :
  `/home/hermes/ecom-builder` (monte en ecriture).
- Les URLs des MCP sont des references `${VAR}` dans `config.yaml`, resolues depuis le
  `.env` du profil. Si une variable manque, le serveur MCP concerne ne se connecte pas.
- Le script `scripts/adapt-server.sh` adapte un clone aux modeles DeepSeek, a la
  timezone, aux chemins et desactive les MCP non construits.
- Le MCP `market` du product-scout passe par `~/web/mcp_server.sh` (wrapper `steam-run`
  obligatoire sur NixOS, pour Playwright et ses bibliotheques) ; s'il n'est pas
  disponible, le laisser desactive.
- La cle SSH et les secrets metier sont montes en lecture seule dans le conteneur ;
  ils ne sont jamais committes.

## Securite

- Chaque profil a ses propres cles, avec le minimum de droits.
- Les jobs cron sont livres en pause : les activer apres revue.
- Les actions qui touchent a l'argent ou a la conformite sont escaladees.
- Les secrets ne sont jamais committes. Voir `.gitignore`.
- Le conteneur ne monte jamais `/home/s/.hermes` : configuration Hermes strictement
  isolee dans `/home/s/docker/hermes/config`.
- Les secrets metier et la cle SSH sont dans `/home/s/docker/hermes/{secrets,ssh}`
  (chmod 600, hors git), montes en lecture seule dans le conteneur.
- Aucun token de messagerie (Telegram/Slack/Discord) dans le conteneur : pas de second
  bot. Le gateway du conteneur tourne sans plateforme de messagerie.
- Le depot site est en ecriture dans le conteneur : les commits/push doivent passer
  par les approvals et ne jamais inclure `.env`, secrets ou fichiers generes.

## Sources

Le dossier `sources/` documente les depots, docs et articles qui ont servi a concevoir
les profils :

- `sources/mapping.md` : source -> profils -> idee -> licence -> usage.
- `sources/repos/` : une fiche par depot (18).
- `sources/docs/` : une fiche par documentation ou article (13).
- `sources/raw/` : requetes GitHub et depots ecartes.

## Licence

MIT pour le contenu original. Voir `LICENSE` et `NOTICE.md` pour les sources
consultees et leurs licences.
