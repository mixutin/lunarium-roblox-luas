# Fisch roadmap - what we are building next

*Last updated: 2027-01-01 - living document, updated whenever a feature ships*

Everything on this page is aimed at one thing: **making a genuinely good Fisch script** - one you can leave running and trust. That means automating as much of the game as possible while keeping your account safe with hard locks, budget guards and zone-unlock checks. This roadmap lists what already works, what is actively being built next, and the bigger ideas after that.

> **Disclaimer:** Lunarium is for **educational purposes and learning only**. Use it at your own risk - we are not responsible for bans. Only use it on accounts you can afford to lose.

## Shipped in 1.9.0

These features are already live in the hub:

| Area | What works now |
| --- | --- |
| **Auto Fish** | Legit + Blatant presets, Auto Shake, cast power/delay, auto-equip rod, status pill with STOP |
| **Money Farm** | Living Garden, Castaway Cliffs and The Depths with session auto-sell, real C$/hour stats and keeps whatever rod you have equipped (pick Tryhard Rod for 10x money) |
| **Rods tab** | Rod of the Forgotten Fang, Heaven's Rod, Apollo's Song of Light, **Auto Tryhard Rod** (RoRed Parts 1-3, Keeper Warden chain, Sovereign First Ritual, Hasty + Cosmic Tryhard, Megalodon Hunt) |
| **Relic Farm** | Auto-buy Cosmic Relics with C$ (Kaito weekly 50k, Rare Goods Dealer 125 S$), loot Fallen Stars during Starfall, Starfall Totem use and Money Farm while waiting |
| **Teleports** | Teleport to players, **52 locations + 589 NPCs** with `antizone` zone-unlock check and safe ground raycasts |
| **Aurora Totem Hunter** | Finds the scatter Aurora Totem around the map, teleports, confirms the 500k C$ purchase, follows relocation, also buys Kaito weekly Aurora Totems (150k) |
| **Other tools** | Grandpa Horseshoe Crab ESP + harpoon, Nuke auto-balance, Forsaken Shores levers + TNT, New Years 2027 helpers (temporary) |

## Next up (next 2-3 updates)

### 1. Hunt Engine 2.0
- Generic hunt detection using fishing-zone names/abundance values and server announcements: **Megalodon, Ancient/Phantom Megalodon, Scylla, Kraken, Colossal Dragon, Livyatan, Bloop** and more.
- Automatic **boat travel to the red pool** with a saved safe shore/boat spot per hunt, not just a single saved spot.
- Auto rod/bait selection per hunt (weight limit, resilience, preferred bait), catch tracking and instant stop when the target fish is caught.
- **Disturbance farming mode**: fish Ancient Isle with a high-disturbance setup until a natural hunt triggers, then auto-switch into hunt mode.
- Hunt alert HUD with time remaining and which limited fish can spawn.

### 2. Weather & Totem Orchestrator
- Target conditions like **Aurora Borealis, Starfall, Eclipse, Night, Rain, Fog, Storm, Tidefall**.
- Auto-use the right totem from your bag only when the condition is not already active, with cooldowns and public-server-friendly toggles.
- Auto-use **Aurora Totem at Night**, track banked totems, and never waste one while Aurora is already up.
- Live weather/event badge with time left + **Discord webhook alerts** when rare weather or an event starts.

### 3. Bestiary & Target Fish Solver
- Read your live bestiary + fish library and compute the best **spot, rod, bait, time, weather and season** for any missing fish.
- One click "catch this fish": auto travel, equip, fish and stop when the entry is caught (notify or webhook when done).
- **Abundance tracker**: detect active abundance zones (`Abundance` values), find the nearest profitable/needed one, teleport and auto-fish it.
- Top 5 "easiest missing fish" suggestions on the dashboard.

### 4. Unified Shop Scanner + Budget Guard
- One scanner for **Kaito weekly, Daily Shop, Rare Goods Dealer, Glorp Shop, Shark Shop, Black Market events and event vendors**.
- Buy list rules with per-item price caps, max spend per hour/day, restock countdowns and "notify when in stock".
- **Dry-run mode** that previews every planned purchase with total cost before spending a single C$.
- Auto currency exchange (C$, Shady Scrip, Glorp Bux, Shark Tokens) only when a purchase actually needs it.

### 5. "Auto Everything" Goal Engine
- One toggle with profiles: **Money only**, **Level/XP**, **Rod collecting**, **Bestiary completion**, **Events**, or a custom priority queue.
- Account dashboard: rods owned/missing, bestiary %, zones discovered, Keeper Level, quest states, banked totems, relic counts.
- Automatic stuck detection: if no progress for N minutes, rescue, reset the cast/spot, or switch goals.
- Optional auto-rejoin to a private server and resume the queue after a disconnect.

## Planned

### 6. Full Keeper & Enchant Automation
- Keeper Warden loop to **Keeper Level 10**, all pillars (Exalted, Twisted, Limited, Quest), Keeperbound recharging and Sovereign fish turn-ins.
- **Enchant advisor**: best enchant per rod and per goal, with expected roll/Relic cost.
- Hard **rod/enchant locks** ("never touch this rod") and target presets with a protected primary enchant.
- Sovereign-enchant pillar combos, ritual planner and Relic budget simulator.
- **Totem Crafting automation**: start crafts, claim finished totems, use efficiency C$ upgrades and craft Megalodon / Starfall / other hunt totems automatically.

### 7. All Rod Quests
- Finish the **Planned rods**: **Onirifalx** (Nick's Charred Boot, Wrath Scylla + chessboard puzzle/boss, Shiny Sparkling Wrath Floppy), **Ruinous Oath** and **Verdant Oath**.
- Generic NPC dialog + quest-state engine so new quest chains are data entries instead of new code paths.
- Daily/weekly quest helpers: Angler requests, Kaito purchases, event quest chains.

### 8. Inventory, Storage & Economy Tools
- Keep/sell rule lists: protect favourites, Limited, quest items, relics and specific fish; auto-sell dupes and low value catches.
- Auto-store valuables in storage, auto-fill the Personal Aquarium, auto-open crates/bags/fish eggs with a value log.
- Net-worth tracker (C$, items, fish), purchase planner ("earn X for the next Aurora Totem") and historical earnings graphs.

### 9. More Teleports & Quality-of-Life
- Search box for the 589 NPCs and 52 locations directory, plus **favourite/pinned spots**.
- More verified safe spots for shops, caves, puzzles and underground areas.
- Searchable in-hub database: fish stats, price/kg, best spot/weather, rod recipes and relic sources.
- Config profiles/presets for AFK money, questing, hunting and relic farming.

### 10. Puzzle & Boss Helpers
- Automate the map puzzles: Ancient Archives fragments/altars, Solar Fragment (Eclipse), Atlantis, Northern Summit crystals, Forsaken Shores, Vertigo, Scylla chessboard and similar.
- Boss and minigame helpers with safe reset/retry loops.

## Ideas & research

- Trade helper and trade-value calculator for the Trade Plaza.
- Multi-sea support (First Sea / Second Sea differences).
- Mobile / console friendly compact layout and gamepad focus.
- Localization for the hub UI.
- Better stealth posture: smoother teleports, optional no-teleport walk/boat mode and per-feature "stay under the radar" presets.

## How to follow progress

Every shipped item lands in the [Fisch script docs](/fisch/) and the [changelog](/changelog/). Feature requests and votes are open on the [requests board](/board/).
