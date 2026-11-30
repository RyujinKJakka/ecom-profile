---
name: perf-budget
description: Mesure et respecte un budget de performance sur les pages critiques.
---

# Budget de performance

## Cibles

| Metrique | Cible mobile |
|---|---|
| LCP | < 2,5 s |
| INP | < 200 ms |
| CLS | < 0,1 |
| JS initial | < 180 Ko |
| Images hero | < 200 Ko |

## Procedure

1. Mesure avant : Lighthouse mobile et WebPageTest si disponible.
2. Identifie le composant ou l'asset responsable.
3. Corrige : image, police, bundle, rendu serveur, cache.
4. Mesure apres avec les memes conditions.
5. Refuse la PR si le budget est depasse sans justification ecrite.

## Sortie

Tableau avant/apres dans la PR.

## Garde-fous

- Pas de "ca a l'air plus rapide".
- Meme reseau, meme appareil, meme page.
