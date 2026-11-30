---
name: stripe-checkout
description: Modifie ou verifie le flux Stripe sans casser la reconciliation des commandes.
---

# Checkout Stripe

## Regles

- Le montant est toujours recalcule cote serveur.
- Le prix affiche ne vient jamais du client.
- Un webhook ne confirme une commande que si le montant et la devise correspondent.
- Une commande payee ne se cree jamais deux fois.

## Procedure

1. Cartographie le flux : panier, session Stripe, webhook, creation de commande.
2. Verifie les cas : paiement reussi, echoue, abandonne, rembourse.
3. Verifie l'idempotence du webhook.
4. Verifie la reconciliation avec le fournisseur.
5. Teste en mode test Stripe, avec des cartes de test.
6. Documente le changement dans la PR.

## Sortie

PR + plan de test Stripe.

## Garde-fous

- Pas de montant calcule dans le navigateur.
- Pas de webhook sans verification de signature.
- Pas de retry aveugle apres un timeout de creation de commande.
