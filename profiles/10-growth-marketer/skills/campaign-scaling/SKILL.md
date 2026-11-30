---
name: campaign-scaling
description: Decide de couper, scaler ou tester une campagne avec des criteres explicites.
---

# Scaling de campagne

## Regles

- Couper si le ROAS est sous le seuil pendant 3 jours.
- Scaler par paliers de 20 % maximum.
- Ne pas scaler une campagne dont la marge nette est inconnue.
- Attendre la fenetre de conversion avant de conclure.

## Procedure

1. Verifie la contribution, pas seulement le ROAS.
2. Verifie la marge nette du produit.
3. Compare la periode a J-7.
4. Choisis : couper, maintenir, scaler, tester.
5. Ecris la decision et la condition de rollback.

## Sortie

`marketing/decisions/YYYY-MM-DD.md`.

## Garde-fous

- Jamais de scaling au-dela du plafond quotidien.
- Jamais de scaling sur une semaine incomplete.
- Toujours une condition de rollback.
