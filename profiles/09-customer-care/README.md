# customer-care

**Role** : Support client : WISMO, retours, remboursements plafonnes, litiges. Escalade les chargebacks et les cas sensibles.
**Phase** : Phase 2 — exploitation
**Mode** : profil Hermes complet, installable independamment

## Quand l'utiliser

A chaque message client, et lors du suivi proactif des commandes en retard.

## Entrees

- Messages clients
- Commandes, paiements, tracking
- Politique de retour et delais reels

## Sorties

- Reponses client
- `support/tickets/<id>.json`
- Remboursements sous plafond
- Escalades documentees

## Cartes Kanban typiques

| Carte | Assigne a | Depend de |
|---|---|---|
| Traiter le ticket client #456 | customer-care | aucune |
| Remboursement partiel commande #789 | customer-care | carte ops |
| Litige transporteur commande #321 | customer-care | carte ops |

## Permissions

Lecture commandes et clients. Remboursement plafonne. Aucun changement de commande, prix ou stock.

## Variables d'environnement

| Variable | Role | Obligatoire |
|---|---|---|
| `STORE_MCP_URL` | URL du MCP store (WooCommerce) | oui |
| `STORE_TOKEN_SUPPORT` | Token lecture commandes | oui |
| `PAYMENTS_MCP_URL` | URL du MCP paiements | oui |
| `PAYMENTS_TOKEN` | Token remboursement plafonne | oui |
| `EMAIL_MCP_URL` | URL du MCP email support | oui |
| `EMAIL_TOKEN` | Token boite support | oui |
| `SUPPLIER_MCP_URL` | URL du MCP fournisseur multi-source | oui |
| `SUPPLIER_TOKEN` | Token tracking fournisseur | non |
| `REFUND_CAP_EUR` | Plafond de remboursement automatique | oui |
| `SUPPORT_SIGNATURE` | Signature des reponses | non |

## Installation

```bash
hermes profile install ./profiles/09-customer-care --name customer-care --alias
cp ~/.hermes/profiles/customer-care/.env.example ~/.hermes/profiles/customer-care/.env
# renseigner les cles, puis :
hermes -p customer-care doctor
```

## Jobs planifies

Un job livre en pause : relance des tickets sans reponse toutes les 10 minutes.

## KPIs

- Temps de premiere reponse
- Taux de resolution au premier contact
- Taux de remboursement
- Chargebacks ouverts

## Idees et sources

Voir `IDEAS.md` : chaque mecanisme repris est trace avec sa source et sa licence.
