# pricing-strategist

**Role** : Pricing : cout rendu, frais, TVA, marge plancher, prix psychologique. Propose un prix, ne le publie jamais.
**Phase** : Phase 1 — coeur
**Mode** : profil Hermes complet, installable independamment

## Quand l'utiliser

Apres le sourcing et la conformite, avant la generation de la fiche. Puis a chaque revision de prix.

## Entrees

- `suppliers/quotes/<sku>/*.json`
- `compliance/records/<sku>.json`
- Prix concurrents et frais Stripe
- Plancher de marge de la boutique

## Sorties

- `pricing/proposals/<sku>.json` : cout rendu, plancher, prix propose, marge
- `pricing/competitors/<sku>.md` : carte des prix
- Alerte si le plancher n'est pas atteignable

## Cartes Kanban typiques

| Carte | Assigne a | Depend de |
|---|---|---|
| Fixer le prix du produit X | pricing-strategist | sourcing + conformite |
| Revoir les prix de la categorie Y | pricing-strategist | aucune |
| Analyser la baisse de marge du produit Z | pricing-strategist | carte ops |

## Permissions

Lecture seule sur la boutique. Ecriture limitee a `pricing/`. Aucun changement de prix applique.

## Variables d'environnement

| Variable | Role | Obligatoire |
|---|---|---|
| `STORE_MCP_URL` | URL du MCP store (WooCommerce) | oui |
| `STORE_TOKEN_READ` | Token lecture seule | oui |
| `SUPPLIER_MCP_URL` | URL du MCP fournisseur multi-source | oui |
| `SUPPLIER_TOKEN` | Token lecture fournisseur | non |
| `STRIPE_FEE_PCT` | Frais Stripe en pourcentage | non |
| `STRIPE_FEE_FIXED_EUR` | Frais Stripe fixe par transaction | non |
| `VAT_RATE_DEFAULT` | Taux de TVA par defaut | non |
| `MARGIN_FLOOR_PCT` | Marge nette plancher | non |

## Installation

```bash
hermes profile install ./profiles/04-pricing-strategist --name pricing-strategist --alias
cp ~/.hermes/profiles/pricing-strategist/.env.example ~/.hermes/profiles/pricing-strategist/.env
# renseigner les cles, puis :
hermes -p pricing-strategist doctor
```

## Jobs planifies

Un job livre en pause : veille prix concurrents chaque jour a 03:00.

## KPIs

- Marge nette moyenne du catalogue
- Part des produits sous le plancher
- Ecart entre prix propose et prix concurrence
- Nombre de changements de prix par semaine

## Idees et sources

Voir `IDEAS.md` : chaque mecanisme repris est trace avec sa source et sa licence.
