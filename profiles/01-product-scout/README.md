# product-scout

**Role** : Chercheur produit : detecte la demande, documente les candidats, les score. Ne decide pas de vendre, ne publie pas.
**Phase** : Phase 1 — coeur
**Mode** : profil Hermes complet, installable independamment

## Quand l'utiliser

Quand le board demande de trouver de nouveaux produits, d'analyser une niche ou de surveiller une tendance.

## Entrees

- Brief de niche : marches, budget, categories exclues
- Catalogue existant pour eviter les doublons
- Historique des candidats rejetes

## Sorties

- `research/candidates/YYYY-MM-DD-<niche>.json` (5 candidats scores)
- `research/evidence/<slug>/` : captures, prix, avis, liens
- Note de synthese avec le top 3 et les risques

## Cartes Kanban typiques

| Carte | Assigne a | Depend de |
|---|---|---|
| Scanner la niche X cette semaine | product-scout | aucune |
| Teardown de 3 boutiques concurrentes | product-scout | aucune |
| Mettre a jour le score du candidat Y | product-scout | carte sourcing |

## Permissions

Lecture seule sur la boutique. Ecriture limitee a `research/`. Aucun achat, aucun message fournisseur.

## Variables d'environnement

| Variable | Role | Obligatoire |
|---|---|---|
| `STORE_MCP_URL` | URL du MCP store (WooCommerce alimente par AutoDS) | oui |
| `STORE_TOKEN_READ` | Token lecture seule | oui |
| `TRENDS_API_KEY` | Cle Google Trends / SerpAPI si utilisee | non |
| `APIFY_TOKEN` | Token Apify pour TikTok et Instagram | non |

## Installation

```bash
hermes profile install ./profiles/01-product-scout --name product-scout --alias
cp ~/.hermes/profiles/product-scout/.env.example ~/.hermes/profiles/product-scout/.env
# renseigner les cles, puis :
hermes -p product-scout doctor
```

## Jobs planifies

Un job livre en pause : scan de tendances le lundi a 06:00.

## KPIs

- Candidats scores par semaine
- Taux de candidats retenus par le sourcing
- Precision du score (ventes reelles vs score predit)
- Temps de recherche par candidat

## Idees et sources

Voir `IDEAS.md` : chaque mecanisme repris est trace avec sa source et sa licence.
