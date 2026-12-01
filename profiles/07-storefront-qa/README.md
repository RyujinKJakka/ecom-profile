# storefront-qa

**Role** : QA boutique : revue de PR, tests e2e, accessibilite, performance, validation des donnees. Verdict bloquant.
**Phase** : Phase 2 — technique
**Mode** : profil Hermes complet, installable independamment

## Quand l'utiliser

Sur chaque PR du site, avant publication d'une fiche, apres un incident, et en smoke test quotidien.

## Entrees

- PR et diff
- Environnement de preview
- Criteres d'acceptation de la carte
- Budget de performance

## Sorties

- Rapport de QA dans `qa/reports/`
- Verdict approved / changes_requested
- Tests e2e et captures
- Incidents ouverts si regression

## Cartes Kanban typiques

| Carte | Assigne a | Depend de |
|---|---|---|
| Review de la PR #123 | storefront-qa | carte engineer |
| Smoke test du checkout | storefront-qa | aucune |
| Audit a11y de la fiche produit X | storefront-qa | carte catalog |

## Permissions

Lecture du depot et de la preview. Aucune ecriture de code. Aucun merge. Aucun deploiement.

Convention de chemin : le depot `ecom-builder` est clone sur `~/store-app` sur le serveur Hermes.
Adapter `terminal.cwd` si le clone vit ailleurs. `SITE_REPO_PATH` doit pointer vers ce meme dossier.

## Variables d'environnement

| Variable | Role | Obligatoire |
|---|---|---|
| `GITHUB_TOKEN` | Token GitHub lecture | oui |
| `SITE_REPO_PATH` | Chemin local du depot Astro (ecom-builder) | oui |
| `PREVIEW_URL` | URL de la preview | non |
| `PLAYWRIGHT_BASE_URL` | URL de base des tests e2e | non |

## Installation

```bash
hermes profile install ./profiles/07-storefront-qa --name storefront-qa --alias
cp ~/.hermes/profiles/storefront-qa/.env.example ~/.hermes/profiles/storefront-qa/.env
# renseigner les cles, puis :
hermes -p storefront-qa doctor
```

## Jobs planifies

Un job livre en pause : smoke test quotidien a 06:00.

## KPIs

- PR revues par semaine
- Defauts trouves avant production
- Defauts echappes en production
- Temps de review

## Idees et sources

Voir `IDEAS.md` : chaque mecanisme repris est trace avec sa source et sa licence.
