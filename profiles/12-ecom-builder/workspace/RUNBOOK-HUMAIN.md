# RUNBOOK — actions humaines (ecom-builder)

L'agent prépare et vérifie ; l'humain crée les comptes, paie et fournit les secrets. Ne jamais coller un secret dans le chat :
utilise les secrets GitHub, le dashboard Cloudflare ou exporte-le dans l'environnement.

## 0. À fournir avant tout déploiement ou import (exigence du brief)

- [ ] **Nom de marque** — original, sans ressemblance juridique avec Amazon.
- [ ] **Nom de domaine** prévu.
- [ ] **URL du dépôt GitHub cible** (`owner/repo`, privé recommandé au début).
- [ ] **Clés API déjà disponibles ?** Cloudflare, GitHub, WooCommerce (pour AutoDS) — oui/non, et lesquelles manquent.

Sans ces quatre réponses, l'agent ne crée ni dépôt distant ni déploiement.

## 1. Dépôt GitHub

- [ ] Créer un dépôt **privé** (nom à décider) et fournir le `owner/repo`.
- [ ] Configurer l'authentification : `gh auth login`, clé SSH, ou token `repo` scope.
- [ ] Ajouter `HERMES.md` à la racine (copie de `workspace/HERMES.md`).
- [ ] Protéger `main` : PR obligatoire, CI verte.

## 2. Cloudflare

- [ ] Compte Cloudflare (gratuit suffit pour Pages/Workers).
- [ ] Créer un **API token** : permission *Workers Scripts: Edit* + *Account Settings: Read*.
- [ ] Fournir le **Account ID**.
- [ ] Secrets GitHub : `CLOUDFLARE_API_TOKEN`, `CLOUDFLARE_ACCOUNT_ID`.
- [ ] Variables GitHub : `SITE_URL`, `PUBLIC_SITE_NAME` (ou `NEXT_PUBLIC_SITE_NAME`), `CATALOG_SOURCE`.
- [ ] Nom de domaine : achat et validation humaine ; l'agent peut préparer les DNS.

## 3. WooCommerce (Phase 2)

- [ ] Héberger WooCommerce (le fournisseur et le coût sont une décision humaine).
- [ ] Connecter le compte **AutoDS** à ce WooCommerce.
- [ ] Générer des clés API REST **lecture/écriture** (WooCommerce → Réglages → Avancé → API REST).
- [ ] Fournir : `WOOCOMMERCE_URL`, `WOOCOMMERCE_CONSUMER_KEY`, `WOOCOMMERCE_CONSUMER_SECRET`.
- [ ] Vérifier qu'un produit AutoDS remonte bien dans l'API avant de passer `CATALOG_SOURCE=woocommerce`.

## 4. Stripe (paiement)

- [ ] Compte Stripe (mode test d'abord).
- [ ] Fournir `STRIPE_PUBLIC_KEY` et `STRIPE_SECRET_KEY` (test), puis les clés live au moment de la mise en production.
- [ ] Configurer le webhook Stripe → endpoint serveur (à créer dans le projet).
- [ ] Ne jamais partager la clé secrète dans un message ; la déposer dans le gestionnaire de secrets.

## 5. Informations légales

- [ ] Raison sociale, forme juridique, siège, SIRET, TVA, RCS.
- [ ] Responsable de publication.
- [ ] Médiateur de la consommation (obligatoire en France).
- [ ] Politique de retours (30 jours commerciaux + rappel du droit légal de 14 jours).
- [ ] Contact e-mail et adresse de retour.

## 6. Ce que l'agent ne fait jamais

- Créer un compte, accepter un contrat, payer un abonnement ou un domaine.
- Saisir un mot de passe, une carte bancaire ou un code 2FA.
- Lire un fichier `.env` ou afficher un secret.
