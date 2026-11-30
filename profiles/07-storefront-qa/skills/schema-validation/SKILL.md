---
name: schema-validation
description: Valide les donnees produit et commande contre les schemas.
---

# Validation des schemas

## Procedure

1. Valide chaque fiche contre `product.schema.json`.
2. Valide chaque record de conformite contre `compliance.schema.json`.
3. Valide chaque candidat contre `candidate.schema.json`.
4. Verifie les champs obligatoires GPSR.
5. Verifie les types, les devises et les arrondis.
6. Signale les champs supplementaires non prevus.

## Sortie

Liste des erreurs par fichier, avec chemin et valeur fautive.

## Garde-fous

- Un schema valide ne garantit pas la verite du contenu : la QA humaine reste necessaire.
- Pas de correction automatique silencieuse.
