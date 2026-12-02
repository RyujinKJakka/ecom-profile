# HERMES.md — Architecture & règles du projet e-commerce

> **Version historique de préparation.** La version opérationnelle et à jour vit dans
> `/home/s/projects/ecom-builder/HERMES.md` (dépôt `RyujinKJakka/ecom-builder`). Ce fichier est conservé pour
> référence ; en cas de divergence, le HERMES du dépôt prime.
>
> Fichier de référence du dépôt. À placer à la racine du dépôt GitHub.
> Tout agent (Hermes ou autre) et tout contributeur doit le lire avant de modifier le projet.
>
> **Source** : `brief-projet-ecommerce.md` (brief utilisateur du 2026-11-21). Ce document en est la version
> opérationnelle développée ; en cas de doute, le brief fait foi.

## 1. Vision & stack technique

Boutique en ligne **multi-catégories** à l'ergonomie inspirée d'Amazon, versionnée sur **GitHub**, compilée avant mise en ligne (**Build**) et déployée sur **Cloudflare**.

**Shopify n'est pas retenu pour ce projet.** Le backend catalogue et commandes est **WooCommerce**, alimenté par **AutoDS**. Le paiement passe par **Stripe Checkout** ou **WooCommerce Payments**, côté serveur uniquement.

### Architecture retenue (headless, compatible AutoDS)

| Couche | Choix |
|---|---|
| Code, composants, pages, configs | **GitHub** — source de vérité |
| Frontend | **Next.js** avec `@opennextjs/cloudflare` **ou** **Astro** avec `@astrojs/cloudflare` (hybride SSR/SSG) + **Tailwind CSS** |
| Hébergement | **Cloudflare Pages** ou **Cloudflare Workers Assets**, déploiement via `wrangler` |
| Catalogue Phase 1 | Données de démonstration typées, locales au repo (`src/data/mock-products.json`) |
| Catalogue Phase 2 | API REST **WooCommerce** dédiée, alimentée par **AutoDS** |
| Paiement | **Stripe Checkout** ou **WooCommerce Payments** — création de session côté serveur |
| Médias & perf | WebP/AVIF, lazy loading, CDN Cloudflare, Cache Rules |

**AutoDS ne se connecte nativement qu'à WooCommerce, Shopify ou Wix.** Comme Shopify est exclu, le pont obligatoire est :

```
AutoDS  →  WooCommerce (produits, prix, stocks, commandes)  →  API REST  →  frontend Cloudflare
```

Ne pas tenter d'intégration directe à une API AutoDS : elle n'est pas publique.

### Décision de framework

Choisir **une seule** option au bootstrap et la consigner ici (ou dans un ADR) :

- **Next.js + `@opennextjs/cloudflare`** — si le projet a besoin de routes serveur riches, de Server Actions et d'un écosystème React complet.
- **Astro + `@astrojs/cloudflare` (hybride)** — si le rendu majoritairement statique et la performance priment, avec des îlots serveur ciblés.

Ne jamais mélanger les deux dans le même dépôt.

### Couche catalogue obligatoire

Tout accès produit passe par `src/lib/catalog/`, jamais directement depuis un composant :

```
src/lib/catalog/
├── index.ts          # interface CatalogSource commune
├── mock.ts           # Phase 1 : lit src/data/mock-products.json
└── woocommerce.ts    # Phase 2 : API REST WooCommerce + mapping
```

L'implémentation active est choisie par `CATALOG_SOURCE` (`mock` ou `woocommerce`). Le reste du code ne connaît que l'interface.

## 2. Exigences design & UX (inspiration Amazon)

Reproduire l'**efficacité ergonomique** d'une grande marketplace, sans copier la marque, le logo, la flèche, les couleurs ou les éléments déposés d'Amazon.

### Header sticky

- Logo original de la marque.
- Sélecteur de catégorie + grande barre de recherche centrale avec **auto-complétion**.
- Accès rapide **Compte**, **Suivi de commande**, **Panier** avec compteur en temps réel.
- Navigation secondaire : méga-menu « Toutes nos catégories », **Meilleures ventes**, **Nouveautés**, **Offres du jour**.

### Page d'accueil

- Bannière héroïque promotionnelle (carrousel léger, pas de librairie lourde).
- Grilles de cartes par univers/catégories : **4 colonnes desktop, 2 mobile**.
- Carrousels horizontaux : « Meilleures ventes », « Offres flash », « Sélection du moment ».

### Pages catégories & recherche

- Barre latérale de filtres : catégorie, fourchette de prix, note client minimum, disponibilité / livraison rapide.
- Grille paginée : **24 à 36 produits maximum par page** pour préserver la vitesse.
- Cartes produits denses : image carrée propre, titre tronqué à 2 lignes, note en étoiles + nombre d'avis, prix actuel + prix barré éventuel, badge « Livraison rapide ».

