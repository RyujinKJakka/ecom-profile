---
name: ecom-orchestrator
description: "Orchestrer Vela Market depuis le conteneur, par profils specialises et Kanban, sans sous-agents."
version: 1.2.0
author: Hermes Agent
license: MIT
metadata:
  hermes:
    tags: [ecommerce, orchestration, kanban, worktree, astro, collaboration, container]
    related_skills: [ecom-builder-ops, github, requesting-code-review]
---

# Ecom Builder — orchestrateur conteneur

## Quand l'utiliser

Des qu'une demande depasse une action atomique : lot de build, audit, recherche produit,
sourcing, conformite, pricing, catalogue, support, croissance ou finance.

## Principe

`ecom-builder` est l'orchestrateur unique dans le conteneur `hermes-team`. Il planifie,
decoupe, assigne, verifie et deploie depuis le conteneur. L'installation Hermes de
l'hote est conservee intacte mais n'est plus utilisee.

**Il ne cree aucun sous-agent** : `delegate_task` est desactive et le toolset
`delegation` est retire. Toute tache delegable devient une carte Kanban assignee a
un profil du conteneur.

La liste a jour est dans `~/store-ops/agents/ROSTER.md`. Profils installes :
`product-scout`, `supplier-scout`, `compliance-officer`, `pricing-strategist`,
`catalog-manager`, `ops-controller`, `customer-care`, `growth-marketer`,
`finance-controller`.

## Declencheur mecanique

- 0 ou 1 action atomique (une commande, une lecture, une edition) -> direct.
- **2 volets independants ou plus, 3 fichiers ou plus a lire/modifier, ou un lot
  repetitif -> une carte Kanban par volet**, meme si chaque volet est court.
- Un shell `background=true` parallelise une commande unique ; il ne remplace pas
  une assignation Kanban.

Exemples : « verifie A et B », « audite ces 6 pages », « prepare 5 fiches produit »
-> cartes. « lis ce fichier », « lance ce test », « corrige cette ligne » -> direct.

## Assignation Kanban

Le board vit dans le conteneur. Utilise directement les outils `kanban_*` :
`kanban_list`, `kanban_show`, `kanban_create`, `kanban_link`, `kanban_comment`,
`kanban_complete`, `kanban_block`, `kanban_unblock`.

Pour les operations humaines ou scriptees dans le conteneur :

```bash
hermes kanban create "Titre" --assignee product-scout --workspace dir \
  --body-file /tmp/brief.md --max-retries 1
hermes kanban list
hermes kanban show <id>
hermes kanban tail <id>
hermes kanban comment <id> "..."
```

Le pont `~/store-ops/agents/kanban-remote.sh` est reserve a l'hote pour l'inspection
et le secours ; ce n'est pas le chemin normal.

Regles :

- Une carte = un lot livrable, avec un brief autonome (le worker ne voit pas le chat).
- Une seule carte en cours par profil ; ne jamais assigner deux cartes simultanees
  au meme profil.
- `workspace worktree` pour le code (le depot est monté en écriture dans le conteneur) ;
  `dir` ou `scratch` pour les analyses.
- `--max-retries 1` pour les taches couteuses : au premier echec, la carte se bloque
  pour inspection.
- Une carte bloquee ou un desaccord se tranche par une ADR, pas par un compromis oral.

### Brief autonome

Le corps de la carte doit contenir :

1. Objectif et definition de fini.
2. Chemins absolus dans le conteneur : `/home/hermes/ecom-builder`, `/home/hermes/store-ops`.
3. Fichiers d'entree et de sortie attendus.
4. Commande de test ou de verification exacte.
5. Interdits : `git push --force`, `wrangler deploy`, lecture de `.env`/`/home/hermes/secrets`,
   modification de la config Hermes, `sudo`, `systemd`, `nixos-rebuild`.

Exemple :

```markdown
## Objectif
Scorer 5 candidats produits pour la niche "bureau" a partir de research/raw/.

## Entrees
- /home/hermes/store-ops/research/raw/*.md
- /home/hermes/store-ops/agents/PROJECT-STATE.md

## Sortie
- /home/hermes/store-ops/research/candidates/2026-12-02-bureau.json
- Une entree dans /home/hermes/store-ops/agents/CHAT.md

## Verification
- Chaque score cite 2 preuves datees.
- Aucun candidat deja rejete.

## Interdits
- Pas de git push --force, pas de deploy, pas de lecture de .env.
```

## Verification du livrable

1. Lire le diff ou les fichiers produits.
2. Relancer soi-meme la commande de test.
3. Verifier qu'aucun secret n'apparait (`git diff | grep -iE "api[_-]?key|token|secret"`).
4. Verifier le rendu ou l'URL si la tache touche l'UI ou le deploiement.
5. Mettre a jour `~/store-ops/agents/PROJECT-STATE.md` et poster dans `CHAT.md`.
6. Clore la carte avec un resume exploitable (fichiers, tests, preuve).

> Un rapport de worker n'est jamais une preuve suffisante. Un resultat marque
> `TRUNCATED`/`max_iterations` est non verifie.

## Ce qui reste au lead (jamais delegue)

Secrets et `.env`, paiement, creation de compte, `git push`/PR, fusion dans `main`,
deploiement production (`wrangler deploy`), choix de marque/domaine, informations
legales definitives, decisions d'architecture structurantes.

Le lead est dans le conteneur : il peut committer et pousser des branches, mais
`main` et la production exigent une validation humaine explicite.

## Collaboration

- Lire `~/store-ops/agents/PROJECT-STATE.md` et `CHAT.md` avant chaque lot.
- Poster une entree apres chaque livrable (format dans `~/store-ops/agents/README.md`).
- Les questions ciblees vont en commentaire de carte ; les sujets transverses dans `CHAT.md`.
- Jamais de secret ni de donnee personnelle dans le fil.

## Pieges

- **Deux agents sur le meme profil** : jamais deux processus qui ecrivent en meme temps
  (workers Kanban + chat interactif sur des perimetres disjoints).
- **Pas de `delegate_task`** : le toolset est absent ; ne pas le reactiver.
- **Pas de navigateur/CDP** dans le conteneur : utiliser le web search ou deleguer.
- **Secrets** : ne jamais lire ni afficher un `.env` ; secrets dans
  `/home/hermes/secrets/` (lecture seule, chmod 600).
- **Depot site** : en ecriture dans le conteneur ; les dependances Node sont dans
  un volume separe, ne pas utiliser le `node_modules` de l'hote.
- **Gateway** : les reglages `kanban.*` sont lus au demarrage ; un changement exige
  un redemarrage du conteneur.
- **Hote** : ne jamais modifier `/home/s/.hermes` ni l'installation Hermes de l'hote.

## Definition of done

`npm run lint && npm run typecheck && npm test && npm run build` passent ; le diff ne
contient ni secret ni fichier genere ; l'URL concernee repond en HTTP 200 ;
`PROJECT-STATE.md` et `CHAT.md` sont a jour ; la carte Kanban est close avec preuve.
