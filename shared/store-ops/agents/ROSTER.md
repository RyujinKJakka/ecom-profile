# ROSTER — agents disponibles

Derniere mise a jour : 2026-12-02

| Profil | Role | Assigner quand | Workspace | Statut |
|---|---|---|---|---|
| `ecom-builder` | Lead technique : architecture, build, deploy, revue, arbitrage | Toute decision technique, build, deploiement, PR, securite | `/home/s/projects/ecom-builder` (hote) | actif |
| `product-scout` | Recherche produit, tendances, scoring | Trouver et scorer des candidats produits | `~/store-ops` | equipe |
| `supplier-scout` | Sourcing, devis, cout rendu, documents | Apres un candidat retenu | `~/store-ops` | equipe |
| `compliance-officer` | GPSR, restrictions, allegations, veto | Avant toute publication | `~/store-ops` | equipe |
| `pricing-strategist` | Prix, marge, TVA, garde-fous | Apres sourcing et conformite | `~/store-ops` | equipe |
| `catalog-manager` | Fiches produit, SEO, medias, publication | Apres pricing et conformite | `~/store-ops` | equipe |
| `ops-controller` | Monitoring commandes, stocks, incidents | En continu, apres mise en ligne | `~/store-ops` | equipe |
| `customer-care` | SAV, retours, WISMO, remboursements plafonnes | Tickets support | `~/store-ops` | equipe |
| `growth-marketer` | Ads, UGC, email, AOV | Apres catalogue pret | `~/store-ops` | equipe |
| `finance-controller` | TVA/IOSS, marges, tresorerie | Revue hebdomadaire et mensuelle | `~/store-ops` | equipe |

Profils presents dans le depot mais non installes par defaut : `orchestrator` (00),
`storefront-engineer` (06), `storefront-qa` (07). `ecom-builder` couvre ces roles
sur l'hote ; les installer plus tard si le volume de code le justifie.

## Commandes utiles

```bash
hermes profile list
hermes profile describe <profil>
hermes profile show <profil>
```

Le lead assigne via le pont Kanban du conteneur :

```bash
~/store-ops/agents/kanban-remote.sh kanban create "Titre" \
  --assignee product-scout --workspace dir \
  --body-file /tmp/brief.md --max-retries 1
```

Une seule carte en cours par profil. Verifier le livrable avant de clore.
