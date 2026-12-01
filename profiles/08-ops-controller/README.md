# ops-controller

**Role** : Exploitation : surveille commandes, stocks, prix, livraisons, erreurs et marges. Ouvre des incidents, ne corrige pas seul.
**Phase** : Phase 2 — exploitation
**Mode** : profil Hermes complet, installable independamment

## Quand l'utiliser

En continu via cron, et des qu'une anomalie est signalee.

## Entrees

- Commandes, paiements, stocks, tracking
- Metriques analytics et erreurs
- Seuils d'alerte de la boutique

## Sorties

- `reports/daily/YYYY-MM-DD.md`
- `incidents/INC-*.md`
- Cartes Kanban d'anomalie
- Alertes Telegram ou email

## Cartes Kanban typiques

| Carte | Assigne a | Depend de |
|---|---|---|
| Commande #123 bloquee depuis 48 h | ops-controller | aucune |
| Rupture de stock sur le produit Y | ops-controller | aucune |
| Derive de prix fournisseur sur le produit Z | ops-controller | carte sourcing |

## Permissions

Lecture seule sur la boutique, Stripe et analytics. Ecriture limitee a `reports/` et `incidents/`.

## Variables d'environnement

| Variable | Role | Obligatoire |
|---|---|---|
| `STORE_MCP_URL` | URL du MCP store (WooCommerce) | oui |
| `STORE_TOKEN_READ` | Token lecture seule | oui |
| `ANALYTICS_MCP_URL` | URL du MCP analytics | oui |
| `STRIPE_SECRET_KEY_READ` | Cle Stripe restreinte lecture | oui |
| `ANALYTICS_TOKEN` | Token analytics | non |
| `ALERT_CHAT_ID` | Canal Telegram d'alerte | non |

## Installation

```bash
hermes profile install ./profiles/08-ops-controller --name ops-controller --alias
cp ~/.hermes/profiles/ops-controller/.env.example ~/.hermes/profiles/ops-controller/.env
# renseigner les cles, puis :
hermes -p ops-controller doctor
```

## Jobs planifies

Trois jobs livres en pause : commandes toutes les 15 min, erreurs toutes les heures, digest a 07:00.

## KPIs

- Commandes bloquees detectees avant le client
- Delai moyen de detection d'incident
- Taux de fausses alertes
- Ruptures non detectees

## Idees et sources

Voir `IDEAS.md` : chaque mecanisme repris est trace avec sa source et sa licence.
