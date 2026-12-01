# Hermes Agent — Configuration MCP

| | |
|---|---|
| Source | hermes-agent.nousresearch.com/docs/reference/mcp-config-reference |
| Type | Reference officielle |
| Consulte le | 30/11/2026 |
| Usage | Connexion des serveurs store, supplier, analytics, payments, email, ads |

## Ce que dit la source

Les serveurs MCP se declarent dans `config.yaml` sous `mcp_servers`. Deux
transports : stdio (`command`, `args`, `env`) et HTTP (`url`, `headers`, `auth: oauth`).
Filtrage par `tools.include` / `tools.exclude`, ressources et prompts activables.
Les outils deviennent `mcp__<serveur>__<outil>`.

## Points cles retenus

- Le runtime lit `config.yaml -> mcp_servers`, pas `mcp.json` (bug open #69863).
- `tools.exclude` est la bonne facon de retirer les outils dangereux.
- `auth: oauth` gere OAuth 2.1 avec PKCE et stocke les tokens par profil.
- `enabled: false` garde la configuration sans connecter le serveur.
- Les references `${VAR}` resolvent depuis le `.env` du profil.

## Ce qu'on en a fait

- Tous les MCP sont declares dans `config.yaml`, jamais dans un `mcp.json`.
- Les outils d'ecriture sont filtres par profil.
- Les tokens viennent du `.env` du profil, pas du YAML.

## Limites

Un serveur MCP indisponible bloque les jobs qui le nomment explicitement.

## Liens

- https://hermes-agent.nousresearch.com/docs/reference/mcp-config-reference
- https://hermes-agent.nousresearch.com/docs/user-guide/features/mcp
