# Mapping source -> profil

Vue d'ensemble de ce qui a ete repris, par source et par profil.
Detail dans les fiches `repos/` et `docs/`.

| Source | Profils | Idee reprise | Licence | Usage |
|---|---|---|---|---|
| [nexscope-ai/eCommerce-Skills](repos/nexscope-ecommerce-skills.md) | pricing, compliance, finance, catalog, growth, supplier, qa | pricing, TVA/IOSS, SEO, PPC, CRO | MIT | reecrit |
| [MAD-AI-NLP/fully-automated-dropshipping-agent](repos/mad-fully-automated-dropshipping-agent.md) | product-scout, pricing, catalog, ops, orchestrator | pipeline, scoring, variantes, dedup | aucune | reecrit |
| [Ignitic-AI/ignitic](repos/ignitic.md) | orchestrator, catalog, tous | superviseur, MCP par domaine, tool surface | Apache-2.0 + conditions | reecrit |
| [dsers/dsers-mcp-server](repos/dsers-mcp.md) | supplier, ops, support | read/write/dangerous, etat avant ecriture | Apache-2.0 | reecrit |
| [CJ-dropshipping/api-mcp](repos/cj-api-mcp.md) | supplier, ops | endpoints, auth, sandbox, webhooks | aucune | cite |
| [branded-dropshipping/skills](repos/branded-dropshipping-skills.md) | product-scout, growth, support, supplier | teardown, UGC, hooks, chargeback, support | Limited Use | cite |
| [openshiporg/openship](repos/openship.md) | ops, supplier, catalog | order router, matching, retry | AGPL-3.0 | reecrit |
| [ndgigliotti/shopify-spy](repos/shopify-spy.md) | product-scout, pricing | veille concurrentielle | MIT | cite |
| [sudheer-ranga/aliexpress-product-scraper](repos/aliexpress-product-scraper.md) | product-scout, supplier | donnees produit de secours | MIT | cite |
| [Efsirr/dropagent](repos/dropagent.md) | ops, pricing, product-scout | digest, marge, watchlist | aucune | reecrit |
| [logeshkannan19/DropShipping-AI-Agent](repos/logeshkannan-dropshipping-ai-agent.md) | product-scout | flow recherche -> rentabilite | MIT | reecrit |
| [notrab/headless-dropshipping-starter](repos/notrab-headless-dropshipping-starter.md) | ops, engineer, finance, support | draft confirme apres paiement, idempotence | MIT | reecrit |
| [shopnex-ai/shopnex](repos/shopnex.md) | engineer, catalog | modele de donnees | MIT | cite |
| [medusajs/medusa-agent-skills](repos/medusa-agent-skills.md) | engineer, qa | structure de skills | aucune | cite |
| [Shopify/Shopify-AI-Toolkit](repos/shopify-ai-toolkit.md) | engineer, qa | packaging plugin Hermes, validation | MIT | reecrit |
| [Cybrarist/Discount-Bandit](repos/discount-bandit.md) | ops, pricing | watchlist prix | aucune | reecrit |
| [superjack2050/1688-cli](repos/1688-cli.md) | supplier | sourcing, RFQ | MIT | cite |
| [MCP Printful / Printify](repos/printful-printify-mcp.md) | catalog, supplier | surface POD | MIT / ISC | cite |
| [Hermes — Profiles](docs/hermes-profiles.md) | tous | profils complets, .env, SOUL, skills | documentation | reecrit |
| [Hermes — Kanban](docs/hermes-kanban.md) | orchestrator, tous | board, review, block, reprise | documentation | reecrit |
| [Hermes — Delegation](docs/hermes-delegation.md) | orchestrator | briefs, output_schema, profondeur | documentation | reecrit |
| [Hermes — Cron](docs/hermes-cron.md) | ops, scout, pricing, compliance, qa, support, director, finance | jobs en pause, livraison, kill switch | documentation | reecrit |
| [Hermes — Toolsets](docs/hermes-toolsets.md) | tous | moindre privilege | documentation | reecrit |
| [Hermes — MCP](docs/hermes-mcp-config.md) | tous | mcp_servers dans config.yaml | documentation | reecrit |
| [Hermes — Skills](docs/hermes-skills.md) | tous | format SKILL.md | documentation | reecrit |
| [GPSR 2023/988](docs/gpsr-ue-2023-988.md) | compliance | 4 blocs art. 19, personne responsable UE | texte public | cite |
| [AliExpress DS API](docs/aliexpress-ds-api.md) | supplier, scout | acces API, OAuth, limites | documentation | cite |
| [CJ API v2](docs/cj-api-v2.md) | supplier, ops | endpoints, sandbox, webhooks | documentation | cite |
| [DSers MCP](docs/dsers-mcp-service.md) | supplier, ops, support | modele de securite | documentation | cite |
| [Stripe MCP](docs/stripe-mcp.md) | ops, support, finance | paiements, remboursements, litiges | documentation | reecrit |
| [Articles 2026](docs/market-research-2026.md) | tous | pratiques et garde-fous | articles | cite |

## Profils sans source directe

- `orchestrator` : combine Hermes Kanban, Hermes Delegation et l'architecture Ignitic.
- `storefront-engineer` : combinaison de patterns Next.js et du packaging Shopify AI Toolkit.
- `storefront-qa` : combinaison de la validation Shopify AI Toolkit et des checklists Nexscope.

## Sources ecartees

Voir `raw/rejected.md` pour la liste et les motifs.
