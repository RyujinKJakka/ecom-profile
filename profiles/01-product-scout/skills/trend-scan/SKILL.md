---
name: trend-scan
description: Scan hebdomadaire des tendances par niche et par marche, avec deduplication.
---

# Scan de tendances

## Procedure

1. Charge les niches actives depuis `research/niches.yaml`.
2. Pour chaque niche et chaque marche (FR, IT, DE), collecte : Google Trends, TikTok Creative Center, Reddit, Amazon Movers.
3. Normalise les mots-cles en categories canoniques. Deux mots-cles qui designent le meme produit fusionnent.
4. Exclus les produits deja vus : `research/seen.json`.
5. Classe par acceleration, pas par volume brut.
6. Envoie le top 10 au scoring produit.

## Sortie

`research/trends/YYYY-WW.json` + top 10 lisible.

## Garde-fous

- Respecter `robots.txt` et les limites de debit.
- Pas de donnees personnelles collectees.
- Un signal isole n'est pas une tendance : deux sources minimum.
