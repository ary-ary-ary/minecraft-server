#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER_DIR="$ROOT_DIR/server"
MODS_DIR="$SERVER_DIR/mods"
MC_VERSION="${MC_VERSION:-26.3}"

mkdir -p "$SERVER_DIR" "$MODS_DIR"

echo "==> Checking Fabric Server ($MC_VERSION)..."
if [ ! -f "$SERVER_DIR/fabric-server.jar" ]; then
  LOADER_VERSION="$(curl -fsSL "https://meta.fabricmc.net/v2/versions/loader/${MC_VERSION}" | python3 -c "
import sys, json
data = json.load(sys.stdin)
stable = [d for d in data if d['loader'].get('stable', False)] or data
print(stable[0]['loader']['version'])
")"
  INSTALLER_VERSION="$(curl -fsSL "https://meta.fabricmc.net/v2/versions/installer" | python3 -c "
import sys, json
data = json.load(sys.stdin)
stable = [d for d in data if d.get('stable', False)] or data
print(stable[0]['version'])
")"
  FABRIC_URL="https://meta.fabricmc.net/v2/versions/loader/${MC_VERSION}/${LOADER_VERSION}/${INSTALLER_VERSION}/server/jar"
  echo "==> Downloading Fabric server ($MC_VERSION, loader $LOADER_VERSION, installer $INSTALLER_VERSION)..."
  curl -fL "$FABRIC_URL" -o "$SERVER_DIR/fabric-server.jar"
else
  echo "    fabric-server.jar already exists, skipping."
fi

download_modrinth_mod() {
  local slug="$1"
  local out_name="$2"
  if [ -f "$MODS_DIR/$out_name" ]; then
    echo "    $out_name already exists, skipping."
    return 0
  fi
  echo "==> Downloading $slug ($MC_VERSION) from Modrinth..."
  local url
  url="$(curl -fsSL "https://api.modrinth.com/v2/project/${slug}/version?loaders=%5B%22fabric%22%5D" | python3 -c "
import sys, json
versions = json.load(sys.stdin)
mc = '${MC_VERSION}'
for v in versions:
    if mc in v.get('game_versions', []):
        print(v['files'][0]['url'])
        sys.exit(0)
")" || true
  if [ -n "$url" ]; then
    curl -fL "$url" -o "$MODS_DIR/$out_name"
  else
    echo "    Warning: No $MC_VERSION Fabric build found for $slug"
  fi
}

# Server-side only performance & utility mods (players join with a 100% vanilla client)
download_modrinth_mod "fabric-api"    "fabric-api.jar"
download_modrinth_mod "lithium"       "lithium.jar"
download_modrinth_mod "ferrite-core"  "ferrite-core.jar"
download_modrinth_mod "krypton"       "krypton.jar"
download_modrinth_mod "c2me-fabric"   "c2me-fabric.jar"
download_modrinth_mod "scalablelux"   "scalablelux.jar"
download_modrinth_mod "chunky"        "chunky.jar"
download_modrinth_mod "spark"         "spark.jar"

echo "==> Setup complete! Run ./scripts/start.sh to start the server."
