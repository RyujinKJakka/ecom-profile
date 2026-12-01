# Hermes Agent — Profiles

| | |
|---|---|
| Source | hermes-agent.nousresearch.com/docs/user-guide/profiles |
| Type | Documentation officielle |
| Consulte le | 30/11/2026 |
| Usage | Architecture des 12 profils |

## Ce que dit la source

Un profil est un home Hermes complet et independant : `config.yaml`, `.env`,
`SOUL.md`, `memories/`, `skills/`, `cron/`, `sessions/`, `state.db`. Chaque profil
devient une commande (`coder chat`). Les profils ne partagent ni memoire ni sessions.
Un profil n'est pas un sandbox : sur backend local, l'agent garde les droits de
l'utilisateur ; l'isolation vient des cles et des permissions.

## Points cles retenus

- Un profil = un agent persistant, pas un sous-agent ephemere.
- Creation : `hermes profile create <nom>`, puis `--alias`.
- `terminal.cwd` est distinct du home du profil.
- Cloner avec `--clone` copie config, SOUL, skills et memoires curees.
- Les canaux de messagerie ne sont jamais clones par defaut.
- Un profil = une identite ; ne jamais faire tourner deux agents sur le meme home.

## Ce qu'on en a fait

- Chaque dossier de `profiles/` suit cette structure et s'installe seul.
- Un `.env` par profil, avec des cles de moindre privilege.
- Pas de memoire partagee : la source de verite est le depot `store-ops`.

## Limites

La documentation ne couvre pas la repartition des droits par outil : c'est `hermes tools` qui la porte.

## Liens

- https://hermes-agent.nousresearch.com/docs/user-guide/profiles
- https://hermes-agent.nousresearch.com/docs/user-guide/profile-distributions
