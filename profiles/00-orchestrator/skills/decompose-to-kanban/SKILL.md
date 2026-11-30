---
name: decompose-to-kanban
description: Decoupe un objectif business en cartes Kanban avec contrat de sortie et dependances.
---

# Decomposer en cartes Kanban

## Quand l'utiliser

Des qu'un objectif demande plus d'une tache ou plus d'un profil.

## Procedure

1. Reformule l'objectif en un resultat verifiable (pas une activite).
2. Identifie le livrable final : chemin de fichier ou etat de la boutique.
3. Remonte la chaine : quelle carte produit ce livrable, de quoi a-t-elle besoin.
4. Cree une carte par livrable, jamais une carte par etape interne.
5. Renseigne pour chaque carte : objectif, entrees, sortie, criteres, budget, interdits.
6. Lie les dependances avec `kanban_link` (parent -> enfant).
7. Assigne le profil le plus specialise, pas le plus disponible.
8. Termine par `kanban_complete` en resumant l'arbre cree.

## Contrat de sortie type

```text
Objectif : 5 candidats produits niche animaux, marches FR/IT
Entrees : research/briefs/2026-11-30-animaux.md
Sortie : research/candidates/2026-11-30-animaux.json (schema candidate.schema.json)
Criteres : 5 candidats, score >= 70, chaque score justifie par 2 preuves datees
Budget : 40 appels web max, 1 h
Interdit : publier, contacter un fournisseur, modifier catalog/
```

## Garde-fous

- Pas de carte "faire X" sans chemin de sortie.
- Pas de carte dont le livrable est un avis au lieu d'un artefact.
- Une carte bloquee doit avoir un motif et un responsable.
