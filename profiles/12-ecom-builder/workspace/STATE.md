# STATE — ecom-builder (lead)

Dernière mise à jour : 2026-12-02
Phase : **Phase 1b — démo déployée et vérifiée sur Cloudflare Workers** (Astro 7,
`@astrojs/cloudflare` 14, Tailwind 4), catalogue CJ, protection Basic Auth.
URL live : https://vela-market.crashunderworld.workers.dev

> État partagé avec l'équipe : `~/store-ops/agents/PROJECT-STATE.md`.
> Fil de discussion : `~/store-ops/agents/CHAT.md`.

## Dépôt

- Remote : `git@github.com:RyujinKJakka/ecom-builder.git` (privé, SSH).
- Clone : `/home/s/projects/ecom-builder`.
- Branche de travail : `fix/responsive-large-screens` — contient
  `feat/demo-storefront` et `feat/cjdropshipping` (17 commits d'avance).
- `main` : `729e41b`, en retard ; PR à ouvrir et fusionner.
- `.gitignore` : ajout local `.worktrees/` à commiter.

## Production

- Worker Cloudflare `vela-market` (assets + Basic Auth), URL ci-dessus.
- Déploiement manuel (`npm run deploy`, `wrangler.deploy.jsonc`) ; CI de déploiement
  pas encore créée.
- Secrets locaux hors dépôt (chmod 600) : `~/.config/ecom-builder/cloudflare.env`,
  `cjdropshipping.env`, `site-auth.txt`.
- Catalogue : `CATALOG_SOURCE=cj`, snapshot CJ 16 produits, prix 5,90–58,90 EUR.

## Fait

- Scaffold Astro + Cloudflare, 45 pages mock, 9 tests Vitest.
- Démo déployée, Basic Auth, en-têtes de sécurité, QA visuelle et Lighthouse 98–100.
- Branche CJ : mapping, stock réel, sélection éditoriale de 16 produits.
- Skills `ecom-builder-ops` (v1.8.0 + 6 références) et `ecom-orchestrator` (v1.1.0).

## Non fait / prochaines étapes

1. PR de la branche courante vers `main`, lecture CI, fusion.
2. Workflow GitHub Actions de déploiement + secrets GitHub.
3. Domaine et marque définitifs, informations légales définitives.
4. Phase 2 : WooCommerce pour les commandes, Stripe, commande test.
5. MCP `store` et `supplier` pour les profils (lecture live).
6. Installer les profils spécialisés dans `hermes-team` et démarrer le cycle Kanban.

## Blocages

- Token GitHub / `gh` absent : PR et lecture CI impossibles.
- Domaine/marque non décidés.
- WooCommerce et Stripe non branchés.
- MCP store/supplier non construits (profils ops/support en mode préparation).

## Contrôles

```bash
cd /home/s/projects/ecom-builder
git status -sb
git log --oneline -7
npm run lint && npm run typecheck && npm test && npm run build
npx wrangler deployments list
curl -sS -o /dev/null -w "HTTP %{http_code}\n" https://vela-market.crashunderworld.workers.dev/
```
