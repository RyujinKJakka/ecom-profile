# Idees retenues — orchestrator

Chaque ligne indique d'ou vient l'idee, sous quelle licence, et comment elle est utilisee ici.

| Idee | Source | Licence | Usage |
|---|---|---|---|
| Super-agent qui delegue a des specialistes et garde le contexte | Ignitic-AI/ignitic | Apache-2.0 + conditions | reecrit |
| Orchestrateur-worker avec briefs explicites et schema de sortie | Anthropic, multi-agent research system | article public | reecrit |
| File durable, review, block/unblock, reprise apres crash | Hermes Kanban | documentation | cite |
| LLM propose, le code dispose : planchers et blocklists hors du prompt | MAD-AI-NLP/fully-automated-dropshipping-agent | aucune licence | reecrit |
| Routage d'une tache vers un profil complet (profile_routes) | Hermes delegation | documentation | cite |

## Regle de licence

- `copie` : texte ou code reutilise tel quel, attribution dans `NOTICE.md`.
- `reecrit` : mecanisme reimplemente, aucun texte tiers reproduit.
- `cite` : reference documentaire, rien n'est repris.

Aucun texte provenant d'un depot sans licence n'est reproduit dans ce dossier.

## Ce que ce profil ne reprend pas

Aucun code d'Ignitic ni de MAD n'est copie. Le board reste le Kanban natif Hermes, pas une base maison.
