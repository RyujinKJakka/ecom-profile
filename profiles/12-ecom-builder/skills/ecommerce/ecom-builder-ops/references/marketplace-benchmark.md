# Benchmark marketplace — comparer sans copier

Recette pour comparer le storefront Vela à une marketplace publique (Amazon) et transformer les écarts en
priorités produit. Le but est de comparer l'**ergonomie** et la **qualité de preuve**, jamais de reproduire une
identité ou des composants propriétaires.

## When to Use

Déclencher quand l'utilisateur demande d'ouvrir Amazon (ou une autre marketplace) pour comparer les deux sites,
comprendre les écarts d'ergonomie, ou décider quoi reprendre d'un parcours marketplace sans copier son identité.

## 1. Captures comparables

- Même viewport pour les deux sites : **1440 × 1000** desktop ; **390 × 900** mobile si le responsive est en jeu.
- Servir le build Vela localement (`python3 -m http.server 4321 --bind 127.0.0.1 --directory dist/client`).
- Pour Amazon, ouvrir une **URL de recherche directe** : `https://www.amazon.fr/s?k=<termes>`. Choisir une fiche
  en ouvrant un lien `a[href*="/dp/"]` ; ne pas cliquer par coordonnées dans le header (risque d'ouvrir
  « Commandes » ou la connexion).
- Vérifier que le DOM est prêt avant de conclure à un blocage : `document.readyState === "complete"`, logo présent,
  `body.innerText` non vide. Une première capture peut être blanche : attendre et recapturer.
- **Copier la capture immédiatement** dans le scratch (`cache/scratch/`) avant toute autre navigation : le chemin
  de capture du harnais peut être réutilisé par l'appel suivant. Ne pas lancer une navigation et une copie de
  capture en parallèle.
- Conserver les captures concurrentes **hors du dépôt** ; les assets Amazon ne doivent jamais être commités.
- Si la page reste bloquée après attente (challenge, captcha, WAF), appliquer `blocked-page-recovery` au lieu de
  marteler la page live ; une capture live reste préférable pour juger l'ergonomie, une archive ne remplace pas
  un parcours interactif.

## 2. Grille de comparaison

Comparer au minimum ces dimensions :

| Dimension | Questions à trancher |
| --- | --- |
| Header | Recherche centrale, sélecteur de catégorie, compte/commandes, panier, nombre de niveaux |
| Premier écran | Hero éditorial ou carrousel promotionnel ? Quelle densité ? Combien de CTA ? |
| Navigation | Méga-menu, nombre de rayons, liens secondaires, clarté des libellés |
| Cartes produit | Photo réelle vs placeholder, note, prix, remise, livraison, ajout rapide |
| Fiche produit | Galerie, variantes, informations, description, avis, similaires |
| Buy Box | Prix, stock, quantité, CTA, date de livraison, vendeur, retours, réassurance |
| Confiance | Volume d'avis, achats vérifiés, politique de retour, transparence démo |
| Conversion | Incitations, urgence, promotions, dark patterns éventuels |
| Mobile | Recherche pleine largeur, navigation, barre d'achat sticky, densité |
| Technique | Poids, scripts, performance Lighthouse, accessibilité |
| Identité | Palette, logo, ton, originalité, absence de copie |

## 3. Interprétation

- Amazon excelle sur la **profondeur catalogue**, la **photo produit**, la **preuve sociale**, la **précision
  logistique** et les incitations promotionnelles. Ce sont des avantages de données et d'assets, pas seulement de
  CSS.
- Vela excelle sur la **curation**, la **lisibilité**, l'**espace blanc**, la **transparence démo** et la
  **performance statique**. Ne pas diluer ces forces pour imiter la densité Amazon.
- Ce qui se reprend : recherche centrale, fil d'Ariane, fiche en 3 colonnes, Buy Box à droite, variantes avec
  stock, note/avis, panier persistant, barre d'achat mobile.
- Ce qui se construit : photos réelles (WooCommerce), date de livraison estimée et fiable, tri/filtres de
  recherche, vrais avis, compte/commandes, informations vendeur si le modèle le justifie.
- Ce qui ne se copie jamais : logo, flèche, couleurs signature, badge « Choix d'Amazon », 1-Click, textes
  propriétaires, fausse urgence et faux avis.
- Une page d'accueil peut être saisonnière (Black Friday, soldes) et exagérer la densité. Pour juger la structure
  stable, comparer aussi une **fiche produit**.

## 4. Livrable

- Une planche 2 × 2 (accueil et fiche produit, Amazon vs Vela) rendue avec Chromium depuis un HTML local qui
  référence les captures en `file:///...` ; la garder dans le scratch, pas dans `docs/qa/`.
- Un tableau « Amazon / Vela / décision » et 3 à 5 priorités classées par impact.
- Indiquer la viewport et la date des captures. Ne pas annoncer un nouveau score du site sans une nouvelle
  évaluation indépendante.
