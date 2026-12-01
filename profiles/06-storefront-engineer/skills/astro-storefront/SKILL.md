---
name: astro-storefront
description: Implemente une page ou un composant Astro coherent avec la boutique Vela Market.
---

# Astro storefront

## Checklist avant de coder

- Route et layout existants identifies (`src/pages/`, `src/layouts/`).
- Strategie de rendu : statique par defaut, route serveur (`export const prerender = false`)
  seulement pour le panier, le checkout et les webhooks.
- Source de donnees : `src/lib/catalog/` uniquement, jamais WooCommerce directement.
- Gestion des erreurs et etats vides.
- SEO : metadata, canonical, structured data.
- Deploiement : Cloudflare Workers via `@astrojs/cloudflare` et `wrangler`.

## Procedure

1. Reutilise les composants existants avant d'en creer.
2. Garde le rendu statique par defaut ; n'active une route serveur que si elle manipule
   des donnees sensibles ou personnalisees.
3. Valide les entrees cote serveur, jamais seulement cote client.
4. Gere les etats : chargement, vide, erreur, succes.
5. Ajoute les metadata et le schema Product si la page est indexable.
6. Teste sur mobile et avec une connexion lente.
7. Verifie `npm run lint`, `npm run typecheck`, `npm run build` et
   `npx wrangler deploy --dry-run --outdir=.wrangler/dry-run`.

## Sortie

Branche + PR avec captures avant/apres.

## Garde-fous

- Pas de secret expose au client : aucune valeur sensible en `PUBLIC_*`.
- Pas de fetch direct vers WooCommerce dans un composant : passer par `src/lib/catalog/`.
- Pas d'ile client (`client:*`) pour du rendu qui peut rester statique.
- Cache : `no-store` strict sur panier, checkout et `/api/*` ; cache edge uniquement
  sur les pages publiques, purge apres mise a jour catalogue.
