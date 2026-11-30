---
name: price-guardrails
description: Applique les plafonds et planchers de variation de prix.
---

# Garde-fous de prix

## Regles

- Marge nette minimale : definie par `MARGIN_FLOOR_PCT`.
- Variation maximale par jour : 10 %.
- Variation maximale par semaine : 20 %.
- Aucun prix se terminant par 0 ou 5 si le marche utilise .90 / .99.
- Aucun prix inferieur au prix fournisseur plus fret.

## Procedure

1. Compare le prix propose au dernier prix publie.
2. Verifie le pourcentage de variation.
3. Verifie la marge nette.
4. Si une regle casse : ne publie pas, explique, propose une alternative.
5. Ecris `pricing/proposals/<sku>.json` avec `blocked_reason` si blocage.

## Sortie

```json
{
  "sku": "x",
  "cost_landed_eur": 6.4,
  "price_eur": 24.9,
  "net_margin_pct": 29.4,
  "previous_price_eur": 22.9,
  "change_pct": 8.7,
  "status": "proposed"
}
```

## Garde-fous

- Le prix ne baisse jamais pour suivre un concurrent en dessous du plancher.
- Une hausse de prix se justifie par un cout, pas par une envie.
