---
name: publish-gate
description: Verifie les trois gates avant publication et publie ou bloque.
---

# Gate de publication

## Les trois gates

1. **Conformite** : `compliance/records/<sku>.json` = `approved`.
2. **Prix** : `pricing/proposals/<sku>.json` valide, au-dessus du plancher.
3. **QA** : carte `storefront-qa` terminee avec verdict `approved`.

## Procedure

1. Verifie la presence et la date des trois fichiers.
2. Verifie que la fiche correspond au record (memes blocs, memes avertissements).
3. Verifie que le prix publie correspond au prix propose.
4. Verifie que la QA a teste la page rendue, pas seulement les donnees.
5. Publie via `store_publish_product`.
6. Ecris `catalog/published/<sku>.json` avec la date et les references.

## Si un gate manque

Ne publie pas. Commente la carte avec le gate manquant et le responsable.

## Sortie

Publication + entree dans `catalog/published/`, ou blocage motive.

## Garde-fous

- Aucune exception, meme pour un test.
- Une publication sans QA est un incident, pas une optimisation.
