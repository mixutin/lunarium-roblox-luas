# Changelog

All notable changes to the Lunarium Roblox script hub are listed here.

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
- **Ranked fix:** ranked matches fill empty slots with `TrainingBot` models under `Workspace.Arenas.<MatchId>` instead of real players, so ESP, silent aim, auto shoot and kill effects found no targets. The enemy list now also scans the current arena for `TrainingBot` models whose `BotTeam` differs from your team (same `hostileBot` rule the game's client uses), using the bot's live body and its `BotNames` / `BotFaces` name.
- Kill effects also track bots by their `LookUserId` and name.

### Counter Duels 1.3.0 - Semi Legit preset (silent aim + ESP) and work-in-progress blog post
- **Semi Legit Preset:** middle-ground preset with ESP and silent aim: ESP (box, name tag + background, distance, health, head dot, no chams/particles), silent aim (FOV 120, max distance 400, Head, visibility check, no FOV circle), recoil control, no flash and kill effects. No auto shoot, spinbot, pitch down or third person.
- **Where:** new **Semi Legit Preset** button in the Configs tab and on the Overview quick actions, plus `api.SemiLegitPreset()`.
- **Docs:** Counter Duels page marks the script as work in progress and lists the Semi Legit preset; new build log blog post [Counter Duels: building an HvH-style hub script (work in progress)](https://mixutin.github.io/lunarium-roblox-luas/blog/counter-duels/).

### Counter Duels 1.2.0 - Legit preset, Configs tab, visual options, night mode and kill effects
- **Legit Preset:** subtle setup for normal play - ESP (box, name tag + background, distance, health, head dot, no chams/particles), small 50px silent aim with Head hitbox, visibility check and no FOV circle, recoil control, no flash and kill effects. No auto shoot, spinbot, pitch down or third person.
- **Configs tab:** new top tab with the **HvH Preset** and **Legit Preset** buttons, config file info, Save config now, Reload saved config and Reset to defaults (moved out of Settings). Presets are also on the Overview quick actions.
- **Custom ESP colours:** colour pickers for the ESP overlay (box, fill, tracer, head dot, distance), the name tag text, chams, floating particles and kill effects. All saved with the config.
- **Name tags:** dark backdrop behind the name tag (toggle) and separate name tag colour.
- **Chams:** 3D highlight now parented to the game's drawn body model (`Bodies.drawn`), with custom cham colour, fill opacity slider and outline transparency slider.
- **Floating particles:** sparkles orbiting each enemy box, adjustable colour and count (4-24).
- **Night mode:** darkens the map with dim blue ambient lighting, night clock, lower brightness/exposure and a blue colour correction; restores original lighting when turned off or on unload.
- **Kill effects:** reads the game's `Remotes.Kill` event and plays a KILL / HEADSHOT popup with the victim's name, particle burst, shockwave rings and lightning at the kill location (or crosshair). Style dropdown: All, Burst, Shockwave, Lightning; custom colour.
- **Spinbot movement fix:** movement input is now counter-rotated with the exact yaw that each consumed movement command used (paired spin/camera yaw queue), so you no longer walk the wrong way or freeze in place while spinning.
- **Docs:** Counter Duels page updated with the new tabs, presets and effects.

## 2027-01-02

### Counter Duels 1.1.0 - new game hub script (HvH style)
- **New game:** Counter Duels (`PlaceId 132370404543881`) added to `hub.lua` (hub version 1.10.0) with [`games/counterduels.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/counterduels.lua).
- **Player ESP:** 2D boxes, box fill, names, distance, vertical health bar, head marker, tracers and 3D highlight chams for enemies from the game's own match enemy list. Uses the game's `Bodies` module so boxes sit on the real drawn enemy bodies (remote characters are parked underground by the game).
- **Silent aim:** wraps the game's own `Weapon.stepFire(focus, lookVector)` so shots redirect to the best enemy inside an FOV circle around the screen centre while the camera stays where you look. Hit part: Head / Torso / Closest, adjustable FOV radius and max distance, optional visibility check (walls and smoke), FOV circle drawing.
- **Recoil control:** No recoil (steady view) wraps `Weapon.getRecoil` to stop camera kick while spraying; Recoil compensation pre-compensates redirected shots for the game's recoil pattern.
- **Third person camera:** places the camera behind your character during live rounds with adjustable distance and wall clip protection.
- **Anti-aim (HvH):** Spinbot wraps `Movement.step` to spin your character yaw on the server (with adjustable spin speed) while your camera stays normal; Pitch down forces the movement pitch to -89.
- **No flash** toggle and WindUI config save/load/reset/unload.
- **Auto shoot (visible only):** fires automatically only when a visible enemy is inside the red auto shoot circle - forced line-of-sight raycast from your camera to the enemy hit point, so it never fires through walls or cover. Held for automatic rifles, pulsed at the fire interval for semi-auto pistols.
- **HvH Preset button (Overview):** one click enables ESP, silent aim (FOV 260 / 500 studs / Head / visible check), auto shoot (FOV 140 / 450 studs), recoil control, third person, spinbot (720 deg/s), pitch down anti-aim and no flash.
- **Spinbot movement fix:** movement input (W/A/S/D) is counter-rotated by the spin offset in `Counterstrafe.MotionInput.consume` so you keep moving in the direction you hold while your character spins; pitch down no longer stops movement either.
- **Docs:** new [Counter Duels page](https://mixutin.github.io/lunarium-roblox-luas/counterduels/) and README entry.
## 2027-01-02

### Drag a Zombie Home 1.0.0 - new game hub script
- **New game:** Drag a Zombie Home (`PlaceId 110301899020581`) added to `hub.lua` (hub version 1.9.0) with [`games/dragazombie.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/dragazombie.lua).
- **Zombie ESP:** Highlights + Billboard labels showing kind, level, money per second and distance, coloured by the game's danger rating (green = safe, yellow = medium, red = deadly). Optional "Safe zombies only" filter and penned zombie toggle.
- **Auto Fight (safe by default):** flies to zombies that are safe to beat (`Progress.danger == 1`), prefers the highest $/s, only fights Walker and Runner zombies by default, avoids targets with deadly zombies nearby, and moves on if a fight takes too long.
- **Guard parry + crit finisher:** reads the zombie's `LockAt` timer and raises the game's guard just before the hit lands for a zero-damage parry, then triggers the real critical finisher through the game's own weapon module (`GameClient.<Weapon>`: `moves.m1()`, `moves[skillId]()`, `guard(true/false)`).
- **Weapon abilities:** casts unlocked weapon skills (Spinning Kick, Leaping Kicks, Suplex, Rising Kick for Knuckles) while the target is staggered.
- **Never dies safety:** watches HP every tick, retreats to the pen to heal below the Retreat HP % slider and resumes above the Resume HP % slider.
- **Heart auto-click (death minigame):** taps every heart target in the knocked revive minigame via the game's `HeartLook.touched` handler and revives automatically.
- **Drag home + auto pen:** grabs KO'd zombies when the grab window opens (`Remotes.LetGo "grab"`), carries them to the pen and lets the pen accept them.
- **Smart pen replacement:** when the pen is full, compares the new zombie's income with your lowest income penned zombie, teleports to the worst one, sells it to free a slot and pens the new zombie - only if the new one is better. Otherwise the script only hunts for zombies better than your worst penned zombie.
- **Auto collect money:** teleports to your base coin pad (`CoinFace`, tag `CampCoins`) to collect accumulated income after each delivery and every few seconds while idle.
- **Automatic upgrades:** auto buys pen slots (`Remotes.Pen "buySlot"`), weapon skill tiers (`Remotes.Shop:InvokeServer("skill", weaponId)`) and optionally the next money weapon (`Remotes.Shop:InvokeServer("weapon", weaponId)`), with a live "Next upgrade" cost line in the Pen & Sell tab.
- **Pen & Sell + AFK Loop:** auto sells penned zombies under the sell income limit, auto equips the best owned weapon, and a Full AFK Loop cycles fight -> drag home -> collect -> sell.
- **Docs:** new [Drag a Zombie Home page](https://mixutin.github.io/lunarium-roblox-luas/dragazombie/) and README entry.

## 2027-01-01

### Fisch 1.9.0 - Auto Tryhard Rod (RoRed's The True Tryhard), saved fishing spot + Onirifalx planned
- **Tryhard Rod Auto Fish fix:** Auto Fish auto-equip now follows your selected rod (`Stats.rod`, e.g. Tryhard Rod) instead of alphabetical/Maelstrom, and the fish loop unsticks the Tryhard Rod reel state (8 -> 3) after each catch so it keeps casting. Cast rejects retry faster (0.4s). Live test at the Living Garden Leafscale Lemon Shark spot caught Leafscale Lemon Shark, Orchid Anglerfish etc. with Tryhard Rod.
- **Money Farm Living Garden spot updated** to the user's Leafscale Lemon Shark spot at `(-2468.86, -316.672, -2908.448)` looking `(-2465.25, -316.672, -2899.12)`. Money Farm no longer auto-equips a rod when you toggle Living Garden - equip Tryhard Rod (10x Tryhard mutation money) or any rod you like and it stays equipped.
- Published the [Fisch roadmap](/fisch/roadmap/): shipped 1.9.0 features plus the planned Hunt Engine 2.0, Weather & Totem Orchestrator, Bestiary solver, Shop Scanner, Auto Everything goal engine, Keeper/enchant automation and more.
- **Rods tab - Relic Farm (Cosmic, Enchant + Exalted):** `StartRelicFarm()` buys Cosmic Relics with C$ from Kaito's weekly shop (50,000 C$) and the Rare Goods Dealer (125 S$ = 12,500,000 C$ via 100,000 C$ = 1 Shady Scrip), loots Fallen Stars during Starfall, uses a Starfall Totem if owned, runs Money Farm (Living Garden) while waiting and stops after N new Cosmic Relics. API `StartRelicFarm()`, `StopRelicFarm()`, `BuyCosmicRelics()`, `LootFallenStars()`, `RelicFarm`.
- **Teleport tab - Teleport to Locations & NPCs:** dropdowns with 52 locations and 589 NPCs from the Fisch wiki plus teleport buttons. Locked zones are blocked with `antizone` using the discovered-zone check; water is skipped via ground raycasts. API `TeleportToLocation(name)`, `TeleportToNpc(name)`.
- **Teleport tab - Aurora Totem Hunter:** auto-finds the scatter Aurora Totem around the map, checks the zone is unlocked (`antizone` otherwise), teleports to it, fires its `View [500,000 C$]` prompt and confirms the purchase, follows it to its next location, and also buys Aurora Totems from Kaito's weekly shop (150,000 C$ each). Slider for how many new Aurora Totems to buy; API `StartAuroraHunt()`, `StopAuroraHunt()`, `BuyAuroraTotemNow()`.
- **Tryhard fixes:** First Ritual uses a Sovereign Relic on a spare rod, Hasty is never rerolled away once rolled, Cosmic secondary holds a Cosmic Relic directly at the altar (no pillar offering), Money Farm no longer switches your rod (your chosen rod stays equipped, e.g. Tryhard Rod), Megalodon Hunt Totem + hunt pool detection works.
- Added **Rods -> Tryhard Rod - RoRed's Quests** to `lunarium.space.luau` / `games/fisch.lua` (v1.9.0): **Auto Tryhard Rod (RoRed's 3 quests)** runs RoRed's whole questline. It teleports to RoRed at the Roslit Volcano exit (`-1922, 260, 121`), presses E and clicks through his dialogs to accept Part 1 / Part 2 / Part 3, hand in finished parts and claim the **Tryhard Rod** (plus Elite Chair, Tryhard title, Tryhard Chroma skin).
- **Part 1 & Part 2 (Flimsy Rod streaks):** equips your Flimsy Rod via `Rod/Equip`, keeps your bait (or equips a fallback you own), sets Auto Fish to **Blatant (risky)** + Auto shake + cast power 95 (every cast is a Perfect Cast, every catch a Perfect Catch), teleports to your **saved fishing spot** and polls `QuestActive.TryhardRod1/2` until 10 / 25 in a row are done. Live-tested end-to-end: Part 1 reached 10/10 and Part 2 reached 25/25 with the automation stopping at 3 (ready to hand in), then RoRed turn-ins accepted.
- **Saved fishing spot (new):** the auto stores the exact **position and facing** you had when pressing **Set fishing spot to my current position** (persisted to `lunarium_space_tryhard_spot.json`) and teleports back there in future sessions (and if you get moved/respawn). Default spot is the tested Moosewood dock spot `(299.185, 135.093, 217.909)` facing `+Z` (captured from the live client after the old `(305,136,216.5)` spot sometimes cast onto the dock wood).
- **Keeper Warden "Keepers Guidance" chain automation (unlocks the Cosmic pillar):** accepts **Check On Miners** from the Keeper Warden, talks to the 5 miners in the Enchanted Crevice (Evelyn, Harper, Colton, Asher, Caleb), catches **5 fish in the Enchanted Crevice** from the verified safe floor spot next to Evelyn, hands in Check On Miners (+50 XP) and Crevice Power (+100 XP, Sovereign Relic) and accepts **First Ritual**. **First Ritual** needs the **Sovereign Relic** with another relic offered: during Night + Power Burst the auto offers an Enchant Relic, switches the equipped rod to a spare rod (the ritual turns it Keeperbound, keeping the Flimsy Rod normal), holds the Sovereign Relic with `Backpack.equipItemByName`, interacts at the altar and hands the ritual in (+150 XP -> **Keeper Level 2**).
- **Part 3 - Hasty + Tryhard enchanting:** the auto waits at the **Keepers Altar** for the truthy `workspace.PowerBurstActive` timestamp at Night; while no burst is active it fishes the Enchanted Crevice from the safe spot next to Evelyn to build burst chance (`tryhardFishForBurst` toggle). It offers relics on raised `AltarRelicInput` pillars using the inventory id from `SharedKeeperEnchant.FindOfferRelic`, holds the relic with `Backpack.equipItemByName`, resolves the first-enchant `PromptConfirmation` if it appears, and calls `EnchantAltar/Interact`. It rolls Enchant Relics until the primary is **Hasty** and stops immediately (never rerolls Hasty), then offers Enchant + Cosmic relics, holds a Cosmic Relic and rolls until the Cosmic secondary is **Tryhard**.
- **Part 3 - Megalodon Hunt:** once the Flimsy Rod is Hasty + Tryhard, equips **Tryhard Worm** bait (100 from RoRed when Part 3 starts; asks RoRed again if you run out), uses a **Megalodon Hunt Totem** at the saved **Megalodon spot** when no Megalodon Hunt zone is active (`zones.fishing` part named Megalodon), and fishes the hunt with Auto Fish Blatant until `TryhardRod3` completes.
- New UI: toggles `tryhardAutoEnabled` (active, noFlag, never saved or auto-started), `tryhardUseSpot` (default on), `tryhardAutoEnchant` (default on), `tryhardUseHuntTotem` (default on); buttons **Set fishing spot to my current position** / **Set Megalodon spot to my current position**; **Status**, **Progress** (quests, Flimsy Rod enchants, Tryhard Worms, Keeper level) and **Fishing spot** paragraphs; help section. API: `StartTryhard()`, `StopTryhard()`, `RefreshTryhard()`, `SetTryhardSpot()`, `SetTryhardHuntSpot()`, `Tryhard`.
- **Planned rods:** added **Onirifalx** (Nick's Charred Boot, Wrath Scylla incl. chessboard statue puzzle + Scylla boss fight, Shiny Sparkling Wrath Floppy) to the Rods tab **Planned rods** list alongside Verdant Oath and Ruinous Oath.
- Fixed a teleport loop while waiting for a Power Burst: the altar-stand teleport check now only runs while a burst is active, so the auto stays fishing at the Enchanted Crevice spot instead of bouncing between the crevice and the altar.
- Enchanted Crevice power-burst fishing can use your best owned rod (the rod equipped when you started, or Seraphic Rod / No-Life Rod / Heaven's Rod / Zeus Rod etc.) instead of the Flimsy Rod, then switches back to the Flimsy Rod when a Power Burst starts so the altar enchants the right rod.
- Updated the [Fisch docs](https://mixutin.github.io/lunarium-roblox-luas/fisch/), README and CHANGELOG.

### Knife For Animals 1.1.0 - auto-sell bad pets from inventory to clear space
- Reworked the old "sell worst pets when backpack is nearly full" cleanup into **Auto-sell bad pets from inventory** (forced on by the Full AFK Loop). It starts selling when `PetInventory` reaches **55%** of `InventoryLimit` (default 138/250) and sells the lowest `IncomePerSecond` pets down to **35%** (default 87/250); both percentages are new sliders in **Auto Farm -> Catch Options**.
- Selling skips favorites (using the game's `Favorite` module plus attribute checks) and special **Gift Egg / Limited** pets (`GiftEgg.entry`, `LimitedAnimal.is`), counts protected pets against the keep target, and batches up to 200 pets per `SellInventoryItems:InvokeServer` call with the game's 0.4s delay.
- **Fixes getting stuck on `BackpackFull` in the AFK Loop:** bad pets are now pruned in the progression sweep, proactively after catches during the catch phase, and immediately when `BackpackFull` is detected, so throwing resumes instead of looping. If every pet is favorited/special, the status line and a notification say so.
- Added **Sell bad pets now** button under Auto Farm -> Catch Options and `api.SellBadPets()`; AFK status shows **Sold N bad pets for +$X** for a few seconds after each cleanup.
- Updated the [Knife For Animals docs](https://mixutin.github.io/lunarium-roblox-luas/knifeforanimals/) and README/CHANGELOG. Version 1.1.0.

### Fisch 1.8.0 - Auto Catch New Year Nessie (temporary New Years 2027 feature)
- Added **New Years -> New Year Nessie (Auto Catch)** to `lunarium.space.luau` / `games/fisch.lua` (v1.8.0). Checks `EventConfig.NewYears27:IsActive()`, turns in Boomer's final **Light It Up** quest when it is `Finished` (teleports to Boomer, fires Talk, clicks the **"I saw it."** dialog option) to claim Countdown Caster and unlock Nessie, equips Truffle Worm bait when owned via `RE/Bait/Equip`, and fishes at Moosewood Docks with Auto Fish Blatant + Auto shake.
- Stops and restores your previous Auto Fish preset, cast delay, auto-equip, auto-shake and bait when New Year Nessie is caught; tracks `fishStats.lastFish` and the Bestiary entry. Live **Nessie hunt** line shows time of day, equipped bait, Truffle Worm count, session catches/casts, Celebration buff multipliers/stacks and Bestiary state; HUD badge **NESSIE**; STOP/Unload integration.
- New saved toggle `newYearsNessieTruffle` (default on); active toggle `newYearsNessieAuto` is `noFlag` and never saved or auto-started. API: `StartNessieHunt()`, `StopNessieHunt()`, `Nessie`.
- **Temporary event feature:** the whole **New Years** tab (Auto Tube Hunt + Auto Catch New Year Nessie) is scheduled for removal after the New Years 2027 event ends on **January 9, 2027 at 17:00 UTC**. The removal checklist is saved in the blog post under **Temporary event features: removal checklist**; an automation reminder is scheduled for the cleanup.
- Blog guide updated with Auto Catch New Year Nessie instructions, odds/preferences/Celebration details and the removal checklist; Fisch script page, technical notes, README, BLOG copies and site metadata updated.

## 2026-12-31

### Fisch 1.7.0 - New Years Auto Tube Hunt + blog Launch Tube locations
- Added a **New Years** tab to `lunarium.space.luau` / `games/fisch.lua` (v1.7.0) with **Auto Tube Hunt (find all 6 + hand in)** and a saved **Hand in to Boomer after 6/6** toggle (on by default).
- Auto Tube Hunt reads `Tube Hunt` (`NewYears27_02_LaunchTubes`) through `QuestShared`, skips tubes already collected, teleports to each remaining Launch Tube around Moosewood, waits for streaming, fires the **Pick up** prompt, waits for the objective (`1-1` to `1-6`) to tick, then returns to Boomer and talks to him until the quest completes and **A Splash of Color** starts.
- The active toggle is `noFlag` and never saved or auto-started from config. HUD shows **TUBES** with live status and the STOP button stops it. API: `StartTubeHunt()`, `StopTubeHunt()`, `RefreshTubeHunt()`, `NewYears`.
- Live-tested on December 31, 2026 from 1/6 (Launch Tube 1 already collected): tubes 2-6 picked up in order, Boomer prompt fired twice, Tube Hunt reached state 4 (complete) and A Splash of Color became the active quest.
- Blog guide updated with all 6 Launch Tube coordinates and landmarks, how to hand in to Boomer, and Auto Tube Hunt usage: [Fisch New Years 2027 update - Boomer's supplies and all 6 Launch Tube locations](https://mixutin.github.io/lunarium-roblox-luas/blog/fisch-new-years-2027/).
- Added the Tube Hunt map, prompt settings, objective keys and live results to the [Fisch technical notes](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/fisch/); updated the Fisch script page, README, BLOG copies and site metadata.

### Fisch New Years 2027 update guide (blog)
- Added the first post in our Fisch New Years 2027 series: [how to get the Gunpowder Pouch, Fuse Spool and Shell Casings](https://mixutin.github.io/lunarium-roblox-luas/blog/fisch-new-years-2027/) for Boomer's **The Workshop Accident** quest.
- The guide is built from the Dec 31, 2026 Fisch dump (4,667 decompiled scripts) and verified live: exact fishing areas and coordinates for Roslit Bay, Sunstone Island and Terrapin Island, full 7-quest Boomer questline and rewards, Countdown Caster stats and passive, New Year Nessie odds and passive, Firecracker bait, Boomer's fireworks shop, New Years Exclusives spin table, Message in a Bottle and event/reward windows.
- Added a new **Blog** docs section with the guide as the first post; added the New Years 2027 notes to the [Fisch technical notes](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/fisch/) and linked the guide from the home page, Fisch page and README/BLOG copies.

### Snipe For Anime 1.0.1 + hub 1.8.1 - WindUI hover / click fix
- Fixed buttons, toggles and tabs in the WindUI menu being affected by the game's `ClientModules.UIJuice` module: hovering used to tilt elements off screen and clicking shrank them.
- WindUI buttons are now marked `NoJuice` + `NoTilt` synchronously before `UIJuice`'s deferred attach runs, existing `JuiceScale` UIScale / `JuiceGlint` artifacts are destroyed, rotation is reset and every new WindUI descendant is guarded automatically.

### Snipe For Anime 1.0.0 - new game + hub 1.8.0
- Added `games/snipeforanime.lua` (PlaceId `119411665146303`) and registered it in `hub.lua` (hub v1.8.0).
- **Auto Snipe:** steps onto `SnipeAnime.ScopeSpot`, enters scope and invokes the game's `Shoot` RemoteFunction for the best reachable wanderer. Priorities: Best Zone / Highest Rarity / New (Index) / Closest; minimum rarity, zone range, reach margin with adaptive fail margin, shot interval, Lucky Snipes and auto hold of new catches.
- **Catch notifications:** every catch pops a WindUI notification with character, rarity, zone, size, mutation, NEW tag, income and hotbar slot.
- **Auto Train + x2 tap boost:** teleports to the plot training pad, runs the `trainPhase` intro (`ready/grab/toss/flip/down`), keeps `TrainReady` active and clicks the purple x2 hand `TapBubble` offer automatically. Training pays Range and cash based on dummy tier.
- **Auto Equip Best:** sends the game's `equipBest` action on a timer (toggle + interval).
- **Progression:** auto upgrade dummy, auto buy stands, auto buy and equip guns (best affordable / next in order), auto place hotbar characters in the pen, auto sell with threshold + interval.
- **Extras:** auto spin Lucky Wheel (walks next to wheel, checks `status`, spins with credits / free spin / optional ornaments), auto open gifts, daily and group reward claims, Auto Tutorial helper for every tutorial step.
- **Full AFK Loop (Knife For Animals style):** progression sweep -> training phase -> sniping phase -> repeat, with configurable training and sniping times (10-300 seconds each). One toggle turns on all helper features and stops cleanly.
- Config `snipeforanime.json`; active automation toggles are never auto-started from a saved config and never saved as active.
- Docs: new [Snipe For Anime page](https://mixutin.github.io/lunarium-roblox-luas/snipeforanime/) and [technical notes](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/snipeforanime/).

## 2026-12-30

### Steal An Egg 1.0.0 — new game + hub 1.7.0
- Added `games/stealanegg.lua` (PlaceId `107778070777162`) and registered it in `hub.lua` (hub v1.7.0).
- **Auto Steal (best egg you can):** ranks field eggs by expected pet income, only targets areas you can actually escape from (game `GuardEscapeSpeeds` plus a real guard chase-speed check using `Data.Guards` WalkSpeed/FlatRadius/HitDistance and carry slowdown), walks to the nest, carries the egg and runs back across the safe line; retries if a guard ever catches you.
- **Ground Glide:** grounded, floor-level velocity slide in the normal Running state. Tested live: 1.25×, 1.30×, 1.35× and 1.40× stayed stable with no rollback; 1.50× was rubber-banded back and 2.00× was rolled back and killed. Flying in the air gets the character killed, so glide stays on the ground.
- **Speed Boost (risky, optional):** re-applies boosted walk speed while travelling on foot, slider capped at 1.40×, default 1.35×.
- **Auto Train (Treadmill):** stands on the plot treadmill, gains Speed Power every step, supports target Speed Power, leaves cleanly on stop, auto-upgrades treadmill tiers (up to Golden etc.) with trails multiplying gain.
- **Auto Place & Hatch:** plants owned eggs on free raycast spots on the pet area, waits for growth, walks to grown eggs and completes hatch + finish hatch, granting pets.
- **Pets:** Auto Equip Best via `Haul.WearBest`, game auto-sell toggles for Common/Uncommon/Rare/Epic, auto-sell weak unequipped pets up to a configurable rarity rank (equipped and favourited pets untouched).
- **Upgrades & Trails:** auto base tier raise, auto treadmill tier raise, auto-buy & equip best affordable trail (never downgrades an owned better trail), auto-redeem codex rewards.
- **Full AFK Loop:** progression sweep → place & hatch → steal phase (20–600 s) → place & hatch → treadmill training (0–600 s), with config `stealanegg.json` (active toggles never saved / never auto-started) and `getgenv().LunariumSpace` API.
- **Fixes:** WindUI now runs in a sandbox and parents its screens into `PlayerGui`, so old menus are destroyed on reload and a single menu remains (previously reloads stacked duplicate menus); plot routing avoids the treadmill pad; knocked-down characters wait before requesting eggs.
- Docs: new [Steal An Egg page](https://mixutin.github.io/lunarium-roblox-luas/stealanegg/) and [technical notes](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/stealanegg/).

### New OpenCode skills — decompilation, hub development, automation patterns
- `roblox-game-decompilation`: full research workflow (recon, script catalog, `getscriptbytecode` dump, batch decompile with lua.expert, replicated module inspection, live remote probing, documentation templates, ethics) with `volt_dump_scripts.luau` and `batch_decompile.py`.
- `lunarium-hub-development`: hub architecture, WindUI wide window + scrollable top tabs layout surgery, config policy, comment-stripped publish pipeline, raw GitHub caching / SHA live reload, docs site generator and GitHub Pages verification, with `publish_github.mjs`.
- `roblox-automation-patterns`: direct remote protocols, result-event notifications, adaptive cooldowns, treadmill/upgrade/proximity handling, inventory-safe selling, AFK progression loop orchestration, game recipes for Knife For Animals, Fisch and Gakuran, plus automation snippets.
- Published in `dev/skills/` and installed in the workspace `.opencode/skills/` so OpenCode can use them directly.

### Community board — game requests & feature suggestions
- Added a **Requests & suggestions board** at `/board/`, powered by GitHub Issues: live open requests from the repository, filters for game requests / feature suggestions, 👍 vote counts, comments, status labels and refresh/caching.
- Added GitHub issue forms: `.github/ISSUE_TEMPLATE/game-request.yml` (`game-request` label) and `feature-suggestion.yml` (`feature-suggestion` label), plus board status labels `accepted`, `in-progress`, `completed`, `declined`.
- The board is static and serverless: it reads public issues from the GitHub API in the browser, caches for 5 minutes and falls back to GitHub links if the API is rate-limited.

### Docs site assets
- Added the Lunarium logo, banner and 1280×640 social preview image to `docs/assets/`, the README header and the docs site header/home page.
- Versioned CSS/JS URLs (`?v=<content hash>`) and hard image dimensions to prevent stale-cache layout breakage.

### Knife For Animals 1.0.0 — new game
- Added `games/knifeforanimals.lua` (PlaceId `103535523451445`) to the hub, registry and docs.
- **Auto Farm:** direct throw loop against the highest base `$/s` reachable animal, skips all animations and cutscenes (you stand still, no Continue prompts), adaptive throw cooldown, WindUI notifications with rarity, mutation, size and `$/s` for every catch, native Roblox toast for Epic+/new catches.
- **Auto Equip Best** via the game's Equip Best action, automatic worst-pet selling when the backpack gets close to its limit, and game auto-sell for Common/Uncommon rarities.
- **Auto Train:** teleports to the base treadmill circle, stays on the treadmill and claims every Treadmill Tap offer automatically.
- **Auto Buy Knives/Baits:** buys the best affordable bait from the bait shop (unlocking its knife) and always equips the best owned knife.
- **Auto Upgrades:** pet capacity (+1 equip slot), Treadmill level and Base level when affordable (teleports to the base signs when needed).
- **Auto Claim rewards:** playtime gifts (cash/boost/animal/XP) and daily reward claimed whenever ready.
- **Full AFK Loop:** cycles progression sweep → training phase → catching phase, with adjustable phase lengths and full status display.

### Fisch 1.6.0 — top tabs, wider menu, Rods & Nuke
- Window widened to 760×580; tabs moved from the sidebar into a horizontally scrollable strip below the top bar with arrow buttons and scrollbar.
- New **Rods** tab: auto-get Rod of the Forgotten Fang (fishes Ancient Isle ocean for Meg's Fang ×2, Meg's Spine ×2, then crafts at the Ancient Archives), Auto-equip rod, Heaven's Rod, Apollo's Song of Light / Sunshot, planned rods note (Verdant Oath & Ruinous Oath).
- New **Nuke** tab: auto-balance Nuke minigame, **on by default**. Keeps the pointer centred through the 10-second timer for every Nuke type.
- Overview tab is selected on startup.

### Documentation & open source
- License changed from MIT to **0BSD (BSD Zero Clause)** — free to copy our scripts, features, tools and skills into your own work, with or without attribution.
- Added README/CONTRIBUTING/CHANGELOG and site disclaimers: use at your own risk, not responsible for bans, educational purposes and learning only; tested on Project Frost (free, https://projectfrost.live/) and Volt (paid, https://volt.rs/).
- Website redesigned as a GitBook-style documentation site covering every script, how the scripts are made, decompilation guides, decompiled game notes, tools, OpenCode skills and the blog.
- Published development tooling, probe scripts, OpenCode skills, decompilation documentation and `BLOG.md` under `dev/`, `dev/docs/` and the repo root.

### Fisch 1.5.1 — Money Farm polish
- Auto-sell now sells only fish caught during the Money Farm session (including rare/expensive Living Garden fish such as Petal Ray, Orchid Anglerfish, Garden Crab and Flower Guardian) and never touches fish already in your inventory.
- Final flush on stop: the last catch is sold before the farm stops.
- C$/hour is now a rolling 60 second window (shows "sampling..." for the first 12 seconds instead of inflated numbers).
- Safer totem use (equip retry + proper not-consumed reporting).
- Window author line now says "Fisch"; loading animation removed (instant menu).

### Hub 1.5.0 — scripts from raw GitHub
- Hub, game scripts and the WindUI mirror are now loaded from `raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/...` so updates are available the moment they are pushed (no Pages build delay).
- New loadstring: `loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()`
- GitHub Pages keeps serving the website only.

### Hub 1.4.0 — Fisch + WindUI mirror
- Added the Fisch hub (`games/fisch.lua`, PlaceId `16732694052`) and the standalone Grandpa Horseshoe Crab ESP script (`games/grandpa_horseshoe_esp.lua`) to the repository and to the hub registry.
- Mirrored WindUI (`windui/main.lua`, `windui/icons.lua`) in the repository; all scripts now load WindUI from the GitHub Pages mirror.
- New Fisch landing page, updated sitemap and docs.

### Hub 1.3.0 — GitHub Pages
- Moved the hub loader and website to GitHub Pages (`mixutin.github.io/lunarium-roblox-luas`).
- New loadstring: `loadstring(game:HttpGet("https://mixutin.github.io/lunarium-roblox-luas/hub.lua"))()`
- Added per-game landing pages, sitemap and robots.txt for search engines.

### Gakuran 1.0.0
- ESP: boxes, fill, names, distance, health bar, combat style, state tags, head dot, snapline, 3D highlight, enemy hitbox view.
- Auto Parry with windup-timed perfect blocks, Rage Parry, hitbox guard, auto evade (with cooldown fallback), anti-stun.
- Auto Attack kill aura, Auto M2, Target Rage orbit kill (auto-picks nearest player), lock-on, retreat & return, auto revive, auto equip.
- Movement: walk speed, jump power, infinite jump, fly, teleport to player.
- Presets: Legit (safe), Semi-legit, Rage, Max parry setup, Panic.

### Rivals 1.1.0
- ESP, silent aim (closest / head / body) with wall check, auto shoot, wallbang, Anti-Katana, gun mods, auto respawn, presets.

### Killstreak 1.0.0
- ESP, aim assist, silent aim, rage tools, presets.

### Saber Simulator 1.0.0
- Auto swing, auto sell, instant sell.
