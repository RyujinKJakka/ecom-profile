#!/usr/bin/env bash
# Installe/actualise le profil ecom-builder comme orchestrateur unique dans le
# conteneur hermes-team, avec sa mémoire et tout son historique.
#
# L'installation Hermes de l'hote (/home/s/.hermes) est seulement LUE pour
# l'export : aucune config, SOUL, skill, cron ou mémoire de l'hote n'est modifiée.
#
# Usage :
#   scripts/install-container-orchestrator.sh [--archive FILE] [--replace] [--no-test]
#
# Options :
#   --archive FILE   Archive deja creee (sinon export automatique vers /tmp)
#   --replace        Remplace le profil conteneur existant (backup automatique)
#   --no-test        Ne lance pas le test de reponse du modele
set -euo pipefail

CONTAINER="${HERMES_TEAM_CONTAINER:-hermes-team}"
PROFILE="${HERMES_ORCHESTRATOR_PROFILE:-ecom-builder}"
COMPOSE_DIR="${HERMES_COMPOSE_DIR:-/home/s/docker/hermes}"
REPO_DIR="${HERMES_REPO_DIR:-/home/s/ecom-profile}"
HOST_HOME="${HERMES_HOST_HOME:-/home/s/.hermes}"
HOST_PROFILE="$HOST_HOME/profiles/$PROFILE"
UID_GID="${HERMES_TEAM_UID_GID:-1000:100}"

ARCHIVE=""
REPLACE=0
RUN_TEST=1

while [ $# -gt 0 ]; do
  case "$1" in
    --archive) ARCHIVE="$2"; shift 2 ;;
    --replace) REPLACE=1; shift ;;
    --no-test) RUN_TEST=0; shift ;;
    *) echo "option inconnue: $1" >&2; exit 2 ;;
  esac
done

log() { printf '\n== %s ==\n' "$*"; }

[ -d "$HOST_PROFILE" ] || { echo "profil hote absent: $HOST_PROFILE" >&2; exit 1; }
[ -f "$COMPOSE_DIR/docker-compose.yml" ] || { echo "compose absent: $COMPOSE_DIR" >&2; exit 1; }
[ -f "$REPO_DIR/deploy/container-orchestrator/apply_overrides.py" ] || { echo "overrides absents: $REPO_DIR" >&2; exit 1; }
docker inspect "$CONTAINER" >/dev/null 2>&1 || { echo "conteneur absent ou arrete: $CONTAINER" >&2; exit 1; }

if [ -z "$ARCHIVE" ]; then
  ARCHIVE="/tmp/${PROFILE}-orchestrator-$(date +%Y%m%d-%H%M%S).tar.gz"
  log "Export lecture seule du profil hote"
  tar -czf "$ARCHIVE" -C "$HOST_HOME/profiles" \
    --exclude="${PROFILE}/.env" \
    --exclude="${PROFILE}/auth.json" \
    --exclude="${PROFILE}/auth.lock" \
    --exclude="${PROFILE}/platforms/pairing" \
    --exclude="${PROFILE}/pairing" \
    --exclude="${PROFILE}/logs" \
    --exclude="${PROFILE}/backups" \
    --exclude="${PROFILE}/backup-*" \
    --exclude="${PROFILE}/cache" \
    --exclude="${PROFILE}/home" \
    --exclude="${PROFILE}/plugins" \
    --exclude="${PROFILE}/models_dev_cache.json*" \
    --exclude="${PROFILE}/provider_models_cache.json*" \
    --exclude="${PROFILE}/audio_cache" \
    --exclude="${PROFILE}/image_cache" \
    --exclude="${PROFILE}/runtime" \
    --exclude="${PROFILE}/desktop" \
    --exclude="${PROFILE}/telemetry" \
    --exclude="${PROFILE}/lsp" \
    --exclude="${PROFILE}/.curator_backups" \
    --exclude="${PROFILE}/skills/.hub" \
    --exclude="${PROFILE}/worker-outboxes" \
    --exclude="${PROFILE}/source-checks" \
    --exclude="${PROFILE}/plugin-update-checks" \
    --exclude="${PROFILE}/worktree_repos.json*" \
    --exclude="${PROFILE}/gateway.lock" \
    --exclude="${PROFILE}/*.lock" \
    --exclude="${PROFILE}/*.json.lock" \
    --exclude="${PROFILE}/log_hash_salt" \
    "$PROFILE"
