#!/usr/bin/env bash
set -euo pipefail

SERVER_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd -- "$SERVER_DIR/.." && pwd)"
BRIDGE="$ROOT_DIR/tools/port/tsp-rs/scripts/ts-udp-bridge.js"
FRONTEND_NODE_MODULES="$ROOT_DIR/DarkRP/node_modules"
BRIDGE_PORT="${BRIDGE_PORT:-27017}"

if [[ ! -f "$BRIDGE" ]]; then
  printf 'WebSocket bridge source is missing: %s\n' "$BRIDGE" >&2
  exit 1
fi

if [[ ! -d "$FRONTEND_NODE_MODULES/ws" ]]; then
  printf 'Bridge dependency \"ws\" is missing. Run npm install in %s first.\n' "$ROOT_DIR/DarkRP" >&2
  exit 1
fi

export NODE_PATH="$FRONTEND_NODE_MODULES${NODE_PATH:+:$NODE_PATH}"
exec node "$BRIDGE" --listen "$BRIDGE_PORT" \
  --targets "default=127.0.0.1:27015@127.0.0.1:27015"
