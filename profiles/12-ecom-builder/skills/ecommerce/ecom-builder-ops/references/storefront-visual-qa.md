# QA visuelle du storefront Astro

Recette pour prouver qu'une page de démonstration est réellement utilisable, pas seulement que le build passe.
À appliquer après chaque page ou lot de composants, avant de dire à l'utilisateur que la page est prête.

## When to Use

Après avoir écrit ou modifié une page du storefront, ou avant de déclarer une démo prête. À déclencher aussi dès
qu'un build passe mais que le rendu n'a pas encore été inspecté en 390, 768, 1024 et 1280 px.

## 1. Vérifications automatiques

```bash
cd /home/s/projects/ecom-builder
npm run lint
npm run typecheck
npm test
npm run build
python3 scripts/check-links.py dist/client
```

Le build Astro + `@astrojs/cloudflare` en `output: "static"` écrit dans `dist/client/`. Ne pas chercher
`dist/_worker.js` pour un build statique.

## 2. Servir le build (contournement NixOS)

Sur NixOS, `astro dev` et `astro preview` peuvent échouer parce que le runtime local utilise le binaire `workerd`
fourni par npm. Le prérendu, lui, fonctionne avec `prerenderEnvironment: "node"`. Pour la QA, servir directement
le dossier statique :

```bash
python3 -m http.server 4321 --bind 127.0.0.1 --directory dist/client
```

Lancer ce serveur en arrière-plan, vérifier `curl -sS -o /dev/null -w '%{http_code}' http://127.0.0.1:4321/`,
puis l'arrêter après les captures. Ne pas laisser un serveur de QA tourner en fin de session.

## 3. Captures reproductibles

```bash
mkdir -p docs/qa

# Desktop visible
chromium --headless=new --no-sandbox --disable-gpu --hide-scrollbars \
  --window-size=1280,1000 --virtual-time-budget=3500 \
  --screenshot=docs/qa/home-1280.png http://127.0.0.1:4321/

# Desktop page entière (fenêtre haute)
chromium --headless=new --no-sandbox --disable-gpu --hide-scrollbars \
  --window-size=1280,5200 --virtual-time-budget=3500 \
  --screenshot=docs/qa/home-1280-full.png http://127.0.0.1:4321/

# Mobile visible et page entière
chromium --headless=new --no-sandbox --disable-gpu --hide-scrollbars \
  --window-size=390,900 --virtual-time-budget=3500 \
  --screenshot=docs/qa/home-390.png http://127.0.0.1:4321/
chromium --headless=new --no-sandbox --disable-gpu --hide-scrollbars \
  --window-size=390,4800 --virtual-time-budget=3500 \
  --screenshot=docs/qa/home-390-full.png http://127.0.0.1:4321/
```

Ouvrir les PNG avec la vision, puis recadrer les zones douteuses (`region`) au lieu de juger sur l'image entière
downscalée. Vérifier au minimum : header sticky, recherche, héro, grille de catégories, cartes produits, section
promo, footer, et absence de débordement horizontal.

## 4. Checklist de rendu

- [ ] HTTP 200 et contenu attendu, pas seulement un workflow vert.
- [ ] Header lisible et sticky, recherche utilisable, placeholder non tronqué.
- [ ] Héro sans chevauchement de texte, de légende ou de tuile.
- [ ] Cartes produits : visuel assez grand, titre, note, prix, badge, bouton panier.
- [ ] Grille 2 colonnes mobile / 4 colonnes desktop sans débordement.
- [ ] Section promo équilibrée : pas de grande zone vide sous un CTA.
- [ ] Footer complet, liens légaux existants (vérifiés par `check-links.py`).
- [ ] Aucune erreur console, aucune image externe cassée.
- [ ] Aucun nom, logo, flèche ou couleur signature d'Amazon.

## 5. Tests d'interaction locaux (panier, filtres, overflow)

Un screenshot ne prouve pas qu'un clic fonctionne. Pour tester un vrai ajout au panier ou un filtre sans dépendre
d'un navigateur externe, injecter une page temporaire dans `dist/client/` (dossier ignoré par Git) qui charge la
page cible dans une iframe same-origin, interagit, puis écrit le résultat dans son propre DOM.

