---
name: listing-write
description: Genere une fiche produit complete, multilingue, avec SEO et blocs GPSR.
---

# Ecrire une fiche produit

## Entrees obligatoires

- `compliance/records/<sku>.json` avec statut approved
- `pricing/proposals/<sku>.json`
- Fiche fournisseur et medias
- Marches et langues

## Structure de la fiche

1. Titre : benefice + produit + qualificatif, 60 caracteres max.
2. Sous-titre : une phrase, la promesse.
3. Bullets : 5 maximum, chacune un benefice prouve.
4. Description : 150 a 250 mots, usage, matiere, entretien, ce qui est inclus.
5. Specifications : tableau.
6. FAQ : 3 objections reelles.
7. SEO : title, meta description, slug, schema Product.
8. GPSR : fabricant, personne responsable UE, identification, avertissements.
9. Livraison et retours : delais reels, pas de promesse intenable.

## Traduction

- FR, IT, DE a partir de la meme source.
- Les specifications et avertissements ne se traduisent pas librement : ils se verifient.
- Aucune unite convertie sans le mentionner.

## Sortie

`catalog/drafts/<sku>/listing.json` + rendu Markdown pour revue.

## Garde-fous

- Pas de "meilleur", "unique", "garanti" sans preuve.
- Pas de delai de livraison optimiste.
- Pas de photo non conforme au produit expedie.
