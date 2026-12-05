# ROSTER — agents disponibles

Derniere mise a jour : 2026-12-05

> Controle unique : conteneur `hermes-team`. L'installation Hermes de l'hote
> (`/home/s/.hermes`) est conservee intacte mais n'est plus utilisee.

| Profil | Role | Assigner quand | Workspace | Statut |
|---|---|---|---|---|
| `ecom-builder` | Orchestrateur unique (conteneur) : architecture, build, deploy, revue, arbitrage | Toute decision, build, deploiement, PR, carte-objectif | `/home/hermes/ecom-builder` (conteneur, rw) | actif |
| `product-scout` | Recherche produit, tendances, scoring | Trouver et scorer des candidats produits | `~/store-ops` | installe (hermes-team) |
| `supplier-scout` | Sourcing, devis, cout rendu, documents | Apres un candidat retenu | `~/store-ops` | installe (hermes-team) |
| `compliance-officer` | GPSR, restrictions, allegations, veto | Avant toute publication | `~/store-ops` | installe (hermes-team) |
| `pricing-strategist` | Prix, marge, TVA, garde-fous | Apres sourcing et conformite | `~/store-ops` | installe (hermes-team) |
| `catalog-manager` | Fiches produit, SEO, medias, publication | Apres pricing et conformite | `~/store-ops` | installe (hermes-team) |
| `ops-controller` | Monitoring commandes, stocks, incidents | En continu, apres mise en ligne | `~/store-ops` | installe (hermes-team) |
| `customer-care` | SAV, retours, WISMO, remboursements plafonnes | Tickets support | `~/store-ops` | installe (hermes-team) |
| `growth-marketer` | Ads, UGC, email, AOV | Apres catalogue pret | `~/store-ops` | installe (hermes-team) |
| `finance-controller` | TVA/IOSS, marges, tresorerie | Revue hebdomadaire et mensuelle | `~/store-ops` | installe (hermes-team) |

Profils presents dans le depot mais non installes par defaut : `orchestrator` (00),
`storefront-engineer` (06), `storefront-qa` (07). `ecom-builder` couvre ces roles ;
le depot site est maintenant inscriptible dans le conteneur, donc 06/07 peuvent etre
installes plus tard si le volume de code le justifie.

## Commandes utiles

Depuis le conteneur (controle principal) :

```bash
docker exec -u 1000:100 hermes-team hermes -p ecom-builder chat
docker exec -u 1000:100 hermes-team hermes kanban list
docker exec -u 1000:100 hermes-team hermes profile list
```

Dashboard : `http://<serveur>:19120` (authentification du dashboard).

Le pont `/home/s/store-ops/agents/kanban-remote.sh` est reserve a l'inspection et au
secours depuis l'hote ; ce n'est pas le chemin normal. Le lead dans le conteneur
assigne via les outils `kanban_*` natifs.

Une seule carte en cours par profil. Verifier le livrable avant de clore.
