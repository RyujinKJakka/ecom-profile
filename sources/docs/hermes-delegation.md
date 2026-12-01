# Hermes Agent — Delegation

| | |
|---|---|
| Source | hermes-agent.nousresearch.com/docs/user-guide/features/delegation |
| Type | Documentation officielle |
| Consulte le | 30/11/2026 |
| Usage | Delegation synchrone et routage vers un profil |

## Ce que dit la source

`delegate_task` lance des enfants avec un contexte neuf, heritant des toolsets du
parent. Les enfants ne peuvent pas utiliser `clarify`, `memory`, `send_message` ni
`cronjob`. `delegation.backend: profile_routes` permet de router une tache vers un profil
complet, avec son modele, son SOUL et ses cles. La profondeur est plafonnee par
`max_spawn_depth`.

## Points cles retenus

- Un enfant ne connait rien du parent : tout doit etre dans `goal` et `context`.
- `output_schema` impose un contrat de sortie valide.
- `profile_routes` partage les credentials du profil cible : a utiliser avec prudence.
- `max_spawn_depth: 1` = delegation plate, ce qui est le choix retenu.
- Les enfants n'ecrivent pas en memoire partagee.

## Ce qu'on en a fait

- Delegation plate : l'orchestrateur cree des cartes, il ne cree pas de sous-orchestrateurs.
- Les briefs de carte reprennent le format goal + contexte + sortie attendue.
- Pas de `profile_routes` par defaut, pour eviter le partage de cles.

## Limites

La delegation synchrone consomme beaucoup de tokens et ne survit pas a un crash du parent.

## Liens

- https://hermes-agent.nousresearch.com/docs/user-guide/features/delegation