```html
<iframe id="p" src="/produit/<slug>/" style="width:1200px;height:900px;border:0"></iframe>
<pre id="result">pending</pre>
<script>
  const frame = document.getElementById("p");
  frame.onload = () => {
    const doc = frame.contentDocument;
    const qty = doc.querySelector("[data-quantity-input]");
    if (qty) {
      qty.value = "2";
      qty.dispatchEvent(new Event("input", { bubbles: true }));
    }
    doc.querySelector("[data-add-to-cart]")?.click();
    setTimeout(() => {
      document.getElementById("result").textContent =
        frame.contentWindow.localStorage.getItem("vela-market-cart-v1") ?? "vide";
    }, 400);
  };
</script>
```

Lancer Chromium avec `--dump-dom` et filtrer le résultat :

```bash
chromium --headless=new --no-sandbox --disable-gpu --window-size=1280,1000 \
  --virtual-time-budget=6000 --dump-dom http://127.0.0.1:4321/qa-seed-cart.html \
  | grep -o '<pre id="result">[^<]*</pre>'
```

Variantes utiles :

- **Filtre** : cocher `input[data-filter-rating][value="4.5"]`, dispatcher `change`, lire
  `[data-results-count]` et compter les `[data-product-card]` visibles.
- **Panier** : après le clic, naviguer vers `/panier/` et vérifier quantité, compteur header et total formaté.
- **Overflow** : charger chaque route dans une iframe de 390 px, comparer
  `document.documentElement.scrollWidth` et `clientWidth` ; `scrollWidth > clientWidth` = débordement.
- **Variante + cartes similaires** : sur une fiche produit, le script de variante doit interroger un conteneur
  `[data-buybox]` et jamais `document.querySelectorAll("[data-add-to-cart]")` global. Sinon il réécrit le `dataset`
  des cartes « similaires » et leur clic ajoute le produit de la fiche. Après sélection, vérifier qu'une carte
  voisine conserve son `data-product-id`, son `data-product-title` et son prix.
- **Ajout rapide et variantes** : une carte produit avec `variants` non vide ne doit pas exposer
  `data-add-to-cart` sur l'id de base. Elle doit renvoyer vers « Choisir une variante » ; sinon le panier contient
  une ligne `base` et une ligne `base::variante` pour le même article. Vérifier qu'une carte variante n'a pas de
  bouton d'ajout et qu'une carte sans variante en a encore un.
- **Stock panier** : injecter une ligne avec `stock: 3`, cliquer sur `+` jusqu'au plafond en **re-interrogeant le
  bouton après chaque re-render** (le nœud DOM est remplacé), puis vérifier quantité 3, bouton `+` désactivé et
  note « Plus que 3 en stock ». Un article legacy sans `stock` doit rester plafonné à 99.
- **Barre d'achat mobile** : charger la fiche à 390 et 768 px, vérifier que la barre fixe affiche le prix de la
  variante sélectionnée, que le bouton est désactivé si le stock est nul, et que son clic ajoute le bon
  `base::variante` au panier. Le spacer `h-20 lg:hidden` doit empêcher la barre de masquer le bas de page.

Supprimer les fichiers `dist/client/qa-seed-*.html` avant la QA finale, le commit et le déploiement : ces fichiers
comptent comme pages/liens dans `check-links.py` et peuvent être commités. Après suppression, refaire `npm run build`
puis vérifier que `find dist/client -name 'qa-seed-*' -print` est vide et que le nombre de pages attendu est retrouvé
(45 pour la démo actuelle).

Un seed qui injecte des données françaises ou des emojis dans `localStorage` doit inclure
`<meta charset="utf-8">` : sans cela Chromium interprète le HTML en Latin-1 et les captures du panier affichent
`Clavier mÃ©canique` / `â‚¬`, ce qui ressemble à un bug du site alors que c'est un artefact du harnais.

## 6. Pièges de layout

- **Marges qui fusionnent + transformation négative** : deux marges verticales entre frères fusionnent (`mb-3` +
  `mt-6` donne 24 px, pas 36 px). Une tuile avec `-translate-y-*` ou `scale-*` remonte au-dessus de sa cellule et
  recouvre la légende précédente. Corriger avec une seule marge plus grande (`lg:mt-8`) ou supprimer le décalage
  négatif ; vérifier la capture, pas le code seul.
