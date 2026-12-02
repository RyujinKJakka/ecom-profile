# CJdropshipping comme source produit

Contrat vérifié le 2026-11-22 sur `developers.cjdropshipping.com` (API v2).

## Obtenir la clé API (le premier blocage)

L'entrée **API n'existe pas** sur un compte CJ neuf : elle apparaît après l'installation de l'app.

1. Menu de gauche → **Apps** → **Install App** (App Store) → catégorie **Others** → carte **API** → installer.
   Un toast « Installed Successfully » s'affiche et l'icône passe en coche verte.
2. Ouvrir **https://www.cjdropshipping.com/my.html#/authorize/API** (connecté) → onglet **API** → **Add API**.
3. Dialogue : **API Key Name** (case « Same As API Key Name » cochée par défaut), **Type = API Key** — pas un autre
   type — puis **Confirm**, puis copier la clé (préfixe `CJUser…`).

Installer l'app ne crée **aucune** clé : c'est l'étape oubliée quand l'utilisateur dit « il n'y a pas de section
API ». Chercher la clé dans le dashboard marchand ne donne rien : elle vit dans le centre personnel `/my.html`.
Si ni **Apps** ni **API** n'apparaissent, le compte n'est pas validé (profil/KYC) : passer par le support CJ, ne pas
inventer un autre chemin.

Dépôt du secret sans laisser de trace dans l'historique du shell :

```bash
read -rsp 'Clé API CJ : ' CJKEY && printf 'CJ_API_KEY=%s\n' "$CJKEY" > ~/.config/ecom-builder/cjdropshipping.env \
  && chmod 600 ~/.config/ecom-builder/cjdropshipping.env && unset CJKEY
```

Puis vérifier avant d'appeler l'API : fichier présent, `chmod 600`, longueur de la valeur non nulle — jamais le
contenu. Le script `sync-cj` échoue avec la marche à suivre si `CJ_API_KEY` manque.

## Contrat

| Appel | Endpoint | Notes |
| --- | --- | --- |
| Auth | `POST /api2.0/v1/authentication/getAccessToken` `{apiKey}` | `data.accessToken` (180 j, même jeton pendant 24 h) |
| Liste | `GET /product/listV2?page&size&keyWord&features=enable_description,enable_category` | page ≤ 1000, size ≤ 100, total plafonné à 6000 |
| Fiche | `GET /product/query?pid=` | `variants[]`, `variantSellPrice` — **`inventories` y vaut `null`** |
| Stock | `GET /product/stock/getInventoryByPid?pid=` | `inventories[]` par entrepôt + `variantInventories[]` par `vid` |
| Catégories | `GET /product/getCategory` | arborescence 3 niveaux |

- Jeton dans l'en-tête **`CJ-Access-Token`** ; sans jeton : `401` + `1600002`.
- **QPS = 1** : espacer chaque appel de **1,1 s** (1 s pile déclenche encore `1600200`) et réessayer avec un recul
  croissant (1,5 s × tentative) plutôt que perdre le produit.
- Erreurs en **HTTP 200** avec `result:false` (`1600005` clé fausse) → lever sur `result`, pas sur le statut.
  Mais certains endpoints (`getInventoryByPid`) renvoient **`{code:200}` sans champ `result`** : un client qui exige
  `result === true` jette une erreur et perd tout le stock. Accepter `code === 200 && result !== false`.
- Noms de champs incohérents selon l'endpoint : `productNameEn`/`bigImage` sur `/product/query`, mais
  `nameen`/`sellprice`/`bigimg` sur l'ancien `/product/productDetail/query`.

## Montage retenu

1. `npm run sync:cj` (hors build) → `src/data/cj-raw.json` : snapshot versionné, auditable, sans secret.
2. `CATALOG_SOURCE=cj` au build → `src/lib/cj/map.ts` convertit, `src/lib/catalog/cj.ts` expose un `CatalogSource`
   sur le moteur partagé `local.ts`. Build sans réseau, reproductible, échoue bruyamment si le snapshot est vide.
3. La clé API vit hors du dépôt (`~/.config/ecom-builder/cjdropshipping.env`, chmod 600) et n'est jamais journalisée.

## Pièges vérifiés

