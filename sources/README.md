# Sources

Ce dossier documente les sources externes qui ont servi a concevoir les 12 profils.
Il ne contient aucun code ni texte provenant d'un depot sans licence : uniquement des
fiches, des liens et la trace de ce qui a ete repris.

## Methode

- Recherche via l'API GitHub Search, tri par etoiles decroissantes.
- Releve du **30 novembre 2026**.
- Filtres : activite en 2026, licence identifiable, projet lie a l'e-commerce.
- Verification complementaire : lecture du README, de la licence et des points d'entree.
- Documentation officielle : Hermes Agent, Commission europeenne, editeurs d'API.

## Structure

```
sources/
├── README.md          ce fichier
├── mapping.md         source -> profils -> idee -> licence -> usage
├── repos/             une fiche par depot
├── docs/              une fiche par documentation ou article
└── raw/               requetes GitHub et depots ecartes
```

## Regle de licence

| Licence | Ce qui est autorise ici | Ce qui est fait |
|---|---|---|
| MIT / ISC / BSD | Reutilisation avec attribution | Mecanisme reecrit, attribution dans `NOTICE.md` |
| Apache-2.0 | Reutilisation avec attribution et mention des modifications | Mecanisme reecrit, attribution |
| Apache-2.0 + conditions | Selon les conditions | Mecanisme reecrit, conditions respectees |
| Aucune licence | Tous droits reserves | Aucune reproduction, reference documentaire seulement |
| Limited Use | Usage pour sa propre boutique seulement | Aucune copie, aucune adaptation, lien d'installation separe |
| AGPL-3.0 | Copyleft reseau | Aucun code repris, architecture seulement |

## Vocabulaire des fiches

- `copie` : texte ou code reutilise tel quel (aucun cas dans ce depot).
- `reecrit` : mecanisme reimplemente, aucun texte tiers reproduit.
- `cite` : reference documentaire, rien n'est repris.

## Mise a jour

1. Relancer les requetes de `raw/github-search-2026-11-30.md`.
2. Verifier la licence et le dernier push de chaque depot.
3. Mettre a jour la fiche concernee et `mapping.md`.
4. Si une licence change, retirer immediatement tout contenu derive.

## Ce que ce dossier n'est pas

- Pas un vendor : aucun code tiers n'est copie dans les profils.
- Pas une bibliographie exhaustive : uniquement les sources reellement utilisees.
- Pas un avis juridique : les textes reglementaires sont cites, pas interpretes.
