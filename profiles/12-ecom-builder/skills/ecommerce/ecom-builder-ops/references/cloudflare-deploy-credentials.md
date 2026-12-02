# Habilitation Cloudflare — secrets, permissions, preuve de déploiement

À lire avant tout `wrangler deploy` ou demande de clé à l'utilisateur.

## 1. Ce qu'il faut réellement demander

| Élément | Nature | Où le mettre |
| --- | --- | --- |
| `CLOUDFLARE_ACCOUNT_ID` | non secret (32 hex) | même fichier que le token |
| `CLOUDFLARE_API_TOKEN` | secret, scopé | fichier hors dépôt |
| `GITHUB_TOKEN` | secret, fine-grained PAT limité au dépôt | même fichier (ne pas le confondre avec Cloudflare) |

- **Jamais la « Global API Key »** ni l'email du compte : accès total, non scopable, non révocable par service.
- L'utilisateur trouve l'Account ID dans le dashboard (**Workers & Pages / Compute**, colonne de droite) ou dans
  l'URL `dash.cloudflare.com/<account_id>/…`.

### Permissions minimales du token

| Type | Ressource | Niveau | Pourquoi |
| --- | --- | --- |
| Account | **Workers Scripts** | **Edit** | upload du script, des assets et des secrets |
| Account | **Account Settings** | Read | résolution du compte par `wrangler` |
| Zone | Workers Routes + Zone | Edit / Read | **seulement** quand un domaine réel sera branché |

`Workers Scripts: Read` suffit à faire croire que tout va bien (`wrangler whoami` passe, `GET /workers/scripts`
répond `success: true`) et ne bloque qu'à l'upload des assets. Ne jamais accepter un token sans avoir sondé
l'écriture (§3).

## 2. Transmission du secret sans le mettre dans le chat

Le transcript de chat est archivé : un secret collé dedans doit être considéré comme fuité. Faire créer par
l'utilisateur un fichier protégé **hors du dépôt** (le `.gitignore` du projet ignore `.env*`, mais un chemin
absolu est plus sûr) :

```bash
mkdir -p ~/.config/ecom-builder && chmod 700 ~/.config/ecom-builder
# l'utilisateur colle ses 2 lignes dans ~/.config/ecom-builder/cloudflare.env
chmod 600 ~/.config/ecom-builder/cloudflare.env
```

Chargement sans jamais afficher les valeurs :

```bash
set -a; source ~/.config/ecom-builder/cloudflare.env; set +a
echo "TOKEN len=${#CLOUDFLARE_API_TOKEN} prefix=${CLOUDFLARE_ACCOUNT_ID:0:6}..."
```

Ne jamais `cat`, `echo $TOKEN`, ni de `set -x` sur ce fichier. Les exports du shell terminal persistent entre
appels : après un `wrangler login`, il faut `unset CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID`, sinon wrangler
continue d'utiliser le token de l'environnement.

## 3. Échelle de diagnostic (chaque test prouve une chose)

```bash
ACC=$(grep -oP '^CLOUDFLARE_ACCOUNT_ID=\K.*' ~/.config/ecom-builder/cloudflare.env)
H="Authorization: Bearer $CLOUDFLARE_API_TOKEN"
API=https://api.cloudflare.com/client/v4

# a) le token existe, est actif, et QUEL token c'est (id stable)
curl -s -H "$H" $API/user/tokens/verify
#    => success:true, status:"active", id  (noter l'id : c'est l'empreinte du secret)

# b) le compte est bien celui attendu
curl -s -H "$H" $API/accounts/$ACC
#    => name du compte ; sert aussi à repérer un mauvais Account ID

# c) lecture Workers
curl -s -H "$H" $API/accounts/$ACC/workers/scripts
#    => success:true  ; liste vide = compte vierge, aucun conflit de nom

# d) ECRITURE — seul test qui compte avant de builder
curl -s -X PUT -H "$H" -H 'Content-Type: application/javascript' \
  --data-binary 'export default { fetch(){ return new Response("ok") } }' \
  $API/accounts/$ACC/workers/scripts/probe-permission
#    => success:true : Edit OK (penser à DELETE le probe ensuite)
#    => {"errors":[{"message":"No access to the specified resource."}]} SANS code : permission Edit absente

# e) le token peut-il se modifier lui-même ?
curl -s -H "$H" $API/user/tokens
#    => 9109 Unauthorized : pas de droit "User API Tokens" => correction par API impossible (§5)
#    => success:true        : le token porte le droit => réparer directement le token (§4 bis)

# f) sous-domaine et zones
curl -s -H "$H" $API/accounts/$ACC/workers/subdomain   # => <sub>  => <worker>.<sub>.workers.dev
curl -s -H "$H" $API/zones?per_page=5                   # 0 zone = aucun domaine à brancher
```

