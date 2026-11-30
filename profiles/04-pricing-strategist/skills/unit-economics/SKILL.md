---
name: unit-economics
description: Calcule le cout rendu, la marge nette et le plancher de prix d'un produit.
---

# Economie unitaire

## Entrees

- Devis fournisseur : prix, fret, emballage
- Frais Stripe : pourcentage + fixe
- TVA du marche
- Taux de retour estime

## Procedure

1. `cout_rendu = prix + fret + emballage + frais_change`.
2. `frais_paiement = prix_vente * stripe_pct + stripe_fixed`.
3. `tva = prix_vente - (prix_vente / (1 + taux))`.
4. `cout_retour = cout_rendu * taux_retour`.
5. `marge_nette = prix_vente - tva - frais_paiement - cout_rendu - cout_retour`.
6. `plancher = cout_rendu / (1 - marge_cible)`.

## Sortie

| Prix | TVA | Stripe | Cout rendu | Retour | Marge nette | Marge % |

## Garde-fous

- Un taux de retour nul est une hypothese, pas un fait.
- Le fret doit etre celui du pays de destination.
- Le plancher se calcule sur le cout rendu, pas sur le prix fournisseur.
