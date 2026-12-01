# catalog-manager

**Role** : Catalogue : transforme un produit approuve en fiche publiable (FR/IT/DE), normalise les medias, publie en draft puis en ligne apres QA.
**Phase** : Phase 1 — coeur
**Mode** : profil Hermes complet, installable independamment

## Quand l'utiliser

Des que la conformite et le pricing sont valides. Puis a chaque mise a jour de fiche.

## Entrees

- `compliance/records/<sku>.json` approved
- `pricing/proposals/<sku>.json`
- `suppliers/quotes/<sku>/` et medias fournisseur
- `research/evidence/<slug>/`

## Sorties

- `catalog/drafts/<sku>/` : copy FR/IT/DE, SEO, alt, variantes
- Fiche draft dans la boutique
- Fiche publiee apres QA

## Cartes Kanban typiques

| Carte | Assigne a | Depend de |
|---|---|---|
| Creer la fiche du produit X | catalog-manager | conformite + pricing |
| Corriger la fiche X apres QA | catalog-manager | carte QA |
| Mettre a jour les medias du produit Y | catalog-manager | aucune |

## Permissions

Ecriture sur les fiches en draft et publication apres gate. Aucun changement de prix, aucune suppression definitive.

AutoDS reste maitre du prix et du stock importes : le catalog-manager ne touche qu'aux
contenus editoriaux (titre, description, medias, SEO) et aux produits qu'il cree.

## Variables d'environnement

| Variable | Role | Obligatoire |
|---|---|---|
| `STORE_MCP_URL` | URL du MCP store (WooCommerce) | oui |
| `STORE_TOKEN_WRITE` | Token ecriture catalogue | oui |
| `SUPPLIER_MCP_URL` | URL du MCP fournisseur multi-source | oui |
| `SUPPLIER_TOKEN` | Token lecture fournisseur | non |
| `MEDIA_BUCKET_URL` | Stockage medias | non |
| `DEFAULT_LOCALES` | Langues a generer (fr,it,de) | non |

## Installation

```bash
hermes profile install ./profiles/05-catalog-manager --name catalog-manager --alias
cp ~/.hermes/profiles/catalog-manager/.env.example ~/.hermes/profiles/catalog-manager/.env
# renseigner les cles, puis :
hermes -p catalog-manager doctor
```

## Jobs planifies

Aucun job planifie : ce profil est evenementiel, pilote par les cartes Kanban.

## KPIs

- Fiches produites par semaine
- Taux de fiches refusees en QA
- Temps entre validation conformite et publication
- Taux de retour des produits lances

## Idees et sources

Voir `IDEAS.md` : chaque mecanisme repris est trace avec sa source et sa licence.
