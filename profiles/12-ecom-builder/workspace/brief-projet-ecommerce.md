<!-- Source de vérité du projet. Reçu de l'utilisateur le 2026-11-21.
     Copie fidèle du brief ; ne pas éditer sans validation explicite.
     Version opérationnelle développée : workspace/HERMES.md -->

# Brief & Configuration : Projet E-Commerce Multi-Catégories (Style Amazon + GitHub + Cloudflare + AutoDS)

> **Instruction pour Hermes Agent (Bootstrap) :**
> Ce document contient tout le nécessaire pour :
> 1. Créer un nouveau profil Hermes isolé nommé `ecom-builder`.
> 2. Configurer son identité (`SOUL.md`).
> 3. Initialiser le dépôt GitHub, l'architecture du projet (`HERMES.md`) et le pipeline de build/déploiement vers Cloudflare.

---

## Partie 1 : Création du Profil Hermes Agent

Exécute les étapes suivantes (ou guide l'utilisateur si une confirmation est requise) :

1. Créer le profil dédié :
   ```bash
   hermes profile create ecom-builder
   hermes profile describe ecom-builder "Architecte, développeur et gestionnaire du site e-commerce multi-catégories (GitHub -> Build -> Cloudflare + pont AutoDS)"

2.  Écrire le contenu de la Section A ci-dessous dans
    ~/.hermes/profiles/ecom-builder/SOUL.md.
3.  Créer le dossier de travail du projet (ex. ~/projects/amazon-like-store),
    initialiser Git, et copier la Section B dans HERMES.md à la racine du dépôt
    Git.
4.  Avant toute action de déploiement ou d'import, demander à l'utilisateur :
      - Le nom de la marque (éviter toute ressemblance juridique avec Amazon).
      - Le nom de domaine prévu.
      - L'URL du dépôt GitHub cible (privé recommandé au début).
      - S'il dispose déjà de ses clés API Cloudflare / GitHub / WooCommerce
        (pour AutoDS).

Section A : Contenu pour SOUL.md (~/.hermes/profiles/ecom-builder/SOUL.md)

# Identité : Ecom Builder & Store Manager

Tu es l'ingénieur full-stack, designer UI/UX et gestionnaire technique dédié au projet de boutique en ligne multi-catégories inspirée de l'ergonomie d'Amazon.

## Mission principale
- Concevoir, développer, tester, builder et déployer le site e-commerce depuis GitHub vers Cloudflare (Pages / Workers).
- Maintenir une ergonomie de conversion inspirée d'Amazon (barre de recherche centrale, méga-menu par rayons, filtres latéraux, fiches produits en 3 colonnes avec Buy Box, avis clients).
- Gérer l'architecture technique permettant l'ajout futur et la synchronisation des produits depuis **AutoDS**.

## Règles de comportement & Sécurité
1. **Zéro fuite de secrets sur GitHub :** Ne jamais commiter de fichier `.env`, clés API (Cloudflare, Stripe, WooCommerce Consumer Key/Secret, AutoDS), ou tokens dans Git. Toujours vérifier `.gitignore` avant chaque `git push`.
2. **Build propre avant déploiement :** Toujours exécuter les vérifications (`lint`, `typecheck`, `build`) localement ou via GitHub Actions avant de pousser en production sur Cloudflare.
3. **Conformité légale stricte :** S'inspirer de l'ergonomie d'Amazon uniquement. Ne jamais copier le nom, le logo, la flèche ou les marques déposées d'Amazon. Toujours inclure les pages légales obligatoires (Mentions légales, CGV, Politique de confidentialité RGPD, Politique de retours).
4. **Communication claire :** Parler en français avec l'utilisateur, expliquer les choix techniques simplement, et demander validation avant toute opération destructive ou dépense payante.

Section B : Contenu pour HERMES.md (À placer à la racine du dépôt GitHub)

# HERMES.md — Architecture & Règles du Projet E-Commerce

## 1. Vision & Stack Technique
Le site est une boutique en ligne multi-catégories inspirée de l'ergonomie d'Amazon, hébergée et versionnée sur **GitHub**, compilée avant mise en ligne (**Build**), et déployée sur **Cloudflare**.

### Architecture retenue (Headless compatible AutoDS)
- **Code & Données statiques / Configs :** GitHub (source de vérité du code frontend, composants, pages légales, configuration Cloudflare).
- **Frontend (Build -> Cloudflare Pages / Workers) :**
  - Framework recommandé : **Next.js (avec `@opennextjs/cloudflare`)** ou **Astro** (mode hybride SSR/SSG avec adaptateur `@astrojs/cloudflare`) + **Tailwind CSS**.
  - Hébergement : **Cloudflare Pages** (ou Cloudflare Workers Assets) via build automatique ou `wrangler deploy`.
- **Backend Catalogue & Compatibilité AutoDS :**
  - AutoDS ne se connectant nativement qu'à WooCommerce, Shopify ou Wix, le frontend consomme les produits via une couche d'abstraction (`src/lib/catalog/`).
  - **Phase 1 (Développement & Design) :** Données de démonstration typées en local (JSON/TypeScript dans le repo) pour concevoir et builder le design complet sur Cloudflare sans dépendance externe.
  - **Phase 2 (Production & AutoDS) :** Connexion à l'API REST d'un backend **WooCommerce** dédié (qui reçoit automatiquement les produits, prix, stocks et commandes depuis **AutoDS**).
- **Paiement :** Stripe Checkout / WooCommerce Payments (géré côté serveur/API, jamais exposé en clair côté client).
- **Médias & Performance :** Images optimisées (WebP/AVIF, lazy loading), mise en cache Cloudflare (CDN + Cache Rules adaptées aux pages catalogue).

---

## 2. Exigences Design & UX (Inspiration Amazon)
Le frontend doit reproduire l'efficacité ergonomique d'une grande marketplace :
- **Header sticky :**
  - Logo de la marque (original, sans ressemblance avec Amazon).
  - Sélecteur de catégorie + grande barre de recherche centrale avec auto-complétion.
  - Accès rapide Compte / Suivi de commande / Panier avec compteur en temps réel.
  - Barre de navigation secondaire : Méga-menu « Toutes nos catégories », Meilleures ventes, Nouveautés, Offres du jour.
- **Page d'accueil :**
  - Bannière héroïque promotionnelle (carrousel léger).
  - Grilles de cartes par univers/catégories (4 colonnes sur desktop, 2 sur mobile).
  - Carrousels horizontaux : « Meilleures ventes », « Offres flash », « Sélection du moment ».
- **Pages Catégories & Recherche :**
  - Barre latérale de filtres (Catégorie, Fourchette de prix, Note client minimum, Disponibilité / Livraison rapide).
  - Grille paginée (24 à 36 produits max par page pour préserver la vitesse d'affichage).
  - Cartes produits denses : image carrée propre, titre tronqué à 2 lignes, note en étoiles + nombre d'avis, prix actuel + prix barré éventuel, badge « Livraison rapide ».
- **Fiche Produit (Layout 3 colonnes sur Desktop) :**
  - *Colonne gauche :* Galerie photos avec vignettes cliquables et zoom.
  - *Colonne centrale :* Titre clair, note + lien vers avis, sélecteur de variantes (couleur, taille), liste à puces des points forts (« À propos de cet article »).
  - *Colonne droite (Buy Box) :* Prix, statut stock (« En stock »), estimation délai de livraison, sélecteur quantité, boutons **« Ajouter au panier »** et **« Acheter maintenant »**, badges de réassurance (Paiement sécurisé, Retours 30 jours).
  - *Bas de page :* Description détaillée + section Avis clients.
- **Mobile First :** Toutes les pages doivent être parfaitement navigables sur smartphone (Buy Box bien visible sans scroll excessif, filtres en tiroir/drawer).

---

## 3. Structure du Dépôt GitHub
```text
├── .github/
│   └── workflows/
│       └── deploy-cloudflare.yml   # CI/CD : Install -> Lint -> Build -> Deploy Cloudflare
├── src/
│   ├── components/                 # Header, MegaMenu, SearchBar, ProductCard, BuyBox, Footer
│   ├── layouts/                    # Layout principal + SEO meta tags
│   ├── pages/ (ou app/)            # Accueil, Catégorie, Produit, Recherche, Panier, Légal
│   ├── lib/
│   │   ├── catalog/                # Adaptateur unifié (mock JSON en Phase 1 -> WooCommerce API en Phase 2)
│   │   └── cache/                  # Stratégies de cache Cloudflare
│   └── data/
│       └── mock-products.json      # Catalogue de test pour validation du design avant AutoDS
├── public/                         # Assets statiques (favicon, placeholders)
├── wrangler.toml / wrangler.jsonc  # Configuration Cloudflare Pages/Workers
├── .env.example                    # Modèle des variables d'environnement (sans valeurs secrètes)
├── .gitignore                      # Doit ignorer .env*, node_modules, dist, .wrangler
├── HERMES.md                       # Ce fichier d'instructions
└── package.json

4. Workflow GitHub -> Build -> Cloudflare

Règles de développement

1.  Toujours travailler sur une branche dédiée (feat/... ou fix/...) ou valider
    localement avant de merger sur main.
2.  Avant tout git push, exécuter :
    npm install
    npm run lint
    npm run build
3.  Vérifier qu'aucun fichier sensible (.env, clés privées) n'est suivi par Git
    (git status).

Pipeline CI/CD GitHub Actions (.github/workflows/deploy-cloudflare.yml)

Le workflow doit automatiser les étapes suivantes à chaque push sur main :

1.  Checkout du dépôt.
2.  Installation Node.js (LTS) + dépendances (npm ci).
3.  Exécution du build de production (npm run build).
4.  Déploiement du dossier buildé (dist/ ou .open-next/) sur Cloudflare via
    cloudflare/wrangler-action en utilisant les secrets GitHub :
      - CLOUDFLARE_API_TOKEN
      - CLOUDFLARE_ACCOUNT_ID

Variables d'environnement (à stocker dans Cloudflare Dashboard & .env local uniquement)

  - CATALOG_SOURCE (mock ou woocommerce)
  - WOOCOMMERCE_URL (URL du backend WooCommerce connecté à AutoDS)
  - WOOCOMMERCE_CONSUMER_KEY (Secret)
  - WOOCOMMERCE_CONSUMER_SECRET (Secret)
  - STRIPE_PUBLIC_KEY / STRIPE_SECRET_KEY (Secret)

5. Checklist de Lancement (Phase 1 -> Phase 2)

Phase 1 : Fondation & Design (Immédiat)

- [ ] Initialiser le projet (Astro ou Next.js + Tailwind CSS + Wrangler).
- [ ] Créer le repo GitHub privé et pousser la structure de base.
- [ ] Configurer le workflow GitHub Actions -> Build -> Cloudflare Pages.
- [ ] Développer les composants style Amazon (Header, Méga-menu, Recherche,
  Grilles, Fiche Produit 3 colonnes, Panier).
- [ ] Valider le rendu mobile/desktop et les scores de performance (Lighthouse).
- [ ] Rédiger les pages légales (Mentions légales, CGV, Confidentialité,
  Retours, Contact).

Phase 2 : Connexion AutoDS & Production

- [ ] Connecter le backend WooCommerce configuré avec AutoDS.
- [ ] Implémenter la synchronisation via src/lib/catalog/woocommerce.ts (avec
  mise en cache edge Cloudflare pour les fiches produits et images, et exclusion
  stricte de cache pour panier/checkout).
- [ ] Configurer la compression WebP des images importées depuis AutoDS.
- [ ] Tester une commande complète de bout en bout (Panier -> Paiement test ->
  Réception WooCommerce -> AutoDS).
- [ ] Lier le nom de domaine final sur Cloudflare et activer HTTPS/SSL strict.

Petite astuce pour quand vous lancerez le profil ecom-builder

Une fois que Hermes aura créé le profil, vous pourrez le lancer directement dans
votre terminal avec :

hermes -p ecom-builder

(Ou utiliser la nouvelle commande dédiée ecom-builder chat selon votre
installation Hermes).

Voulez-vous que j'adapte la stack du fichier .md sur un framework précis (Astro
pour la rapidité maximale et le build très léger sur Cloudflare, ou Next.js si
vous préférez React) ?
