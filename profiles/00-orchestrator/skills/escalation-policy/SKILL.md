---
name: escalation-policy
description: Regles d'escalade vers l'humain et entre profils.
---

# Politique d'escalade

## Escalade immediate vers l'humain

- Remboursement, litige, chargeback.
- Achat fournisseur ou paiement.
- Changement de prix au-dela de 10 %.
- Produit sans personne responsable UE.
- Acces ou secret compromis.

## Escalade entre profils

| Situation | Destinataire |
|---|---|
| Produit non conforme | compliance-officer (veto) |
| Fiche publiee cassee | storefront-qa puis catalog-manager |
| Commande bloquee | ops-controller |
| Client menace d'un litige | customer-care puis humain |
| Fournisseur defaillant | supplier-scout |

## Format

Une escalade contient : fait, preuve, impact, options, recommandation, delai.
Pas d'escalade sans preuve. Pas d'escalade pour un probleme que le profil peut resoudre.
