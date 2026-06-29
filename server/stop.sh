#!/bin/bash
SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
PID_FILE="$SCRIPT_DIR/mem0-sync.pid"
if [ ! -f "$PID_FILE" ]; then
  echo "No PID file found at $PID_FILE" >&2
  exit 1
fi
kill "$(cat "$PID_FILE")" && rm "$PID_FILE" && echo "mem0-sync stopped"