Règles de lecture :

- `10007 This Worker does not exist` sur un script nommé **est une bonne nouvelle** : la requête est autorisée,
  elle répond juste qu'il n'existe pas. Un refus de permission n'a jamais ce code.
- `No access to the specified resource.` **sans code d'erreur** = mur de permission, pas un problème de payload.
  Ne pas réécrire la config wrangler ni le build : c'est le token.
- `wrangler versions upload` n'est pas un test : Cloudflare refuse d'abord avec
  `You cannot upload a new version of a Worker that does not yet exist. Please run the deploy command first.`
- `wrangler deploy --dry-run` ne touche pas l'API : il ne prouve **aucune** permission.

## 4. Quand l'utilisateur dit « c'est corrigé »

Un « j'ai mis les droits » n'est pas une preuve. Re-sonder (§3 d et e) puis comparer l'`id` de
`/user/tokens/verify` avec celui observé avant la correction :

- même `id` + toujours refusé → l'édition n'a pas été sauvegardée (l'UI demande **Continue to summary → Save**).
- `id` différent → un **nouveau** token a été créé, mais le fichier contient encore l'ancien.

Éditer un token **ne change pas sa valeur** : après correction des droits, le fichier de secrets reste valide et
l'utilisateur n'a rien à retransmettre. Le dire explicitement, sinon il croit devoir recommencer.

## 4 bis. Réparer le token par API (quand il porte `User API Tokens: Write`)

Si §3 e renvoie `success:true`, le token peut corriger son propre scope : inutile de renvoyer l'utilisateur au
dashboard. Une seule permission à ajouter, en repartant du token lu pour ne rien perdre des ~180 existantes.

```bash
API=https://api.cloudflare.com/client/v4
H="Authorization: Bearer $CLOUDFLARE_API_TOKEN"
TID=$(curl -s -H "$H" $API/user/tokens/verify \
  | python3 -c 'import sys,json;print(json.load(sys.stdin)["result"]["id"])')

# 1. lire le token complet (policies + resources)
curl -s -H "$H" $API/user/tokens/$TID > /tmp/tok.json

# 2. trouver l'id du groupe manquant — re-query, ne pas coder en dur
curl -s -H "$H" $API/user/tokens/permission_groups \
  | python3 -c 'import sys,json;[print(g["id"],"|",g["name"]) for g in json.load(sys.stdin)["result"] if "Workers Scripts" in g["name"]]'
#    "Workers Scripts Read" / "Workers Scripts Write" — c'est la *Write* qui débloque l'upload des assets

# 3. ajouter le groupe au policy de portée compte, en repartant du JSON lu
python3 - <<'EOF'
import json
d = json.load(open('/tmp/tok.json'))['result']
GROUPE = '<id de Workers Scripts Write>'
pol = d['policies']
if GROUPE not in [g['id'] for p in pol for g in p['permission_groups']]:
    account = next(p for p in pol if 'com.cloudflare.api.account.*' in p['resources'])
    account['permission_groups'].append({'id': GROUPE})
body = {'name': d['name'], 'policies': pol, 'status': d['status']}
if d.get('condition'):  body['condition'] = d['condition']
if d.get('expires_on'): body['expires_on'] = d['expires_on']
json.dump(body, open('/tmp/tok_put.json', 'w'))
EOF

# 4. PUT — remplace l'INTÉGRALITÉ des policies => toujours partir du JSON lu
curl -s -X PUT -H "$H" -H 'Content-Type: application/json' \
  --data @/tmp/tok_put.json $API/user/tokens/$TID
```

- `PUT /user/tokens/<id>` **remplace** tout le jeu de policies : un body minimal efface les autres permissions du
  token (dont celles de zones ou de lecture). Construire le body depuis la lecture, jamais à la main.
- Cibler le policy de portée compte par la clé **exacte** `com.cloudflare.api.account.*` :
  `com.cloudflare.api.account.zone.*` contient la même sous-chaîne et capterait la mauvaise entrée.
- La **valeur** du token ne change pas : le fichier de secrets reste valide, l'utilisateur n'a rien à retransmettre.
- Preuve d'application : `success:true`, le nombre de permissions augmente de 1, puis §3 d renvoie une erreur de
  **syntaxe** (`Uncaught SyntaxError: Unexpected token 'export'`) — le mur de permission est tombé.
- N'ajouter que le minimum manquant ; ne jamais retirer une permission existante au passage.

## 5. Repli OAuth (`wrangler login`) quand le token est bloqué

```bash
unset CLOUDFLARE_API_TOKEN CLOUDFLARE_ACCOUNT_ID
npx wrangler login --browser=false   # lancer en arrière-plan, garder le process vivant
```

La commande imprime une URL `dash.cloudflare.com/oauth2/auth?...` et écoute sur `localhost:8976` jusqu'au
callback. **L'approbation doit se faire dans le navigateur de l'utilisateur, déjà connecté à Cloudflare** : le
navigateur automatisé n'a pas de session et retombe sur `dash.cloudflare.com/login` (page de vérification de
sécurité) — ne pas tenter d'y cliquer à sa place. Donner le lien, laisser cliquer **Allow**, puis relancer le
déploiement. L'OAuth ne fournit pas de secret réutilisable pour la CI : il débloque la machine, pas GitHub Actions.

