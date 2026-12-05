# ecom-builder

> **Deploiement recommande (2026-12-05)** : ce profil est importe dans le conteneur
> `hermes-team` avec tout son historique et sa memoire, et devient l'orchestrateur
> unique. Voir `deploy/container-orchestrator/` et `docs/DOCKER-DEPLOYMENT.md`.
> L'installation Hermes de l'hote (`/home/s/.hermes`) n'est pas modifiee et n'est plus
> utilisee.

**Role** : Orchestrateur unique (conteneur) : architecture, build Astro/Cloudflare, catalogue CJ multi-source, revue, deploiement, PR et orchestration des profils specialises via Kanban.
**Phase** : Phase 0 — lead
**Mode** : profil Hermes complet, installable independamment

## Quand l'utiliser

Pour toute decision technique, tout build, deploiement, audit de securite, revue de PR, arbitrage entre profils et pilotage du board.

## Entrees

- Objectif business et contraintes du site
- Etat du depot `ecom-builder` et de la production Cloudflare
- Rapport des profils dans `~/store-ops/` et fil `agents/CHAT.md`

## Sorties

- Code, build et deploiement verifies (HTTP 200 + contenu)
- Cartes Kanban assignees aux profils specialises
- Revue des livrables et mise a jour de `PROJECT-STATE.md`
- Decisions techniques dans `decisions/` et `docs/DECISIONS.md`

## Equipe et Kanban

La liste a jour est dans `~/store-ops/agents/ROSTER.md`. Dans le conteneur,
l'orchestrateur assigne avec les outils `kanban_*` natifs :

```bash
hermes kanban create "Titre" --assignee product-scout --workspace dir \
  --body-file /tmp/brief.md --max-retries 1
```

Le pont `~/store-ops/agents/kanban-remote.sh` est reserve a l'inspection/secours
depuis l'hote ; ce n'est pas le chemin normal.

Le lead ne cree **aucun sous-agent** : `delegate_task` est desactive. Il garde les
secrets, le deploiement, les PR, la marque/domaine et les decisions structurantes.

## Espace d'echange

Lire `~/store-ops/agents/PROJECT-STATE.md` et `CHAT.md` avant chaque lot ; poster une
entree apres chaque livrable. Format et regles dans `~/store-ops/agents/README.md`.

## Permissions

Lecture/ecriture dans le depot du site, secrets externes uniquement, deploiement
uniquement sur demande explicite. Aucun achat, aucun paiement, aucune creation de compte.

## Variables d'environnement

| Variable | Role | Obligatoire |
|---|---|---|
| `DEEPSEEK_API_KEY` | Cle API DeepSeek | oui |
| `GITHUB_TOKEN` | Token GitHub pour PR/CI (gh) | non |
| `ECOM_SECRETS_DIR` | Secrets metier dans le conteneur | non |

Secrets externes hors depot, dans le conteneur :
`/home/hermes/secrets/cloudflare.env`, `cjdropshipping.env`, `site-auth.txt`
(lecture seule, chmod 600).

## Installation

Hote (mode legacy) :

```bash
hermes profile install ./profiles/12-ecom-builder --name ecom-builder --alias
cp ~/.hermes/profiles/ecom-builder/.env.example ~/.hermes/profiles/ecom-builder/.env
hermes -p ecom-builder doctor
```

Conteneur (recommande) :

```bash
bash scripts/install-container-orchestrator.sh \
  --compose-dir /home/s/docker/hermes
```

## Jobs planifies

Deux jobs livres en pause : verification quotidienne du site (07:00) et revue QA
hebdomadaire (lundi 09:00).

## KPIs

- Lots livres et verifies par semaine
- Cartes terminees par profil
- Taux de livrables renvoyes pour preuve manquante
- Disponibilite du site et budget performance

## Sources

Voir `skills/ecommerce/ecom-builder-ops/references/` pour les recettes Astro,
Cloudflare, CJ, QA visuelle et deploiement.
