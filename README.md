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

1. `00-orchestrator` : cree le board et les conventions.
2. `01` a `05` : le pipeline produit, dans cet ordre.
3. `06` et `07` : le code et la QA.
4. `08` et `09` : l'exploitation.
5. `10` et `11` : la croissance et la finance.

```bash
hermes profile install ./profiles/00-orchestrator --name orchestrator --alias
hermes profile install ./profiles/01-product-scout --name product-scout --alias
# ...
hermes profile list
```

## Modeles

Les modeles des `config.yaml` sont des valeurs de depart (`openrouter/...`).
Ajuste-les selon les providers reellement configures dans ton Hermes :

```bash
hermes -p <profil> config set model.default <provider>/<modele>
```

Les profils de raisonnement (orchestrator, compliance, pricing, code, QA, finance)
meritent un modele fort ; la recherche, le catalogue et le support peuvent tourner
sur un modele rapide et moins cher.

## Prerequis

- Hermes Agent a jour (`hermes doctor` doit etre vert).
- Un depot `store-ops` monte sur `~/store-ops` : c'est la source de verite
  partagee entre profils (catalogue, recherche, devis, conformite, decisions).
- Le depot du site clone sur `~/store-app` : `ecom-builder`, Astro + `@astrojs/cloudflare`
  + Tailwind, catalogue WooCommerce alimente par AutoDS, paiement Stripe Checkout.
- Un MCP `store` local exposant l'API de la boutique (WooCommerce alimente par AutoDS).
- Un MCP `supplier` local en lecture seule, multi-source (CJ, DSers, AutoDS via
  WooCommerce, toute source ajoutee ensuite).
- Les URLs des MCP dans le `.env` de chaque profil (`STORE_MCP_URL`, `SUPPLIER_MCP_URL`,
  `ANALYTICS_MCP_URL`, `PAYMENTS_MCP_URL`, `EMAIL_MCP_URL`, `ADS_MCP_URL`).
- Les cles dans le `.env` de chaque profil, jamais dans `config.yaml`.

## Deploiement sur le serveur Hermes

Les profils sont portables : les chemins de travail sont des conventions a creer sur
le serveur qui heberge Hermes.

- `~/store-ops` : depot de donnees partage (catalogue, recherche, devis, conformite,
  decisions). Le creer avant d'installer les profils.
- `~/store-app` : clone du depot `ecom-builder` (Astro + Cloudflare Workers).
- Les URLs des MCP sont des references `${VAR}` dans `config.yaml`, resolues depuis le
  `.env` du profil. Si une variable manque, le serveur MCP concerne ne se connecte pas.
- Si votre version de Hermes n'expanse pas `${VAR}` dans `terminal.cwd`, fixez-le :
  `hermes -p <profil> config set terminal.cwd /chemin/absolu`.
- Le MCP `market` du product-scout passe par `~/web/mcp_server.sh` (wrapper `steam-run`
  obligatoire sur NixOS, pour Playwright et ses bibliotheques).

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
