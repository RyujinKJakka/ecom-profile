# dsers/dsers-mcp-server

| | |
|---|---|
| URL | https://github.com/dsers/dsers-mcp-server |
| Etoiles | 20 (releve du 30/11/2026) |
| Licence | Apache-2.0 (documentation et metadonnees) |
| Dernier push | 2026-11-17 |
| Langage | Documentation / JSON |
| Statut | Service heberge officiel, 60 outils |

## Ce que c'est

MCP officiel DSers pour le dropshipping AliExpress. Sourcing AliExpress, Alibaba et
1688, import vers Shopify, Wix, WooCommerce et TikTok Shop, edition de fiches, prix,
publication, commandes, fulfillment et tracking. Endpoint heberge
`https://ai.dsers.com/mcp`, OAuth 2.1 avec PKCE, pas de serveur stdio local.

## Ce qu'on en a repris

| Idee | Profils | Usage |
|---|---|---|
| Classification read / write / dangerous des outils | supplier-scout, ops-controller, customer-care | reecrit |
| Identifiants de ressource exacts et verification d'etat avant ecriture | supplier-scout | reecrit |
| Ecriture incertaine signalee comme non retryable | ops-controller | reecrit |
| Codes d'erreur structures : scope, plan, rate limit, validation | ops-controller | reecrit |
| Workflow sourcing puis mapping puis publication | supplier-scout, catalog-manager | cite |

## Ce qu'on n'a pas repris

Le service heberge n'est pas utilise comme dependance dure : la boutique est en
Next.js custom et DSers ne publie que vers Shopify, Wix, WooCommerce et TikTok Shop.
Le modele de securite est repris, pas le service.

## Risques

Service tiers : les donnees passent par DSers. Verrouillage fournisseur possible.
Les connecteurs boutique ne couvrent pas une boutique custom.

## Liens

- Depot : https://github.com/dsers/dsers-mcp-server
- Endpoint : https://ai.dsers.com/mcp
- Docs outils : docs/tools.md, docs/auth.md, docs/privacy.md
