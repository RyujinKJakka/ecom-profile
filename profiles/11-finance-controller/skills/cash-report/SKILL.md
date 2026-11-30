---
name: cash-report
description: Produit la position de tresorerie et le runway.
---

# Tresorerie

## Procedure

1. Solde bancaire a date.
2. Encours Stripe disponible et en attente.
3. Prochains payouts.
4. Dettes fournisseurs et dates d'echeance.
5. Charges fixes du mois.
6. Runway en semaines.

## Sortie

`finance/cash/YYYY-MM-DD.md` : disponible, engage, runway, risque.

## Garde-fous

- Ne jamais confondre encours et disponible.
- Ne jamais ignorer les remboursements en cours.
- Signaler tout runway inferieur a 8 semaines.
