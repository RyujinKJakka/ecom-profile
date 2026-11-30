---
name: daily-digest
description: Produit le digest quotidien : ventes, marge, incidents, stocks, alertes.
---

# Digest quotidien

## Contenu

1. Commandes et chiffre d'affaires de la veille.
2. Marge brute estimee et marge nette si les couts sont disponibles.
3. Incidents ouverts, nouveaux, resolus.
4. Stocks sous seuil.
5. Prix fournisseur en hausse.
6. Trois priorites du jour.

## Procedure

1. Collecte les donnees via le MCP store, Stripe et analytics.
2. Verifie la coherence : paiements vs commandes.
3. Calcule les variations par rapport a J-7.
4. Ecris `reports/daily/YYYY-MM-DD.md`.
5. Livre le resume sur le canal d'alerte.

## Sortie

10 lignes maximum, chiffres dates, trois priorites.

## Garde-fous

- Pas de chiffre sans source.
- Pas de "tout va bien" si un incident est ouvert.
- Pas de marge calculee sans cout rendu.
