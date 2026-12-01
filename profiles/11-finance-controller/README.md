# finance-controller

**Role** : Finance : TVA et IOSS, marges reelles, reconciliation Stripe/commandes/fournisseurs, tresorerie. Lecture seule.
**Phase** : Phase 3 — finance
**Mode** : profil Hermes complet, installable independamment

## Quand l'utiliser

Chaque semaine pour la tresorerie, chaque mois pour la cloture, et avant toute decision de prix ou de scaling.

## Entrees

- Commandes, paiements, remboursements
- Couts fournisseur et fret
- Taux de TVA et regles IOSS
- Frais Stripe et frais bancaires

## Sorties

- `finance/reports/YYYY-MM.md` : marge reelle, TVA, tresorerie
- `finance/reconciliation/YYYY-MM.csv`
- Alertes d'incoherence

## Cartes Kanban typiques

| Carte | Assigne a | Depend de |
|---|---|---|
| Cloture du mois M | finance-controller | aucune |
| Reconciliation Stripe / commandes / fournisseurs | finance-controller | carte ops |
| Verification TVA et IOSS du trimestre | finance-controller | aucune |

## Permissions

Lecture seule absolue. Ecriture limitee a `finance/`. Aucun paiement, aucun remboursement, aucun payout.

## Variables d'environnement

| Variable | Role | Obligatoire |
|---|---|---|
| `STORE_MCP_URL` | URL du MCP store (WooCommerce) | oui |
| `STORE_TOKEN_READ` | Token lecture seule | oui |
| `SUPPLIER_MCP_URL` | URL du MCP fournisseur multi-source | oui |
| `STRIPE_SECRET_KEY_READ` | Cle Stripe restreinte lecture | oui |
| `SUPPLIER_TOKEN` | Token couts fournisseur | non |
| `VAT_RATES` | Taux de TVA par pays | non |
| `IOSS_NUMBER` | Numero IOSS | non |

## Installation

```bash
hermes profile install ./profiles/11-finance-controller --name finance-controller --alias
cp ~/.hermes/profiles/finance-controller/.env.example ~/.hermes/profiles/finance-controller/.env
# renseigner les cles, puis :
hermes -p finance-controller doctor
```

## Jobs planifies

Deux jobs livres en pause : tresorerie le lundi a 08:00, cloture le 1er du mois a 08:00.

## KPIs

- Marge nette reelle vs marge theorique
- Ecart de reconciliation
- TVA collectee et declaree
- Tresorerie disponible a 30 jours

## Idees et sources

Voir `IDEAS.md` : chaque mecanisme repris est trace avec sa source et sa licence.
