# Hermes Agent — Cron

| | |
|---|---|
| Source | hermes-agent.nousresearch.com/docs/user-guide/features/cron |
| Type | Documentation officielle |
| Consulte le | 30/11/2026 |
| Usage | Jobs planifies par profil |

## Ce que dit la source

Jobs planifies executes par le gateway dans des sessions isolees. Chaque job a un
prompt, une expression cron, une timezone, une cible de livraison et peut charger des
skills. Les jobs crees par une distribution arrivent en pause. Un job peut aussi etre
un script sans LLM (`no_agent`).

## Points cles retenus

- Le scheduler tourne dans le gateway ; sans gateway, rien ne part.
- `--paused` cree un job desactive avec un motif auditable.
- `hermes pause` est l'arret d'urgence global.
- Un job cron ne peut pas creer d'autres jobs par defaut.
- `workdir` charge les `AGENTS.md` du projet dans le prompt.

## Ce qu'on en a fait

- Tous les jobs du depot sont livres en pause, a activer apres revue.
- Chaque profil a au plus 3 jobs, avec un prompt court et mesurable.
- Les sorties vont dans `reports/` et non dans la conversation.

## Limites

Un job rate ne rattrape que dans une fenetre limitee. Les jobs agent coutent des tokens a chaque tick.

## Liens

- https://hermes-agent.nousresearch.com/docs/user-guide/features/cron
