---
name: competitor-price-map
description: Cartographie les prix concurrents et identifie les positionnements.
---

# Carte des prix concurrents

## Procedure

1. Identifie 5 concurrents qui vendent le meme produit ou une alternative proche.
2. Releve : prix, bundle, frais de port, delai, garantie.
3. Normalise en prix TTC rendu (produit + port).
4. Classe : entree de gamme, milieu, premium.
5. Identifie l'ecart de valeur, pas seulement l'ecart de prix.
6. Conclus : position tenable, position risquee, position impossible.

## Sortie

`pricing/competitors/<sku>.md` avec tableau et recommandation.

## Garde-fous

- Comparer des produits comparables, pas un prix d'appel a un bundle.
- Noter la date du releve.
- Ne pas conclure sur un seul concurrent.
