---
name: reconciliation
description: Reconcilie Stripe, commandes et couts fournisseur, et documente les ecarts.
---

# Reconciliation

## Procedure

1. Exporte la liste des paiements Stripe sur la periode.
2. Exporte les commandes boutique.
3. Exporte les couts fournisseur.
4. Fais correspondre par identifiant et montant.
5. Isole : paiement sans commande, commande sans paiement, commande sans cout, doublon.
6. Documente chaque ecart avec un statut et un responsable.

## Sortie

`finance/reconciliation/YYYY-MM.csv` + note des ecarts.

## Garde-fous

- Ne jamais corriger une donnee source.
- Ne jamais ignorer un doublon de paiement.
- Un ecart non explique est un incident financier.
