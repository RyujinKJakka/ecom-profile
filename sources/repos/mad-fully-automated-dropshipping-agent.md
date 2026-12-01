# MAD-AI-NLP/fully-automated-dropshipping-agent

| | |
|---|---|
| URL | https://github.com/MAD-AI-NLP/fully-automated-dropshipping-agent |
| Etoiles | 8 (releve du 30/11/2026) |
| Licence | Aucune licence detectee (tous droits reserves) |
| Dernier push | 2026-09-26 |
| Langage | Python |
| Statut | Projet de demonstration issu d'un client reel, non maintenu publiquement |

## Ce que c'est

Pipeline LangGraph en deux couches. Couche 1 : TrendScout (Google Trends, TikTok,
Instagram via Apify) puis SupplierFinder (CJ Dropshipping) puis Scorer (score
deterministe + passage LLM en elimination). Couche 2 : generation de fiche SEO,
pricing par paliers, images, publication Shopify. Le depot decrit aussi les couches
3 a 5 restees privees.

## Ce qu'on en a repris

| Idee | Profils | Usage |
|---|---|---|
| TrendScout multi-regions puis SupplierFinder puis Scorer | product-scout | reecrit |
| Score deterministe pondere + LLM en elimination seulement | product-scout | reecrit |
| Plancher de qualite applique dans le code, pas dans le prompt | product-scout, orchestrator | reecrit |
| Pricing par paliers, prix psychologique, marge plancher | pricing-strategist | reecrit |
| Classification des variantes par contenu et regle de coherence 60 % | catalog-manager | reecrit |
| Deduplication a trois niveaux et retry/backoff 429/5xx | ops-controller | reecrit |
| Erreurs non fatales accumulees par noeud | ops-controller | reecrit |

## Ce qu'on n'a pas repris

Aucun code, aucun texte. Le publisher Shopify n'est pas repris puisque la boutique
est en Next.js custom. La dependance Apify reste optionnelle.

## Risques

Aucune licence : impossible de reutiliser le code ou le texte. Le projet est
single-worker, sans suite de tests, avec des seuils ajustes empiriquement. Utile comme
architecture, pas comme dependance.

## Liens

- Depot : https://github.com/MAD-AI-NLP/fully-automated-dropshipping-agent
- Points cles : architecture en couches, agents.md, production-validation.md
