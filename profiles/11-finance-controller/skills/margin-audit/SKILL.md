---
name: margin-audit
description: Compare la marge theorique du pricing a la marge reelle constatee.
---

# Audit de marge

## Procedure

1. Prends les prix et couts du pricing.
2. Prends les paiements reels et les couts fournisseur reels.
3. Calcule la marge nette reelle par produit.
4. Compare a la marge theorique.
5. Isole les causes d'ecart : fret, retours, frais, remise, change.
6. Classe les produits : sous-performants, conformes, sur-performants.

## Sortie

Tableau : produit, marge theorique, marge reelle, ecart, cause.

## Garde-fous

- Un ecart explique vaut mieux qu'un ecart moyen.
- Ne pas melanger les periodes.
- Les retours sont dans le mois ou ils arrivent, pas dans celui de la vente.