fi

[ -f "$ARCHIVE" ] || { echo "archive absente: $ARCHIVE" >&2; exit 1; }
ARCHIVE_LIST="$(mktemp)"
trap 'rm -f "$ARCHIVE_LIST"' EXIT
tar -tzf "$ARCHIVE" > "$ARCHIVE_LIST"
grep -q "${PROFILE}/state.db" "$ARCHIVE_LIST" || {
  echo "archive sans state.db : l'historique serait perdu" >&2; exit 1;
}
if grep -qE "${PROFILE}/(\\.env|auth\\.json)$" "$ARCHIVE_LIST"; then
  echo "archive contient des credentials : refus" >&2; exit 1;
fi

log "Copie de l'archive dans le conteneur"
docker cp "$ARCHIVE" "$CONTAINER:/tmp/${PROFILE}-orchestrator.tar.gz"

PROFILE_DIR="/home/hermes/.hermes/profiles/$PROFILE"
BACKUP_DIR="$COMPOSE_DIR/backups/ecom-builder-profile-$(date +%Y%m%d-%H%M%S)"

log "Import du profil dans le conteneur"
if docker exec -u "$UID_GID" "$CONTAINER" test -d "$PROFILE_DIR"; then
  if [ "$REPLACE" -ne 1 ]; then
    echo "le profil $PROFILE existe deja dans le conteneur ; relancer avec --replace" >&2
    exit 1
  fi
  mkdir -p "$COMPOSE_DIR/backups"
  docker cp "$CONTAINER:$PROFILE_DIR" "$BACKUP_DIR"
  docker exec -u "$UID_GID" "$CONTAINER" rm -rf "$PROFILE_DIR"
  echo "ancien profil sauvegarde dans $BACKUP_DIR"
fi

docker exec -u "$UID_GID" "$CONTAINER" \
  hermes profile import "/tmp/${PROFILE}-orchestrator.tar.gz" --name "$PROFILE"

log "Application des overrides conteneur"
docker cp "$REPO_DIR/deploy/container-orchestrator/SOUL.md" \
  "$CONTAINER:$PROFILE_DIR/SOUL.md"
docker exec -u "$UID_GID" "$CONTAINER" mkdir -p \
  "$PROFILE_DIR/skills/ecommerce/ecom-orchestrator"
docker cp "$REPO_DIR/deploy/container-orchestrator/skills/ecommerce/ecom-orchestrator/SKILL.md" \
  "$CONTAINER:$PROFILE_DIR/skills/ecommerce/ecom-orchestrator/SKILL.md"
docker cp "$REPO_DIR/deploy/container-orchestrator/config.overrides.yaml" \
  "$CONTAINER:/tmp/ecom-config.overrides.yaml"
docker cp "$REPO_DIR/deploy/container-orchestrator/apply_overrides.py" \
  "$CONTAINER:/tmp/ecom-apply_overrides.py"
docker cp "$REPO_DIR/deploy/container-orchestrator/memory-append.md" \
  "$CONTAINER:/tmp/ecom-memory-append.md"
docker cp "$HOST_HOME/memories/MEMORY.md" "$CONTAINER:/tmp/host-MEMORY.md" 2>/dev/null || true
docker cp "$HOST_HOME/memories/USER.md" "$CONTAINER:/tmp/host-USER.md" 2>/dev/null || true
docker exec -u "$UID_GID" "$CONTAINER" touch /tmp/host-MEMORY.md /tmp/host-USER.md

PY="$(docker exec -u "$UID_GID" "$CONTAINER" sh -lc '
  for p in $(find /home/hermes/.hermes/installs -path "*/venv/bin/python" 2>/dev/null); do
    if "$p" -c "import yaml" >/dev/null 2>&1; then echo "$p"; exit 0; fi
  done
  if python3 -c "import yaml" >/dev/null 2>&1; then echo python3; fi
