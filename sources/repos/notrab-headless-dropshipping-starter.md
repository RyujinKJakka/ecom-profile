# notrab/headless-dropshipping-starter

| | |
|---|---|
| URL | https://github.com/notrab/headless-dropshipping-starter |
| Etoiles | 874 (releve du 30/11/2026) |
| Licence | MIT |
| Dernier push | 2026-11-28 |
| Langage | TypeScript (Astro) |
| Statut | Actif, maintenu |

## Ce que c'est

Boutique print-on-demand complete : catalogue Printful, panier, checkout Stripe,
frais de port en direct, commande fournisseur en draft confirmee uniquement apres
paiement, page de suivi, webhook idempotent. Le README detaille le cycle de commande.

## Ce qu'on en a repris

| Idee | Profils | Usage |
|---|---|---|
| Draft fournisseur confirme seulement si le paiement correspond exactement | ops-controller, storefront-engineer | reecrit |
| Idempotence du webhook et verification du montant | storefront-engineer, finance-controller | reecrit |
| Page de suivi de commande et reprise de paiement | customer-care | reecrit |
| Gestion TVA en pass-through | finance-controller | cite |

## Ce qu'on n'a pas repris

La stack Astro + Printful n'est pas reprise. Le projet est Printful, pas AliExpress.

## Risques

POD uniquement. Limite de 120 requetes/minute chez Printful. Le catalogue ne change
qu'au rebuild.

## Liens

- Depot : https://github.com/notrab/headless-dropshipping-starter
