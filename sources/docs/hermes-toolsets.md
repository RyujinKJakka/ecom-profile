# Hermes Agent — Toolsets

| | |
|---|---|
| Source | hermes-agent.nousresearch.com/docs/reference/toolsets-reference |
| Type | Reference officielle |
| Consulte le | 30/11/2026 |
| Usage | Moindre privilege par profil |

## Ce que dit la source

Les toolsets sont des bundles d'outils. `kanban` doit etre active explicitement,
`all` ne l'inclut pas. `agent.disabled_toolsets` retire un toolset partout, apres la
configuration par plateforme. Les outils sont filtrables individuellement via
`hermes tools`.

## Points cles retenus

- Chaque profil n'a que les toolsets dont il a besoin.
- `kanban` est opt-in : c'est le bon defaut pour les profils d'execution.
- `agent.disabled_toolsets` est autoritaire et se combine avec `toolsets`.
- Les toolsets MCP sont dynamiques : `mcp-<serveur>`.

## Ce qu'on en a fait

- Les profils de lecture (compliance, pricing, finance) n'ont ni terminal ni navigateur.
- Seul `catalog-manager` a l'ecriture catalogue.
- `orchestrator` a `kanban` et `delegation`, pas l'ecriture produit.

## Limites

Un toolset reste grossier : le filtrage outil par outil se fait dans `hermes tools`, pas dans le YAML du profil.

## Liens

- https://hermes-agent.nousresearch.com/docs/reference/toolsets-reference
