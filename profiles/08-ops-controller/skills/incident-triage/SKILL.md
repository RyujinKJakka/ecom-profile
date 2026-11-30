---
name: incident-triage
description: Qualifie un incident : severite, impact, responsable, delai.
---

# Triage d'incident

## Severites

| Niveau | Definition | Delai |
|---|---|---|
| S1 | Perte d'argent, fuite de donnees, site indisponible | Immediate |
| S2 | Commandes bloquees, checkout degrade | 1 h |
| S3 | Fiche cassee, stock incoherent | 24 h |
| S4 | Cosmetique, alerte informative | 72 h |

## Procedure

1. Decris le fait, pas l'interpretation.
2. Mesure l'impact : commandes, argent, clients.
3. Choisis la severite.
4. Assigne le profil qui peut corriger.
5. Fixe un delai et une condition de cloture.
6. Ecris l'incident et lie la carte Kanban.

## Sortie

Incident qualifie, carte creee, alerte envoyee.

## Garde-fous

- Un S1 est toujours escalade a l'humain.
- Pas de cloture sans preuve de resolution.
- Pas de severite baissee pour eviter l'alerte.
