---
name: refund-policy
description: Applique la politique de retour et de remboursement, avec plafond.
---

# Politique de remboursement

## Regles

- Article non recu : remboursement ou renvoi apres enquete transporteur.
- Article casse : photo exigee, remboursement ou remplacement.
- Article non conforme : remboursement integral.
- Changement d'avis : selon la politique, frais de retour eventuels.
- Au-dela de `REFUND_CAP_EUR` : validation humaine obligatoire.

## Procedure

1. Verifie la commande et le paiement.
2. Verifie la date de livraison et le delai de retour.
3. Verifie les preuves fournies par le client.
4. Choisis la solution la moins couteuse qui respecte le droit du client.
5. Applique le remboursement via `payments_refund_capped`.
6. Documente la decision et le motif.

## Garde-fous

- Ne jamais demander de photo d'un produit dangereux en usage.
- Ne jamais rembourser deux fois la meme commande.
- Ne jamais promettre un remboursement non valide.
