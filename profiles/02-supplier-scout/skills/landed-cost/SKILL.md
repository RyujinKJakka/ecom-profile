---
name: landed-cost
description: Calcule le cout rendu complet et la marge nette avant pricing.
---

# Cout rendu

## Formule

```text
cout_rendu = prix_unitaire
           + fret_reel
           + frais_plateforme
           + emballage
           + (prix_unitaire * taux_retour_estime)
           + (prix_unitaire * frais_change)
```

## Procedure

1. Prends le prix au volume cible, pas le prix unitaire affiche.
2. Prends le fret vers le pays de destination final.
3. Ajoute les frais de paiement (Stripe) estimes sur le prix de vente cible.
4. Ajoute la TVA applicable : elle n'est pas une marge.
5. Estime le taux de retour par categorie et integre-le au cout.
6. Calcule la marge nette pour 3 prix candidats.
7. Compare au plancher defini par `pricing-strategist`.

## Sortie

Tableau : cout rendu, prix candidat, marge brute, marge nette, marge %.

## Garde-fous

- Ne jamais confondre marge brute et marge nette.
- Ne jamais ignorer la TVA ni les frais de paiement.
- Un cout rendu sans date n'est pas valide.
