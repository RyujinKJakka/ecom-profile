---
name: qa-gate
description: Checklist de revue bloquante avant merge ou publication.
---

# Gate de QA

## Checklist bloquante

- [ ] Build, lint, types et tests verts
- [ ] `npx wrangler deploy --dry-run` vert (Cloudflare Workers)
- [ ] Pas de secret dans le diff
- [ ] Validation serveur des entrees
- [ ] Gestion des erreurs et des etats vides
- [ ] Parcours achat teste de bout en bout
- [ ] Webhook Stripe idempotent
- [ ] Aucune ecriture en production pendant les tests
- [ ] Performance dans le budget
- [ ] Accessibilite : focus, contrastes, labels
- [ ] Donnees de test supprimees apres verification

## Procedure

1. Lis la carte et les criteres d'acceptation.
2. Lis le diff en entier, pas seulement les fichiers modifies.
3. Execute la CI localement si necessaire.
4. Reproduis le parcours sur la preview.
5. Ecris les constats par severite : bloquant, majeur, mineur.
6. Rends le verdict.

## Sortie

`approved` ou `changes_requested` avec la liste des bloquants.

## Garde-fous

- Pas de "LGTM" sans test.
- Pas de bloquant sans reproduction.
- Pas de mineur qui cache un bloquant.
