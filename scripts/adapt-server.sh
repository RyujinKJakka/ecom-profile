#!/usr/bin/env bash
# Adapte un clone d'ecom-profile a un serveur Hermes (DeepSeek, timezone, chemins)
# et desactive les MCP qui ne sont pas encore construits.
#
# Usage :
#   scripts/adapt-server.sh <repo-dir> [--site-repo PATH] [--timezone TZ] \
#     [--model-fast NAME] [--model-strong NAME] [--keep-mcp]
set -euo pipefail

ROOT="${1:?usage: adapt-server.sh <repo-dir> [options]}"
shift || true

SITE_REPO="/home/s/projects/ecom-builder"
TZ_NAME="Europe/Brussels"
MODEL_FAST="deepseek-flash"
MODEL_STRONG="deepseek-v4-pro"
KEEP_MCP=0

while [ $# -gt 0 ]; do
  case "$1" in
    --site-repo) SITE_REPO="$2"; shift 2 ;;
    --timezone) TZ_NAME="$2"; shift 2 ;;
    --model-fast) MODEL_FAST="$2"; shift 2 ;;
    --model-strong) MODEL_STRONG="$2"; shift 2 ;;
    --keep-mcp) KEEP_MCP=1; shift ;;
    *) echo "option inconnue: $1" >&2; exit 2 ;;
  esac
done

cd "$ROOT"

python3 - "$SITE_REPO" "$TZ_NAME" "$MODEL_FAST" "$MODEL_STRONG" "$KEEP_MCP" <<'PY'
import pathlib, re, sys

site_repo, tz_name, model_fast, model_strong, keep_mcp = sys.argv[1:6]
keep_mcp = keep_mcp == "1"
root = pathlib.Path("profiles")

model_map = {
    "openrouter/deepseek/deepseek-v4-pro": model_strong,
    "openrouter/deepseek/deepseek-v4-flash": model_fast,
    "openrouter/anthropic/claude-sonnet-5-5": model_strong,
    "openrouter/anthropic/claude-sonnet-5": model_strong,
}

mcp_header = re.compile(r"^  [A-Za-z0-9_.-]+:\s*$")

for cfg in sorted(root.glob("*/config.yaml")):
    lines = cfg.read_text().splitlines()
    out = []
    i = 0
    in_mcp = False
    while i < len(lines):
        line = lines[i]

        # modeles
        for old, new in model_map.items():
            if f'default: "{old}"' in line or f"default: {old}" in line:
                indent = line[:len(line) - len(line.lstrip())]
                line = f"{indent}default: {new}"

        # timezone
        if line.startswith("timezone:"):
            line = f'timezone: "{tz_name}"'

        # cwd du depot site
        if 'cwd: "~/store-app"' in line:
            line = f'cwd: "{site_repo}"'

        # MCP : ajouter enabled: false a chaque serveur
        if line.startswith("mcp_servers:"):
            in_mcp = True
            out.append(line)
            i += 1
            continue
        if in_mcp and line and not line.startswith(" "):
            in_mcp = False

        if in_mcp and mcp_header.match(line):
            out.append(line)
            j = i + 1
            has_enabled = False
            while j < len(lines) and (lines[j].startswith("    ") or lines[j].strip() == ""):
                if lines[j].strip().startswith("enabled:"):
                    has_enabled = True
                j += 1
            if not keep_mcp and not has_enabled:
                out.append("    enabled: false")
            i += 1
            continue

        out.append(line)
        i += 1

    cfg.write_text("\n".join(out).rstrip() + "\n")

    # Ajouter le provider DeepSeek si le bloc model ne le declare pas.
    text = cfg.read_text()
    lines = text.splitlines()
    try:
        mi = lines.index("model:")
    except ValueError:
        mi = None
    if mi is not None:
        end = mi + 1
        while end < len(lines) and (lines[end].startswith(" ") or lines[end].strip() == ""):
            end += 1
        block = lines[mi + 1:end]
        if not any(l.strip().startswith("provider:") for l in block):
            di = next((k for k, l in enumerate(block) if l.strip().startswith("default:")), None)
            insert_at = mi + 1 + (di + 1 if di is not None else 0)
            lines[insert_at:insert_at] = [
                "  provider: deepseek",
                "  base_url: https://api.deepseek.com/v1",
                "  api_mode: chat_completions",
            ]
            cfg.write_text("\n".join(lines).rstrip() + "\n")

    print(f"adapte: {cfg}")

print("OK : modeles, timezone, chemins et MCP adaptes.")
PY
