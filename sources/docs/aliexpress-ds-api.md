# AliExpress — Dropshipping API

| | |
|---|---|
| Source | AliExpress Open Platform, guides et comparatifs |
| Type | Documentation API et analyses |
| Consulte le | 30/11/2026 |
| Usage | Profil supplier-scout, fallback product-scout |

## Ce que dit la source

Deux APIs distinctes : Affiliate (publishers) et Dropshipping (acheteurs qui
revendent). La DS API exige un compte acheteur, un compte developpeur, une app de type
Drop Shipping, une callback HTTPS valide et un OAuth pour obtenir un access token. Elle
expose recherche texte et image, details produit et variantes avec stock, fret, commandes
et tracking. L'Affiliate API ne renvoie pas de stock et plafonne les variantes.

## Points cles retenus

- La DS API est la bonne famille : `aliexpress.ds.*`.
- L'approbation est mecanique mais bloque souvent sur une callback HTTPS qui ne resout pas.
- Les appels sont signes avec l'app secret et passent par un token OAuth.
- L'Affiliate API ne suffit pas pour du sourcing : pas de stock.
- Un scraper reste le fallback tant que l'app n'est pas approuvee.

## Ce qu'on en a fait

- `supplier-scout` utilise une facade `supplier` en lecture seule.
- Le modele de scraping de secours vient de `aliexpress-product-scraper`.
- Les commandes ne sont jamais passees par l'agent sans plafond.

## Limites

Pas de sandbox publique. Les quotas dependent de la categorie d'application. Le scraping est fragile.

## Liens

- https://openservice.aliexpress.com/doc/api.htm
- https://quarralabs.com/guides/aliexpress-api-alternative
- https://www.monocrawl.com/compare/aliexpress-data-apis
- https://fetchordertracking.com/blog/aliexpress-dropshipping-api-access.php
- https://github.com/moh3a/ae_sdk
