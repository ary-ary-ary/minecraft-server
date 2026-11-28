#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER_DIR="$ROOT_DIR/server"
PLUGINS_DIR="$SERVER_DIR/plugins"
MC_VERSION="${MC_VERSION:-1.21.4}"

mkdir -p "$SERVER_DIR" "$PLUGINS_DIR"

echo "==> Checking PaperMC ($MC_VERSION)..."
if [ ! -f "$SERVER_DIR/paper.jar" ]; then
  PAPER_BUILD="$(curl -fsSL "https://api.papermc.io/v2/projects/paper/versions/$MC_VERSION/builds" | python3 -c "
import sys, json
data = json.load(sys.stdin)
builds = [b for b in data['builds'] if b.get('channel') == 'default'] or data['builds']
print(builds[-1]['build'])
")"
  PAPER_JAR="paper-${MC_VERSION}-${PAPER_BUILD}.jar"
  PAPER_URL="https://api.papermc.io/v2/projects/paper/versions/${MC_VERSION}/builds/${PAPER_BUILD}/downloads/${PAPER_JAR}"
  echo "==> Downloading $PAPER_JAR..."
  curl -fL "$PAPER_URL" -o "$SERVER_DIR/paper.jar"
else
  echo "    paper.jar already exists, skipping."
fi

download_modrinth_plugin() {
  local slug="$1"
  local out_name="$2"
  if [ -f "$PLUGINS_DIR/$out_name" ]; then
    echo "    $out_name already exists, skipping."
    return 0
  fi
  echo "==> Downloading $slug plugin from Modrinth..."
  local url
  url="$(curl -fsSL "https://api.modrinth.com/v2/project/${slug}/version?loaders=%5B%22paper%22%2C%22purpur%22%2C%22spigot%22%2C%22bukkit%22%5D" | python3 -c "
import sys, json
versions = json.load(sys.stdin)
mc = '${MC_VERSION}'
for v in versions:
    if mc in v.get('game_versions', []):
        print(v['files'][0]['url'])
        sys.exit(0)
if versions:
    print(versions[0]['files'][0]['url'])
")"
  if [ -n "$url" ]; then
    curl -fL "$url" -o "$PLUGINS_DIR/$out_name"
  else
    echo "    Warning: Could not find download URL for $slug"
  fi
}

download_modrinth_plugin "spark" "spark.jar"
download_modrinth_plugin "chunky" "Chunky.jar"

echo "==> Setup complete! Run ./scripts/start.sh to start the server."
