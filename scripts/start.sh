#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER_DIR="$ROOT_DIR/server"

if [ ! -f "$SERVER_DIR/fabric-server.jar" ]; then
  echo "==> fabric-server.jar not found. Running setup first..."
  "$ROOT_DIR/scripts/setup.sh"
fi

JAVA_MAJOR="$(java -version 2>&1 | awk -F'"' '/version/ {print $2}' | cut -d. -f1)"
if [ "${JAVA_MAJOR:-0}" -lt 25 ]; then
  echo "ERROR: Minecraft 26.3 requires Java 25, but found Java ${JAVA_MAJOR:-unknown}."
  echo "In GitHub Codespaces, press Ctrl+Shift+P -> 'Codespaces: Rebuild Container' (or create a fresh Codespace)."
  exit 1
fi

cd "$SERVER_DIR"

if [ ! -f "eula.txt" ] || ! grep -qi "eula=true" "eula.txt"; then
  if [ "${EULA:-}" = "TRUE" ] || [ "${EULA:-}" = "true" ]; then
    echo "eula=true" > eula.txt
  else
    echo "You must accept the Minecraft EULA (https://aka.ms/MinecraftEULA) to run the server."
    read -r -p "Accept Minecraft EULA? [y/N]: " reply
    if [[ "$reply" =~ ^[Yy]$ ]]; then
      echo "eula=true" > eula.txt
    else
      echo "EULA not accepted. Exiting."
      exit 1
    fi
  fi
fi

# Auto-tune RAM based on host memory unless MC_RAM is explicitly set
# Leave headroom for VS Code Server, C2ME off-heap buffers, and OS
if [ -z "${MC_RAM:-}" ]; then
  TOTAL_MB="$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 8192)"
  if [ "$TOTAL_MB" -ge 14000 ]; then
    MC_RAM="8G"
  elif [ "$TOTAL_MB" -ge 7000 ]; then
    MC_RAM="4G"
  else
    MC_RAM="2G"
  fi
fi

echo "==> Starting Fabric 26.3 with ${MC_RAM} RAM (Java ${JAVA_MAJOR} + CompactObjectHeaders + G1GC)..."
echo "==> IMPORTANT: Type 'stop' in this console when finished so the world saves cleanly!"

exec java \
  -Xms"$MC_RAM" -Xmx"$MC_RAM" \
  -XX:+UseCompactObjectHeaders \
  -XX:+UseG1GC \
  -XX:+DisableExplicitGC \
  -XX:+PerfDisableSharedMem \
  -XX:+UnlockExperimentalVMOptions \
  -XX:G1HeapRegionSize=8M \
  -XX:G1NewSizePercent=30 \
  -XX:G1MaxNewSizePercent=40 \
  -XX:G1MixedGCCountTarget=4 \
  -XX:G1MixedGCLiveThresholdPercent=90 \
  -XX:G1RSetUpdatingPauseTimePercent=5 \
  -XX:G1ReservePercent=20 \
  -XX:InitiatingHeapOccupancyPercent=15 \
  -XX:MaxTenuringThreshold=1 \
  -XX:SurvivorRatio=32 \
  -jar fabric-server.jar nogui
