# Minecraft Vanilla Server (PaperMC + GitHub Codespaces)

A lag-free, super smooth **Vanilla Minecraft** server setup designed to run **on-demand in GitHub Codespaces (Free Plan)** and shut down cleanly when you're done playing.

## What's Included
- **PaperMC (Java 21):** High-performance drop-in vanilla server core (players join with a normal vanilla client).
- **Aikar's G1GC Flags:** Auto-tuned RAM allocation (`5G` on 8 GB Codespaces, `10G` on 16 GB) for stutter-free garbage collection.
- **Tuned Vanilla Configs:**
  - `view-distance=10`, `simulation-distance=6` (smooth visuals without wasting CPU on far-away ticks)
  - `ALTERNATE_CURRENT` redstone, optimized explosions, smart entity activation ranges, and item merging
  - `prevent-moving-into-unloaded-chunks: true` to stop elytra/chunk-loading lag spikes
- **Spark & Chunky Plugins:** Auto-downloaded on setup for lag profiling and world pre-generation.
- **`playit.gg` Tunnel Script:** Exposes port `25565` from Codespaces so you and your friends can join from anywhere.

---

## How to Play (On-Demand on GitHub Free Plan)

### 1. Start a Codespace
1. On GitHub, click **Code** → **Codespaces** → **`...`** → **New with options...**.
   - **Region:** Pick **Europe West** if you are playing from **India + South Africa** (this gives both of you balanced ~140–170ms ping instead of ~250ms+ on US servers).
   - **Machine type:** 2-core / 8 GB is included on GitHub Free (**120 core-hours/month** = 60 hours/month on 2-core, plus **15 GB free storage**).
2. Wait for the container to finish creating (it automatically runs `./scripts/setup.sh` to download PaperMC, Spark, and Chunky).

### 2. Start the Server & Tunnel
Open **two terminals** inside the Codespace:

**Terminal 1 — Start Minecraft Server:**
```bash
./scripts/start.sh
```
*(Accept the Minecraft EULA when prompted on the first run, or run `EULA=TRUE ./scripts/start.sh`.)*

**Terminal 2 — Start the `playit.gg` Tunnel:**
```bash
./scripts/tunnel.sh
```
Follow the claim link printed in Terminal 2 on your first run, add a **Minecraft Java** tunnel pointing to `127.0.0.1:25565`, and share your `*.joinmc.link` address with your friend!
- Your friend in South Africa does **not** need a GitHub account—they just join with that address in Minecraft Java.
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
- **Change Minecraft version:** `MC_VERSION=1.21.4 ./scripts/setup.sh`
- **Override RAM:** `MC_RAM=6G ./scripts/start.sh`
