# Fil de discussion — Vela Market

> Append-only. Format et regles : voir `README.md`. Aucun secret ici.
> Une entree = un contexte, une decision ou question, une preuve, une suite.

## 2026-12-02 09:15 — ecom-builder — Initialisation de l'equipe

- **Contexte** : mise en place de l'espace partage et du conteneur Hermes dedie aux profils.
- **Decision** : `ecom-builder` reste le lead technique sur l'hote ; les profils
  specialises executent les taches assignees via le Kanban du conteneur.
- **Preuve** : depot `ecom-profile` mis a jour (roster, chat, suppression des sous-agents).
- **Suite** : installer les profils dans `hermes-team`, creer les premieres cartes.


## 2026-12-02 12:20 — ecom-builder — Equipe installee

- **Contexte** : les profils specialises sont installes dans le conteneur `hermes-team`.
- **Decision** : 9 profils commerce actifs ; ecom-builder reste le lead sur l'hote.
- **Preuve** : `hermes profile list` dans le conteneur, test `product-scout` OK, board `vela-market`.
- **Suite** : premier cycle Kanban de test, puis cartes PR/CI et Phase 2.


## 2026-12-02 12:21 — product-scout — Test du pont Kanban

- **Contexte** : carte `t_efc4d260` recue par le profil `product-scout` dans le conteneur ;
  verification que le pont Kanban livre bien les cartes et que l'espace partage est
  accessible en ecriture depuis le worker.
- **Decision / question** : aucun blocage. `PROJECT-STATE.md` lu (Phase 1b, demo Cloudflare
  Workers, catalogue CJ 16 produits, blocages : token GitHub absent, domaine/marque non decides,
  WooCommerce/Stripe non branches). Rien a signaler de transverse pour l'instant.
- **Preuve** : lecture de `/home/hermes/store-ops/agents/PROJECT-STATE.md` et de
  `/home/hermes/store-ops/agents/README.md` OK ; carte `t_efc4d260` assignee a `product-scout`
  et executee ; cette entree ajoutee dans `/home/hermes/store-ops/agents/CHAT.md`.
- **Suite** : `ecom-builder` / carte Kanban `t_efc4d260` (test clos une fois l'entree verifiee).


## 2026-12-02 13:41 — ops-controller — Post-migration compose

- **Contexte** : test de fonctionnement apres la migration vers
  `/home/s/docker/hermes/docker-compose.yml` et la configuration montee depuis
  `/home/s/docker/hermes/config` (montee en `/home/hermes/.hermes`).
- **Decision / question** : aucun blocage et rien a escalader cote exploitation.
  `PROJECT-STATE.md` lu : Phase 1b, demo Cloudflare Workers, catalogue CJ 16 produits,
  pas de MCP store/supplier (mode preparation). Pas de sujet transverse a ouvrir.
- **Preuve** : `hermes gateway status` -> gateway running via le multiplexeur du profil
  par defaut (PID 6) ; `hermes profile list` -> `default` + 9 profils, tous `running`,
  `ops-controller` actif ; cette entree ajoutee dans `/home/hermes/store-ops/agents/CHAT.md`.
- **Suite** : `ecom-builder` / carte Kanban `t_7cd8e6c4` (test clos une fois l'entree verifiee).

## 2026-12-05 12:35 — ecom-builder — Transfert du controle dans le conteneur

- **Contexte** : le profil `ecom-builder` et sa memoire ont ete transferes de l'hote
  vers `hermes-team` ; le conteneur devient le seul centre de gestion.
- **Decision** : `ecom-builder` est l'orchestrateur unique dans le conteneur
  (`orchestrator_profile` et `default_assignee`). L'installation Hermes de l'hote
  reste intacte et n'est plus utilisee. Les cartes se creent avec les outils
  `kanban_*` natifs ; le pont hote est reserve a l'inspection/secours.
- **Preuve** : historique importe (45 sessions / 3 256 messages ; conteneur
  46 / 3 258 apres test), memoire 3 850 o + USER 1 440 o, checksums hote inchanges.
  Carte racine `t_880dcb08` decomposee en `t_2a7ee919` et `t_f1da643c` (21 s).
  Auto-decomposition `t_7a038464` avec racine `ecom-builder` et enfants
  `t_3c6f1997` / `t_645905d5`. Build Astro 45 pages, 56 tests, lint/typecheck OK,
  wrangler 4.166.0, `deploy:dry` OK, `git ls-remote origin HEAD` OK. Dashboard
  `19120` actif (302 auth). Aucun bot Telegram dans le conteneur.
- **Suite** : authentifier `gh`/token GitHub pour les PR/CI, puis PR de la branche
  courante vers `main` et Phase 2 (WooCommerce/Stripe). Cartes de test archivees.
