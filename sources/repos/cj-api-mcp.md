# CJ-dropshipping/api-mcp

| | |
|---|---|
| URL | https://github.com/CJ-dropshipping/api-mcp |
| Etoiles | 5 (releve du 30/11/2026) |
| Licence | Aucune licence detectee |
| Dernier push | 2026-08-08 |
| Langage | TypeScript |
| Statut | Depot officiel CJ, jeune |

## Ce que c'est

Serveur MCP officiel CJ Dropshipping. Produits, variantes, stocks, commandes,
logistique, paiement, litiges, gestion de boutique et authentification. Transport stdio
ou HTTP. Le README est en chinois, avec une documentation d'integration en anglais.

## Ce qu'on en a repris

| Idee | Profils | Usage |
|---|---|---|
| Mapping des endpoints utiles : produit, variante, stock, fret, commande, tracking | supplier-scout, ops-controller | cite |
| Mode sandbox pour les commandes | supplier-scout | cite |
| Webhooks produit et stock | ops-controller | cite |
| Modele de token et refresh | supplier-scout | cite |

## Ce qu'on n'a pas repris

Aucun code. Les outils de paiement et de creation de commande ne sont pas exposes
aux profils en lecture seule.

## Risques

Pas de licence : utilisation comme service possible, pas de fork. Authentification
par formulaire navigateur dans certains modes. Outils de paiement dangereux.

## Liens

- Depot : https://github.com/CJ-dropshipping/api-mcp
- API : https://developers.cjdropshipping.cn/en/api/api2
