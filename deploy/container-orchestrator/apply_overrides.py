#!/usr/bin/env python3
"""Applique les overrides conteneur au profil ecom-builder importe.

Usage:
  apply_overrides.py --profile-dir DIR --overrides FILE --memory-append FILE \
      --host-memory FILE --host-user FILE --global-env FILE
"""

from __future__ import annotations

import argparse
import os
import shutil
import stat
from pathlib import Path

import yaml


def deep_merge(base: dict, over: dict) -> dict:
    for key, value in over.items():
        if isinstance(value, dict) and isinstance(base.get(key), dict):
            deep_merge(base[key], value)
        else:
            base[key] = value
    return base


def read(path: Path) -> str:
    try:
        return path.read_text(encoding="utf-8-sig")
    except FileNotFoundError:
        return ""


def write_private(path: Path, text: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")
    path.chmod(0o600)


def merge_memory(profile_dir: Path, append_file: Path, host_memory: Path, host_user: Path) -> tuple[int, int]:
    mem_path = profile_dir / "memories" / "MEMORY.md"
    existing = read(mem_path).strip()
    append = read(append_file).strip()
    host = read(host_memory).strip()

    if "Contexte conteneur — 2026-12-05" not in existing:
        chunks = [existing] if existing else []
        if append:
            chunks.append(append.lstrip("§").strip())
        if host:
            chunks.append("[Mémoire globale importée de l'hôte le 2026-12-05]\n" + host)
        text = "\n§\n".join(c for c in chunks if c) + "\n"
        text = text.replace(
            "ecom-builder = orchestrateur : model_map fast/deep, board kanban vela-market, skill ecom-orchestrator.",
            "ecom-builder = orchestrateur via Kanban (profils 01-05/08-11 dans hermes-team), board vela-market, skill ecom-orchestrator.",
        )
        write_private(mem_path, text)

    user_path = profile_dir / "memories" / "USER.md"
    existing_user = read(user_path).strip()
    host_user_text = read(host_user).strip()
    if host_user_text and host_user_text not in existing_user:
        chunks = [existing_user] if existing_user else []
        chunks.append("[Profil utilisateur importé de l'hôte le 2026-12-05]\n" + host_user_text)
        write_private(user_path, "\n§\n".join(c for c in chunks if c) + "\n")

    mem_size = mem_path.stat().st_size if mem_path.exists() else 0
    user_size = user_path.stat().st_size if user_path.exists() else 0
    return mem_size, user_size


def merge_env(profile_dir: Path, global_env: Path) -> None:
    env_path = profile_dir / ".env"
    existing = read(env_path).strip()
    lines = existing.splitlines() if existing else []

    wanted: list[str] = []
    key_line = ""
    for line in read(global_env).splitlines():
        if line.startswith("DEEPSEEK_API_KEY="):
            key_line = line.strip()
            break
    if key_line and not any(l.startswith("DEEPSEEK_API_KEY=") for l in lines):
        wanted.append(key_line)
    for line in (
        "ECOM_SECRETS_DIR=/home/hermes/secrets",
        "ECOM_SITE_DIR=/home/hermes/ecom-builder",
    ):
        k = line.split("=", 1)[0] + "="
        if not any(l.startswith(k) for l in lines):
            wanted.append(line)
    if wanted:
        lines.extend(wanted)
        write_private(env_path, "\n".join(lines).rstrip() + "\n")
    elif env_path.exists():
        env_path.chmod(0o600)


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--profile-dir", required=True)
    parser.add_argument("--overrides", required=True)
    parser.add_argument("--memory-append", required=True)
    parser.add_argument("--host-memory", required=True)
    parser.add_argument("--host-user", required=True)
    parser.add_argument("--global-env", required=True)
    parser.add_argument("--global-config", default="/home/hermes/.hermes/config.yaml")
    args = parser.parse_args()

    profile_dir = Path(args.profile_dir)
    config_path = profile_dir / "config.yaml"
    config = yaml.safe_load(read(config_path)) or {}
    overrides = yaml.safe_load(read(Path(args.overrides))) or {}
    deep_merge(config, overrides)

    # Pas de navigateur, STT/TTS ni CDP dans le conteneur.
    for key in ("browser", "stt", "tts"):
        config.pop(key, None)

    config.setdefault("terminal", {})
    config["terminal"]["backend"] = "local"
    config["terminal"]["cwd"] = "/home/hermes/ecom-builder"
    config["terminal"]["timeout"] = 600
    config["timezone"] = "Europe/Brussels"

    config.setdefault("memory", {})
    config["memory"].update(
        {
            "memory_enabled": True,
            "user_profile_enabled": True,
            "memory_char_limit": 6000,
            "user_char_limit": 4000,
        }
    )

    config.setdefault("agent", {})
    disabled = set(config["agent"].get("disabled_toolsets") or [])
    disabled.update(
        {
            "delegation",
            "browser",
            "image_gen",
            "tts",
            "video",
            "video_gen",
            "computer_use",
            "discord",
            "discord_admin",
            "catalog",
            "project",
            "desktop_ui",
        }
    )
    config["agent"]["disabled_toolsets"] = sorted(disabled)
    config["agent"]["clarify_timeout"] = 90

    config.setdefault("platform_toolsets", {})
    config["platform_toolsets"]["cli"] = [
        "kanban",
        "terminal",
        "file",
        "memory",
        "skills",
        "session_search",
        "todo",
        "clarify",
        "cronjob",
        "connections",
        "web",
    ]

    config.setdefault("web", {})
    config["web"]["backend"] = "ddgs"
    config["web"]["use_gateway"] = False
    config["security"] = {"redact_secrets": True}
    config["session_reset"] = {"mode": "none"}
    config["telemetry"] = {"shared_metrics": {"enabled": False, "send": False, "offer_version": 2}}
    config["checkpoints"] = {"enabled": True, "max_snapshots": 20}

    # Le dashboard tourne en --isolated sur ce profil : il lui faut le basic_auth
    # existant de la config globale (username, hash, secret). On ne copie jamais
    # le mot de passe en clair.
    global_cfg = yaml.safe_load(read(Path(args.global_config))) or {}
    global_ba = (global_cfg.get("dashboard") or {}).get("basic_auth") or {}
    keep = {k: v for k, v in global_ba.items() if k in ("username", "password_hash", "secret")}
    current_ba = (config.get("dashboard") or {}).get("basic_auth") or {}
    if keep.get("username") and keep.get("password_hash") and not (
        current_ba.get("username") and current_ba.get("password_hash")
    ):
        config.setdefault("dashboard", {})["basic_auth"] = keep

    config_path.write_text(
        yaml.safe_dump(config, sort_keys=False, allow_unicode=True),
        encoding="utf-8",
    )
    config_path.chmod(0o600)

    mem_size, user_size = merge_memory(
        profile_dir,
        Path(args.memory_append),
        Path(args.host_memory),
        Path(args.host_user),
    )
    merge_env(profile_dir, Path(args.global_env))

    plugin = profile_dir / "plugins" / "advanced-delegation"
    if plugin.exists():
        shutil.rmtree(plugin)

    # Le profil doit rester privé et non inscriptible par le groupe.
    profile_dir.chmod(0o700)
    for path in profile_dir.rglob("*"):
        try:
            if path.is_symlink():
                continue
            mode = path.lstat().st_mode
            if stat.S_ISREG(mode):
                path.chmod(mode & ~0o022)
            elif stat.S_ISDIR(mode):
                path.chmod(mode | 0o700)
        except OSError:
            pass

    print(f"config: {config_path}")
    print(f"memoire: {mem_size} octets, profil utilisateur: {user_size} octets")
    print("plugin advanced-delegation: retire" if not plugin.exists() else "plugin encore present")


if __name__ == "__main__":
    main()
