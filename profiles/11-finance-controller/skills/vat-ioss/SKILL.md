---
name: vat-ioss
description: Verifie la TVA collectee, les seuils et le regime IOSS par pays.
---

# TVA et IOSS

## Procedure

1. Liste les pays de livraison et les ventes par pays.
2. Verifie le seuil de TVA par pays.
3. Verifie si IOSS s'applique : envois de moins de 150 EUR, vente a distance.
4. Verifie le taux applique sur chaque commande.
5. Compare la TVA collectee a la TVA declaree.
6. Signale les ecarts et les commandes sans TVA.

## Sortie

`finance/vat/YYYY-QN.md` : pays, ventes, taux, TVA attendue, TVA collectee, ecart.

## Garde-fous

- Pas de conseil fiscal definitif : un comptable valide.
- Ne jamais considerer la TVA comme de la marge.
- Verifier la date des taux.
