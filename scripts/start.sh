#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SERVER_DIR="$ROOT_DIR/server"

if [ ! -f "$SERVER_DIR/paper.jar" ]; then
  echo "==> paper.jar not found. Running setup first..."
  "$ROOT_DIR/scripts/setup.sh"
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
if [ -z "${MC_RAM:-}" ]; then
  TOTAL_MB="$(awk '/MemTotal/ {print int($2/1024)}' /proc/meminfo 2>/dev/null || echo 8192)"
  if [ "$TOTAL_MB" -ge 14000 ]; then
    MC_RAM="10G"
  elif [ "$TOTAL_MB" -ge 7000 ]; then
    MC_RAM="5G"
  else
    MC_RAM="3G"
  fi
fi

echo "==> Starting PaperMC with ${MC_RAM} RAM (Aikar's G1GC Flags)..."
echo "==> IMPORTANT: Type 'stop' in this console when finished so the world saves cleanly!"

# Aikar's Flags for smooth, low-pause garbage collection
exec java \
  -Xms"$MC_RAM" -Xmx"$MC_RAM" \
  -XX:+UseG1GC \
  -XX:+ParallelRefProcEnabled \
  -XX:MaxGCPauseMillis=200 \
  -XX:+UnlockExperimentalVMOptions \
  -XX:+DisableExplicitGC \
  -XX:+AlwaysPreTouch \
  -XX:G1NewSizePercent=30 \
  -XX:G1MaxNewSizePercent=40 \
  -XX:G1HeapRegionSize=8M \
  -XX:G1ReservePercent=20 \
  -XX:G1HeapWastePercent=5 \
  -XX:G1MixedGCCountTarget=4 \
  -XX:InitiatingHeapOccupancyPercent=15 \
  -XX:G1MixedGCLiveThresholdPercent=90 \
  -XX:G1RSetUpdatingPauseTimePercent=5 \
  -XX:SurvivorRatio=32 \
  -XX:+PerfDisableSharedMem \
  -XX:MaxTenuringThreshold=1 \
  -Dusing.aikars.flags=https://mcflags.emc.gs \
  -Daikars.new.flags=true \
  -jar paper.jar --nogui
