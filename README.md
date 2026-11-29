# Minecraft 26.3 Vanilla Server (Fabric + Performance Mods on GitHub Codespaces)

A lag-free, 100% **Vanilla Minecraft 26.3** server setup designed to run **on-demand in GitHub Codespaces (Free Plan)** and shut down cleanly when you're done playing.

Players join with a **completely unmodified Vanilla 26.3 client** — all performance mods run server-side only.

## What's Included
- **Fabric Server (`26.3`, Java 25):** 100% vanilla mechanics and farm parity.
- **Server-Side Performance & Ping Mods (auto-downloaded):**
  - **Lithium** — Optimizes game physics, mob AI, and block ticking without changing vanilla behavior.
  - **FerriteCore** — Cuts memory usage significantly (ideal for Codespaces).
  - **Krypton** — Optimizes Minecraft's Netty network stack for smoother cross-region play.
  - **C2ME** — Multi-threaded chunk generation and disk I/O.
  - **ScalableLux** — Fast multi-threaded lighting engine.
  - **ServerCore** — Dynamic view/simulation distance, activation ranges, and mob-cap tuning to keep 20 TPS.
  - **VMP (Very Many Players)** — Optimizes chunk & entity packet tracking (especially helpful at `view-distance=16`).
  - **Alternate Current** — Ultra-fast redstone dust updates.
  - **Clumps & Get It Together, Drops!** — Merges XP orbs and item drops to prevent farm lag.
  - **Packet Fixer** — Prevents large-packet disconnect errors over tunnels.
  - **Let Me Despawn & LazyAI** — Prevents item-holding mobs from clogging mob caps and reduces idle mob AI overhead.
  - **Debugify** — Patches vanilla Minecraft server bugs.
  - **FallingTree** — Chop down entire trees by breaking the bottom log.
  - **Universal Graves** — Saves your items in a grave on death instead of despawning.
  - **Terralith** — ~100 new biomes using vanilla blocks only.
  - **Chunky & Spark** — World pre-generation and live TPS/CPU/memory profiler.
- **Java 25 + Tuned G1GC Flags (`-XX:+UseCompactObjectHeaders`):** Auto-tuned RAM allocation (`5G` on 8 GB Codespaces, `10G` on 16 GB).
- **Tuned `server.properties`:** `view-distance=10`, `simulation-distance=6`, `sync-chunk-writes=false`, `network-compression-threshold=256`.
- **`playit.gg` Tunnel Script:** Exposes port `25565` from Codespaces so you and your friends can join from anywhere.

---

## How to Play (On-Demand on GitHub Free Plan)

### 1. Start a Codespace
1. On GitHub, click **Code** → **Codespaces** → **`...`** → **New with options...**.
   - **Region:** Pick **Europe West** if you are playing from **India + South Africa** (this gives both of you balanced ~140–170ms ping instead of ~250ms+ on US servers).
   - **Machine type:** 2-core / 8 GB is included on GitHub Free (**120 core-hours/month** = 60 hours/month on 2-core, plus **15 GB free storage**).
2. Wait for the container to finish creating (it automatically runs `./scripts/setup.sh` to download Fabric `26.3` and all performance mods).

### 2. Start the Server & Tunnel
**Option A — Single-Terminal Launcher (Recommended):**
```bash
./scripts/play.sh
```
This starts `playit.gg` in the background (logs saved to `playit.log`) and launches the Minecraft server console in the foreground. When you type `stop`, it automatically shuts down the tunnel too.

**Option B — Two Separate Terminals:**
- **Terminal 1 (Minecraft Server):** `./scripts/start.sh` *(accept the EULA when prompted on first run, or run `EULA=TRUE ./scripts/start.sh`)*
- **Terminal 2 (`playit.gg` Tunnel):** `./scripts/tunnel.sh`

On your very first run, open the `playit.gg` claim link (shown in `playit.log` or Terminal 2), add a **Minecraft Java** tunnel pointing to `127.0.0.1:25565`, and share your `*.joinmc.link` address with your friend!
- Your friend in South Africa does **not** need a GitHub account or any mods—they just join with that address in Vanilla Minecraft `26.3`.
- `playit.gg` uses Anycast edge servers (including South Africa), which helps keep the connection stable across regions.
- **Recommended:** Enable the whitelist in the server console so random players can't join your tunnel address:
  ```text
  whitelist on
  whitelist add YourUsername
  whitelist add FriendsUsername
  ```

### 3. Pre-generate the World (Recommended Once)
Exploring new chunks is the #1 cause of lag. Pre-generating a 3,000-block radius keeps disk usage well within Codespaces' 15 GB limit while making exploration buttery smooth. In the **server console** (Terminal 1), run:
```text
chunky world world
chunky radius 3000
chunky start
```

### 4. Shut Down Cleanly When Done (Save World & Free Hours!)
**Always** stop the Minecraft server properly before closing the Codespace so your world doesn't corrupt:
1. In Terminal 1 (Minecraft console), type:
   ```text
   stop
   ```
2. Wait until it says `Closing Server` and returns to the bash prompt.
3. Stop the Codespace from the GitHub Codespaces dashboard (`...` → **Stop codespace**) so it stops using your monthly free core-hours. Your `server/world` folder stays saved in the Codespace!

---

## Useful Commands
- **Check TPS & performance:** `/spark tps` or `/spark profiler start --timeout 30`
- **Update Fabric & all performance mods:** `./scripts/update.sh`
- **Change Minecraft version:** `MC_VERSION=26.3 ./scripts/update.sh`
- **Override RAM:** `MC_RAM=6G ./scripts/start.sh`
