# Ignitic-AI/ignitic

| | |
|---|---|
| URL | https://github.com/Ignitic-AI/ignitic |
| Etoiles | 16 (releve du 30/11/2026) |
| Licence | Apache-2.0 + conditions (Ignitic Open Source License) |
| Dernier push | 2026-11-23 |
| Langage | TypeScript, Go, Python |
| Statut | Jeune release open source, auto-hebergeable |

## Ce que c'est

Plateforme d'agents e-commerce auto-hebergee. Un super-agent LangGraph delegue a
14 agents specialises (recherche produit, analyste business, marketing, SEO, Shopify,
support, ads Meta/Google, analytics, email), chacun monte comme serveur MCP.
190+ outils, memoire conversationnelle et graphe, credentials chiffres par organisation.

## Ce qu'on en a repris

| Idee | Profils | Usage |
|---|---|---|
| Superviseur qui delegue a des specialistes par domaine | orchestrator | reecrit |
| Un serveur MCP par domaine avec surface d'outils limitee | catalog-manager, orchestrator | reecrit |
| Surface produit : create, read, update, delete, publish, unpublish | catalog-manager | reecrit |
| Credentials chiffres et scopes par organisation | tous | reecrit |
| Memoire longue duree et knowledge graph | orchestrator | cite |

## Ce qu'on n'a pas repris

La stack complete (Go, Neo4j, MongoDB, RabbitMQ, n8n) n'est pas reprise : trop lourde
pour une boutique unique. L'interface multi-tenant et le frontend ne sont pas repris.

## Risques

Licence avec deux conditions : interdiction de service multi-tenant heberge et
interdiction de retirer la marque. Release jeune, couverture de tests partielle.

## Liens

- Depot : https://github.com/Ignitic-AI/ignitic
- Reference : apps/mcp/docs/tools-reference.md
