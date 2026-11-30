---
name: variant-split
description: Decoupe les variantes fournisseur en options propres (couleur, taille, pack).
---

# Decouper les variantes

## Probleme

Les fournisseurs melangent les options dans une seule chaine : `Bleu-M`, `Pack 2-Rouge-XL`.

## Procedure

1. Liste toutes les variantes avec SKU, prix, stock, image.
2. Teste chaque colonne candidate : est-ce que la majorite des variantes se decoupe de facon coherente ?
3. Applique la regle des 60 % : une colonne n'est retenue que si au moins 60 % des variantes la respectent.
4. Nomme la colonne par son contenu (couleur, taille, pack), pas par sa position.
5. Si une colonne reste ambigue, ne l'invente pas : marque `unknown` et escalade.
6. Verifie que chaque combinaison a un SKU et un stock.

## Sortie

`catalog/drafts/<sku>/variants.json` : options, valeurs, SKU, prix, stock, image.

## Garde-fous

- Pas de valeur inventee.
- Pas de variante sans stock verifie.
- Une option mal nommee coute plus cher qu'une option absente.
