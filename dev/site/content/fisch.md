# Fisch Script

**Free Lunarium hub script for Fisch** — Auto Fish, Money Farm, Grandpa Horseshoe Crab ESP + harpoon automation, a dedicated Rods tab with Rod of the Forgotten Fang automation, Tryhard Rod automation, Heaven's Rod, Apollo's Song of Light / Sunshot, Nuke auto-balance (on by default), teleports and Forsaken Shores levers.

**PlaceId:** `16732694052` · **Version:** 1.9.0 · **Menu key:** `RightShift`

> **New Years 2027 update (Dec 31, 2026):** new Boomer questline, Countdown Caster rod, New Year Nessie and Firecracker bait. Step-by-step guide: [Fisch New Years 2027 update](/blog/fisch-new-years-2027/).

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

The hub detects Fisch and loads it automatically. Direct script: `games/fisch.lua`. Standalone Grandpa Horseshoe Crab ESP: `games/grandpa_horseshoe_esp.lua`.

## What's new in 1.9.0

- **Rods tab — Auto Tryhard Rod (RoRed's The True Tryhard):** automates RoRed's three quests at the Roslit Volcano exit.
  - **Talks to RoRed** for you: accepts Part 1 / Part 2 / Part 3, hands in finished parts and claims the **Tryhard Rod** (plus the Elite Chair boat, Tryhard title and Tryhard Chroma skin).
  - **Part 1 & Part 2 (Flimsy Rod streaks):** equips your **Flimsy Rod**, keeps your saved bait (or equips a fallback bait you own), sets **Auto Fish** to **Blatant (risky)** + **Auto shake** + **cast power 95** so every cast is a Perfect Cast and every catch a Perfect Catch, teleports to your **saved fishing spot** and fishes until the streak completes (10, then 25).
  - **Saved fishing spot (new):** the auto stores the exact **position and facing** you were at when you press **Set fishing spot to my current position** (saved to `lunarium_space_tryhard_spot.json`) and teleports back there in future sessions, including after respawns. The default is the tested Moosewood dock spot `(299.185, 135.093, 217.909)` facing `+Z`.
  - **Keeper Warden quests (unlocks the Cosmic pillar):** the Cosmic pillar at the Keepers Altar only rises at **Keeper Level 2**, so the auto runs the "Keepers Guidance" chain when needed: accepts **Check On Miners** from the Keeper Warden, talks to the 5 miners in the **Enchanted Crevice** (Evelyn, Harper, Colton, Asher, Caleb), catches **5 fish in the Enchanted Crevice** from a safe floor spot next to Evelyn (Auto Fish Blatant), hands both quests in (+50 and +100 Keeper XP) and accepts **First Ritual**. To complete **First Ritual** the auto offers an Enchant Relic, switches to a spare rod (e.g. Carbon Rod - the ritual turns the equipped rod Keeperbound, so the Flimsy Rod is left alone), holds a **Sovereign Relic** and interacts at the altar during a Power Burst at Night, then hands the ritual in to the Keeper Warden (+150 Keeper XP -> **Keeper Level 2**).
  - **Part 3 — Hasty + Tryhard enchanting:** the auto goes to the **Keepers Altar** under the Statue of Sovereignty and waits for **Night + a Power Burst**. It offers an Enchant Relic on the raised Enchant pillar (using the relic's inventory id from `SharedKeeperEnchant.FindOfferRelic`), holds an Enchant Relic in hand (`Backpack.equipItemByName`) and rolls `EnchantAltar/Interact` until the primary enchant is **Hasty** - as soon as Hasty shows it stops rolling primary enchants and never rerolls it. While waiting for a Power Burst it fishes the Enchanted Crevice from the safe spot next to Evelyn to build burst chance (**Fish Enchanted Crevice while waiting for Power Burst** toggle). After the First Ritual (which needs Night + Power Burst), the regular Hasty and Cosmic rolls only need **Night**. For the Cosmic secondary it stands on the altar pedestal, holds a **Cosmic Relic** and calls `EnchantAltar/Interact` - no pillar offering is needed for normal Cosmic use, and it never touches the Hasty primary. It repeats until the Cosmic secondary is **Tryhard** (1 of 7 Cosmic enchants).
  - **Part 3 — Megalodon Hunt:** once the Flimsy Rod is Hasty + Tryhard, it equips **Tryhard Worm** bait (100 come from RoRed when Part 3 starts), uses a **Megalodon Hunt Totem** at the saved Megalodon spot when no hunt is active, and fishes the red hunt pool behind Ancient Isle with Auto Fish Blatant.
  - New toggles: **Auto Tryhard Rod (RoRed's 3 quests)**, **Teleport to my saved fishing spot**, **Auto enchant Flimsy Rod (Hasty + Tryhard)**, **Use a Megalodon Hunt Totem if needed**, **Fish Enchanted Crevice while waiting for Power Burst**; buttons **Set fishing spot to my current position** and **Set Megalodon spot to my current position**; live **Status**, **Progress** and **Fishing spot** paragraphs.
  - API: `StartTryhard()`, `StopTryhard()`, `RefreshTryhard()`, `SetTryhardSpot()`, `SetTryhardHuntSpot()`, `Tryhard`.
- **Rods tab - Relic Farm (Cosmic, Enchant + Exalted):** **Auto Relic Farm** buys Cosmic Relics with C$ from **Kaito's weekly shop** (50,000 C$) and the **Rare Goods Dealer** at the Shady Bazaar (125 S$ = 12,500,000 C$, exchanging 100,000 C$ = 1 Shady Scrip), loots **Fallen Stars** during Starfall (teleports to `MeteorItem` / `MeteorCrater` objects and fires their prompts), uses a **Starfall Totem** if owned and runs **Money Farm (Living Garden)** while waiting so the session earns C$ for the next relic. Stops after the selected number of new Cosmic Relics (slider 1-10). Buttons **Buy Cosmic Relics now (uses C$)** and **Loot Fallen Stars now**; Status and Relics paragraphs. API: `StartRelicFarm()`, `StopRelicFarm()`, `BuyCosmicRelics()`, `LootFallenStars()`, `RelicFarm`.
- **Planned rods:** **Onirifalx** (Nick's Charred Boot, Wrath Scylla and Shiny Sparkling Wrath Floppy quests, including the chessboard statue puzzle and Scylla boss fight) was added to the **Planned rods** list alongside Verdant Oath and Ruinous Oath.

## What's new in 1.8.0

- **New Years tab — Auto Catch New Year Nessie:** fishes for the limited New Year Nessie until one is caught. It checks the event is active, turns in Boomer's final **Light It Up** quest if it is ready (including clicking the **"I saw it."** dialogue option to claim Countdown Caster), equips Truffle Worm bait when owned, fishes at Moosewood Docks with Auto Fish Blatant + Auto shake, tracks the Celebration buff and stops/restores your settings when Nessie is caught.
- Live **Nessie hunt** line shows time of day, equipped bait, Truffle Worm count, session catches/casts, Celebration multipliers and Bestiary state; HUD badge **NESSIE** and STOP support.
- API: `StartNessieHunt()`, `StopNessieHunt()`, `Nessie`.
- **Temporary event feature:** the whole **New Years** tab (Auto Tube Hunt and Auto Catch New Year Nessie) exists only for the New Years 2027 event and is scheduled to be removed after **January 9, 2027 17:00 UTC**. The removal checklist is saved in the [blog guide](/blog/fisch-new-years-2027/#temporary-event-features-removal-checklist).

## What's new in 1.7.0

- **New Years tab — Auto Tube Hunt:** completes **Tube Hunt** (Boomer's second New Years 2027 quest) automatically. It reads the quest state, skips tubes you already picked up, teleports to each remaining Launch Tube around Moosewood, fires the **Pick up** prompt, waits for the counter to tick, then returns to Boomer and talks to him to hand in. Completing Tube Hunt starts **A Splash of Color**.
- **Hand in to Boomer after 6/6** toggle (on by default); active automation never auto-starts from a saved config.
- **Launch Tube locations** listed in the tab and in the [blog guide](/blog/fisch-new-years-2027/#tube-hunt-all-6-launch-tube-locations): `(436, 148, 204)`, `(504, 148, 290)`, `(606, 161, 257)`, `(402, 132, 332)`, `(582, 161, 206)` and `(462, 149, 254)`.
- Live-tested from 1/6 to 6/6 plus Boomer hand-in on the real game: Tube Hunt complete, next quest active.
- API: `StartTubeHunt()`, `StopTubeHunt()`, `RefreshTubeHunt()`, `NewYears`.

## What's new in 1.6.0

- **Wider menu:** 760×580 instead of 620×540, and tabs now sit in a **horizontally scrollable top bar** below the title bar (scrollbar, mouse drag and `<` `>` arrow buttons) instead of a left sidebar.
- **Rods tab:** all rod content is grouped together — Rod of the Forgotten Fang auto-get, Auto-equip rod, Heaven's Rod, Apollo's Song of Light / Sunshot and a planned-rods note.
- **Rod of the Forgotten Fang auto-get:** fishes the Ancient Isle ocean spot for **Meg's Fang ×2** and **Meg's Spine ×2**, checks your **Lunar Thread** and coins, then teleports to the Ancient Archives Rod Crafting anvil, selects the recipe and presses Craft. Stops as soon as the rod is in your inventory. Includes **Go to Ancient Isle fishing spot** and **Open crafting bench** buttons.
- **Nuke tab — Auto-balance Nuke minigame (ON by default):** watches `PlayerGui.NukeMinigame` and keeps the pointer centred with Q/E taps for the full 10-second timer. Works for Nuke, Atomic, Cursed, Love, Shady and Northstar Nuke. Status shows live pointer angle, seconds left and press count.
- **Overview** tab selected automatically on launch.

## All features

### Auto Fish
- Equips a rod, casts, plays the fishing minigame and reels in one fish after another.
- **Legit** preset plays the minigame; **Blatant (risky)** finishes it instantly.
- Auto-equip rod, cast power, cast delay, auto shake (LureShake) and humanized timing.
- On-screen status pill with STOP button.

### Money Farm
- Methods: **Living Garden**, **Castaway Cliffs** and **The Depths** (Living Garden pays far more).
- Teleports to a tested shore spot, pops owned luck totems (Northstar Borealis, Clearcast) if enabled, fishes and auto-sells.
- **Session-only auto-sell:** sells only fish caught during the farm session (including rare/expensive catches such as Petal Ray, Orchid Anglerfish, Garden Crab and Flower Guardian); fish already in your inventory are never touched. Last catch is flushed when stopping.
- Real C$ stats: earned, **rolling 60-second C$/hour**, sales, catches, average per catch and session time.

### Rods tab
- **Rod of the Forgotten Fang:** full auto-get described above. Recipe costs 500,000 C$, requires level 450, gives the Tidal mutation passive and a chance to summon a Meg after 3 perfect catches.
- **Tryhard Rod (RoRed's The True Tryhard, new in 1.9.0):** full auto-get described above — RoRed dialogs, Flimsy Rod perfect streaks at your saved spot, Hasty + Tryhard enchanting at the Keepers Altar and a Megalodon Hunt with Tryhard Worm bait.
- **Auto-equip rod:** moved here from Auto Fish.
- **Heaven's Rod:** full Northern Summit crystal puzzle automation — Blue crystal pickaxe, Green NPC, Yellow Avalanche Totem, Red crystal buttons, shard placement, oxygen refills and buying the rod.
- **Apollo's Song of Light (Wrath of Olympus 2nd floor):** instruments, mirrors, Solar Chorus tablets, Helios Sunray hunt, Apollo boss and auto-buy **Apollo's Sunshot (17,500,000 C$)**.
- **Planned rods:** **Onirifalx** (Nick's three quests in The Depths — Charred Boot, Wrath Scylla with the Scylla boss fight, Shiny Sparkling Wrath Floppy), Verdant Oath and Ruinous Oath automation are on the list for later.

### Nuke tab
- **Auto-balance Nuke minigame** toggle, **on by default** (the only automation default-on; it only reacts when a Nuke minigame actually starts).
- Live status: pointer angle, seconds left, presses. Help explains the pointer drift and 10-second survival timer.

### Grandpa Horseshoe Crab ESP + Harpoon
- ESP: boxes, fill, name + rarity, distance, tracers, 3D highlight (chams), off-screen arrows, range tint (green when inside harpoon range), auto-detect owned harpoon range, color, text size, max distance, nearest-only filter and spawn alerts.
- Harpoon loadout: best owned harpoon detection, auto-equip highest-range gun.
- Grandpa Horseshoe Crab automation: auto-catch, teleport style, humanized timing, minigame auto-play, cooldowns and stats.

### Teleport & Forsaken Shores
- Teleport next to other players with optional zone unlock check (`antizone` message for locked zones).
- **Teleport to Locations & NPCs:** a directory of **52 locations** (islands, caves, landmarks and shops) and **589 NPCs** scraped from the Fisch wiki. Pick one from the Location or NPC dropdown and press the teleport button. The same zone unlock check applies: if the target is in a zone you have not discovered, the teleport is blocked and the status says **antizone**. Teleports drop you on the nearest safe ground (raycast) and skip water. API: `TeleportToLocation(name)`, `TeleportToNpc(name)`, `Locations`, `Npcs`.
- **Aurora Totem Hunter:** **Auto-find & buy Aurora Totems around the map** scans the world's interactables for the scatter **Aurora Totem**, checks the zone is unlocked (otherwise `antizone` blocks it), teleports to it, fires its `View [500,000 C$]` prompt and confirms the purchase, then follows it to its next location. It also buys Aurora Totems from **Kaito's weekly shop** (150,000 C$ each) when in stock, and stops after the selected number of new Aurora Totems or when C$ runs out. Toggles: **Auto-find & buy Aurora Totems around the map** (active, never saved), **Buy Aurora Totems from Kaito's weekly shop too**; slider **Stop after this many new Aurora Totems** (1-25); button **Find & buy Aurora Totem now**. API: `StartAuroraHunt()`, `StopAuroraHunt()`, `BuyAuroraTotemNow()`, `Aurora`.
- Forsaken Shores: auto-pull only the levers you still need, grab the TNT when the vault opens, return you, plus lever ESP.

### New Years 2027 — Tube Hunt (temporary, removed after January 9, 2027)
- **Auto Tube Hunt (find all 6 + hand in)** toggle in the **New Years** tab. Requires **Tube Hunt** to be active; if the quest is not started or already complete, the toggle switches itself back off and tells you why.
- Teleports to each uncollected Launch Tube in Moosewood, waits for the map to stream in, fires its **Pick up** prompt and checks the quest objective (`1-1` to `1-6`) before moving on. The HUD shows **TUBES** with live status and the STOP button also stops this automation.
- After 6/6 it teleports to Boomer in Moosewood and talks to him to finish Tube Hunt (optional **Hand in to Boomer after 6/6** toggle, on by default).
- **Status** and **Tube Hunt progress** paragraphs plus a **Refresh Tube Hunt status** button; the tab lists all six Launch Tube coordinates under **Launch Tube locations**.

### New Years 2027 — Auto Catch New Year Nessie (temporary, removed after January 9, 2027)
- **Auto Catch New Year Nessie** toggle in the **New Years** tab. Requires Boomer's Big Show to be finished (or ready to turn in). If **Light It Up** is `Finished`, the automation teleports to Boomer, fires **Talk** and clicks the **"I saw it."** dialog option to claim Countdown Caster and unlock Nessie.
- **Equip Truffle Worm bait if owned** toggle (on by default): equips Truffle Worm through `RE/Bait/Equip` if your bait count is above 0 and restores your previous bait when the hunt stops.
- Teleports to Moosewood Docks `(305, 136, 216.5)` looking west, resets any stuck cast and runs Auto Fish with **Blatant (risky)** + **Auto shake** + auto-equip, cast delay 0.3. Stops and restores your old settings when **New Year Nessie** is caught (or when Auto Fish is stopped).
- Tracks catches with `fishStats.lastFish` and the Bestiary entry for New Year Nessie. Live **Status** and **Nessie hunt** paragraphs, HUD badge **NESSIE**; STOP button stops it. Event-inactive or unfinished-quest states switch the toggle back off with a notification.

### Settings & API
- Menu keybind, auto-saved config (`knifeforanimals`-style per-game config in `WindUI/lunarium/config/default.json`), save/reload/reset, Unload.
- API: `getgenv().LunariumSpace` exposes `StartFish/StopFish/ToggleFish`, `StartMoneyFarm(method)/StopMoneyFarm`, `StartHeaven/StopHeaven`, `StartApollo/StopApollo`, `StartForgottenFang/StopForgottenFang`, `OpenForgottenFangBench`, `TeleportToForgottenFangSpot`, `StartTryhard/StopTryhard/RefreshTryhard`, `SetTryhardSpot/SetTryhardHuntSpot`, `StartTubeHunt/StopTubeHunt/RefreshTubeHunt`, `StartNessieHunt/StopNessieHunt`, `TeleportTo`, `Config`, `Fang`, `Nuke`, `Tryhard`, `NewYears`, `Nessie`, `MoneyFarm`, `Apollo`, `Window`, `Unload`.

## FAQ

### How do I get the Rod of the Forgotten Fang?

Turn on **Auto-get Rod of the Forgotten Fang** in the Rods tab (or call `getgenv().LunariumSpace.StartForgottenFang()`). The script fishes the Ancient Isle ocean for Meg's Fang ×2 and Meg's Spine ×2 using the Auto Fish Blatant loop, counts any Lunar Thread and materials you already own, then crafts at the Ancient Archives when you have 500,000 C$. Use **Open crafting bench** if you want to open and select the recipe yourself.

### How do I get the Tryhard Rod?

Stand where you want to fish (for example the Moosewood dock), face the water and press **Rods -> Tryhard Rod -> Set fishing spot to my current position**. Then turn on **Auto Tryhard Rod (RoRed's 3 quests)** (or call `getgenv().LunariumSpace.StartTryhard()`). It talks to RoRed, fishes Part 1 (10 Perfect Catches in a row) and Part 2 (25 Perfect Casts + Catches in a row) with the Flimsy Rod using Auto Fish Blatant at your saved spot. For Part 3 it enchants the Flimsy Rod with **Hasty** (Enchant Relic, Enchant pillar) and **Tryhard** (Cosmic Relic, Cosmic pillar — requires **Keeper Level 2** from the Keeper Warden's quests) at the Keepers Altar during Night + a Power Burst, then uses a Megalodon Hunt Totem at your saved Megalodon spot (stand on the Ancient Isle shore facing the red hunt pool behind the island) and fishes with **Tryhard Worm** bait until the Megalodon is caught. If you are below Keeper Level 2 the status line tells you and the auto stops until you level up.

### Does Nuke auto-balance start turned on?

Yes — the Nuke tab option defaults to on as requested. It is a passive guard: it does nothing until the Nuke minigame starts, then keeps the pointer centred with Q/E until the 10-second timer finishes.

### How do I complete Tube Hunt automatically?

Open the **New Years** tab and turn on **Auto Tube Hunt (find all 6 + hand in)** (or call `getgenv().LunariumSpace.StartTubeHunt()`). It picks up all remaining Launch Tubes around Moosewood and hands the quest in to Boomer. See the [New Years 2027 guide](/blog/fisch-new-years-2027/#tube-hunt-all-6-launch-tube-locations) for all six coordinates.

### How do I auto catch New Year Nessie?

Finish Boomer's Big Show through **Light It Up** (if the final quest is ready to turn in, the auto claims it from Boomer with the "I saw it." dialog option), then turn on **New Years -> New Year Nessie (Auto Catch)** or call `getgenv().LunariumSpace.StartNessieHunt()`. It equips Truffle Worm when owned, fishes at Moosewood Docks with Auto Fish Blatant + Auto shake, shows the Celebration buff and stops when Nessie is caught. This is a temporary New Years 2027 feature and will be removed after the event. See the [blog guide](/blog/fisch-new-years-2027/#auto-catch-new-year-nessie-in-the-lunarium-fisch-hub-v180).

### Is the Fisch script free?

Yes, free and open source under the **0BSD license**. You are free to copy the script or its features into your own work. See [Disclaimer](/disclaimer/).
