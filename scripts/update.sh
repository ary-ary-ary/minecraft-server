#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER_DIR="$ROOT_DIR/server"
MC_VERSION="${MC_VERSION:-26.3}"

echo "==> Updating Fabric server and mods for Minecraft ${MC_VERSION}..."
rm -f "$SERVER_DIR/fabric-server.jar" "$SERVER_DIR"/mods/*.jar

MC_VERSION="$MC_VERSION" "$ROOT_DIR/scripts/setup.sh"
