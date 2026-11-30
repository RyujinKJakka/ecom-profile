---
name: checkout-e2e
description: Teste le parcours d'achat complet avec Stripe en mode test.
---

# E2E checkout

## Parcours

1. Accueil -> collection -> fiche produit.
2. Ajout au panier, changement de variante, quantite.
3. Panier -> checkout.
4. Paiement test reussi.
5. Webhook -> commande creee une seule fois.
6. Page de confirmation et suivi.
7. Paiement echoue, puis retry.
8. Remboursement test.

## Procedure

1. Utilise Stripe en mode test uniquement.
2. Verifie le montant affiche et le montant envoye.
3. Verifie que le webhook ne cree pas de doublon.
4. Verifie les emails et les notifications.
5. Verifie le comportement mobile et les wallets.
6. Nettoie les donnees de test.

## Sortie

Rapport avec captures, identifiants de session test, et resultat par etape.

## Garde-fous

- Jamais de carte reelle.
- Jamais de commande reelle chez le fournisseur.
- Un doublon de commande est un bloquant absolu.
