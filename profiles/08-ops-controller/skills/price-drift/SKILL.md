---
name: price-drift
description: Detecte les derive de prix fournisseur et les baisses de marge.
---

# Derive de prix

## Procedure

1. Compare le prix fournisseur actuel au prix du dernier devis.
2. Calcule l'impact sur la marge nette.
3. Signale toute hausse de plus de 10 % ou toute marge sous le plancher.
4. Verifie si le prix de vente a bouge en meme temps.
5. Ouvre un incident et une carte pour `pricing-strategist`.

## Sortie

Liste : produit, ancien cout, nouveau cout, impact marge, action.

## Garde-fous

- Ne jamais changer le prix de vente soi-meme.
- Verifier la devise et la date du devis.
- Un cout en hausse peut etre temporaire : le noter.
