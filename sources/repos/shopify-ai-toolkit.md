# Shopify/Shopify-AI-Toolkit

| | |
|---|---|
| URL | https://github.com/Shopify/Shopify-AI-Toolkit |
| Etoiles | 657 (releve du 30/11/2026) |
| Licence | MIT |
| Dernier push | 2026-11-25 |
| Langage | Multi |
| Statut | Officiel Shopify, actif |

## Ce que c'est

Plugin agent officiel Shopify : documentation et schemas d'API, validation de code
GraphQL, Liquid et extensions UI, gestion de boutique via le CLI. Fournit un installateur
natif Hermes (`/.hermes-plugin/install.sh`) et des skills de validation.

## Ce qu'on en a repris

| Idee | Profils | Usage |
|---|---|---|
| Modele de packaging d'un plugin Hermes par un editeur | storefront-engineer | reecrit |
| Validation du code contre les schemas avant deploiement | storefront-qa | reecrit |
| Recherche documentaire integree a l'agent | storefront-engineer | cite |

## Ce qu'on n'a pas repris

Les skills Shopify ne sont pas repris : la boutique n'est pas sur Shopify. Le plugin
n'est pas installe.

## Risques

Telemetrie activee par defaut : opt-out par fichier `~/.config/shopify-ai-toolkit/opt-out`.
Pas de pull requests acceptees.

## Liens

- Depot : https://github.com/Shopify/Shopify-AI-Toolkit
- Docs : https://shopify.dev/docs/apps/build/ai-toolkit
