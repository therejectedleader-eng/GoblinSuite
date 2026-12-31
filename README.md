# GoblinSuite — GoblinPi & GoblinGPS for WoW Forever

| GoblinPi | GoblinGPS |
| :---: | :---: |
| <img src="assets/goblinpi_logo.jpg" width="180" alt="GoblinPi Logo"/> | <img src="assets/goblingps_logo.jpg" width="180" alt="GoblinGPS Logo"/> |
| *"Everyone wants a piece of the Pi."* | *Leveling, Gold Farming, Talents & Live Routing* |

Two companion addons + a 1-click Windows Desktop Updater for **WoW Forever (`1.60.1`)**:

1. **GoblinPi** — *"Everyone wants a piece of the Pi."* Auction House Suite with Browse (multi-tier quantity buy), Post / Sell (AH vs DE vs Vendor + Reagent Bag support), My Auctions (undercut scan & cancel), Cross-Faction Arbitrage live shopping list, Account-Wide Alt Inventory Tooltips, and Mailbox helper.
2. **GoblinGPS** — Zygor-style 1–60 Leveling Guides, Class-Specific Gold Farming Routes, Dungeon Entrance Finder, Professions (1–300), Tier 0.5/1 & Attunement Guides, Smart Waypoint Arrow (with Corpse Tracking, Hearthstone/Flight Path routing, and bouncing **FLY HERE** arrow on the Flight Map), and a live **Talent Advisor** (with in-game Talent Tree overlay).
3. **GoblinSuite Updater** — Zero-install Windows desktop app (double-click `ForeverUpdater.bat`) to update both addons from GitHub and sync live AH prices (`PriceData.lua`) in one click.

---

## Quick Setup for Friends

### 1. Download & Run the Updater
1. Click **Code → Download ZIP** on this GitHub repo (or download the latest release) and extract it anywhere (e.g. `Desktop\ForeverSuite`).
2. Double-click **`ForeverUpdater\ForeverUpdater.bat`**.
3. Verify your **WoW AddOns Folder** (e.g. `...\World of Warcraft\_forever_\Interface\AddOns`) — click **Browse...** if needed.
4. Click **`Update Both Addons from GitHub`** to install/update **ForeverGuide** and **GoblinPi**.

### 2. Connect to Live GoblinPi AH Prices (via Tailscale)
1. Install free **[Tailscale](https://tailscale.com/download)** and accept the private invite link from the host.
2. In **ForeverUpdater**, verify **GoblinPi URL** is set to `http://100.127.81.89:8000` (pre-filled automatically!) and click **Save**.
3. Click **`Sync Live AH Prices (PriceData.lua)`** (and optionally tick **Auto-sync every 30 min**).
4. Click **`Web UI`** anytime to browse the live GoblinPi Auction House dashboard in your browser!

### 3. In-Game Slash Commands
* **ForeverGuide:** `/fg` (toggle), `/fg gold` (Gold Farming guides), `/fg talents` (Talent Advisor), `/fg dung` (Dungeon Finder)
* **GoblinPi:** `/gp` (toggle), `/gp mail` (Mailbox) — or just talk to any Auctioneer!
