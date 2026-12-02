#!/usr/bin/env bash
# Pont Kanban hote -> conteneur Hermes de l'equipe.
# A installer sur l'hote dans ~/store-ops/agents/kanban-remote.sh.
# Usage : kanban-remote.sh kanban create ... | list | show | tail | comment
set -euo pipefail

CONTAINER="${HERMES_TEAM_CONTAINER:-hermes-team}"
UID_GID="${HERMES_TEAM_UID_GID:-1000:100}"

exec docker exec -u "$UID_GID" -i "$CONTAINER" hermes "$@"