- **Emoji trop petit dans une grande carte** : un `text-5xl` fixe paraît vide dans une carte de 280–320 px. Utiliser
  une taille responsive (`text-6xl sm:text-7xl lg:text-8xl`) et vérifier sur les deux largeurs.
- **Recherche tronquée** : un select de catégorie ou une adresse de livraison qui partagent la rangée réduisent
  l'input ; « Rechercher un produit… » peut être coupé dès 1024 px. Masquer select et localisation sous `xl`,
  raccourcir le placeholder et contrôler la capture à 1024 px, pas seulement à 1280.
- **Navigation secondaire qui wrap à 768** : les liens du bandeau passent sur deux lignes quand le libellé du
  méga-menu et « Retours 30 jours » restent visibles. Ajouter `whitespace-nowrap`, afficher « Catégories » sous `lg`
  (libellé complet au-delà), masquer « Retours » sous `lg` ; vérifier 768 et 1024.
- **Barre d'achat mobile** : sous `lg`, une barre `fixed inset-x-0 bottom-0` doit laisser un spacer de la même
  hauteur (`h-20 lg:hidden`) dans le flux. Sans lui, le CTA recouvre le bas de la fiche et le footer. Vérifier
  aussi que le prix/stock changent avec la variante et que le clic déclenche bien le bouton Buy Box.
- **Carte promo trop haute** : une carte promo placée dans une colonne de grille s'étire sur deux rangées de
  produits et laisse un vide. Préférer un bandeau horizontal pleine largeur, puis une grille de 4 produits.
- **Espace inline supprimé par Astro** : un `<span>fin.</span>` suivi d'un texte peut rendre `fin.Ce site`. Ajouter
  explicitement `{' '}` entre les deux.
- **Composant non importé** : un composant peut passer `eslint` et `astro check` sans être rendu. Seule une page qui
  l'importe + une capture prouvent son rendu.

## 7. Lighthouse mobile et accessibilité

Lancer Lighthouse sur le build servi, accueil et fiche produit :

```bash
npx --yes lighthouse@latest http://127.0.0.1:4321/ \
  --chrome-path=$(command -v chromium) \
  --chrome-flags="--headless --no-sandbox --disable-gpu" \
  --only-categories=performance,accessibility,best-practices,seo \
  --output=json --output-path=/tmp/lighthouse-home.json --quiet
```

Lire les scores et les audits en échec :

```bash
python3 - <<'PY'
import json
d = json.load(open('/tmp/lighthouse-home.json'))
print({k: round(v['score']*100) for k, v in d['categories'].items()})
for key in ('color-contrast', 'label-content-name-mismatch'):
    a = d['audits'][key]
    print(key, (a.get('details') or {}).get('items', []))
PY
```

- **`color-contrast`** : un petit texte doit atteindre 4,5:1. Blanc sur `coral-500` (~3,4:1) échoue ; utiliser
  `coral-700` pour les badges et un `coral-600` plus sombre pour le texte sur fond blanc.
- **`label-content-name-mismatch`** : le nom accessible doit contenir le texte visible. Retirer l'`aria-label`
  d'un logo (le texte de marque suffit), inclure « Panier, N article » dans le lien panier, et libeller les boutons
  `Ajouter au panier — <titre>` plutôt que `Ajouter « <titre> » au panier`. Pour un lien-image contenant des
  badges/prix, retirer aussi l'`aria-label` et ajouter un `<span class="sr-only">Voir la fiche de …</span>` dans
  le lien ; sinon Lighthouse signale 16 occurrences tout en affichant A11y 100.
- **Seuils** : viser 100 en A11y/BP/SEO sur l'accueil et la fiche produit ; une performance ≥ 90 suffit. Le
  `cache-insight` d'un serveur Python local n'est pas représentatif du cache Cloudflare. Lire malgré tout les
  audits en échec : un score parfait peut masquer des avertissements de poids nul.

## 8. Preuves à conserver

- Captures desktop et mobile dans `docs/qa/` (garder la version finale, supprimer les itérations).
- Sortie de `check-links.py`, des commandes de validation et scores Lighthouse dans la PR.
- Matrice responsive finale (360/390/768/1024/1280/1440 px) et routes testées : accueil, fiche produit, catégorie,
  recherche, panier, légal, 404.
