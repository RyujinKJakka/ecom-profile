---
name: freight-compare
description: Compare les options de fret et de delai vers les marches cibles.
---

# Comparer le fret

## Procedure

1. Liste les entrepots disponibles (CN, UE, US).
2. Pour chaque destination (FR, IT, DE), calcule le fret et le delai annonce.
3. Compare : economique, standard, express.
4. Verifie le suivi et le transporteur final.
5. Identifie le seuil de commande moyen qui rend l'express rentable.
6. Signale les destinations ou le delai depasse l'attente client.

## Sortie

Tableau par destination : transporteur, delai, cout, suivi, seuil de rentabilite.

## Garde-fous

- Un delai annonce de 7 jours est souvent 12 a 15 jours reels.
- Toujours verifier le pays d'expedition, pas le pays du vendeur.
- Pas de fret sans numero de suivi pour une commande payee.
