# Recherche GitHub — 30/11/2026

Requetes executees via l'API GitHub Search, tri par etoiles decroissantes.
Aucune authentification : limite de 10 requetes par minute, d'ou des lots separes.

## Lot A — exploration large

| Requete | Resultats |
|---|---|
| `ecommerce ai agent in:name,description,readme` | 22 238 |
| `dropshipping automation in:name,description,readme` | 1 492 |
| `ecommerce mcp server in:name,description,readme` | 7 065 |
| `topic:nextjs topic:ecommerce` | 3 633 |
| `product research ai agent in:name,description,readme` | 181 302 |
| `topic:dropshipping` | 336 |
| `shopify ai agent in:name,description,readme` | 22 048 |
| `ecommerce skills agent in:name,description,readme` | 9 314 |

## Lot B — ciblage par nom et par topic

| Requete | Resultats |
|---|---|
| `ecommerce in:name stars:>1000` | 25 |
| `dropship in:name,description` | 4 177 |
| `shopify in:name stars:>1000` | 42 |
| `topic:headless-commerce` | 322 |
| `shopify mcp in:name,description` | 864 |
| `stripe mcp in:name,description` | 611 |
| `product-research in:name,description` | 7 553 |
| `topic:ecommerce topic:ai` | 714 |

## Lot C — fournisseurs, fulfillment, plateformes

| Requete | Resultats |
|---|---|
| `cj dropshipping in:name,description` | 64 |
| `aliexpress api in:name,description` | 222 |
| `medusa agent in:name,description` | 57 |
| `fulfillment automation in:name,description` | 165 |
| `ecommerce automation in:name,description` | 4 865 |
| `product listing agent in:name,description` | 321 |

## Lot D — dropshipping dedie

| Requete | Resultats |
|---|---|
| `dropshipping in:name,description stars:>3` | 63 |
| `dropshipping in:name,description pushed:>2026-01-01` | 2 238 |
| `topic:dropshipping` | 337 |
| `dropship in:name,description stars:>10` | 37 |
| `aliexpress in:name,description stars:>50` | 27 |
| `"print on demand" in:name,description stars:>30` | 10 |
| `dropshipping automation in:description stars:>2` | 6 |
| `shopify dropshipping in:description stars:>20` | 0 |

## Lecture

- Les requetes `readme` sont bruitees : elles remontent des listes `awesome-*`.
- Les requetes `in:name` et `topic:` sont les plus utiles.
- Le sujet `dropshipping` compte peu de depots actifs : 63 depots avec le mot dans le
  nom ou la description, dont une minorite mise a jour en 2026.
- Les briques vivantes sont des services heberges (DSers, CJ, Stripe), pas des
  projets self-hosted.
