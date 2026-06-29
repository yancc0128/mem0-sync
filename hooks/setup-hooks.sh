#!/bin/bash
set -e

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PULL_PATH="$SCRIPT_DIR/pull.sh"
SETTINGS_PATH="$HOME/.claude/settings.json"

mkdir -p "$(dirname -- "$SETTINGS_PATH")"
python3 - "$SETTINGS_PATH" "$PULL_PATH" <<'PY'
import json
import os
import sys

settings_path, pull_path = sys.argv[1], os.path.abspath(sys.argv[2])
try:
    with open(settings_path, "r", encoding="utf-8") as handle:
        settings = json.load(handle)
except FileNotFoundError:
    settings = {}
except json.JSONDecodeError as exc:
    raise SystemExit(f"Invalid JSON in {settings_path}: {exc}")

if not isinstance(settings, dict):
    raise SystemExit(f"Expected a JSON object in {settings_path}")
hooks = settings.setdefault("hooks", {})
if not isinstance(hooks, dict):
    raise SystemExit("Expected settings.hooks to be an object")
entries = hooks.setdefault("UserPromptSubmit", [])
if not isinstance(entries, list):
    raise SystemExit("Expected settings.hooks.UserPromptSubmit to be an array")

registered = any(
    isinstance(entry, dict)
    and any(
        isinstance(hook, dict) and hook.get("command") == pull_path
        for hook in entry.get("hooks", [])
    )
    for entry in entries
)
if not registered:
    entries.append({"hooks": [{"type": "command", "command": pull_path}]})

with open(settings_path, "w", encoding="utf-8") as handle:
    json.dump(settings, handle, ensure_ascii=False, indent=2)
    handle.write("\n")
PY

echo "Registered mem0-sync UserPromptSubmit hook: $PULL_PATH"
