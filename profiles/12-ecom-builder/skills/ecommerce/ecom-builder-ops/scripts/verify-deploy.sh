#!/usr/bin/env bash
# Recette post-deploiement Cloudflare pour ecom-builder.
#
# Usage :
#   bash scripts/verify-deploy.sh https://<worker>.<sous-domaine>.workers.dev
#   BASIC_AUTH="utilisateur:motdepasse" bash scripts/verify-deploy.sh https://...
#   bash scripts/verify-deploy.sh https://... "utilisateur:motdepasse"
#
# Sortie : une ligne par controle, code de sortie 2 si le site est protege et
# qu'aucun identifiant n'a ete fourni, 1 si un controle echoue.
set -uo pipefail

BASE="${1:-}"
if [ -z "$BASE" ]; then
  echo "usage: $0 <base-url> [utilisateur:motdepasse]" >&2
  exit 2
fi
BASE="${BASE%/}"
AUTH="${2:-${BASIC_AUTH:-}}"

# Tableau vide sur set -u (bash 4.3) : passer par l'expansion conditionnelle.
if [ -n "$AUTH" ]; then CURL_AUTH=(-u "$AUTH"); else CURL_AUTH=(); fi
curl_auth() { if [ "${#CURL_AUTH[@]}" -gt 0 ]; then curl "${CURL_AUTH[@]}" "$@"; else curl "$@"; fi; }

fail=0
body=$(mktemp)
trap 'rm -f "$body"' EXIT

echo '== acces =='
anon=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$BASE/")
if [ "$anon" = "401" ]; then
  if [ -z "$AUTH" ]; then
    echo "site protege par mot de passe (401) : relancer avec BASIC_AUTH=\"utilisateur:motdepasse\""
    exit 2
  fi
  echo "401 sans identifiants, puis verification avec identifiants (attendu)"
fi

check() { # <path> <status-attendu> [texte-attendu]
  local path="$1" want="$2" needle="${3:-}" code
  code=$(curl_auth -s -o "$body" -w '%{http_code}' -L --max-time 25 "$BASE$path")
  if [ "$code" != "$want" ]; then
    printf '%-46s HTTP %s  ECHEC (attendu %s)\n' "$path" "$code" "$want"
    fail=1; return
  fi
  if [ -n "$needle" ] && ! grep -qF -- "$needle" "$body"; then
    printf '%-46s HTTP %s  ECHEC (contenu "%s" absent)\n' "$path" "$code" "$needle"
    fail=1; return
  fi
  printf '%-46s HTTP %s  ok\n' "$path" "$code"
}

header() { # <path> <en-tete exige (minuscules)>
  if curl_auth -sSI --max-time 20 "$BASE$1" | grep -qi -- "$2"; then
    printf 'header %-30s %-18s ok\n' "$2" "$1"
  else
    printf 'header %-30s %-18s ECHEC\n' "$2" "$1"
    fail=1
  fi
}

echo '== pages fixes =='
check "/" 200
check "/panier/" 200
# Les pages legales vivent sous /legal/<slug>/ ; verifier les vrais chemins dans dist/client.
check "/legal/mentions-legales/" 200
check "/legal/cgv/" 200
check "/legal/confidentialite/" 200
check "/legal/retours/" 200
check "/contact/" 200
check "/recherche/?q=lampe" 200
check "/sitemap.xml" 200
check "/robots.txt" 200
check "/page-qui-nexiste-pas" 404

# Les routes produit/categorie se lisent dans le sitemap : les slugs changent quand
# on passe du mock a CJ, un chemin code en dur produit un faux 404.
echo '== routes du sitemap =='
map=$(curl_auth -s --max-time 25 "$BASE/sitemap.xml")
if [ -z "$map" ]; then
  echo 'sitemap illisible : impossible de verifier les fiches'; fail=1
else
  for path in $(printf '%s' "$map" | grep -o '<loc>[^<]*/produit/[^<]*</loc>' | sed -e 's/<[^>]*>//g' | head -3); do
    check "${path#$BASE}" 200
  done
  for path in $(printf '%s' "$map" | grep -o '<loc>[^<]*/categorie/[^<]*</loc>' | sed -e 's/<[^>]*>//g' | head -2); do
    check "${path#$BASE}" 200
  done
fi

echo '== URL publique publiee =='
canon=$(curl_auth -s --max-time 20 "$BASE/" | grep -o 'rel="canonical"[^>]*href="[^"]*"' | head -1 | sed -e 's/.*href="//' -e 's/"$//')
base_host=$(printf '%s' "$BASE" | sed -e 's#^https\?://##' -e 's#/.*##')
if [ -z "$canon" ]; then
  echo 'aucune balise canonique sur l accueil : ECHEC'; fail=1
elif printf '%s' "$canon" | grep -q "$base_host"; then
  printf 'canonique accueil  %s  ok\n' "$canon"
else
  printf 'canonique accueil  %s  ECHEC (hote different de %s)\n' "$canon" "$base_host"; fail=1
fi
if curl_auth -s --max-time 20 "$BASE/robots.txt" | grep -q "Sitemap: $BASE/sitemap.xml"; then
  echo 'robots.txt Sitemap  ok'
else
  echo 'robots.txt Sitemap  ECHEC (ne pointe pas vers ce domaine)'; fail=1
fi

echo '== cache et en-tetes =='
header "/panier/" "cache-control: no-store"
header "/" "x-content-type-options"
header "/" "referrer-policy"
header "/" "x-frame-options"
header "/" "permissions-policy"

echo '== asset =='
css=$(curl_auth -s --max-time 20 "$BASE/" | grep -o '/_astro/[^"]*\.css' | head -1)
if [ -n "$css" ]; then check "$css" 200; else echo "aucun CSS reference dans l'accueil"; fail=1; fi

if [ "$fail" -eq 0 ]; then
  echo 'RESULTAT: OK'
else
  echo 'RESULTAT: au moins un controle a echoue'
fi
exit "$fail"
