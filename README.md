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
| `12-ecom-builder` | ecom-builder | Lead technique : build Astro/Cloudflare, deploiement, revue, orchestration Kanban | 0 |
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

1. `12-ecom-builder` : le lead technique, sur l'hote (depot du site, build, deploiement).
2. `01` a `05` : le pipeline produit, dans l'ordre.
3. `08` et `09` : l'exploitation et le support.
4. `10` et `11` : la croissance et la finance.
5. `06` et `07` : optionnels, si le volume de code justifie des executeurs dedies.
   `00-orchestrator` n'est pas installe : `ecom-builder` tient ce role.

```bash
hermes profile install ./profiles/12-ecom-builder --name ecom-builder --alias
hermes profile install ./profiles/01-product-scout --name product-scout --alias
# ...
hermes profile list
```

## Architecture recommandee : lead hote + equipe conteneur

- `ecom-builder` (12) reste sur l'hote : depot du site, build, deploiement, PR, secrets.
- Les profils 01–05 et 08–11 tournent dans un conteneur Hermes dedie (`hermes-team`).
- Les deux partagent `~/store-ops/` (volume monte) : roster, fil de discussion, etat,
  donnees metier.
- Le lead assigne via le pont `~/store-ops/agents/kanban-remote.sh` (`docker exec`).
- **Aucun sous-agent** : `delegate_task`, le toolset `delegation` et le plugin
  `advanced-delegation` sont retires de tous les profils. La hierarchie est plate :
  lead -> cartes Kanban -> profils.

Voir `docs/DOCKER-DEPLOYMENT.md` pour le montage du conteneur, des volumes, de l'UID
et du pont Kanban.

## Collaboration inter-profils

Le dossier `shared/store-ops/` contient les templates a deployer dans `~/store-ops/` :

- `agents/ROSTER.md` : liste des agents, roles, assignee Kanban.
- `agents/PROJECT-STATE.md` : etat partage (phase, version, blocages, prochaines etapes).
- `agents/CHAT.md` : fil de discussion append-only (contexte, decision, preuve, suite).
- `agents/README.md` : protocole et format des entrees.
- `agents/kanban-remote.sh` : pont Kanban hote -> conteneur.

Chaque SOUL contient une section « Collaboration inter-profils » qui impose de lire
`PROJECT-STATE.md` et `CHAT.md` avant une tache, et d'y poster apres un livrable.

## Modeles

Les modeles des `config.yaml` sont des valeurs de depart (`openrouter/...` pour la
plupart, `deepseek-flash` pour `ecom-builder`). Ajuste-les selon les providers
reellement configures dans ton Hermes :

```bash
hermes -p <profil> config set model.default <provider>/<modele>
```

Les profils de raisonnement (orchestrator, compliance, pricing, code, QA, finance)
meritent un modele fort ; la recherche, le catalogue et le support peuvent tourner
sur un modele rapide et moins cher.

## Prerequis

- Hermes Agent a jour (`hermes doctor` doit etre vert).
- Un dossier partage `~/store-ops` avec les templates de `shared/store-ops/` :
  c'est la source de verite partagee (agents, catalogue, recherche, devis, conformite,
  pricing, decisions).
- Le depot du site clone sur `/home/s/projects/ecom-builder` (ou `~/store-app`) :
  `ecom-builder`, Astro + `@astrojs/cloudflare` + Tailwind, catalogue CJ (ADR-011),
  WooCommerce prevu pour les commandes, paiement Stripe Checkout.
- Un MCP `store` local exposant l'API de la boutique (WooCommerce ou snapshot CJ).
- Un MCP `supplier` local en lecture seule, multi-source (CJ, DSers, AutoDS via
  WooCommerce, toute source ajoutee ensuite).
- Les URLs des MCP dans le `.env` de chaque profil (`STORE_MCP_URL`, `SUPPLIER_MCP_URL`,
  `ANALYTICS_MCP_URL`, `PAYMENTS_MCP_URL`, `EMAIL_MCP_URL`, `ADS_MCP_URL`).
- Les cles dans le `.env` de chaque profil, jamais dans `config.yaml`.
- **Aucun sous-agent** : `delegate_task` et le toolset `delegation` sont retires.
  L'orchestration passe par Kanban.

## Deploiement sur le serveur Hermes

Deux modes possibles :

1. **Tout dans le meme Hermes** : installer `12-ecom-builder`, `01`–`05` et `08`–`11`
   dans `~/.hermes/profiles`. C'est le plus simple ; le board Kanban est partage
   nativement.
2. **Lead hote + equipe conteneur** : `ecom-builder` reste sur l'hote, les autres
   profils tournent dans un conteneur Docker `hermes-team`. `~/store-ops` est monte
   dans les deux, et le lead assigne via `~/store-ops/agents/kanban-remote.sh`
   (`docker exec`). Voir `docs/DOCKER-DEPLOYMENT.md`.

Conventions :

- `~/store-ops` : copier `shared/store-ops/` (agents, research, suppliers, compliance,
  pricing, catalog, reports, support, marketing, finance, decisions).
- Site : `/home/s/projects/ecom-builder` (ou `~/store-app`) ; adapter `terminal.cwd`.
- Les URLs des MCP sont des references `${VAR}` dans `config.yaml`, resolues depuis le
  `.env` du profil. Si une variable manque, le serveur MCP concerne ne se connecte pas.
- Si votre version de Hermes n'expanse pas `${VAR}` dans `terminal.cwd`, fixez-le :
  `hermes -p <profil> config set terminal.cwd /chemin/absolu`.
- Le script `scripts/adapt-server.sh` adapte un clone aux modeles DeepSeek, a la
  timezone, aux chemins et desactive les MCP non construits.
- Le MCP `market` du product-scout passe par `~/web/mcp_server.sh` (wrapper `steam-run`
  obligatoire sur NixOS, pour Playwright et ses bibliotheques) ; s'il n'est pas
  disponible, le laisser desactive.

## Securite

- Chaque profil a ses propres cles, avec le minimum de droits.
- Les jobs cron sont livres en pause : les activer apres revue.
- Les actions qui touchent a l'argent ou a la conformite sont escaladees.
- Les secrets ne sont jamais committes. Voir `.gitignore`.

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
