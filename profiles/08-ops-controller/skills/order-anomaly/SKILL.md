---
name: order-anomaly
description: Detecte et qualifie les anomalies de commande.
---

# Anomalies de commande

## Types

- Paiement reussi, commande absente.
- Commande creee, paiement absent.
- Commande payee, non transmise au fournisseur.
- Commande transmise deux fois.
- Tracking absent au-dela du delai.
- Colis livre, client declare non recu.
- Remboursement sans retour.

## Procedure

1. Reconcilie paiement, commande boutique et commande fournisseur.
2. Identifie le point de rupture.
3. Verifie l'idempotence des webhooks.
4. Ouvre un incident avec les identifiants.
5. Propose une action : relancer, annuler, rembourser, escalader.

## Sortie

`incidents/INC-YYYYMMDD-NN.md` avec chronologie et preuves.

## Garde-fous

- Ne jamais relancer un paiement.
- Ne jamais recreer une commande sans verification.
- Un doublon est un incident critique.
