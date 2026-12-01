# CJ Dropshipping — API v2

| | |
|---|---|
| Source | developers.cjdropshipping.cn |
| Type | Documentation API |
| Consulte le | 30/11/2026 |
| Usage | Profil supplier-scout, ops-controller |

## Ce que dit la source

API REST v2 : authentification par token, produits (liste, requete, variantes,
stock), entrepots, commandes (creation, liste, detail, confirmation), paiement solde,
logistique (calcul de fret, tracking), litiges. Webhooks produit et stock. Mode sandbox
pour les commandes.

## Points cles retenus

- Endpoints utiles : `/product/query`, `/product/variant/query`, `/product/stock/queryByVid`, `/logistic/freightCalculate`.
- `createOrderV2` accepte `payType=3` : creer sans payer.
- Les webhooks produit et stock evitent le polling.
- Le mode sandbox permet de tester sans paiement reel.
- Les outils de paiement sont a exclure des profils en lecture.

## Ce qu'on en a fait

- Le MCP `supplier` expose une facade lecture seule au-dessus de ces endpoints.
- `ops-controller` surveille stock et delais, pas les paiements.
- Aucun profil ne peut payer une commande fournisseur sans validation.

## Limites

Documentation partiellement en chinois. Les quotas et points ne sont pas publics. Le paiement reste un sujet sensible.

## Liens

- https://developers.cjdropshipping.cn/en/api/api2
- https://developers.cjdropshipping.cn/en/api/api2/api/product.html
- https://developers.cjdropshipping.cn/en/api/api2/api/shopping.html
