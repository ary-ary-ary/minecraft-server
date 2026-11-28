#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_DIR="$ROOT_DIR/bin"
PLAYIT_BIN="$BIN_DIR/playit"
SECRET_FILE="$HOME/.config/playit_gg/secret"

mkdir -p "$BIN_DIR" "$HOME/.config/playit_gg"

# Ensure /run/playit exists for playitd 2.x IPC socket inside containers without systemd
if [ ! -d /run/playit ]; then
  sudo mkdir -p /run/playit && sudo chown "$USER:$USER" /run/playit
fi

if [ ! -x "$PLAYIT_BIN" ]; then
  echo "==> Downloading playit.gg agent for Linux..."
  ARCH="$(uname -m)"
  case "$ARCH" in
    x86_64|amd64)
      URL="https://github.com/playit-cloud/playit-agent/releases/latest/download/playit-linux-amd64"
      ;;
    aarch64|arm64)
      URL="https://github.com/playit-cloud/playit-agent/releases/latest/download/playit-linux-aarch64"
      ;;
    *)
      echo "Unsupported architecture: $ARCH"
      exit 1
      ;;
  esac
  curl -fL "$URL" -o "$PLAYIT_BIN"
  chmod +x "$PLAYIT_BIN"
fi

# Stop any lingering playit instance from an earlier run
pkill -f "$PLAYIT_BIN" 2>/dev/null || true

if [ -n "${PLAYIT_SECRET:-}" ]; then
  printf '%s' "$PLAYIT_SECRET" > "$SECRET_FILE"
  chmod 600 "$SECRET_FILE"
fi

if [ -s "$SECRET_FILE" ]; then
  SECRET="$(cat "$SECRET_FILE")"
  echo "==> Starting playit.gg tunnel using saved secret..."
  exec "$PLAYIT_BIN" --secret "$SECRET"
else
  echo "==> No playit.gg secret found yet."
  echo "    1. On playit.gg, go back to 'Integration Choice' and click 'Docker' to get your SECRET_KEY."
  echo "    2. Run: PLAYIT_SECRET=your_secret_key ./scripts/play.sh"
  echo "    (It will be saved automatically for future runs.)"
  exec "$PLAYIT_BIN"
fi
