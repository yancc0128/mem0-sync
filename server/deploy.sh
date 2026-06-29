#!/bin/bash
set -e

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$SCRIPT_DIR"

if ! command -v python3 >/dev/null 2>&1; then
  echo "Error: Python 3 is required." >&2
  exit 1
fi

python3 -m pip install -r requirements.txt

if [ ! -f .env ]; then
  ADMIN_TOKEN=$(python3 -c "import secrets; print(secrets.token_hex(32))")
  {
    echo "ADMIN_TOKEN=$ADMIN_TOKEN"
    echo "DATABASE_PATH=$SCRIPT_DIR/mem0.db"
  } > .env
  chmod 600 .env
fi

set -a
source ./.env
set +a

if [ -z "$ADMIN_TOKEN" ]; then
  echo "Error: ADMIN_TOKEN is missing from $SCRIPT_DIR/.env" >&2
  exit 1
fi

nohup python3 -m uvicorn main:app --host 0.0.0.0 --port 8765 > mem0-sync.log 2>&1 &
echo $! > mem0-sync.pid

echo "mem0-sync is running at http://0.0.0.0:8765"
echo "ADMIN_TOKEN=$ADMIN_TOKEN"
echo "PID=$(cat mem0-sync.pid); logs: $SCRIPT_DIR/mem0-sync.log"
echo "Run stop.sh to stop the server"
