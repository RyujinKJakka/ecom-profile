# PROJECT-STATE — Vela Market

> Snapshot partage. Mis a jour par `ecom-builder` apres chaque lot.
> Le fil de discussion est dans `CHAT.md`.

Derniere mise a jour : 2026-12-02
Phase : Phase 1b — demo deployee sur Cloudflare Workers, catalogue CJ, Basic Auth.
URL : https://vela-market.crashunderworld.workers.dev
Version deployee : a confirmer avec `npx wrangler deployments list`
Branche de travail : `fix/responsive-large-screens` (contient `feat/demo-storefront`
et `feat/cjdropshipping`) ; `main` est en retard de 17 commits.
Catalogue : `CATALOG_SOURCE=cj`, snapshot CJ 16 produits, prix 5,90–58,90 EUR.

## Prochaines etapes

1. PR de la branche courante vers `main`, lecture CI, fusion.
2. Workflow GitHub Actions de deploiement + secrets GitHub.
3. Domaine et marque definitifs, informations legales definitives.
4. Phase 2 : WooCommerce pour les commandes, Stripe, commande test.
5. MCP `store` et `supplier` pour les profils (lecture live commandes/stock).

## Blocages

- Token GitHub / `gh` absent : PR et lecture CI impossibles.
- Domaine et marque non decides.
- WooCommerce et Stripe non branches.
- MCP store/supplier non construits : les profils ops/support/growth/finance
  travaillent en mode preparation (fichiers), pas en lecture live.

## Regle de mise a jour

Chaque lot termine ajoute une entree dans `CHAT.md` et met a jour ce fichier
(phase, version, blocages, prochaine etape). Ne jamais y mettre de secret.
