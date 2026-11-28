#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BIN_DIR="$ROOT_DIR/bin"
PLAYIT_BIN="$BIN_DIR/playit"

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

echo "==> Starting playit.gg tunnel (point it to 127.0.0.1:25565 for Minecraft Java)..."
exec "$PLAYIT_BIN"
