---
name: weekly-business-review
description: Revue hebdomadaire : marge, incidents, qualite fournisseurs, trois decisions.
---

# Revue hebdomadaire

## Entrees

- `reports/daily/` de la semaine
- `incidents/` ouverts et clos
- `pricing/proposals/` et `catalog/drafts/`
- Metriques `store_get_metrics`

## Procedure

1. Calcule par produit : ventes, marge brute, taux de retour, delai de livraison constate.
2. Classe les produits en : garder, optimiser, arreter.
3. Liste les incidents recurrents et leur cause racine.
4. Note chaque fournisseur : delai, stock, litiges, conformite.
5. Propose exactement trois decisions, chacune avec une carte Kanban associee.
6. Ecris `reports/weekly/YYYY-WW.md` et livre le resume.

## Sortie

Trois decisions maximum. Chacune tient en une phrase et se traduit en une carte.

## Garde-fous

- Pas de decision sans chiffre.
- Pas de "il faudrait" : une decision ou rien.
- Les sujets d'argent et de conformite sont escalades, pas tranches.
