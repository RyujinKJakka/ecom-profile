# Hermes Agent — Skills

| | |
|---|---|
| Source | hermes-agent.nousresearch.com/docs/user-guide/features/skills |
| Type | Documentation officielle |
| Consulte le | 30/11/2026 |
| Usage | Format des 44 skills du depot |

## Ce que dit la source

Un skill est un dossier avec `SKILL.md` : frontmatter `name` / `description`, puis
des instructions. Les skills peuvent declarer des variables d'environnement requises et
des reglages non secrets dans `skills.config`. `skills.write_approval` permet de revoir
chaque ecriture de skill par l'agent.

## Points cles retenus

- Le nom et la description sont le signal de selection par le modele.
- Un skill doit avoir un declencheur clair et une procedure.
- `required_environment_variables` bloque le skill si la cle manque.
- `skills.auto_load` charge un skill a chaque session.

## Ce qu'on en a fait

- Chaque skill a un `description` explicite et une procedure numerotee.
- Les skills sont ranges par tache, pas par outil.
- `skills.write_approval: true` est active dans tous les profils.

## Limites

Le prompt du skill coute des tokens a chaque session ou il est charge.

## Liens

- https://hermes-agent.nousresearch.com/docs/user-guide/features/skills
- https://agentskills.io
