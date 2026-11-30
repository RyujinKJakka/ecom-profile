---
name: pr-workflow
description: Ouvre une PR propre avec contexte, tests et risque de regression.
---

# Workflow de PR

## Procedure

1. Branche depuis main, nom explicite.
2. Commits atomiques, message au present.
3. PR : probleme, solution, comment tester, captures, risque.
4. Verifie la CI : build, lint, types, tests.
5. Demande la revue a `storefront-qa`.
6. Reponds aux commentaires par des commits, pas par des explications.
7. Squash merge apres approbation.

## Modele de description

```text
## Probleme
## Solution
## Comment tester
## Captures
## Risque de regression
## Rollback
```

## Garde-fous

- Pas de PR fourre-tout.
- Pas de modification non liee a la carte.
- Pas de merge sans QA.
