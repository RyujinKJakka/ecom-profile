---
name: ecom-builder-ops
description: "Build/déploiement boutique Cloudflare + WooCommerce."
version: 1.8.0
author: Hermes Agent
license: MIT
metadata:
  hermes:
    tags: [ecommerce, cloudflare, woocommerce, cj, astro, tailwind, kanban]
    related_skills: [github, requesting-code-review]
---

# Ecom Builder — ops du storefront

## Quand l'utiliser

Dès qu'une tâche concerne le site e-commerce `ecom-builder` : bootstrap du dépôt, design des pages, couche catalogue,
workflow GitHub Actions, déploiement Cloudflare, raccordement CJ/WooCommerce et sources multiples.

## Source de vérité

Ordre de priorité :

1. **`workspace/brief-projet-ecommerce.md`** — brief utilisateur original, prime sur tout en cas de divergence.
2. **`workspace/HERMES.md`** — historique de préparation ; la version opérationnelle à jour est celle du dépôt.
3. Ce skill.

Le dépôt de travail réel est **`/home/s/projects/ecom-builder`** (remote
`git@github.com:RyujinKJakka/ecom-builder.git`). La version opérationnelle à jour est
**`/home/s/projects/ecom-builder/HERMES.md`** ; `workspace/HERMES.md` n'est qu'un historique de préparation.
Lire le HERMES du dépôt et `workspace/STATE.md` avant toute action.

## État et suivi

Ne pas figer l'état du projet ici. **Les docs de suivi retardent presque toujours sur le code** :
`docs/ROADMAP.md`, `docs/KANBAN.md`, `docs/CJ-DROPSHIPPING.md` et `PLACEHOLDERS.md` décrivent un état antérieur
et se contredisent avec la production (roadmap « déploiement à faire » alors que le Worker répond ; doc CJ
« aucune clé API fournie » alors que le catalogue CJ tourne). Pour toute question « où en est-on / que reste-t-il ? »,
ne jamais répondre depuis les docs : recouper `git branch -vv`, `git rev-list --left-right --count main...HEAD`,
`ls .github/workflows/`, la liste réelle de `src/pages/` et un appel authentifié sur le site.
Recette et interprétation : **`references/launch-readiness-audit.md`**.
Faits durables : ne pas supposer que `gh` est installé/authentifié ni qu'un token GitHub est disponible ; vérifier
avant de compter sur l'API. Sans accès, ne jamais inventer un statut CI. La marque et le domaine restent provisoires
tant que `PLACEHOLDERS.md` n'est pas purgé.

## Règles dures

