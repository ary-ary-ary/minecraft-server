#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER_DIR="$ROOT_DIR/server"
MODS_DIR="$SERVER_DIR/mods"
MC_VERSION="${MC_VERSION:-26.3}"

mkdir -p "$SERVER_DIR" "$MODS_DIR"

if ! command -v jq >/dev/null 2>&1; then
  echo "==> Installing jq..."
  sudo apt-get update -qq && sudo apt-get install -y -qq jq >/dev/null
fi

echo "==> Checking Fabric Server ($MC_VERSION)..."
if [ ! -f "$SERVER_DIR/fabric-server.jar" ]; then
  LOADER_VERSION="$(curl -fsSL "https://meta.fabricmc.net/v2/versions/loader/${MC_VERSION}" | jq -r '([.[] | select(.loader.stable == true)] | .[0].loader.version) // .[0].loader.version')"
  INSTALLER_VERSION="$(curl -fsSL "https://meta.fabricmc.net/v2/versions/installer" | jq -r '([.[] | select(.stable == true)] | .[0].version) // .[0].version')"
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
  url="$(curl -fsSL "https://api.modrinth.com/v2/project/${slug}/version?loaders=%5B%22fabric%22%5D" | jq -r --arg mc "$MC_VERSION" '[.[] | select(.game_versions | index($mc))] | .[0].files[0].url // empty')" || true
  if [ -n "$url" ]; then
    curl -fL "$url" -o "$MODS_DIR/$out_name"
  else
    echo "    Warning: No $MC_VERSION Fabric build found for $slug"
  fi
}

# Server-side only performance, network/ping & utility mods (players join with a 100% vanilla client)
download_modrinth_mod "fabric-api"            "fabric-api.jar"
download_modrinth_mod "forge-config-api-port" "forge-config-api-port.jar"
download_modrinth_mod "polymer"               "polymer.jar"
download_modrinth_mod "lithostitched"         "lithostitched.jar"
download_modrinth_mod "almanac"               "almanac.jar"
download_modrinth_mod "lithium"               "lithium.jar"
download_modrinth_mod "ferrite-core"          "ferrite-core.jar"
download_modrinth_mod "krypton"               "krypton.jar"
download_modrinth_mod "c2me-fabric"           "c2me-fabric.jar"
download_modrinth_mod "scalablelux"           "scalablelux.jar"
download_modrinth_mod "servercore"            "servercore.jar"
download_modrinth_mod "vmp-fabric"            "vmp-fabric.jar"
download_modrinth_mod "alternate-current"     "alternate-current.jar"
download_modrinth_mod "clumps"                "clumps.jar"
download_modrinth_mod "get-it-together-drops" "get-it-together-drops.jar"
download_modrinth_mod "packet-fixer"          "packet-fixer.jar"
download_modrinth_mod "lmd"                   "lmd.jar"
download_modrinth_mod "lazyai"                "lazyai.jar"
download_modrinth_mod "debugify"              "debugify.jar"
download_modrinth_mod "fallingtree"           "fallingtree.jar"
download_modrinth_mod "universal-graves"      "universal-graves.jar"
download_modrinth_mod "terralith"             "terralith.jar"
download_modrinth_mod "chunky"                "chunky.jar"
download_modrinth_mod "spark"                 "spark.jar"

echo "==> Setup complete! Run ./scripts/start.sh to start the server."
