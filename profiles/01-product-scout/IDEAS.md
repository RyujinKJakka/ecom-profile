# Idees retenues — product-scout

Chaque ligne indique d'ou vient l'idee, sous quelle licence, et comment elle est utilisee ici.

| Idee | Source | Licence | Usage |
|---|---|---|---|
| TrendScout multi-regions puis SupplierFinder puis Scorer | MAD-AI-NLP/fully-automated-dropshipping-agent | aucune licence | reecrit |
| Scoring deterministe 35/30/20/15 + passage LLM en elimination | Bento, automated product research | article public | reecrit |
| Elimination par blocklist avant et apres le LLM | MAD-AI-NLP | aucune licence | reecrit |
| Skills recherche produit, gap analysis, analyse d'avis | nexscope-ai/eCommerce-Skills | MIT | reecrit |
| Teardown de boutique concurrente et voice-of-customer Reddit | branded-dropshipping/skills | Limited Use | cite |
| Scraping produits/images/collections de concurrents | ndgigliotti/shopify-spy | MIT | cite |
| Donnees produit AliExpress en JSON | sudheer-ranga/aliexpress-product-scraper | MIT | cite |

## Regle de licence

- `copie` : texte ou code reutilise tel quel, attribution dans `NOTICE.md`.
- `reecrit` : mecanisme reimplemente, aucun texte tiers reproduit.
- `cite` : reference documentaire, rien n'est repris.

Aucun texte provenant d'un depot sans licence n'est reproduit dans ce dossier.

## Ce que ce profil ne reprend pas

Pas de dependance a Apify dans le code : le token est optionnel et le profil doit fonctionner sans. Pas de scraping agressif : une requete lente et polie par domaine.
