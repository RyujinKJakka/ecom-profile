---
name: restricted-products
description: Verifie si un produit est interdit ou reglemente sur les marches cibles.
---

# Produits restreints

## Categories a verifier

- Sante et dispositifs medicaux.
- Cosmetiques et produits de contact avec la peau.
- Jouets et articles pour enfants.
- Equipements electriques, batteries, chargeurs.
- Aliments et complements.
- Produits de securite : casques, gilets, detecteurs.
- Contrefacons et marques.
- Armes, objets tranchants, lasers.

## Procedure

1. Classe le produit dans une categorie.
2. Cherche la legislation sectorielle applicable.
3. Verifie les documents obligatoires : certificat, notice, marquage, tests.
4. Verifie les restrictions du transporteur et du processeur de paiement.
5. Conclus : autorise, autorise sous conditions, interdit.

## Sortie

Une ligne par categorie : statut, texte, document manquant.

## Garde-fous

- Le marquage CE n'est pas un label general de qualite.
- Un produit importe par tes soins change ton role : importateur.
- En cas de doute, bloquer et escalader.
