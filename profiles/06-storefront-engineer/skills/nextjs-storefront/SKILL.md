---
name: nextjs-storefront
description: Implemente une page ou un composant Next.js App Router coherent avec la boutique.
---

# Next.js storefront

## Checklist avant de coder

- Route et layout existants identifies.
- Strategie de rendu : serveur, client, statique.
- Source de donnees : API interne, cache, base.
- Gestion des erreurs et etats vides.
- SEO : metadata, canonical, structured data.

## Procedure

1. Reutilise les composants existants avant d'en creer.
2. Garde les composants serveur par defaut, client seulement si necessaire.
3. Valide les entrees cote serveur, jamais seulement cote client.
4. Gere les etats : chargement, vide, erreur, succes.
5. Ajoute les metadata et le schema Product si la page est indexable.
6. Teste sur mobile et avec une connexion lente.

## Sortie

Branche + PR avec captures avant/apres.

## Garde-fous

- Pas de secret en variable publique.
- Pas de fetch non mis en cache sur une page statique.
- Pas de composant client pour du rendu qui peut rester serveur.
