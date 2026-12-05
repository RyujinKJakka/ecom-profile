# Orchestrateur conteneur — ecom-builder

Ce dossier contient les overrides qui transforment le profil `ecom-builder` importé
dans le conteneur `hermes-team` en **orchestrateur unique** du projet Vela Market.

L'installation Hermes de l'hôte (`/home/s/.hermes`) n'est **jamais** modifiée : le
profil est exporté en lecture, puis importé dans le home isolé du conteneur
(`/home/s/docker/hermes/config`).

## Contenu

| Fichier | Rôle |
|---|---|
| `SOUL.md` | Persona conteneur : orchestrateur unique, Kanban natif, build/deploy depuis le conteneur |
| `config.overrides.yaml` | Chemins, toolsets, limites mémoire, approvals, web |
| `apply_overrides.py` | Fusionne les overrides, la mémoire et le `.env` dans le profil importé |
| `memory-append.md` | Contexte conteneur ajouté à `MEMORY.md` |
| `skills/ecommerce/ecom-orchestrator/SKILL.md` | Variante conteneur du skill d'orchestration |

## Procédure

Depuis l'hôte, avec le conteneur démarré :

```bash
cd /home/s/ecom-profile
bash scripts/install-container-orchestrator.sh \
  --compose-dir /home/s/docker/hermes \
  --archive /tmp/ecom-builder-orchestrator.tar.gz
```

Le script :

1. exporte le profil `ecom-builder` de l'hôte (lecture seule, secrets exclus) ;
2. l'importe dans `hermes-team` sous le nom `ecom-builder` ;
3. applique `SOUL.md`, `config.overrides.yaml` et le skill conteneur ;
4. fusionne `MEMORY.md` + la mémoire globale de l'hôte + `USER.md` ;
5. crée le `.env` du profil avec la clé DeepSeek du conteneur ;
6. retire le plugin `advanced-delegation` de la copie conteneur ;
7. configure le board dans la config **globale** du gateway
   (`hermes -p default config set kanban.orchestrator_profile ecom-builder`) et dans
   le profil ; le gateway tourne en `-p default`, donc un réglage écrit seulement dans
   le profil actif ne serait pas lu par le dispatcher ;
8. redémarre le conteneur et vérifie le profil.

Le dashboard tourne en `--isolated` sur le profil `ecom-builder` : il lit la config
du profil. Le `dashboard.basic_auth` existant (username, password_hash, secret) doit
y être présent pour autoriser un bind `0.0.0.0`. Le script de déploiement peut le
copier depuis la config globale du conteneur.

## Mémoire et historique

L'archive inclut `state.db` (tout l'historique des sessions du profil `ecom-builder`).
La mémoire globale de l'hôte (`~/.hermes/memories/MEMORY.md` et `USER.md`) est
fusionnée dans la mémoire du profil conteneur pour ne pas polluer les 9 profils
spécialisés.

## Secrets

Le profil conteneur lit les secrets métier dans `/home/hermes/secrets` (monté en
lecture seule depuis `/home/s/docker/hermes/secrets`) :

- `cloudflare.env`
- `cjdropshipping.env`
- `site-auth.txt`

Ils ne sont jamais copiés dans le dépôt ni affichés. La clé SSH GitHub est montée
en lecture seule depuis `/home/s/docker/hermes/ssh`.

## Vérification

```bash
docker exec -u 1000:100 hermes-team hermes profile list
docker exec -u 1000:100 hermes-team hermes -p ecom-builder tools list
docker exec -u 1000:100 hermes-team hermes -p default config get kanban.orchestrator_profile
docker exec -u 1000:100 hermes-team hermes -p ecom-builder -z "Rappelle le Worker Cloudflare et la source catalogue."
```
