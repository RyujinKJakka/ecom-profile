# Audit d'état — « que reste-t-il à mettre en place ? »

Une réponse à cette question se prouve, elle ne se lit pas dans `docs/ROADMAP.md`. Les docs du dépôt sont en
retard de plusieurs cycles : la roadmap peut marquer « déploiement à faire » pendant que le Worker sert des pages,
la doc CJ peut écrire « aucune clé API » pendant qu'un catalogue de 16 produits est en ligne. Toujours recouper
les sources ci-dessous avant de parler.

## 1. Chaîne d'intégration (git)

```bash
cd /home/s/projects/ecom-builder
git branch -vv
git rev-list --left-right --count main...HEAD     # « 0 18 » = 18 commits jamais intégrés
git log --oneline main..HEAD | wc -l
ls .github/workflows/                             # ci.yml seul = aucun déploiement automatique
git ls-files dist | wc -l                         # 0 = build non versionné
git status --short                                # reste-t-il un .gitignore modifié ?
```

Interprétation : des branches `feat/*`/`fix/*` non fusionnées et un `main` en retard signifient que **le code en
production n'existe sur aucune branche intégrée**. Un `ci.yml` sans `deploy-cloudflare.yml` signifie que livrer
dépend de la machine locale. Un `npm run deploy` réduit à `wrangler deploy --config wrangler.deploy.jsonc`
ne build pas : c'est le scénario du catalogue mock publié par erreur.

## 2. Production (ce qui est réellement servi)

Identifiants : `~/.config/ecom-builder/site-auth.txt` (`chmod 600`), variables **`URL`**, **`USER`**,
**`PASSWORD`**. Ne jamais afficher le contenu — lister les noms de variables suffit :
`grep -oE '^[A-Za-z_]+=' ~/.config/ecom-builder/site-auth.txt`.

1. Statut public : `curl -sS -o /dev/null -w "%{http_code}\n" "$URL/"` après
   `set -a; source ~/.config/ecom-builder/site-auth.txt; set +a`. Un **401 est la preuve que la protection
   fonctionne**, pas une panne.
2. Contenu authentifié : passer par `scripts/verify-deploy.sh` (il gère lui-même l'en-tête d'authentification et
   le cas « 401 partout »), jamais en recopiant les identifiants dans une ligne de commande.
3. Identifier le catalogue servi par le **nombre d'URLs du sitemap** (`grep -c '<loc>'`) : CJ ≈ 16 fiches /
   ~29 URLs, mock = 30 fiches. Un `server: cloudflare` sans `cf-cache-status` sur `/panier` rappelle que
   `workers.dev` n'est pas une zone du compte : la purge par zone n'existe pas encore.

## 3. Ce qui n'existe pas — le prouver par absence

```bash
find src/pages \( -name '*.astro' -o -name '*.ts' \) | sort
grep -rln "export const POST\|export async function POST" src/pages   # vide = aucune route API
ls src/pages/api 2>/dev/null
ls worker/
```

Une route absente n'est pas une amélioration à prévoir : c'est un **blocage**. Pas de `/api/checkout` ⇒ aucun
encaissement possible, quel que soit l'état du reste (panier `localStorage` + « commande démo » ne vendent rien).
Même logique pour le webhook Stripe, `/commande/merci`, un formulaire de contact réel et
`shopping/order/createOrder` côté CJ.

## 4. `dist/` n'est pas la production

```bash
ls dist/client/produit | wc -l    # 30 = le dernier build local est le mock
```

Le `dist/` local peut contenir 30 fiches mock alors que la prod tourne 16 produits CJ. Ne jamais déduire du
`dist/` ce qui est en ligne, et refaire `npm run build:cj` avant tout `npm run deploy`.

## 5. Ordre de restitution attendu

Tableaux par priorité, chaque ligne adossée à un constat prouvé (commande + résultat) :

1. **Chaîne CI/CD et `main`** — le risque le plus concret (déploiement accidentel du mock, aucune traçabilité).
2. **Encaissement** — checkout serveur, webhook idempotent, commande fournisseur, e-mail de confirmation.
3. **Identité et domaine** — `PLACEHOLDERS.md` non purgé (marque, domaine, logo, e-mail).
4. **Légal réel** — raison sociale, SIRET/TVA, médiateur, adresse de retour, DPO, **GPSR**.
5. **Exploitation** — Basic Auth à retirer, images CJ rapatriées, observabilité, `npm audit`.
6. **Dette documentaire** — roadmap/Kanban/doc CJ obsolètes, `.gitignore` non commité.

Terminer par **une** recommandation chiffrée et actionnable, avec la décision humaine qu'elle exige (domaine,
prestataire de paiement, statut juridique) — pas une liste de vingt options.
