# supplier-scout

**Role** : Sourcier : transforme un candidat en devis fournisseur reel (cout rendu, stock, delai, documents, fiabilite). Ne commande pas, ne paie pas.
**Phase** : Phase 1 — coeur
**Mode** : profil Hermes complet, installable independamment

## Quand l'utiliser

Des qu'un candidat produit est retenu et qu'il faut un fournisseur reel, un cout rendu et des documents.

## Entrees

- `research/candidates/*.json`
- Marches cibles et entrepots acceptes
- Exigences de delai et de conformite

## Sorties

- `suppliers/quotes/<sku>/<supplier>.json`
- `suppliers/docs/<sku>/` : fiches, certificats, photos
- Recommandation argumentee (1 fournisseur principal, 1 secours)

## Cartes Kanban typiques

| Carte | Assigne a | Depend de |
|---|---|---|
| Sourcer le candidat X (3 devis) | supplier-scout | carte recherche |
| Verifier le stock et le delai du fournisseur Y | supplier-scout | aucune |
| Collecter les documents de conformite | supplier-scout | carte sourcing |

## Permissions

Lecture fournisseur et boutique. Ecriture limitee a `suppliers/`. Aucun paiement, aucun compte cree ou modifie.

## Variables d'environnement

| Variable | Role | Obligatoire |
|---|---|---|
| `SUPPLIER_API_URL` | URL du MCP fournisseur | oui |
| `SUPPLIER_TOKEN` | Token lecture du MCP fournisseur | oui |
| `SUPPLIER_DEFAULT_COUNTRY` | Pays de destination par defaut | non |
| `SUPPLIER_CURRENCY` | Devise de reference (EUR) | non |

## Installation

```bash
hermes profile install ./profiles/02-supplier-scout --name supplier-scout --alias
cp ~/.hermes/profiles/supplier-scout/.env.example ~/.hermes/profiles/supplier-scout/.env
# renseigner les cles, puis :
hermes -p supplier-scout doctor
```

## Jobs planifies

Un job livre en pause : rafraichissement stock et delais chaque jour a 05:00.

## KPIs

- Devis produits par semaine
- Ecart entre cout rendu estime et cout reel
- Taux de fournisseurs rejetes apres test
- Delai moyen constate vers FR/IT

## Idees et sources

Voir `IDEAS.md` : chaque mecanisme repris est trace avec sa source et sa licence.
