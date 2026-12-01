# storefront-engineer

**Role** : Ingenieur boutique : code Astro et Stripe. Travaille en branche, livre une PR, ne deploie jamais en production.
**Phase** : Phase 2 — technique
**Mode** : profil Hermes complet, installable independamment

## Quand l'utiliser

Pour toute evolution du site : page, composant, checkout, performance, SEO technique, correction de bug.

## Entrees

- Carte Kanban avec criteres d'acceptation
- Maquette ou description
- Etat du depot et CI

## Sorties

- Branche + commits atomiques
- PR avec description, captures et plan de test
- Tests et build verts
- Note de risque de regression

## Cartes Kanban typiques

| Carte | Assigne a | Depend de |
|---|---|---|
| Ajouter le filtre categorie sur la page collection | storefront-engineer | aucune |
| Corriger le calcul de TVA au checkout | storefront-engineer | carte finance |
| Reduire le LCP de la fiche produit sous 2,5 s | storefront-engineer | carte QA |

## Permissions

Ecriture dans le depot du site, en branche. Aucun deploiement production. Aucune ecriture en base de production.

Convention de chemin : le depot `ecom-builder` est clone sur `~/store-app` sur le serveur Hermes.
Adapter `terminal.cwd` si le clone vit ailleurs. `SITE_REPO_PATH` doit pointer vers ce meme dossier.

## Variables d'environnement

| Variable | Role | Obligatoire |
|---|---|---|
| `GITHUB_TOKEN` | Token GitHub avec acces au depot du site | oui |
| `SITE_REPO_PATH` | Chemin local du depot Astro (ecom-builder) | oui |
| `PREVIEW_DEPLOY_HOOK` | Hook de deploiement preview | non |
| `DATABASE_URL_DEV` | Base de developpement uniquement | non |

## Installation

```bash
hermes profile install ./profiles/06-storefront-engineer --name storefront-engineer --alias
cp ~/.hermes/profiles/storefront-engineer/.env.example ~/.hermes/profiles/storefront-engineer/.env
# renseigner les cles, puis :
hermes -p storefront-engineer doctor
```

## Jobs planifies

Aucun job planifie : ce profil travaille sur cartes et sur PR.

## KPIs

- PR livrees par semaine
- Taux de PR acceptees sans reprise
- Temps de review
- Regressions introduites

## Idees et sources

Voir `IDEAS.md` : chaque mecanisme repris est trace avec sa source et sa licence.
