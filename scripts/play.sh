#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PLAYIT_LOG="$ROOT_DIR/playit.log"
PLAYIT_PID=""

cleanup() {
  if [ -n "$PLAYIT_PID" ] && kill -0 "$PLAYIT_PID" 2>/dev/null; then
    echo "==> Stopping playit.gg tunnel..."
    kill "$PLAYIT_PID" 2>/dev/null || true
    wait "$PLAYIT_PID" 2>/dev/null || true
  fi
}
trap cleanup EXIT INT TERM

echo "==> Starting playit.gg tunnel in background (logs: playit.log)..."
"$ROOT_DIR/scripts/tunnel.sh" >"$PLAYIT_LOG" 2>&1 &
PLAYIT_PID=$!

sleep 3
if [ -f "$PLAYIT_LOG" ]; then
  echo "==> playit.gg status:"
  tail -n 10 "$PLAYIT_LOG" || true
  echo "    (Run 'cat playit.log' in another terminal if you need the claim link or address.)"
fi

echo ""
"$ROOT_DIR/scripts/start.sh"
