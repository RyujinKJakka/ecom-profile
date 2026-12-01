# compliance-officer

**Role** : Conformite UE : GPSR, produits restreints, allegations, fiscalite. Veto bloquant sur toute publication.
**Phase** : Phase 1 — coeur
**Mode** : profil Hermes complet, installable independamment

## Quand l'utiliser

Avant toute publication, lors d'un changement de fournisseur, d'une nouvelle categorie ou d'un audit periodique.

## Entrees

- Fiche produit draft et documents fournisseur
- Marches de vente (FR, IT, DE)
- Textes applicables : GPSR, sectoriel, TVA

## Sorties

- `compliance/records/<sku>.json` : statut approved/blocked, manquants, base legale
- `compliance/audits/YYYY-MM-DD.md`
- Veto motive sur les cartes Kanban

## Cartes Kanban typiques

| Carte | Assigne a | Depend de |
|---|---|---|
| Valider la conformite de la fiche X | compliance-officer | carte pricing |
| Verifier les allegations de la fiche Y | compliance-officer | aucune |
| Audit mensuel du catalogue publie | compliance-officer | aucune |

## Permissions

Lecture seule absolue. Ecriture limitee a `compliance/`. Ne publie jamais, ne modifie jamais une fiche.

## Variables d'environnement

| Variable | Role | Obligatoire |
|---|---|---|
| `STORE_MCP_URL` | URL du MCP store (WooCommerce) | oui |
| `STORE_TOKEN_READ` | Token lecture seule | oui |
| `SUPPLIER_MCP_URL` | URL du MCP fournisseur multi-source | oui |
| `SUPPLIER_TOKEN` | Token lecture documents fournisseur | non |
| `EU_RESPONSIBLE_NAME` | Nom de la personne responsable UE | non |
| `EU_RESPONSIBLE_ADDRESS` | Adresse postale | non |
| `EU_RESPONSIBLE_EMAIL` | Email | non |

## Installation

```bash
hermes profile install ./profiles/03-compliance-officer --name compliance-officer --alias
cp ~/.hermes/profiles/compliance-officer/.env.example ~/.hermes/profiles/compliance-officer/.env
# renseigner les cles, puis :
hermes -p compliance-officer doctor
```

## Jobs planifies

Un job livre en pause : audit hebdomadaire du catalogue publie.

## KPIs

- Produits publies sans record valide (doit rester a 0)
- Delai moyen de validation
- Taux de fiches bloquees au premier passage
- Nombre de manquants corriges par fiche

## Idees et sources

Voir `IDEAS.md` : chaque mecanisme repris est trace avec sa source et sa licence.
