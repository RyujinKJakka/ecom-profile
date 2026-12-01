# Hermes Agent — Kanban multi-agents

| | |
|---|---|
| Source | hermes-agent.nousresearch.com/docs/user-guide/features/kanban |
| Type | Documentation officielle |
| Consulte le | 30/11/2026 |
| Usage | Orchestration entre les 12 profils |

## Ce que dit la source

Board de taches durable partage entre profils, stocke dans SQLite. Chaque carte a
un assigne, un statut, des dependances parent/enfant, des commentaires et des pieces
jointes. Le dispatcher, heberge dans le gateway, spawne le profil assigne comme worker.
Les workers utilisent des outils `kanban_*`, pas le CLI. Review, block/unblock, reprise
apres crash.

## Points cles retenus

- `delegate_task` = enfant ephemere ; Kanban = file durable et nommee.
- Une carte peut passer par plusieurs profils (retry, review, suivi).
- `kanban_request_review` et `kanban_request_changes` forment le gate de revue.
- `kanban_block` avec `kind=dependency` attend un parent ; `needs_input` remonte a l'humain.
- Le dispatcher tourne dans le gateway (`kanban.dispatch_in_gateway`).
- Les workers recoivent les outils `kanban_*` automatiquement.

## Ce qu'on en a fait

- Le pipeline produit est un DAG de cartes : scout -> supplier -> compliance -> pricing -> catalog -> QA -> publish.
- `orchestrator` cree les cartes et verifie les contrats de sortie.
- `storefront-qa` utilise `request_changes` comme gate bloquant.

## Limites

Le board est mono-hote par conception. Les workers ont les droits du profil qui les spawn.

## Liens

- https://hermes-agent.nousresearch.com/docs/user-guide/features/kanban
- https://hermes-agent.nousresearch.com/docs/user-guide/features/kanban-tutorial
