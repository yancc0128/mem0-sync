#!/bin/bash
set -e

CLAUDE_DIR="$HOME/.claude"
PLUGIN_DIR="$CLAUDE_DIR/plugins/mem0-sync"
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if [ ! -d "$CLAUDE_DIR" ]; then
  echo "Error: Claude Code directory not found at $CLAUDE_DIR" >&2
  echo "Install and run Claude Code once, then retry." >&2
  exit 1
fi

mkdir -p "$PLUGIN_DIR/skills" "$PLUGIN_DIR/hooks"
cp "$SCRIPT_DIR/plugin.json" "$PLUGIN_DIR/"
cp -R "$SCRIPT_DIR/skills/." "$PLUGIN_DIR/skills/"
mkdir -p "$CLAUDE_DIR/skills"
cp "$SCRIPT_DIR/skills/configure.md" "$SCRIPT_DIR/skills/forget.md" "$SCRIPT_DIR/skills/save.md" "$SCRIPT_DIR/skills/show.md" "$CLAUDE_DIR/skills/"
cp -R "$SCRIPT_DIR/hooks/." "$PLUGIN_DIR/hooks/"
chmod +x "$PLUGIN_DIR/hooks/"*.sh
"$PLUGIN_DIR/hooks/setup-hooks.sh"

echo "mem0-sync installed in $PLUGIN_DIR"
echo "Run the configure skill with your API URL and token to finish setup."
