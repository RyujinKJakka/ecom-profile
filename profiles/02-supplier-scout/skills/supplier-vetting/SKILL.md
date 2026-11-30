---
name: supplier-vetting
description: Evalue un fournisseur : fiabilite, stock, delais, litiges, documents, conformite.
---

# Evaluer un fournisseur

## Grille

| Critere | Poids | Preuve attendue |
|---|---|---|
| Delai constate vers la cible | 25 | Historique, avis, tracking |
| Fiabilite stock | 20 | Taux de rupture, stock temps reel |
| Documents conformite | 20 | Fiche, certificat, fabricant, personne UE |
| Qualite produit | 15 | Echantillon, photos, avis |
| Prix rendu | 10 | Devis detaille |
| Communication | 10 | Delai de reponse, langue |

## Procedure

1. Identifie le fournisseur reel derriere la fiche (pas le revendeur).
2. Demande : stock actuel, delai de preparation, transporteur, pays d'expedition.
3. Verifie les avis recents et les litiges, pas seulement la note moyenne.
4. Demande les documents : fiche technique, certificat, coordonnees fabricant.
5. Note chaque critere avec une preuve datee.
6. Rejette si un critere critique est a zero, quel que soit le total.

## Sortie

`suppliers/quotes/<sku>/<supplier>.json` avec score, preuves, statut `recommended`, `backup` ou `rejected`.

## Garde-fous

- Pas de fournisseur recommande sans documents.
- Pas de fournisseur recommande sans delai verifie.
- Un prix tres bas est un signal d'alerte, pas un argument.
