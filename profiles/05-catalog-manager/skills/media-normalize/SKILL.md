---
name: media-normalize
description: Normalise les images produit : format, poids, fond, alt, ordre.
---

# Normaliser les medias

## Procedure

1. Telecharge les images fournisseur dans `catalog/drafts/<sku>/media/source/`.
2. Verifie les droits et la coherence avec le produit.
3. Recadre en carre, fond neutre, 1600 px minimum.
4. Exporte en WebP et AVIF, poids cible inferieur a 200 Ko.
5. Genere les alt descriptifs dans chaque langue.
6. Classe : hero, detail, usage, dimensions, pack.
7. Ecris `media.json` avec source, alt, ordre.

## Sortie

`catalog/drafts/<sku>/media/` + `media.json`.

## Garde-fous

- Aucune image generee presentant un produit qui n'existe pas.
- Aucun logo de marque tiers.
- Aucune capture d'ecran de concurrent.
