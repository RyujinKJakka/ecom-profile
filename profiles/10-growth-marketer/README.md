# growth-marketer

**Role** : Croissance : creatives, UGC, email, offres, scaling publicitaire. Plafond de budget et allegations verifiees.
**Phase** : Phase 3 — croissance
**Mode** : profil Hermes complet, installable independamment

## Quand l'utiliser

Apres la publication d'un produit, pour lancer une acquisition, relancer un panier ou ameliorer l'AOV.

## Entrees

- Produits publies et marges
- Donnees analytics et campagnes
- Base email et segments
- Historique des creatives

## Sorties

- `marketing/briefs/<campagne>.md`
- Visuels et scripts UGC
- Sequences email en brouillon
- Rapport de performance et recommandation de budget

## Cartes Kanban typiques

| Carte | Assigne a | Depend de |
|---|---|---|
| Lancer la campagne de lancement du produit X | growth-marketer | carte catalog |
| Produire 5 hooks UGC pour le produit Y | growth-marketer | aucune |
| Optimiser la sequence panier abandonne | growth-marketer | carte ops |

## Permissions

Ecriture dans `marketing/`. Creation de brouillons de campagnes et d'emails. Budget plafonne par le MCP ads.

## Variables d'environnement

| Variable | Role | Obligatoire |
|---|---|---|
| `ANALYTICS_MCP_URL` | URL du MCP analytics | oui |
| `ANALYTICS_TOKEN` | Token analytics | oui |
| `ADS_MCP_URL` | URL du MCP publicitaire | oui |
| `ADS_TOKEN` | Token publicitaire avec plafond | oui |
| `ADS_DAILY_CAP_EUR` | Budget quotidien maximum | oui |
| `EMAIL_MCP_URL` | URL du MCP email marketing | oui |
| `EMAIL_TOKEN` | Token email marketing | non |
| `BRAND_VOICE_GUIDE` | Chemin du guide de marque | non |

## Installation

```bash
hermes profile install ./profiles/10-growth-marketer --name growth-marketer --alias
cp ~/.hermes/profiles/growth-marketer/.env.example ~/.hermes/profiles/growth-marketer/.env
# renseigner les cles, puis :
hermes -p growth-marketer doctor
```

## Jobs planifies

Un job livre en pause : revue des campagnes le lundi a 10:00.

## KPIs

- ROAS par campagne
- Cout d'acquisition client
- Taux d'ouverture et de clic email
- AOV
- Contribution par visiteur

## Idees et sources

Voir `IDEAS.md` : chaque mecanisme repris est trace avec sa source et sa licence.
