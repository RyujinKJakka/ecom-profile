# DSers MCP — service heberge

| | |
|---|---|
| Source | ai.dsers.com/mcp, depot dsers/dsers-mcp-server |
| Type | Documentation de service |
| Consulte le | 30/11/2026 |
| Usage | Modele de securite fournisseur |

## Ce que dit la source

MCP heberge en Streamable HTTP, OAuth 2.1 avec PKCE. 60 outils groupes :
compte, boutiques connectees, sourcing, produits pre-publication, mapping fournisseur,
publication, commandes, paiement, fulfillment, packages et tracking. Les outils sont
classes read, write ou dangerous ; les workflows d'ecriture verifient l'identifiant,
la propriete et l'etat avant d'agir.

## Points cles retenus

- Un outil qui ecrit et dont le resultat est incertain est non retryable.
- Les erreurs sont structurees : reauth, scope, plan, rate limit, validation.
- Les outils exposes dependent du role et des scopes OAuth.
- Les connecteurs boutique sont Shopify, Wix, WooCommerce, TikTok Shop.

## Ce qu'on en a fait

- Le modele read/write/dangerous est repris dans tous les profils.
- Les facades locales exposent des listes d'outils explicites par profil.
- Aucune dependance dure : la boutique custom n'est pas connectable a DSers.

## Limites

Service tiers, donnees chez le fournisseur. Pas de connexion vers une boutique Next.js custom.

## Liens

- https://ai.dsers.com/mcp
- https://github.com/dsers/dsers-mcp-server