## 6. Séquence de déploiement prouvée

```bash
cd /home/s/projects/ecom-builder
set -a; source ~/.config/ecom-builder/cloudflare.env; set +a
npm run lint && npm run typecheck && npm test && npm run build   # build AVANT deploy, toujours
find dist/client -name '*.html' | wc -l                          # 45 pages attendues
npx wrangler deploy
```

- `wrangler` lit la config **redirigée** générée par l'adaptateur (`dist/client/wrangler.json` + une version
  minimale dans `.wrangler/deploy/`), pas directement `wrangler.jsonc` : le message
  `Using redirected Wrangler configuration` est normal.
- Un `deploy` réussi affiche `Read N files from the assets directory dist/client` puis une URL
  `https://<worker>.<sous-domaine>.workers.dev`.
- **La preuve est côté HTTP**, pas dans la sortie de wrangler :

```bash
BASE=https://<worker>.<sous-domaine>.workers.dev
bash scripts/verify-deploy.sh "$BASE"    # recette complète : routes, contenu, cache, en-têtes, 404
```

Les pages légales ne sont **pas** à la racine : elles vivent sous `/legal/mentions-legales/`, `/legal/cgv/`,
`/legal/confidentialite/`, `/legal/retours/`. Toujours lister les routes réelles avec
`find dist/client -name index.html` avant de conclure à un 404 — un mauvais slug ressemble exactement à un
échec de déploiement.

Une 404 attendue sur une URL bidon est un bon signe ; un 200 sur tout est un mauvais signe (page de fallback).

Vérifier aussi le contenu, pas seulement le code : `curl -s "$BASE/" | grep -o '<title>[^<]*</title>'`, et pour un
produit la présence de la Buy Box et du prix.

## 7. En-têtes et cache

`public/_headers` est la source versionnée des en-têtes servis par Workers assets ; l'adaptateur y **fusionne** sa
règle `/_astro` injectée. Après ajout ou modification, rebuild et relire `dist/client/_headers` avant de déployer.

```text
/_astro/*            Cache-Control: public, max-age=31536000, immutable
/panier/*            Cache-Control: no-store, no-cache, must-revalidate, private  + X-Robots-Tag: noindex
/checkout/*          idem
/*                   X-Content-Type-Options, Referrer-Policy, X-Frame-Options, Permissions-Policy
```

Piège : sur `workers.dev` un asset peut rester `cf-cache-status: HIT` à l'edge alors que l'en-tête envoyé au client
est bien `no-store`. `workers.dev` n'est pas une zone du compte → aucune purge possible. L'impact est nul pour un
panier rendu côté client, mais le noter et le revérifier après le branchement du domaine réel.

## 8. Après un déploiement réussi

Consigner dans `docs/DEPLOYMENT.md` l'URL, l'`Account ID`, l'id de **version** courante et le tableau de
vérification réel (données mesurées, pas « devrait répondre 200 ») ; répercuter URL et versions dans
`workspace/STATE.md`, puis commiter sur la branche de travail. Rollback : `npx wrangler deployments list` puis
`npx wrangler rollback`.