1. **Pas de Shopify.** Produits : API **CJdropshipping** (ADR-011, `CATALOG_SOURCE=cj`) ; commandes et backend :
   WooCommerce en Phase 2. AutoDS reste écarté comme source directe (pas d'API publique) ; il pourra être ajouté
   plus tard via WooCommerce, sur demande explicite.
2. **Multi-source par abstraction.** Toute source passe par l'interface `CatalogSource` de `src/lib/catalog/`
   (`mock`, `cj`, puis `woocommerce`, et toute source future) ; aucun composant n'appelle une API directement.
   Ajouter une source ne doit pas modifier les profils ni le contrat du catalogue.
3. **Phase 1 = mock.** Le design et le build doivent tourner avec `CATALOG_SOURCE=mock` et
   `src/data/mock-products.json`, sans WooCommerce.
4. **Phase 2 = WooCommerce.** Tout accès passe par `src/lib/catalog/` (`mock.ts` / `woocommerce.ts`), jamais depuis un composant.
5. **Paiement côté serveur.** Stripe Checkout ou WooCommerce Payments ; aucune clé secrète dans le bundle client, aucun prix
   calculé uniquement côté client.
6. **Secrets hors dépôt.** `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`, clés WooCommerce et Stripe vivent dans les
   secrets GitHub / le dashboard Cloudflare / le `.env` local. Ne jamais lire ni afficher un `.env`. Sur cette machine,
   le fichier canonique est `~/.config/ecom-builder/cloudflare.env` (`chmod 600`, hors dépôt) : le charger avec
   `set -a; source …; set +a` et n'afficher que longueur/préfixe. Ne **jamais** demander à l'utilisateur de coller un
   secret dans le chat (le transcript est archivé) : donner la commande qui crée le fichier, de préférence via
   `read -rsp` pour qu'il ne reste ni à l'écran ni dans l'historique.
   Quand l'utilisateur annonce « c'est fait », **vérifier** au lieu de lancer : existence du fichier, droits
   (`chmod 600`), longueur de la valeur — jamais le contenu. S'il est absent, chercher les emplacements plausibles
   puis annoncer le chemin manquant exact ; ne pas réclamer la clé deux fois, ne pas laisser croire qu'elle est
   arrivée.
7. **Build vert avant push et avant déploiement** : `npm ci` (ou `npm install`), `npm run lint`, `npm run typecheck`,
   `npm run build`. Aucun `wrangler deploy` sans build frais : on publie `dist/client`, pas un état de mémoire.
   Branche `feat/…` ou `fix/…`, PR vers `main`.
8. **Déploiement prouvé** : HTTP 200 sur l'URL Cloudflare + contenu attendu. Un workflow vert ne suffit pas.
9. **4 réponses avant tout déploiement/import** : nom de marque (original, sans ressemblance Amazon), nom de domaine,
   URL du dépôt GitHub cible, clés API déjà disponibles (Cloudflare / GitHub / WooCommerce). Sans elles : ne rien
   déployer. Exception bornée : une **démo** sur `<worker>.workers.dev` (marque provisoire, gratuite, réversible)
   peut partir sur un go explicite de l'utilisateur (« build puis publie ») — l'annoncer comme provisoire et la
   consigner dans `PLACEHOLDERS.md` et `docs/DEPLOYMENT.md`. Le blocage dur porte sur une mise en production sous
   marque et domaine définitifs.
10. **Valeurs différées** : si l'utilisateur laisse la marque, le domaine ou des comptes ouverts, choisir des
    placeholders explicites (marque originale, domaine en `.example`) et les centraliser dans `PLACEHOLDERS.md`
    avec une recherche des occurrences (`search_files`) avant production. Ne jamais présenter une valeur provisoire
    comme définitive.

## Stack

- **Astro + `@astrojs/cloudflare`** (décision ADR-001 ; ne pas rouvrir sans ADR). **Tailwind CSS 4** via
  `@tailwindcss/vite`, Node LTS, npm, `wrangler`.
- Hébergement **Cloudflare Workers + assets** (ADR-002).
- Détail du scaffold testé : `references/astro-cloudflare-scaffold.md`.
- Catalogue : interface `CatalogSource` + implémentations mock/WooCommerce.
- Cache : pages catalogue/produit cacheables, panier/checkout en `no-store`.

## Bootstrap du dépôt (quand l'utilisateur le demande)

Suivre **`references/astro-cloudflare-scaffold.md`** : versions testées, `package.json`, config Astro/Tailwind,
adaptateur Cloudflare, ESLint, scripts et commandes de validation.

- Ne pas lancer `npm create astro` dans un dépôt qui contient déjà `docs/` : le scaffolder interactif peut écraser
  des fichiers. Préférer un scaffold manuel contrôlé, puis `npm install`.
- Le bootstrap initial (dépôt vide) peut aller directement sur `main` ; ensuite, branche courte + PR.
- Ne pas initialiser le projet ni créer le dépôt avant demande explicite.

## Assignation par Kanban (profils)

Pour un cycle de build multi-cartes, l'utilisateur attend une assignation traçable et une vérification réelle.
Le board de l'équipe vit dans le conteneur ; depuis l'hôte : `~/store-ops/agents/kanban-remote.sh ...`.

1. Créer la carte avec un brief autonome (objectif, chemins, fichiers, critères, commande de test, interdits)
   et l'assigner au profil spécialisé (`product-scout`, `supplier-scout`, `compliance-officer`, etc.).
   Une seule carte en cours par profil ; `workspace worktree` pour le code, `dir`/`scratch` sinon.
2. Ne confier à un worker que des périmètres de fichiers disjoints ; le lead garde `package.json`, la config,
   les builds, les commits, les PR et l'intégration.
3. Chaque worker lit `HERMES.md`, `docs/PRODUCT-SPEC.md`, `docs/DEMO-SPEC.md` et `docs/KANBAN.md`, et reçoit
   l'interdiction de lancer `npm install`, `git`, `astro build`, `astro dev`/`preview` ou de modifier la config.
   `astro dev` échoue sur NixOS (workerd) ; limiter une carte à une page ou deux composants.
4. Le lead vérifie lui-même : `npm run lint`, `npm run typecheck`, `npm test`, `npm run build`, routes, captures
   desktop/mobile, absence de secrets. Un rapport de worker n'est jamais une preuve suffisante. Un résultat marqué
   `TRUNCATED`/`max_iterations` est non vérifié : inspecter les fichiers écrits et relancer la validation.
5. Valider les fichiers de données (sélection, prix, traductions) avec un script déterministe : un agent peut
   inventer des `pid` ou prétendre avoir lancé un script.
6. Après chaque carte verte, commiter un checkpoint sur la branche avant la carte suivante.
7. Mettre à jour le Kanban, `docs/ROADMAP.md` et `PROJECT-STATE.md`, puis prévenir l'utilisateur seulement quand la
   page est réellement prête (build, captures, test d'interaction).
8. Poster un résumé dans `~/store-ops/agents/CHAT.md` (contexte, preuve, suite, carte liée).

## Audit UX indépendant puis amélioration

Quand l'utilisateur demande de **noter le site sur 100**, de donner des conseils puis d'améliorer :

1. **Assigner une évaluation en lecture seule** à un profil dédié (carte Kanban, par exemple
   `storefront-qa` s'il est installé), avec un barème explicite : design/hiérarchie, UX
   et parcours d'achat, responsive, accessibilité, performance/front-end, confiance/contenu, originalité de marque.
   Exiger une note globale, des sous-notes, des constats prouvés (page/élément) et 5 à 8 recommandations
   P1/P2/P3 avec impact et effort. Interdire au worker de modifier le dépôt ou de lancer un build.
2. **Vérifier ses constats** dans le code et le rendu avant d'agir : une capture ou une lecture peut être obsolète.
   Ne pas appliquer une recommandation sans reproduire le défaut.
3. **Appliquer d'abord les P1**, puis les P2 à fort impact ; après chaque lot, rebuild, captures et test
   d'interaction réel. Ne pas annoncer un nouveau score : le score initial reste l'audit initial tant qu'une
   nouvelle évaluation n'a pas été faite.
4. Documenter les notes, les améliorations et les limites restantes dans `docs/QA-DEMO.md` et `docs/KANBAN.md`,
   puis commiter avec la branche.

## Benchmark marketplace (Amazon)

Quand l'utilisateur demande d'ouvrir Amazon pour comparer les deux sites :

1. Capturer **Amazon et Vela à la même viewport** (1440×1000 desktop, 390×900 mobile si utile), puis comparer les
   captures, pas de mémoire. Pour Amazon, utiliser une **URL de recherche directe** (`/s?k=...`) et ouvrir les
   fiches via un lien `a[href*="/dp/"]` ; éviter les clics par coordonnées dans le header, qui peuvent ouvrir
   « Commandes » ou la connexion.
2. Attendre le DOM complet (`document.readyState === "complete"`, logo et texte présents) avant de conclure à un
   blocage : une première capture blanche peut précéder le rendu. Copier la capture immédiatement dans le scratch,
   avant toute navigation ; les appels navigateur peuvent réutiliser le même chemin de fichier.
3. Comparer l'ergonomie, pas seulement le style : header/recherche, densité du premier écran, cartes, fiche en
   3 colonnes, Buy Box, preuve sociale, logistique, mobile, performance et identité. Distinguer ce qui se
   **reprend** (recherche centrale, panier, Buy Box, variantes, sticky mobile) de ce qui se **construit** (photos
   réelles, date de livraison, avis, profondeur catalogue).
4. Ne jamais commiter les captures ou assets Amazon : ils restent dans le scratch. Produire une planche de
   comparaison et un tableau des écarts, sans recopier logo, flèche, couleurs signature, badges ou dark patterns.
   La page d'accueil Amazon peut être saisonnière (opération promotionnelle) : privilégier la fiche produit pour
   juger la structure stable.

Grille de comparaison, interprétation et livrable : `references/marketplace-benchmark.md`.

## Protéger la démo par mot de passe (avant marque/domaine définitifs)

1. Script `worker/auth.js` : `401` + `WWW-Authenticate` sans identifiants valides, **échec fermé** si
   `SITE_PASSWORD` est absent (un secret oublié ne laisse pas le site ouvert), comparaison à longueur constante,
   puis `return env.ASSETS.fetch(request)`.
2. **Ne pas mettre `main` dans `wrangler.jsonc`** : l'adaptateur écrit `dist/client/wrangler.json` et Wrangler
   redirige vers ce fichier, qui ne reprend pas `main` — le Worker serait silencieusement ignoré et le site
   resterait public. Créer `wrangler.deploy.jsonc` (`main`, `assets.binding: ASSETS`, `run_worker_first: true`,
   `not_found_handling: "404-page"`) et déployer avec `wrangler deploy --config wrangler.deploy.jsonc`.
3. Secrets : `wrangler secret put SITE_PASSWORD --config wrangler.deploy.jsonc` (stdin), jamais dans le dépôt.
4. Prouver les quatre cas : `401` sans identifiants, `401` mauvais mot de passe, `200` avec les bons,
   et asset `_astro/*` également `401` ; vérifier aussi qu'une route inconnue rend `404` **après**
   authentification (sinon `not_found_handling` manque).
5. Générer le mot de passe en Python (`secrets`), **pas** `openssl rand` (absent sur NixOS) : `wrangler secret
   put` accepte silencieusement une valeur vide, donc vérifier la longueur avant de déployer.

## Brancher CJdropshipping (remplace AutoDS comme source produit)

CJ a une API publique, AutoDS non : synchronisation hors build dans `src/data/cj-raw.json`, sélection par
`CATALOG_SOURCE=cj`, aucun appel réseau au build. Contrat, montage et pièges (dont `CATALOG_SOURCE` dans les
`vars` de `wrangler.jsonc` qui écrase le shell, et le `background-image` invalide qui rend les photos invisibles) :
**`references/cjdropshipping.md`**.
Obtenir la clé : l'app **API** doit d'abord être installée depuis l'App Store CJ, puis la clé se crée sur
`https://www.cjdropshipping.com/my.html#/authorize/API` — l'entrée API n'existe pas avant.

## Vérifications

```bash
hermes profile show ecom-builder
test -f ~/.hermes/profiles/ecom-builder/workspace/HERMES.md

cd /home/s/projects/ecom-builder
npm ci            # ou npm install si le lockfile vient d'être créé
npm run lint
npm run typecheck
npm run build
# Vérifier la sortie réelle de l'adaptateur avant d'écrire wrangler.jsonc :
find dist -maxdepth 2 -type f | head
```

Le build Astro + adaptateur Cloudflare 14 produit `dist/client/` (statique) et un `wrangler.json` généré.
Ne pas supposer `dist/_worker.js` : lire la sortie.

```bash
# Phase 1b seulement, après avoir créé wrangler.jsonc à partir de la sortie réelle :
# npx wrangler deploy --dry-run --outdir=.wrangler/dry-run
# (un dry-run ne contacte pas l'API : il ne prouve AUCUNE permission)
```

Habilitation Cloudflare (quelles permissions exactement, où ranger le secret, échelle de sondage lecture/écriture,
repli OAuth, réparation du token par API, commandes de preuve HTTP après déploiement) :
**`references/cloudflare-deploy-credentials.md`**. À consulter avant de demander une clé à l'utilisateur et avant
tout `wrangler deploy`.

Recette automatique après déploiement :
`BASIC_AUTH="utilisateur:motdepasse" bash scripts/verify-deploy.sh https://<worker>.<sous-domaine>.workers.dev`
(statuts, contenu, `no-store` sur `/panier`, en-têtes de sécurité, 404 attendue, routes produit/catégorie tirées du
`sitemap.xml`, hôte des canoniques et ligne `Sitemap:` de `robots.txt`). Sans `BASIC_AUTH`, un site protégé répond
`401` partout : le script s'arrête en expliquant quoi fournir — ne pas conclure à une panne. Les pages légales
vivent sous `/legal/<slug>/` : lire les vrais chemins dans `dist/client` avant de conclure à un 404.

En-têtes : `public/_headers` est versionné (no-store sur `/panier` et `/checkout`, `immutable` sur `/_astro`,
en-têtes de sécurité sur `/*`) ; l'adaptateur le fusionne avec sa règle `/_astro` injectée, sans doublon — après
ajout, rebuild obligatoire pour vérifier le `dist/client/_headers` fusionné. Un déploiement réussi se consigne
(URL + version id) dans `docs/DEPLOYMENT.md` et `workspace/STATE.md`, puis se commite sur la branche de travail.

En Phase 2 :

```bash
CATALOG_SOURCE=woocommerce npm run build
# vérifier au moins une fiche produit issue de WooCommerce, prix et stock réels
```

### QA visuelle

Un build vert ne prouve pas le rendu. Servir `dist/client` (sur NixOS, `astro dev`/`preview` peuvent échouer à
cause de `workerd`), capturer au minimum 390, 768, 1024 et 1280 px, inspecter les images, puis vérifier les liens
internes avec `python3 scripts/check-links.py dist/client`.

Captures d'une page servie en local (URL `127.0.0.1` non joignable depuis l'outil navigateur) :

```bash
python3 -m http.server 4321 --bind 127.0.0.1 --directory dist/client   # en tâche de fond
chromium --headless=new --no-sandbox --disable-gpu --hide-scrollbars --window-size=1440,1150 \
  --virtual-time-budget=10000 --run-all-compositor-stages-before-draw \
  --screenshot=/tmp/capture.png "http://127.0.0.1:4321/produit/<slug>/"
```

Puis inspecter le PNG à la vision. **Une URL présente dans le HTML ne prouve pas que l'image s'affiche** : une
déclaration CSS invalide est ignorée en silence, donc juger sur le pixel, pas sur le balisage. Lancer aussi Lighthouse mobile sur l'accueil et la fiche
produit : viser A11y/SEO/BP 100 et corriger `color-contrast` comme `label-content-name-mismatch`. Recette complète,
pièges de layout, **tests d'interaction locaux (panier, filtres, overflow)** et commandes Lighthouse :
`references/storefront-visual-qa.md`.

## Pièges

- **Largeur de page** : toutes les pages, le header et le footer utilisent l'utilitaire `.shell`
  (`src/styles/global.css` : centré, max 105 rem = 1680 px, gouttières 1/1,5/2/2,5 rem), jamais
  `mx-auto max-w-7xl px-4 sm:px-6 lg:px-8`. Revenir à un `max-w-7xl` isolé désaligne une section du reste ;
  pour une lecture longue (légal), plafonner la colonne (ex. `minmax(0,60rem)`) au lieu de rétrécir le conteneur.
  Contrôle : mesurer `document.documentElement.scrollWidth` et la largeur de `.shell` aux viewports 390 / 768 /
  1024 / 1280 / 1440 / 1920 / 2560 (CDP `Emulation.setDeviceMetricsOverride` + `Runtime.evaluate`), pas
  seulement à 1280.
- **Déployer le catalogue mock par erreur** : `npm run build` (sans variable) part sur `CATALOG_SOURCE=mock`
  (30 produits) et écrase la sélection CJ de production. Avant tout `npm run deploy`, lancer
  `CATALOG_SOURCE=cj npm run build` puis vérifier `ls dist/client/produit | wc -l` = **16** (et non 30) ; après
  déploiement, `sitemap.xml` doit contenir 16 `/produit/`. Le bon comptage se prouve, il ne se suppose pas.
- **Confondre Pages et Workers** : le dossier buildé diffère (`dist/`, `.open-next/`, `.vercel/output/static`). Avec
  Astro 7 + `@astrojs/cloudflare` 14 en `output: "static"`, la sortie est `dist/client/` avec un `wrangler.json`
  généré. Lire la sortie réelle avant d'écrire `wrangler.jsonc`.
- **Préfixe `PUBLIC_`/`NEXT_PUBLIC_` sur un secret** : la valeur part dans le bundle. Interdit.
- **Cache trop large** : ne jamais cacher panier/checkout ; purger le cache produit après mise à jour WooCommerce.
- **Images fournisseur lourdes** : passer en WebP/AVIF et fixer les dimensions.
- **Contrôle CI `.env`** : ne pas utiliser `grep -E '\.env($|\.)'`, qui attrape `.env.example`. Filtrer
  explicitement : `git ls-files | grep -E '(^|/)\.env' | grep -vE '(^|/)\.env\.example$'`. Tester le workflow
  localement avant de le pousser, sinon la première CI est rouge pour un faux positif.
- **Diagramme** : rendu PNG reproductible avec
  `chromium --headless=new --no-sandbox --disable-gpu --hide-scrollbars --force-device-scale-factor=2 --window-size=1280,1150 --virtual-time-budget=4000 --screenshot=docs/diagrams/architecture.png file:///.../architecture.html`.
  Inspecter le PNG à la vision avant commit : labels tronqués et flèches qui traversent les boîtes sont fréquents.
  SVG n'a pas de z-index : dessiner les labels après les rectangles opaques, ou les placer hors des boîtes ;
  sinon le rect de masquage les recouvre.
- **Bootstrap vs PR** : le tout premier commit va sur `main` (dépôt vide) ; ensuite, branche courte + PR. La
  protection de `main` peut nécessiter GitHub Pro/Team sur un dépôt privé ; sans token admin, la documenter dans
  `docs/REPO-SETUP.md` et l'appliquer par convention.
- **404 GitHub sur un dépôt privé** : GitHub renvoie 404 sur l'URL du dépôt, `compare` et `pull/new` quand la
  session n'est pas authentifiée avec un compte ayant accès. Vérifier `git ls-remote --heads origin` : si la
  branche est là, le lien n'est pas cassé et le push a réussi. Demander la connexion au propriétaire ; ne pas
  recréer la branche, ne pas conclure à un échec de push et ne jamais inventer une PR. Sans `gh` authentifié,
  fournir le lien `pull/new/<branche>` avec la mention « 404 sans session GitHub authentifiée ».
- **NixOS + workerd npm** : le binaire `workerd` installé par npm est dynamique et ne démarre pas sur NixOS.
  Configurer l'adaptateur avec `cloudflare({ prerenderEnvironment: "node" })` pour le prérendu statique ; ce n'est
  pas un abandon de Cloudflare, seulement le moteur de build.
- **npm 12 bloque les scripts d'installation** : `esbuild` et `workerd` peuvent être bloqués. Approuver les paquets
  de confiance (`npm install-scripts approve esbuild workerd`) puis `npm rebuild esbuild workerd` avant de builder.
- **Tailwind 4** : utiliser `@tailwindcss/vite` + `@import "tailwindcss"` ; ne pas installer `@astrojs/tailwind`.
  Pour des couleurs variables venues de JSON, passer par des variables CSS inline plutôt que par des classes
  dynamiques que Tailwind ne génère pas.
- **TypeScript 6 et `baseUrl`** : `npx tsc -p tsconfig.json` peut échouer (TS5101, `baseUrl` déprécié) alors que le
  projet est sain. La vérification de référence est `npm run typecheck` (`astro check`), qui couvre les `.astro` et
  les scripts. Ne pas « corriger » la config en supprimant les alias sans revalider le build.
- **Build vert ≠ composant rendu** : un composant non importé par une page passe le build. `astro check` le
  typecheck, mais seule une route qui l'utilise + capture le prouve. Pour la preuve, servir `dist/client` (pas
  `astro dev` sur NixOS), capturer 390/768/1024/1280 et lancer `python3 scripts/check-links.py dist/client`.
  Vérifier chaque page demandée, pas seulement l'accueil.
- **Script de variante non scopé** : une fiche produit qui affiche aussi des cartes « similaires » partage les
  attributs `[data-add-to-cart]` / `[data-buy-now]`. Un script global réécrit le `dataset` des cartes voisines et
  ajoute le mauvais produit. Marquer la Buy Box (`data-buybox`) et n'interroger que ses descendants ; vérifier après
  un changement de variante qu'une carte similaire garde son propre `data-product-id`, son titre et son prix.
- **Header oublié à 768/1024** : les captures 390/1280 ne voient ni la navigation secondaire qui passe sur deux
  lignes à 768 px, ni la recherche tronquée à 1024 px par le select de catégorie. Ajouter `whitespace-nowrap`,
  raccourcir le libellé du méga-menu sous `lg`, masquer select/localisation sous `xl` ; contrôler ces deux largeurs
  dans la matrice responsive.
- **Accessibilité** : un `aria-label` qui ne contient pas le texte visible déclenche `label-content-name-mismatch` ;
  un petit texte blanc sur `coral-500` échoue au contraste 4,5:1. Utiliser `coral-700` pour les badges et un
  `coral-600` plus sombre pour le texte, puis revérifier Lighthouse.
- **Ajout rapide d'un produit à variantes** : une carte qui envoie l'id de base alors que la fiche envoie
  `base::variante` crée une ligne sans variante et un doublon. Si `product.variants` est non vide, remplacer
  l'ajout rapide par un lien « Choisir une variante » vers la fiche ; ne garder `data-add-to-cart` que pour les
  produits sans variantes.
- **Stock du panier** : transporter `stock` dans `CartItem` (`data-product-stock` → `readPayload` → `addToCart`),
  plafonner `clampQuantity` et le bouton `+` au stock réel ; les articles localStorage existants sans `stock`
  gardent un plafond de secours (99). Tester avec un article stock 3 : cliquer jusqu'à 3, vérifier `+` désactivé,
  puis re-interroger le bouton après chaque rendu (le re-render remplace le nœud DOM).
- **Barre d'achat mobile** : sous `lg`, une barre fixe prix + CTA doit être synchronisée par le script de variante
  (prix, stock, `disabled`) et déclencher le bouton de la Buy Box. Ajouter un spacer `h-20 lg:hidden` pour ne pas
  masquer le bas de page ; tester à 390 et 768 px et vérifier l'id de la ligne ajoutée au panier.
- **Lighthouse 100 ne signifie pas zéro défaut** : lire les audits, pas seulement le score. Un
  `aria-label` sur un lien-image contenant des badges déclenche `label-content-name-mismatch` même avec A11y 100.
  Retirer l'`aria-label` et placer un `<span class="sr-only">Voir la fiche de …</span>` **dans** le lien ; le nom
  accessible contient alors le texte visible.
- **Seeds QA dans `dist/client`** : créer les harnais `qa-seed-*.html` après le build, jamais avant ; ils comptent
  comme pages/liens dans `check-links.py`. Ajouter `<meta charset="utf-8">` dans le seed, sinon les textes français
  et emojis injectés dans localStorage deviennent du mojibake (faux défaut de rendu). Rebuild final pour nettoyer.
- **Workers Kanban** : ne jamais les laisser lancer `npm install`, `git`, un build ou modifier `package.json`/config ;
  ils écrivent des fichiers disjoints, le lead intègre et prouve le build.
- **Édition d'un attribut Astro contenant une expression** : changer la valeur d'un attribut qui contient `{…}` ou un
  template literal casse facilement la fermeture (backtick ou accolade) sans que le texte recherché paraisse faux.
  Après une telle édition, lancer `npm run typecheck` avant de conclure — c'est lui qui voit l'expression tronquée,
  pas la lecture du diff.
- **Token Cloudflare en lecture seule (piège silencieux)** : `wrangler deploy` échoue sur
  `assets-upload-session` avec `No access to the specified resource` alors que `wrangler whoami` réussit, que
  `GET /workers/scripts` renvoie `success: true` et qu'un script absent répond `10007 This Worker does not exist`
  (un 10007 **est** la preuve que la lecture passe). Confirmer avec
  `PUT /accounts/<id>/workers/scripts/<nom-probe>` : la même erreur générique, sans code, signifie que la
  permission `Workers Scripts: Edit` est absente (token créé en *Read*). `wrangler versions upload` ne sert pas
  de test : Cloudflare le refuse d'abord (« Worker does not yet exist »). Corriger en **éditant** le token — la
  valeur du token ne change pas, seul son scope est mis à jour ; pas besoin de réécrire le fichier de secrets.
  Un « j'ai mis les droits » de l'utilisateur n'est **pas** une preuve : re-sonder l'écriture et comparer l'`id`
  de `/user/tokens/verify` — même `id` et toujours refusé = édition non sauvegardée ; `id` différent = un nouveau
  token a été créé mais l'ancien est encore dans le fichier. Sans droit `User API Tokens`, on ne peut pas corriger
  le token par API (9109) : renvoyer l'utilisateur vers le dashboard ou proposer `wrangler login` (OAuth approuvé
  dans **son** navigateur connecté, jamais dans le navigateur automatisé).
