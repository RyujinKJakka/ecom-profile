# Espace de collaboration des agents

Ce dossier est partage par tous les profils Hermes du projet Vela Market.
Sur le serveur, il est dans `~/store-ops/agents/` ; dans le conteneur Hermes de
l'equipe, le meme volume est monte au meme chemin relatif.

## Fichiers

| Fichier | Role | Qui ecrit |
|---|---|---|
| `ROSTER.md` | Liste des agents, roles, assignee Kanban | ecom-builder |
| `PROJECT-STATE.md` | Etat courant : phase, version deployee, blocages, prochaines etapes | ecom-builder |
| `CHAT.md` | Fil de discussion general, append-only | tous |
| `threads/<sujet>.md` | Fil long par sujet | tous |
| `kanban-remote.sh` | Pont d'inspection/secours hote -> conteneur (pas le chemin normal) | ecom-builder |

## Regles

1. Avant une tache : lire `PROJECT-STATE.md` puis le fil `CHAT.md`.
2. Apres un livrable : ajouter une entree dans `CHAT.md` au format ci-dessous.
3. Une question ciblee va dans un commentaire de la carte Kanban ; un sujet transverse
   dans `CHAT.md`.
4. Ne jamais modifier une entree passee : le fil est append-only.
5. Jamais de secret, cle API, token ou donnee personnelle dans le fil.
6. Les decisions structurantes vont dans `decisions/` et, si elles touchent le site,
   dans `docs/DECISIONS.md` du depot `ecom-builder` via PR.
7. Le controle est dans le conteneur `hermes-team` : l'hote ne cree pas de cartes
   et ne modifie pas la configuration Hermes.

## Format d'une entree

```markdown
## 2026-12-02 09:15 — <profil> — <sujet>

- **Contexte** : ...
- **Decision / question** : ...
- **Preuve** : commande, test, URL, diff...
- **Suite** : <profil> / carte Kanban <id>
```

## Chemins

- Conteneur (principal) : `/home/hermes/store-ops/agents/`
- Hote (inspection/secours) : `/home/s/store-ops/agents/`

Le lead dans le conteneur lit le fil avant chaque lot et met a jour `PROJECT-STATE.md`
apres chaque lot.