### Fiche produit — 3 colonnes sur desktop

- **Colonne gauche** : galerie photos, vignettes cliquables, zoom.
- **Colonne centrale** : titre clair, note + lien vers les avis, sélecteur de variantes (couleur, taille), liste à puces « À propos de cet article ».
- **Colonne droite (Buy Box)** : prix, statut stock (« En stock »), estimation du délai de livraison, sélecteur de quantité, boutons **« Ajouter au panier »** et **« Acheter maintenant »**, badges de réassurance (paiement sécurisé, retours 30 jours).
- **Bas de page** : description détaillée + section Avis clients.

### Mobile first

Toutes les pages doivent être parfaitement navigables sur smartphone : Buy Box visible sans scroll excessif, filtres en tiroir/drawer, zones tactiles ≥ 44 px.

### Qualité transversale

- Accessibilité : contraste, `alt`, focus visible, navigation clavier, lien d'évitement.
- SEO : titres/meta uniques, canonical, OpenGraph, JSON-LD `Product` + `BreadcrumbList`, sitemap, `robots.txt`.
- Performance : Lighthouse mobile visé ≥ 90 sur Performance, Accessibilité et SEO ; JS client minimal.

## 3. Structure du dépôt GitHub

```text
├── .github/
│   └── workflows/
│       └── deploy-cloudflare.yml   # CI/CD : Install -> Lint -> Build -> Deploy Cloudflare
├── src/
│   ├── components/                 # Header, MegaMenu, SearchBar, ProductCard, BuyBox, Footer
│   ├── layouts/                    # Layout principal + SEO meta tags
│   ├── pages/ (ou app/)            # Accueil, Catégorie, Produit, Recherche, Panier, Légal
│   ├── lib/
│   │   ├── catalog/                # Adaptateur unifié (mock JSON Phase 1 -> WooCommerce API Phase 2)
│   │   └── cache/                  # Stratégies de cache Cloudflare
│   └── data/
│       └── mock-products.json      # Catalogue de test pour valider le design avant AutoDS
├── public/                         # Assets statiques (favicon, placeholders)
├── wrangler.toml / wrangler.jsonc  # Configuration Cloudflare Pages/Workers
├── .env.example                    # Modèle des variables d'environnement (sans valeurs secrètes)
├── .gitignore                      # Doit ignorer .env*, node_modules, dist, .wrangler
├── HERMES.md                       # Ce fichier d'instructions
└── package.json
```

Adapter les chemins au framework choisi (`src/pages/` pour Astro, `app/` ou `src/app/` pour Next.js), sans changer l'organisation logique.

## 4. Workflow GitHub → Build → Cloudflare

### Règles de développement

1. Toujours travailler sur une branche dédiée (`feat/...`, `fix/...`) et valider localement avant de merger sur `main`.
2. Avant tout `git push`, exécuter et faire passer :

```bash
npm install
npm run lint
npm run build
```

3. Vérifier qu'aucun fichier sensible (`.env`, clés privées, `.wrangler/`) n'est suivi par Git (`git status`, `git ls-files`).
4. Commits atomiques, messages clairs. Jamais de `push --force` sur `main`.
5. `main` est protégée : merge par pull request avec build vert.

### Pipeline CI/CD — `.github/workflows/deploy-cloudflare.yml`

À chaque push sur `main` :

1. Checkout du dépôt.
2. Installation de **Node.js LTS** + dépendances (`npm ci`).
3. Lint puis build de production (`npm run build`).
4. Déploiement du dossier buildé (`dist/`, `.open-next/` ou `.vercel/output/static` selon la stack) sur Cloudflare via `cloudflare/wrangler-action`, avec les secrets GitHub :
   - `CLOUDFLARE_API_TOKEN`
   - `CLOUDFLARE_ACCOUNT_ID`

Le workflow doit aussi tourner sur les pull requests en mode **build seul** (sans déploiement).

### Variables d'environnement

À stocker dans le dashboard Cloudflare et dans un `.env` local **non versionné**. `.env.example` ne contient que des noms, jamais de valeurs.

| Variable | Rôle | Exposition |
|---|---|---|
| `CATALOG_SOURCE` | `mock` (Phase 1) ou `woocommerce` (Phase 2) | build |
| `WOOCOMMERCE_URL` | URL du backend WooCommerce connecté à AutoDS | serveur |
| `WOOCOMMERCE_CONSUMER_KEY` | Clé API WooCommerce | **secret** |
| `WOOCOMMERCE_CONSUMER_SECRET` | Secret API WooCommerce | **secret** |
| `STRIPE_PUBLIC_KEY` | Clé publishable Stripe | client |
| `STRIPE_SECRET_KEY` | Clé secrète Stripe | **secret serveur** |
| `SITE_URL` | URL canonique du site | build |
| `PUBLIC_SITE_NAME` / `NEXT_PUBLIC_SITE_NAME` | Nom affiché | client |

