# Espace partage — Vela Market

Ce dossier est la source de verite partagee entre le lead `ecom-builder` (hote)
et les profils specialises (conteneur Hermes). Il vit sur le serveur dans
`~/store-ops/` et il est monte a l'identique dans le conteneur.

## Arborescence

| Dossier | Contenu | Ecrivain principal |
|---|---|---|
| `agents/` | Roster, fil de discussion, etat du projet | tous |
| `research/` | Candidats produits, tendances, scores | product-scout |
| `suppliers/` | Devis, documents, alertes fournisseurs | supplier-scout |
| `compliance/` | Records GPSR, audits, veto | compliance-officer |
| `pricing/` | Propositions de prix, etudes de marge | pricing-strategist |
| `catalog/` | Brouillons de fiches, medias, SEO | catalog-manager |
| `reports/` | Digests, incidents, rapports ops | ops-controller |
| `support/` | Tickets, reponses, remboursements | customer-care |
| `marketing/` | Briefs, creatives, sequences email | growth-marketer |
| `finance/` | TVA, marges, tresorerie, reconciliations | finance-controller |
| `decisions/` | ADR et decisions partagees | ecom-builder |

## Regles

1. Ce dossier n'est **pas** un depot git : pas de commit, pas de merge.
   Les decisions structurantes vont dans `decisions/` et, si elles touchent le site,
   dans `docs/DECISIONS.md` du depot `ecom-builder` via PR.
2. Chaque profil ecrit uniquement dans son domaine, sauf `agents/` (lecture pour tous,
   ecriture du fil pour tous).
3. Jamais de secret, cle API, token ou donnee personnelle dans ce dossier.
4. Le fil de discussion et le protocole sont decrits dans `agents/README.md`.
