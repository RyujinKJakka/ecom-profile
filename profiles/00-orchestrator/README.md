# orchestrator

**Role** : Chef d'orchestre : transforme un objectif business en cartes Kanban, arbitre et rend compte. N'execute rien lui-meme.
**Phase** : Phase 1 — coeur
**Mode** : profil Hermes complet, installable independamment

## Quand l'utiliser

Des qu'un objectif depasse une seule tache : lancement produit, incident, revue hebdomadaire, arbitrage entre profils.

## Entrees

- Objectif business en langage naturel
- Etat du board (`hermes kanban list`)
- Rapports des profils dans `store-ops/`
- Metriques boutique en lecture

## Sorties

- Cartes Kanban avec contrat de sortie
- Decisions ecrites dans `decisions/ADR-*.md`
- Brief quotidien et revue hebdomadaire
- Rapport de blocage et d'escalade

## Cartes Kanban typiques

| Carte | Assigne a | Depend de |
|---|---|---|
| Trouver 5 produits niche X | product-scout | aucune |
| Sourcer les 3 meilleurs candidats | supplier-scout | carte recherche |
| Valider la conformite UE | compliance-officer | carte sourcing |
| Publier la fiche validee | catalog-manager | conformite + pricing + QA |
| Surveiller le produit 30 jours | ops-controller | publication |

## Permissions

Lecture partout, ecriture limitee a `decisions/`. Aucun acces ecriture a la boutique. Aucun paiement.

## Variables d'environnement

| Variable | Role | Obligatoire |
|---|---|---|
| `STORE_MCP_URL` | URL du MCP store (WooCommerce alimente par AutoDS) | oui |
| `STORE_TOKEN_READ` | Token lecture seule du MCP store | oui |
| `ANALYTICS_MCP_URL` | URL du MCP analytics | oui |
| `ANALYTICS_TOKEN` | Token lecture analytics | non |
| `KANBAN_BOARD` | Nom du board Kanban (defaut : boutique) | non |

## Installation

```bash
hermes profile install ./profiles/00-orchestrator --name orchestrator --alias
cp ~/.hermes/profiles/orchestrator/.env.example ~/.hermes/profiles/orchestrator/.env
# renseigner les cles, puis :
hermes -p orchestrator doctor
```

## Jobs planifies

Deux jobs livres en pause : brief quotidien 08:30 et revue hebdomadaire lundi 09:00.

## KPIs

- Cartes terminees par semaine
- Temps moyen en statut blocked
- Taux de cartes renvoyees pour livrable incomplet
- Marge nette des produits lances

## Idees et sources

Voir `IDEAS.md` : chaque mecanisme repris est trace avec sa source et sa licence.
