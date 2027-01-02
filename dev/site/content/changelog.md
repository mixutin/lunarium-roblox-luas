# Changelog

All notable changes to Lunarium. The canonical file is [`CHANGELOG.md`](https://github.com/mixutin/lunarium-roblox-luas/blob/main/CHANGELOG.md) in the repository.

## 2027-01-02

### Bee Swarm Simulator 1.0.0 - Auto Claim Hive
- **New game:** Bee Swarm Simulator (`PlaceId 1537690962`) added to `hub.lua` (hub version 1.13.0) with [`games/beeswarm.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/beeswarm.lua).
- **Auto Claim Hive (only feature for now):** scans `workspace.Honeycombs` Hive1 - Hive6 and `workspace.HivePlatforms`. A hive is free when its `Owner` value and its platform's `PlayerRef` value are empty. The script picks the nearest free hive, moves your character to the hive's own `SpawnPos` (the server checks you are standing at the platform), then fires the game's own `Events.ClaimHive:FireServer(hiveID)` - the same request the game's Claim Hive button sends.
- **Smart handling:** if you already own a hive it tells you which one and switches the toggle off; if all 6 hives are taken it keeps watching and claims the first one that frees up; claims are verified by watching the hive's `Owner` value, failed or stolen hives are skipped for 6 seconds.
- **Live readout:** Overview and Hive tabs show every hive in the server with its owner (or free), your hive, unclaimed count and session claims.
- **Docs:** new [Bee Swarm Simulator script page](https://mixutin.github.io/lunarium-roblox-luas/beeswarm/), README row and changelog entry.

### Flashpoint 1.0.0 - full autofarm + balanced auto skill point spending
- **New game:** Flashpoint (`PlaceId 13796645198`) added to `hub.lua` (hub version 1.12.0) with [`games/flashpoint.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/flashpoint.lua).
- **Auto Farm:** watches `workspace.NPCs` and defeats every mission NPC. Client-side crime NPCs (Crime Scenes) are taken down locally (their death triggers the game's own mission kill report -> Cash, EXP, level ups). Server-owned enemies (Thug, Sniper, Runner, Speed Dampen, ...) get the game's own punch request (`Events["Glimmer;Cedar"] { Action = "Punch", Target = npc }`) at a configurable pace while the script keeps you next to them.
- **Auto claim daily & weekly quests:** reads `PlayerData.QuestsSnapshot` and fires `Events.ClaimQuestRewards(category, index)` for every completed unclaimed Daily / Weekly quest.
- **Auto redeem daily reward:** fires `Events.RedeemDailyReward` and reports when the login streak goes up.
- **Auto spend skill points (balanced):** converts Skillpoints to tokens with the game's `SkillTokens` ratio (Grouped Skill Points on = 3 per token, off = 1) and spends one token at a time on the lowest enabled upgrade via `Events.BuyUpgrade("Upgrade", name, 1)`, so Health / Damage / Speed / Boost Duration / Boost Speed / Flashtime Speed stay balanced (max 50, each can be toggled).
- **Auto spend rebirth tokens (balanced):** same logic for `RebirthUpgrades` with `Events.BuyUpgrade("RebirthUpgrade", name, 1)` and automatic skipping of upgrades the server refuses.
- **Docs:** new [Flashpoint script page](https://mixutin.github.io/lunarium-roblox-luas/flashpoint/), README row and changelog entry.

## 2027-01-02

### Ascendia Online 1.1.0 - auto minibosses and auto dodge (teleport out of attacks and back in)
- **Auto minibosses:** the hourly miniboss quests (Miniboss: Lazy, Mossback Elder / Kodo, Butcher, Moonfang, Tyrant, Vorgath...) are now offered to Auto Quests through `Quests.MinibossOffers(Quests.MinibossHour(now), boardId)` on every board on your floor (taken check uses `Taken[id] == -hour`). New **Auto minibosses** toggle (on by default). The Quest picker now lists all 18 enabled miniboss quests too (marked `[BOSS]`, searchable with "miniboss"), 172 quests in total.
- **Boss-friendly farming:** mob health is tracked so the "mob stuck timeout" does not interrupt a tanky miniboss that is losing HP (Kodo / Moonfang / Butcher have ~2200 HP). Auto Quests keeps farming a miniboss until it dies, then opens the chest like any other quest.
- **Auto dodge:** reads the game's red attack rings (`workspace.AttackRings` parts named `AttackRing`). When a ring is under you it teleports you to a safe ground point outside every ring, keeps all quest/chest teleports paused until the attack has landed (all rings gone + 0.25 s), then Auto Quests teleports you back to the mob to keep attacking. Falls back to the game's own dodge button if no safe spot is found. New **Auto dodge attacks** and **Teleport out of attacks** toggles in the Quests tab (Auto dodge section) plus `api.StartAutoDodge()` / `api.StopAutoDodge()`.
- **Docs:** script page and [decompilation notes](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/ascendia/) updated with the Dodge request / i-frames and AttackRing telegraph internals.

## 2027-01-02

### Ascendia Online 1.0.0 - new game hub script (Auto Quests, quest picker, chests, teleports) + decompilation notes
- **New game:** Ascendia Online (`PlaceId 99739404483021`) added to `hub.lua` (hub version 1.11.0) with [`games/ascendia.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/ascendia.lua).
- **Auto Quests:** takes the quests you picked from the quest boards on your floor (`Quests` NetRay request, `Action = "Take"`), teleports next to the mobs for each active quest in `Workspace.Alive.Mobs`, lets the game's own combat defeat them, and repeats. It skips quests already taken in the current 15-minute board window and checks every board on your floor for your picked quests.
- **Quest picker:** searchable list of every repeatable Defeat quest in the game (154 quests across floors 1-3, tiers F/C/B/A/S). Search by quest name, mob, tier or floor; toggle the quests to farm; picks are saved in the config. Quests offered on a board right now are marked "ON A BOARD NOW".
- **Uses the game's own Auto M1 + Auto skills:** flips the official `AutoM1` / `AutoSkills` settings through the game's Settings controller while farming (AutoFarm controller then draws the weapon, faces mobs, swings and casts skills) and restores your previous values when stopped. Mob stuck timeout re-positions next to a mob that isn't dying.
- **Auto open chests:** finds your own unopened chests in `Workspace.QuestChests` (quest rewards and drops), teleports next to them and opens them with the `QuestChest` request (`{ Id = ChestId }`).
- **Teleport tab:** one-click teleports to NPCs (Lazy Dave, Town Merchant, Blacksmith, Sea Merchant), quest boards (Town Square, The Beach, The High Plateau) and beacons (Town, Beach, Plateau).
- **Docs + decompilation:** new [Ascendia Online script page](https://mixutin.github.io/lunarium-roblox-luas/ascendia/) and full [Ascendia Online technical notes](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/ascendia/) (1,880 client scripts mapped, NetRay request protocol, Quests/QuestChest/Settings/WeaponRequest payloads, offer RNG, chests, AutoFarm, mobs, NPC locations).

## 2027-01-02

### Counter Duels 1.3.1 - ranked bot duel support
- **Ranked fix:** ranked matches fill empty slots with `TrainingBot` models under `Workspace.Arenas.<MatchId>` instead of real players, so ESP, silent aim, auto shoot and kill effects found no targets. The enemy list now also scans the current arena for hostile `TrainingBot` models (`BotTeam` differs from your team), with their `BotNames` / `BotFaces` name.
- Kill effects also track bots by `LookUserId` and name.

### Counter Duels 1.3.0 - Semi Legit preset (silent aim + ESP) and work-in-progress blog post
- **Semi Legit Preset:** middle ground between Legit and HvH: ESP (box, name tag + background, distance, health, head dot, no chams/particles) and silent aim (FOV 120, 400 studs, Head, visibility check, no FOV circle) with recoil control, no flash and kill effects. No auto shoot, spinbot, pitch down or third person.
- Button added to the Configs tab and Overview quick actions; API `api.SemiLegitPreset()`.
- New blog post: [Counter Duels: building an HvH-style hub script (work in progress)](/blog/counter-duels/). The Counter Duels page now notes the script is a work in progress.

### Counter Duels 1.2.0 - Legit preset, Configs tab, visual options, night mode and kill effects
- **Legit Preset:** subtle setup - ESP (box, name tag + background, distance, health, head dot), small 50px silent aim with Head + visibility check and no FOV circle, recoil control, no flash and kill effects (no auto shoot, spinbot, pitch down or third person).
- **Configs tab:** new top tab with HvH Preset, Legit Preset, config file info, Save config now, Reload saved config and Reset to defaults.
- **Custom colours:** colour pickers for ESP overlay, name tag, chams, floating particles and kill effects (all saved with the config).
- **Name tags + chams + particles:** name tag background toggle, chams now highlight the game's drawn body model (`Bodies.drawn`) with fill opacity and outline transparency sliders, and floating particles orbiting enemy boxes with adjustable colour and count.
- **Night mode:** darkens the map with dim blue ambient lighting, night clock, lower brightness/exposure and a blue colour correction; restores original lighting when off or on unload.
- **Kill effects:** observes the game's `Remotes.Kill` event and plays a KILL / HEADSHOT popup with the victim's name, particle burst, shockwave rings and lightning; style dropdown (All / Burst / Shockwave / Lightning) and colour picker.
- **Spinbot movement fix:** movement input is counter-rotated using the exact yaw of each consumed movement command (spin/camera yaw queue), fixing walking the wrong way / freezing in place while spinning.
- Page: [Counter Duels](/counterduels/).

### Counter Duels 1.1.0 - new game hub script (HvH style)
- **New game:** Counter Duels (`PlaceId 132370404543881`) added to `hub.lua` (hub version 1.10.0) with `games/counterduels.lua`.
- **Player ESP:** boxes, box fill, names, distance, health bar, head marker, tracers and 3D highlight chams using the game's `Bodies` module so boxes sit on the real drawn enemy bodies.
- **Silent aim:** wraps the game's `Weapon.stepFire(focus, lookVector)` to redirect shots to the best enemy inside an FOV circle (Head / Torso / Closest), with visibility check and FOV circle.
- **Auto shoot (visible only):** fires only when a visible enemy is inside the auto shoot circle (line-of-sight raycast).
- **HvH Preset:** one click turns on ESP, silent aim, auto shoot, recoil control, third person, spinbot, pitch down and no flash.
- **Recoil control, third person, spinbot + pitch down anti-aim, no flash**, config save/load/reset/unload, docs page and README entry.

## 2027-01-01

### Fisch 1.9.0 - Auto Tryhard Rod, saved fishing spot + Onirifalx planned
- **Tryhard Rod Auto Fish fix:** Auto Fish auto-equip now follows your selected rod (`Stats.rod`, e.g. Tryhard Rod) instead of alphabetical/Maelstrom, and the fish loop unsticks the Tryhard Rod reel state (8 -> 3) after each catch so it keeps casting. Cast rejects retry faster (0.4s). Live test at the Living Garden Leafscale Lemon Shark spot caught Leafscale Lemon Shark, Orchid Anglerfish etc. with Tryhard Rod.
- **Money Farm Living Garden spot updated** to the user's Leafscale Lemon Shark spot at `(-2468.86, -316.672, -2908.448)` looking `(-2465.25, -316.672, -2899.12)`. Money Farm no longer auto-equips a rod when you toggle Living Garden - equip Tryhard Rod (10x Tryhard mutation money) or any rod you like and it stays equipped.
- Published the [Fisch roadmap](/fisch/roadmap/): shipped 1.9.0 features plus the planned Hunt Engine 2.0, Weather & Totem Orchestrator, Bestiary solver, Shop Scanner, Auto Everything goal engine, Keeper/enchant automation and more.
- **Rods tab - Relic Farm (Cosmic, Enchant + Exalted):** `StartRelicFarm()` buys Cosmic Relics with C$ from Kaito's weekly shop (50,000 C$) and the Rare Goods Dealer (125 S$ = 12,500,000 C$ via 100,000 C$ = 1 Shady Scrip), loots Fallen Stars during Starfall, uses a Starfall Totem if owned, runs Money Farm (Living Garden) while waiting and stops after N new Cosmic Relics. API `StartRelicFarm()`, `StopRelicFarm()`, `BuyCosmicRelics()`, `LootFallenStars()`, `RelicFarm`.
- **Teleport tab - Teleport to Locations & NPCs:** dropdowns with 52 locations and 589 NPCs from the Fisch wiki plus teleport buttons. Locked zones are blocked with `antizone` using the discovered-zone check; water is skipped via ground raycasts. API `TeleportToLocation(name)`, `TeleportToNpc(name)`.
- **Teleport tab - Aurora Totem Hunter:** auto-finds the scatter Aurora Totem around the map, checks the zone is unlocked (`antizone` otherwise), teleports to it, fires its `View [500,000 C$]` prompt and confirms the purchase, follows it to its next location, and also buys Aurora Totems from Kaito's weekly shop (150,000 C$ each). Slider for how many new Aurora Totems to buy; API `StartAuroraHunt()`, `StopAuroraHunt()`, `BuyAuroraTotemNow()`.
- **Tryhard fixes:** First Ritual uses a Sovereign Relic on a spare rod, Hasty is never rerolled away once rolled, Cosmic secondary holds a Cosmic Relic directly at the altar (no pillar offering), Money Farm no longer switches your rod (your chosen rod stays equipped, e.g. Tryhard Rod), Megalodon Hunt Totem + hunt pool detection works.
- New **Rods -> Tryhard Rod - RoRed's Quests** automation: talks to RoRed, accepts / hands in **The True Tryhard** Parts 1-3 and claims the **Tryhard Rod**. Parts 1 & 2 fish the 10 / 25 Flimsy Rod perfect streaks with Auto Fish Blatant at your **saved fishing spot** and stop when the objective completes.
- **Keeper Warden "Keepers Guidance" chain automation** unlocks the Cosmic pillar: Check On Miners (talk to the 5 miners in the Enchanted Crevice), catch 5 Enchanted Crevice fish from the safe floor spot next to Evelyn, hand in (+50 and +100 Keeper XP) and accept First Ritual. The **First Ritual** is completed with the **Sovereign Relic** from the Crevice Power reward: during Night + a Power Burst the auto offers an Enchant Relic, switches to a spare rod (so the Flimsy Rod is not turned Keeperbound), holds the Sovereign Relic with `Backpack.equipItemByName` and interacts at the altar, then hands the ritual in (+150 Keeper XP -> **Keeper Level 2**). While waiting for a Power Burst it fishes the Enchanted Crevice from the safe spot to build burst chance (**Fish Enchanted Crevice while waiting for Power Burst** toggle). At the altar it offers relics using `SharedKeeperEnchant.FindOfferRelic` (inventory id), handles the first-enchant confirmation prompt, rolls Enchant Relics until **Hasty** - stopping immediately so Hasty is never rerolled - then rolls Cosmic Relics until the secondary is **Tryhard** (1/7).
- Part 3 then fishes a **Megalodon Hunt** with **Tryhard Worm** bait using a Megalodon Hunt Totem at the saved Megalodon spot.
- **Saved fishing spot:** press **Set fishing spot to my current position** to save your position + facing (persisted to `lunarium_space_tryhard_spot.json`); the auto teleports back there in future runs. Default is the tested Moosewood dock spot `(299.185, 135.093, 217.909)`.
- Toggles: Auto Tryhard Rod (active, never saved/auto-started), Teleport to my saved fishing spot, Auto enchant Flimsy Rod, Use a Megalodon Hunt Totem, Fish Enchanted Crevice while waiting for Power Burst. Buttons for both saved spots; Status / Progress / Fishing spot paragraphs. API `StartTryhard()`, `StopTryhard()`, `RefreshTryhard()`, `SetTryhardSpot()`, `SetTryhardHuntSpot()`, `Tryhard`.
- **Onirifalx** (Nick's Charred Boot, Wrath Scylla with the Scylla boss fight, Shiny Sparkling Wrath Floppy) added to **Planned rods** with Verdant Oath and Ruinous Oath.
- Fixed a teleport loop while waiting for a Power Burst: the altar-stand teleport check now only runs while a burst is active, so the auto stays fishing at the Enchanted Crevice spot instead of bouncing between the crevice and the altar.
- Enchanted Crevice power-burst fishing can use your best owned rod (the rod equipped when you started, or Seraphic Rod / No-Life Rod / Heaven's Rod / Zeus Rod etc.) instead of the Flimsy Rod, then switches back to the Flimsy Rod when a Power Burst starts so the altar enchants the right rod.
- Docs updated: [Fisch script](/fisch/).

### Knife For Animals 1.1.0 - auto-sell bad pets from inventory to clear space
- **Auto-sell bad pets from inventory** now runs continuously in the Full AFK Loop: starts at **55%** full, sells lowest-`IncomePerSecond` pets down to **35%** (configurable sliders), skips favorites and Gift Egg / Limited pets, batches 200 per `SellInventoryItems` call, and clears space immediately when **`BackpackFull`** blocks throwing during the catch phase.
- Added **Sell bad pets now** button in Auto Farm -> Catch Options, `api.SellBadPets()`, and AFK status sale feedback. Fixes being stuck with a full backpack and unable to throw.
- Docs updated: [Knife For Animals script](/knifeforanimals/).

### Fisch 1.8.0 - Auto Catch New Year Nessie (temporary New Years 2027 feature)
- Added **New Years -> New Year Nessie (Auto Catch)**: claims Boomer's final **Light It Up** turn-in (including the **"I saw it."** dialog option) to get Countdown Caster and unlock Nessie, equips Truffle Worm when owned, fishes at Moosewood Docks with Auto Fish Blatant + Auto shake, tracks the Celebration buff and stops/restores settings when New Year Nessie is caught.
- HUD badge **NESSIE**, STOP/Unload support, API `StartNessieHunt()`, `StopNessieHunt()`, `Nessie`. Active toggle never saved or auto-started; saved **Equip Truffle Worm bait if owned** toggle defaults on.
- **Temporary event feature:** the whole **New Years** tab (Auto Tube Hunt + Auto Catch New Year Nessie) must be removed after the event ends on **January 9, 2027 at 17:00 UTC**. The [blog guide](/blog/fisch-new-years-2027/#temporary-event-features-removal-checklist) saves the full removal checklist; technical notes updated with the [Nessie and turn-in internals](/dev/decompiled/fisch/#new-years-2027-update-dec-31-2026-dump).

## 2026-12-31

### Fisch 1.7.0 - New Years Auto Tube Hunt + blog Launch Tube locations
- New **New Years** tab in the Fisch hub: **Auto Tube Hunt (find all 6 + hand in)**. Reads Tube Hunt via `QuestShared`, skips collected tubes, teleports to each remaining Launch Tube around Moosewood, fires **Pick up**, then returns to Boomer and talks to him to hand in. Active toggle is never saved or auto-started; **Hand in to Boomer after 6/6** is on by default.
- HUD **TUBES** badge + STOP button integration; API `StartTubeHunt()`, `StopTubeHunt()`, `RefreshTubeHunt()`, `NewYears`.
- Live-tested from 1/6 to 6/6 and Boomer hand-in: Tube Hunt complete, **A Splash of Color** active.
- Blog guide now lists [all 6 Launch Tube locations](/blog/fisch-new-years-2027/#tube-hunt-all-6-launch-tube-locations) and explains Auto Tube Hunt; technical notes updated with the [Tube Hunt map](/dev/decompiled/fisch/#new-years-2027-update-dec-31-2026-dump).

### Fisch New Years 2027 update guide (blog)
- New blog section and first post in our Fisch New Years 2027 series: [how to get the Gunpowder Pouch, Fuse Spool and Shell Casings](/blog/fisch-new-years-2027/) for Boomer's **The Workshop Accident** quest.
- Built from the Dec 31, 2026 Fisch dump (4,667 decompiled scripts) and verified live: fishing areas and coordinates for Roslit Bay, Sunstone Island and Terrapin Island, the full 7-quest Boomer questline and rewards, Countdown Caster, New Year Nessie, Firecracker bait, Boomer's fireworks shop, New Years Exclusives spin table, Message in a Bottle and event dates.
- Added the raw New Years 2027 dump notes to the [Fisch technical notes](/dev/decompiled/fisch/#new-years-2027-update-dec-31-2026-dump).

### Snipe For Anime 1.0.1 + hub 1.8.1 - WindUI hover / click fix
- Fixed WindUI buttons and toggles being tilted off screen on hover and shrunken on click by the game's `UIJuice` module. WindUI buttons are marked `NoJuice` + `NoTilt` before `UIJuice` attaches, `JuiceScale` / `JuiceGlint` artifacts are removed and new descendants are guarded.

### Snipe For Anime 1.0.0 - new game + hub 1.8.0
- Added `games/snipeforanime.lua` (PlaceId `119411665146303`) and registered it in `hub.lua` (hub v1.8.0). Docs: [Snipe For Anime script](/snipeforanime/) and [technical notes](/dev/decompiled/snipeforanime/).
- **Auto Snipe:** invokes the game's `Shoot` remote for the best reachable wanderer after stepping onto `ScopeSpot` and entering scope; priorities Best Zone / Highest Rarity / New (Index) / Closest, min rarity, zone range, reach margin with adaptive retry, Lucky Snipes and auto hold.
- **Catch notifications:** WindUI popup for every catch with character, rarity, zone, size, mutation, NEW tag, income and slot.
- **Auto Train + x2 tap boost:** pad teleport, intro phases, TrainReady retries, automatic click of the purple x2 hand `TapBubble` offer; pays Range and cash per dummy tier.
- **Auto Equip Best** on a timer, auto upgrade dummy, auto buy stands, auto buy / equip guns, auto place hotbar characters, auto sell with threshold + interval.
- **Extras:** Lucky Wheel auto spin (with optional ornaments), gift boxes, daily / group rewards, Auto Tutorial helper.
- **Full AFK Loop:** progression sweep -> training phase -> sniping phase -> repeat with configurable training and sniping times (10-300 s). Active toggles never auto-start from config.

## 2026-12-30

### Steal An Egg 1.0.0 — new game + hub 1.7.0
- Added `games/stealanegg.lua` (PlaceId `107778070777162`) and registered it in `hub.lua` (hub v1.7.0). Full docs: [Steal An Egg script](/stealanegg/) and [technical notes](/dev/decompiled/stealanegg/).
- **Auto Steal (best egg you can):** ranks eggs by expected pet income, targets only areas you can really escape (sign requirements + guard chase-speed check), carries eggs to the safe line, retries or trains more Speed Power if caught.
- **Ground Glide:** ground-level slide in normal Running state; tested safe at 1.25×/1.30×/1.35×/1.40×, rubber-banded at 1.50×, killed at 2.00×; flying in the air gets killed, so glide stays grounded.
- **Speed Boost (risky, optional):** capped at 1.40×, default 1.35×.
- **Auto Train (treadmill Speed Power), Auto Place & Hatch, Auto Equip Best, auto-sell rarities, weak pet cleanup, auto base/treadmill upgrades, auto-buy & equip best trail, codex redeem and a Full AFK Loop** (progression → place & hatch → steal → place & hatch → train).
- **Fixes:** WindUI sandboxed into `PlayerGui` so reloads destroy old menus (one menu only), plot routes avoid the treadmill pad, knocked-down handling before carrying.

### New OpenCode skills
- Added `roblox-game-decompilation` (research workflow, script dump, batch decompile, live probing, doc templates + helper scripts).
- Added `lunarium-hub-development` (hub architecture, WindUI top-tabs surgery, config policy, publish pipeline, docs generator + `publish_github.mjs`).
- Added `roblox-automation-patterns` (direct remotes, notifications, adaptive cooldowns, inventory safety, AFK loops, game recipes for Knife For Animals / Fisch / Gakuran + snippets).
- All skills published in `dev/skills/` under 0BSD and installed in the workspace `.opencode/skills/`.

### Community board — game requests & feature suggestions
- New [Requests & suggestions board](/board/) powered by GitHub Issues: submits via ready-made GitHub forms (`game-request`, `feature-suggestion`), live open-request list, filters, 👍 vote counts, comments, status labels (`accepted`, `in-progress`, `completed`, `declined`), refresh and caching.
- Issue templates added in `.github/ISSUE_TEMPLATE/`.

### Site assets & fixes
- Added the Lunarium logo, banner and 1280×640 social preview to `docs/assets/`, the README header and the docs home page/top bar/favicon/og:image.
- Versioned CSS/JS URLs (`?v=<hash>`) and hard image dimensions fix stale-cache layout breakage.

### Knife For Animals 1.0.0 — new game
- Added `games/knifeforanimals.lua` (PlaceId `103535523451445`) to the hub, registry and docs.
- **Auto Farm:** direct throw loop against the highest base `$/s` reachable animal, skips all animations and cutscenes (character stands still, no Continue prompts), adaptive cooldown, notifications with rarity, mutation, size and `$/s`, Epic+/new Roblox toasts, game auto-sell for Common/Uncommon, and worst-pet selling when the backpack gets full.
- **Auto Train:** treadmill training with automatic Treadmill Tap boost claims and clean exit.
- **Auto Equip Best** via the game's Equip Best action.
- **Auto Buy Knives/Baits:** best affordable bait (unlocks its knife) and best owned knife always equipped.
- **Auto Upgrades:** pet capacity, Treadmill level and Base level.
- **Auto Claims:** playtime gifts and daily reward.
- **Full AFK Loop:** progression sweep → training phase → catching phase, repeat, with adjustable phase lengths.

### Fisch 1.6.0 — top tabs, wider menu, Rods & Nuke
- Window widened to 760×580; tabs moved into a horizontally scrollable strip under the top bar with arrow buttons and a scrollbar.
- **Rods tab:** auto-get Rod of the Forgotten Fang (Ancient Isle ocean Meg's Fang ×2 / Meg's Spine ×2 → craft at Ancient Archives), Auto-equip rod, Heaven's Rod, Apollo's Song of Light / Apollo's Sunshot, planned-rods note.
- **Nuke tab:** auto-balance Nuke minigame, **on by default**, keeps the pointer centred through the 10-second timer for every Nuke type.
- Overview tab selected on startup.

### Documentation, license & open source
- License changed from MIT to **0BSD (BSD Zero Clause)** — free to copy our scripts, features, tools and skills into your own work, no attribution needed.
- Disclaimers added everywhere: use at your own risk, not responsible for bans, educational purposes and learning only; tested on Project Frost (free, https://projectfrost.live/) and Volt (paid, https://volt.rs/).
- GitBook-style documentation site covering every script, development workflow, decompilation guide, decompiled game notes, tools, OpenCode skills and the blog.
- Published development tools, probes, notes, OpenCode skills, decompilation docs and `BLOG.md` under `dev/`.

### Fisch 1.5.1 — Money Farm polish
- Auto-sell sells only fish caught during the session; final flush on stop; rolling 60-second C$/hour; safer totem use; Author line "Fisch"; loading animation removed.

### Hub 1.5.0 — scripts from raw GitHub
- Hub, game scripts and WindUI mirror load from `raw.githubusercontent.com`, so updates are instant. GitHub Pages serves only the docs site.

### Earlier
- **Hub 1.4.0:** Fisch hub + Grandpa Horseshoe Crab standalone + WindUI mirror.
- **Gakuran 1.0.0:** full combat suite and ESP.
- **Rivals 1.1.0, Killstreak 1.0.0, Saber Simulator 1.0.0.**