' | tail -1)"
[ -n "$PY" ] || { echo "aucun python avec PyYAML dans le conteneur" >&2; exit 1; }

docker exec -u "$UID_GID" "$CONTAINER" "$PY" /tmp/ecom-apply_overrides.py \
  --profile-dir "$PROFILE_DIR" \
  --overrides /tmp/ecom-config.overrides.yaml \
  --memory-append /tmp/ecom-memory-append.md \
  --host-memory /tmp/host-MEMORY.md \
  --host-user /tmp/host-USER.md \
  --global-env /home/hermes/.hermes/.env \
  --global-config /home/hermes/.hermes/config.yaml

log "Description et board Kanban"
docker exec -u "$UID_GID" "$CONTAINER" \
  hermes profile describe "$PROFILE" --text \
  "Orchestrateur unique Vela Market (conteneur) : lead technique, build/deploy Cloudflare, cartes Kanban et arbitrage."
docker exec -u "$UID_GID" "$CONTAINER" hermes profile use "$PROFILE" >/dev/null

for target in default "$PROFILE"; do
  for kv in \
    "kanban.dispatch_in_gateway true" \
    "kanban.review_dispatch true" \
    "kanban.auto_decompose true" \
    "kanban.orchestrator_profile $PROFILE" \
    "kanban.default_assignee $PROFILE" \
    "kanban.max_in_progress_per_profile 1" \
    "kanban.dispatch_interval_seconds 30"; do
    # shellcheck disable=SC2086
    docker exec -u "$UID_GID" "$CONTAINER" hermes -p "$target" config set $kv >/dev/null
  done
  docker exec -u "$UID_GID" "$CONTAINER" \
    hermes -p "$target" config set platforms.telegram.enabled false >/dev/null 2>&1 || true
done

log "Nettoyage des tokens de messagerie du conteneur"
python3 - "$COMPOSE_DIR/config/.env" <<'PY'
import sys, time
from pathlib import Path
p = Path(sys.argv[1])
if p.exists():
    lines = p.read_text(encoding="utf-8").splitlines()
    keep = [l for l in lines if not l.startswith(("TELEGRAM_", "SLACK_", "DISCORD_"))]
    if len(keep) != len(lines):
        backup = p.with_suffix(p.suffix + f".bak.{int(time.time())}")
        backup.write_text("\n".join(lines) + "\n", encoding="utf-8")
        backup.chmod(0o600)
        p.write_text("\n".join(keep) + "\n", encoding="utf-8")
        p.chmod(0o600)
    print(f"lignes de messagerie retirees: {len(lines) - len(keep)}")
PY

log "Redemarrage du conteneur"
(cd "$COMPOSE_DIR" && docker compose up -d --force-recreate >/dev/null)
for _ in $(seq 1 30); do
  status="$(docker inspect -f '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' "$CONTAINER" 2>/dev/null || true)"
  [ "$status" = "healthy" ] && break
  sleep 2
done
echo "etat: ${status:-inconnu}"

log "Verification"
docker exec -u "$UID_GID" "$CONTAINER" hermes profile list | grep -E "ecom-builder|Profile" || true
docker exec -u "$UID_GID" "$CONTAINER" hermes -p default config get kanban.orchestrator_profile
docker exec -u "$UID_GID" "$CONTAINER" hermes -p "$PROFILE" tools list 2>/dev/null \
  | grep -E "kanban|delegation" || true

if [ "$RUN_TEST" -eq 1 ]; then
  log "Test de reponse du profil"
  docker exec -u "$UID_GID" "$CONTAINER" hermes -p "$PROFILE" -z \
    "Reponds uniquement par OK." 2>&1 | tail -3
fi

docker exec -u "$UID_GID" "$CONTAINER" rm -f \
  "/tmp/${PROFILE}-orchestrator.tar.gz" /tmp/ecom-config.overrides.yaml \
  /tmp/ecom-apply_overrides.py /tmp/ecom-memory-append.md \
  /tmp/host-MEMORY.md /tmp/host-USER.md

log "Termine"
echo "Archive conservee: $ARCHIVE"