Règles :

- Aucune clé secrète ne doit être préfixée `PUBLIC_` / `NEXT_PUBLIC_` : ces préfixes exposent la valeur au navigateur.
- Les appels WooCommerce et Stripe se font **côté serveur** (route serveur, Worker, Server Action ou API route).
- `.env*` est ignoré par Git ; `.env.example` est le seul fichier d'exemple versionné.

## 5. Règles impératives

1. **Backend unique : WooCommerce.** Le backend est WooCommerce, alimenté par AutoDS ; Shopify et Wix ne sont pas utilisés. Toute proposition réintroduisant Shopify est hors sujet.
2. **Pas de secrets dans le dépôt.** Tokens Cloudflare, clés WooCommerce et Stripe vivent dans les secrets GitHub / le dashboard Cloudflare / le `.env` local.
3. **Phase 1 sans dépendance externe.** Le design et le build doivent fonctionner avec `CATALOG_SOURCE=mock`, sans WooCommerce ni AutoDS.
4. **Phase 2 via WooCommerce uniquement.** AutoDS pousse vers WooCommerce ; le frontend lit l'API REST WooCommerce via `src/lib/catalog/woocommerce.ts`.
5. **Paiement côté serveur.** Jamais de clé secrète Stripe dans le bundle client ; jamais de montant calculé uniquement côté client.
6. **Cache maîtrisé.** Pages catalogue/produit cacheables avec purge à la mise à jour ; panier, checkout et routes personnalisées en `no-store`.
7. **Images optimisées.** WebP/AVIF, dimensions explicites, `loading="lazy"` hors héros, pas d'image fournisseur brute de plusieurs Mo.
8. **Données produit non inventées.** En Phase 1, les données mock sont marquées comme fictives ; en Phase 2, prix/stocks/avis viennent de WooCommerce.
9. **Conformité légale.** Mentions légales, CGV, confidentialité RGPD, politique de retours, contact. Les « retours 30 jours » sont une politique commerciale qui ne peut pas réduire le droit légal de rétractation de 14 jours.
10. **Identité originale.** Inspiration ergonomique uniquement ; aucun nom, logo, flèche, couleur signature ou élément déposé d'Amazon.
11. **Validation avant déploiement.** Un déploiement n'est considéré réussi qu'après vérification HTTP 200 de l'URL Cloudflare et contrôle du contenu attendu.
12. **Dépenses et comptes.** Toute dépense (domaine, plan Cloudflare payant, Stripe) ou création de compte est une action humaine ; l'agent prépare, l'humain valide.

## 6. Checklist de lancement

### Phase 1 — Fondation & design (immédiat)

- [ ] Initialiser le projet : **Astro** ou **Next.js** + **Tailwind CSS** + **Wrangler**.
- [ ] Créer le dépôt GitHub **privé** et pousser la structure de base, avec ce `HERMES.md` à la racine.
- [ ] Configurer le workflow GitHub Actions → Build → Cloudflare Pages/Workers.
- [ ] Développer les composants style Amazon : Header, méga-menu, recherche, grilles, fiche produit 3 colonnes, panier.
- [ ] Valider le rendu mobile/desktop et les scores Lighthouse.
- [ ] Rédiger les pages légales : mentions légales, CGV, confidentialité, retours, contact.
- [ ] Fonctionner entièrement avec `CATALOG_SOURCE=mock`.

### Phase 2 — Connexion AutoDS & production

- [ ] Connecter le backend WooCommerce configuré avec AutoDS.
- [ ] Implémenter la synchronisation via `src/lib/catalog/woocommerce.ts`, avec cache edge Cloudflare pour les fiches produits et images, et exclusion stricte de cache pour panier/checkout.
- [ ] Configurer la conversion WebP/AVIF des images importées depuis AutoDS.
- [ ] Tester une commande complète de bout en bout : panier → paiement test → réception WooCommerce → AutoDS.
- [ ] Lier le nom de domaine final sur Cloudflare et activer HTTPS/SSL strict.
- [ ] Vérifier la purge du cache à chaque mise à jour produit/stock.

## 7. Definition of done

Une tâche est terminée lorsque :

- `npm run lint` et `npm run build` passent localement et en CI ;
- le rendu est vérifié sur mobile et desktop ;
- aucune donnée sensible n'apparaît dans `git status` ni dans le bundle ;
- les pages concernées sont accessibles (HTTP 200) après déploiement ;
- la documentation impactée (`HERMES.md`, `README.md`, état du projet) est mise à jour.
