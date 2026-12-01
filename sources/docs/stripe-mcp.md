# Stripe MCP

| | |
|---|---|
| Source | mcp.stripe.com, documentation Hermes MCP |
| Type | Service MCP heberge |
| Consulte le | 30/11/2026 |
| Usage | paiements, remboursements, litiges |

## Ce que dit la source

Serveur MCP heberge par Stripe. Authentification par header `Authorization: Bearer`.
Permet de lire les paiements, le solde, les payouts, les litiges et les factures, et
d'effectuer des remboursements selon les scopes de la cle. Le filtrage se fait par
`tools.exclude` dans Hermes.

## Points cles retenus

- Utiliser une cle restreinte, sans payouts ni acces complet.
- Exclure les outils de suppression et de remboursement non plafonne.
- Un remboursement doit passer par une facade plafonnee, pas par l'outil brut.
- Les litiges et chargebacks sont lus, jamais traites seuls.

## Ce qu'on en a fait

- `ops-controller` lit paiements et litiges.
- `finance-controller` lit solde, payouts et factures.
- `customer-care` rembourse via une facade `payments_refund_capped`, pas via Stripe brut.

## Limites

Les outils disponibles dependent de la cle. Un agent avec une cle complete peut faire trop de degats.

## Liens

- https://mcp.stripe.com
- https://hermes-agent.nousresearch.com/docs/reference/mcp-config-reference