- **Origine d'un produit** : avec CJ, la vérité est le snapshot `src/data/cj-raw.json` (produit, prix, stock,
  variantes) ; avec AutoDS (écarté), elle était dans WooCommerce. Chercher une donnée manquante dans le snapshot et
  le mapping, pas dans les composants du frontend.
- **URL publique figée dans la config** : un `site:` écrit en dur dans `astro.config` (ou un `public/robots.txt`
  statique) publie des canoniques, un sitemap et un `robots.txt` qui pointent vers `.example`, donc vers un domaine
  inexistant — le SEO travaille contre le site. Dériver `site` de `process.env.SITE_URL ?? <URL réelle>` et générer
  `robots.txt` depuis `Astro.site`. Avant chaque déploiement, `grep -rl '\.example' dist/client` doit ne rien
  renvoyer ; le jour du domaine définitif, `SITE_URL=https://… npm run build` suffit.
- **Vérifier le rayon d'une fiche depuis son HTML** : `data-category` n'existe que sur les cartes produit ; une
  fiche dont le rayon ne contient qu'un seul produit n'affiche aucune carte « similaires » et paraît sans catégorie.
  Lire le JSON-LD (`"category":"…"`) ou le fil d'Ariane, jamais `data-category`, pour contrôler un classement.
- **Copie Amazon** : inspiration ergonomique seulement, jamais la marque, le logo, la flèche ou les couleurs signature.
- **Légal** : retours 30 jours = politique commerciale, sans réduire le droit légal de rétractation de 14 jours.
  Avant toute ouverture publique, réclamer au humain : raison sociale, SIRET/TVA/RCS, adresse de retour, médiateur
  de la consommation, DPO et durées de conservation. **GPSR** : un produit importé hors UE doit afficher un
  responsable UE identifié (nom + adresse) ; CJ ne le fournit pas systématiquement, et un produit sans responsable
  UE ne se met pas en vente — c'est un motif de retrait, pas une ligne de checklist.