- **`CATALOG_SOURCE` dans les `vars` de `wrangler.jsonc`** : l'adaptateur Cloudflare injecte ces variables dans le
  build et elles **écrasent l'environnement du shell** — `CATALOG_SOURCE=cj npm run build` repartait sur le mock
  sans aucune erreur. Retirer la variable des deux configs wrangler (un site statique n'en a pas besoin).
- **`background-image: url(...) center / cover no-repeat` est invalide** : position et taille ne s'appliquent qu'au
  raccourci `background`. Le navigateur jette la déclaration, la photo reste invisible alors que le HTML est juste
  (piège silencieux : le `style` contient bien l'URL). Utiliser `background-image: url(...)` + classes
  `bg-cover bg-center bg-no-repeat`.
- **`countryCode` sur `/product/query` filtre les variantes** : il supprime celles sans stock dans le pays demandé et
  renvoie `variants: []` — un produit paraît alors sans variante. Ne pas le passer ; choisir le pays à la
  transformation (stock local privilégié, repli sur le total).
- **Sans l'appel stock, tout est « Épuisé »** : la fiche ne porte pas l'inventaire. Un appel
  `getInventoryByPid` par produit (≈ 1,2 s) est obligatoire avant de publier.
- **Avis fabriqués** : la fiche affichait 3 avis de démonstration et un `aggregateRating` même avec
  `reviewCount: 0`. Conditionner l'affichage et retirer `aggregateRating` (avis fictifs interdits).
- **Catégories** : table de mots-clés CJ → rayons du site avec repli « Découvertes », et **toujours renvoyer les six
  rayons** — sinon « rayon 5 sur 6 », le méga-menu et le fil d'Ariane deviennent faux.
- **Images** : servies par `cf.cjdropshipping.com` (hotlink autorisé, ~340 Ko par photo). Les rapatrier (R2 /
  Cloudflare Images) avant une vraie mise en ligne pour maîtriser cache, latence et pérennité.

## Sélection, prix et copie française

Séparer les décisions commerciales du mapping technique — chacune dans un module testé :

| Module | Rôle |
| --- | --- |
| `src/data/cj-curation.json` | produits publiés (`selected[].pid`), motifs de rejet, mots-clés pour élargir |
| `src/lib/pricing.ts` | marge par rayon, plancher incompressible, arrondi « ,90 € » — aucun prix calculé dans le mapping |
| `src/data/cj-copy-fr.json` + `src/lib/store-copy.ts` | titres FR de la sélection, mentions de livraison centralisées |

Règles qui ont coûté des allers-retours :

- **Classer les rayons sur le titre d'ORIGINE (anglais), pas sur le titre traduit.** Les mots-clés sont anglais :
  après francisation, le titre ne matche plus rien et tout retombe sur le chemin CJ, qui range les tasses à thé en
  « maison ». Pondérer le titre ~4× le chemin (le chemin CJ est souvent un fourre-tout « Home Office Storage »).
- **Toujours renvoyer les six rayons**, même vides : sinon « rayon 5 sur 6 », le méga-menu et les compteurs mentent.
- **La sélection filtre à la construction** (`CJ_CURATION=off` pour publier tout le snapshot) et échoue avec un
  message explicite si aucun `pid` ne correspond (snapshot obsolète).
- **Libellés de variantes** : ils restent en anglais après traduction du titre ; traduire les couleurs/matières/
  conditionnements courants (`Antique Brass` → « Laiton antique », `Gift Box` → « coffret cadeau »), laisser le
  reste tel quel plutôt que d'inventer.
- **Traductions ancrées** : un titre FR se vérifie contre la description CJ (matière, capacité, fermeture).
  Une traduction qui ajoute une caractéristique absente est un défaut juridique, pas un détail de style.

## Publier le catalogue CJ (ordre exact)

```bash
node scripts/check-cj-curation.mjs                    # pids réels, stock, images, rayons
npm run lint && npm run typecheck && npm test         # gates du dépôt
CATALOG_SOURCE=cj npm run build                       # build frais, jamais un dist de la veille
grep -rl "\.example" dist/client && echo "URL provisoire publiée"   # doit être vide
set -a; source ~/.config/ecom-builder/cloudflare.env; set +a; npm run deploy
BASIC_AUTH="utilisateur:motdepasse" bash scripts/verify-deploy.sh <url>
```

Puis preuve visuelle sur l'URL réelle : le site est derrière Basic Auth, donc injecter l'en-tête dans le
navigateur avant de naviguer (sinon on capture la page 401) :

```js
cdp('Network.enable')
cdp('Network.setExtraHTTPHeaders', { headers: { Authorization: 'Basic ' + btoa(user + ':' + pass) } })
```

Lire la capture à la vision : titre FR, prix en « ,90 € », variantes traduites, délai « 7 à 15 jours », aucune
mention « 2 à 3 jours ». Un build vert ne prouve rien de tout cela.

Budget de synchronisation : 2 appels par produit (fiche + stock) à ~1,2 s = **~2,5 min pour 60 produits**.
Annoncer la durée avant de lancer une synchro large (100 produits ≈ 4 min, et `listV2` plafonne à 6000 résultats).

## Vérifications

```bash
npm test                                  # mapping + catalogue + client (faux fetch)
node scripts/check-cj-curation.mjs        # pid réels, stock > 0, image, rayons
npm run sync:cj                           # exige CJ_API_KEY, 1 req/s
CATALOG_SOURCE=cj npm run build           # doit échouer si le snapshot est vide
curl -s -o /dev/null -w "%{http_code}\n" -H "Authorization: Bearer $CLOUDFLARE_API_TOKEN" \
  "https://api.cloudflare.com/client/v4/accounts/$CLOUDFLARE_ACCOUNT_ID/workers/scripts"
```

Sans clé API, la preuve acceptable est un snapshot de test clairement identifié : build, fiche produit rendue
(photo, variantes, prix), puis restauration du snapshot vide et rebuild mock avant de committer.
