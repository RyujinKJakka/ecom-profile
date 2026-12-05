# PROJECT-STATE — Vela Market

> Snapshot partage. Mis a jour par `ecom-builder` apres chaque lot.
> Le fil de discussion est dans `CHAT.md`.

Derniere mise a jour : 2026-12-05
Phase : Phase 1b — demo deployee sur Cloudflare Workers, catalogue CJ, Basic Auth ;
controle transfere au conteneur `hermes-team` le 2026-12-05.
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

- `gh` installe mais non authentifie : PR/CI impossibles tant qu'aucun token GitHub
  n'est fourni ; `git push` via SSH fonctionne depuis le conteneur.
- Domaine et marque non decides.
- WooCommerce et Stripe non branches.
- MCP store/supplier non construits : les profils ops/support/growth/finance
  travaillent en mode preparation (fichiers), pas en lecture live.

## Regle de mise a jour

Chaque lot termine ajoute une entree dans `CHAT.md` et met a jour ce fichier
(phase, version, blocages, prochaine etape). Ne jamais y mettre de secret.


## Equipe

- 2026-12-02 : 9 profils installes dans le conteneur `hermes-team`
  (product-scout, supplier-scout, compliance-officer, pricing-strategist,
  catalog-manager, ops-controller, customer-care, growth-marketer, finance-controller).
- Pont Kanban : `/home/s/store-ops/agents/kanban-remote.sh` (hote) -> `docker exec`.
- Gateway du conteneur actif ; board `vela-market`.


## Limites Phase 1

- MCP `store`, `supplier`, `analytics`, `payments`, `email`, `ads` non construits :
  desactives dans les profils. Les travaux passent par les fichiers de `~/store-ops/`.
- Browser/CDP non configure dans le conteneur : utiliser le web search pour la veille.
- `image_gen` et `vision` dependent du provider ; ne pas bloquer une tache dessus.


## Conteneur hermes-team

- Compose : `/home/s/docker/hermes/docker-compose.yml`
- Config Hermes isolee : `/home/s/docker/hermes/config` (`/home/hermes/.hermes`)
- Lanceur/caches : `/home/s/docker/hermes/local` (`/home/hermes/.local`)
- Ports publies : 19119 -> 9120 (webapp) et 19120 -> 9121 (dashboard, auth) ;
  gateway PID 1 ; timer systemd actif.
- Ancien volume `hermes-team-home` conserve comme sauvegarde.
- Ne jamais monter `/home/s/.hermes` dans le conteneur.

## Controle conteneur (2026-12-05)

- `hermes-team` est le seul centre de gestion : orchestration, build, tests,
  deploiement (sur demande), PR et espace partage.
- Profil `ecom-builder` importe dans le conteneur avec tout son historique :
  45 sessions / 3 256 messages, memoire 3 850 o + profil utilisateur 1 440 o.
- L'installation Hermes de l'hote (`/home/s/.hermes`) est intacte (checksums
  verifies) et n'est plus utilisee.
- Kanban global : `orchestrator_profile=ecom-builder`, `default_assignee=ecom-builder`,
  `auto_decompose=true`, `max_in_progress_per_profile=1`.
- Tests reussis : carte racine `t_880dcb08` -> enfants `t_2a7ee919` (product-scout)
  et `t_f1da643c` (supplier-scout) ; auto-decomposition `t_7a038464` -> racine
  `ecom-builder` + enfants `t_3c6f1997` / `t_645905d5`. Cartes de test archivees.
- Toolchain conteneur : Node 24.23.0, npm 11.21.3, wrangler 4.166.0, gh 2.46.0,
  git/ssh. Build Astro 45 pages OK, 56 tests OK, lint/typecheck OK,
  `deploy:dry` OK, `git ls-remote origin HEAD` OK.
- Depot site monte en ecriture ; `node_modules` et caches dans des volumes separes.
  Secrets `cloudflare.env`, `cjdropshipping.env`, `site-auth.txt` dans
  `/home/s/docker/hermes/secrets` (ro, 600) ; cle SSH dans
  `/home/s/docker/hermes/ssh` (ro, 600).
- Aucun bot de messagerie dans le conteneur : tokens Telegram retires et plateforme
  desactivee.
