# openshiporg/openship

| | |
|---|---|
| URL | https://github.com/openshiporg/openship |
| Etoiles | 1 718 (releve du 30/11/2026) |
| Licence | AGPL-3.0 |
| Dernier push | 2026-11-17 |
| Langage | TypeScript (Next.js + Keystone) |
| Statut | Actif, production-ready selon l'editeur |

## Ce que c'est

Routeur de commandes open source. Connecte des boutiques (Shopify, WooCommerce,
API custom) a des canaux de fulfillment (boutique fournisseur, 3PL, email, Google
Sheets). Concepts : shops, channels, links, matches produit/variante. Retry, webhooks,
suivi des erreurs.

## Ce qu'on en a repris

| Idee | Profils | Usage |
|---|---|---|
| Modele shops / channels / links / matches | ops-controller, supplier-scout | reecrit |
| Matching produit et variante entre boutique et fournisseur | catalog-manager | reecrit |
| Webhooks entrants et idempotence | ops-controller | reecrit |
| Retry et gestion des erreurs de fulfillment | ops-controller | reecrit |

## Ce qu'on n'a pas repris

Aucun code : AGPL-3.0 impose le copyleft reseau. La stack Keystone + Postgres n'est
pas ajoutee a la boutique.

## Risques

AGPL : si le routeur est expose comme service, le code derive doit etre publie.
Dependance a Keystone, donc migration lourde si adoption.

## Liens

- Depot : https://github.com/openshiporg/openship
- Ecosysteme : https://github.com/openshiporg/openfront
