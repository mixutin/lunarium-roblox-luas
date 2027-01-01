# Fisch — technical notes

**Game:** Fisch · **PlaceId:** `16732694052` · Notes from the Lunarium Fisch hub 1.6.0 research (December 2026).

## Fishing / Auto Fish

- **Cast:** `ReplicatedStorage.packages.Net["RF/FishingRod/Cast"]:InvokeServer(power, true)` (power 40–100, we default to 95). A rejected cast returns `false`.
- **Reset:** `Net["RE/FishingRod/Reset"]:FireServer()` cancels a stuck cast.
- **Rod state:** the equipped rod Tool has a `values` folder with a `state` child. State machine values observed: `1/2` equipping/unequipping, `3` idle/equipped, `4` casting, `5` waiting for bite, `6` LureShake, `7` hooked, `8` reeling, `9` landed. The reeling minigame is played by reading the reel controller (`ActiveReel`, `ready`, rod/reel `InputStarted`/`InputEnded` with `CurrentInputDirection`).
- **LureShake:** a `PlayerGui.shakeui.safezone` GuiButton appears; clicking it via `firesignal(btn.Activated)` keeps the catch alive. We do not send the stop signal.
- **Blatant preset:** once the reel becomes active and ready, the script drives the minigame to finish immediately (instant catch, higher ban risk).
- **Equip rod:** `Humanoid:EquipTool(tool)`; tools are detected by having `values.state`.

## Money Farm & economy

- **Coins:** `require(ReplicatedStorage.client.modules.legacyLocalPlayerData).fetch().Stats.coins` (ValueBase).
- **Inventory:** `require(ReplicatedStorage.client.legacyControllers.DataController).InventoryReplicator.Data.Inventory` — map of unique key → `{ name, sub = { CaughtBy, Stack, Weight, Mutation?, Favourited? } }`. We snapshot keys at farm start (`knownInv`) and sell only new entries that are real fish names (`library.fish[name]`).
- **Selling:** `ReplicatedStorage.events.SellAll:InvokeServer()` sells only newly caught sellable fish; fish already in inventory from before are not sold (PreviewSellAll returned 0 for the old inventory in testing). The `Sell`/`selleverything` payloads could not be verified, so we do not use them.
- **Methods / spots:** Living Garden `(-2346, -320, -2956)` looking at `(-2346, -324.5, -2930)`; Castaway Cliffs `(601, 160, -1805)`; The Depths `(958, -739, 1370)`. Living Garden is far more profitable. Totems popped at the spot: `Northstar Borealis Totem`, `Clearcast Totem`.
- **Rate:** computed as a rolling 60-second window over actual coin delta after each SellAll, so early minutes show "sampling..." instead of inflated numbers.

## Rods

### Rod Of The Forgotten Fang

- Recipe (`Shared.modules.library.recipes["Rod Of The Forgotten Fang"]`): **Meg's Fang ×2, Meg's Spine ×2, Lunar Thread ×1, 500,000 C$, Level 450, CraftOnce = true**. Crafted at the **Ancient Archives** Rod Crafting anvil (`Workspace.RodCrafting.InteractPart.prompt`, part at `(-3160, -743, 1679)`; safe stand `(-3158, -741, 1682)`).
- **Meg's Fang / Meg's Spine** are entries in `library.fish` with `NonFish = true`, `Rarity = Mythical`, `Chance = 0.05`, `From = Ancient Isle`. They appear only in the pools of zones `Ancient Isle Ocean` (26 entries) and `Livyatan Hunt` (27 entries including `Livyatan`). Pool `Chance` values are relative weights (sum ≈ 799 for Ancient Isle Ocean), so they are rare Mythical catches; `Ancient Isle Ocean` also has `RarityLuckFactorBoosts = { Mythical = 2, Legendary = 1.5 }`.
- **Lunar Thread** is an item (`library.items["Lunar Thread"]`, Exotic) obtained from treasure chests/quests; the player had 3 in inventory.
- **Fishing spot:** zone part `Workspace.zones.fishing["Ancient Isle Ocean"]` is at `(5927, 98, 311)` with size `(1109, 57, 1509)`. We fish from the shore point `(5565, 128.5, -195)` facing away from `(5927, 128.5, 311)`; this produced Ancient Isle Ocean catches (Sardine, Starfish, Onychodus, Anomalocaris, Mullet, Sea Bass, Cod, Piranha, ...) and two Meg's Fangs in live testing.
- **Crafting UI:** `PlayerGui.hud.safezone.crafting` with `items.Rods` ImageButtons (the target is named `Rod Of The Forgotten Fang`), `preview.list` material rows with `amount` labels like `0/2` / `1/1`, `preview.itempreview.rodtitle` (`[Rod Of The Forgotten Fang]`), `preview.Cost`, and `preview.Craft` (`Activated` handler). Selecting uses `firesignal(target.Activated)`; crafting uses `firesignal(preview.Craft.Activated)`.
- Our hub automation: snapshot counts in inventory (`Gear`/`InventoryReplicator`), fish at the spot with the Blatant Auto Fish preset until 2/2/1, check coins ≥ 500,000, teleport to the anvil, open the prompt, select the recipe, verify preview counts, press Craft, confirm ownership through `SharedDataHelper.indexNewFormat(LocalPlayer, {"Rods", "Rod Of The Forgotten Fang"})`.

### Other rods / notes

- **Ruinous Oath:** in `library.rods["Ruinous Oath"]` — `Rarity = Legendary`, `Untradeable`, description in RodSkins: "An oath left to rust beneath the Chapel, still sharp enough to break the deep.", `ReelGuiName = ruinous_ruptor`, passive module `shared.modules.LocalPassive["Ruinous Oath"]`, weapon type `ColossalAncientDragon`. Located around Chapel / Passage of Oaths content (`Workspace.world.map.Terrapin Lair["Passage of Oaths"]`, `zones.player["Passage of Oaths"]` at `(4313, -2463, -4683)`). Not yet automated — planned.
- **Verdant Oath:** interactable `Workspace.world.interactables["Verdant Oath"]` at `(-2168, -320, -3047)` with prompt `"View [12,500,000 C$]"` / object `"Verdant Oath"`. Not yet automated — planned.
- **Heaven's Rod** and **Apollo's Sunshot** automations are driven by the existing hub logic and did not require new decompilation in 1.6.0.

## Nuke minigame (fully decompiled)

`ReplicatedStorage.client.legacyControllers.Items.Nukes.*NukeController` (Nuke, Atomic, Cursed, Love, Shady, Northstar) share the same algorithm. `Start()` listens to `Net:RemoteEvent("Nuke").OnClientEvent` and calls `StartMinigame`. GUI is `PlayerGui.NukeMinigame` (`Center.Marker.Pointer`, `Center.Left` (Q), `Center.Right` (E), `Center.SecondTimer`, `Timer`, `Finished`, `Background`, `Center`).

State variables:

- `angle` (`n2`) starts at **0** and is clamped to **[-30, +30]**.
- Pointer rotation: `Pointer.Rotation = -90 + 180 * ((angle + 30) / 60) = 3 * angle`.
- Each **Q / Left** press: `angle -= 5`. Each **E / Right** press: `angle += 5` (Touch with `|angle| > 10` gives ±10).
- Drift tick:
  - `interval` starts at `0.2`; `speed` (`n3`) starts at `0.22`.
  - Each tick after at least `interval` seconds: `dt = now - lastTick`; `speed += 0.01 * dt`; `lastTick = now`; `interval = clamp(interval - 1.5 * dt, 0.001, 0.2)`.
  - The tick happens when `now - lastTick >= interval`; then `angle = clamp(angle + sign(angle or random) * speed, -30, 30)`.
  - The first tick occurs after 0.2 s; the interval then drops to 0.001 s, so drift happens almost every frame afterwards.
- **Fail:** when `angle` reaches ±30 (rotation ±90), the client fires `Net:RemoteEvent("Nuke"):FireServer()` and shows "You've triggered the Nuke!".
- **Success:** survive **10 seconds** (`ServerTimeNow - start >= 10`) without hitting ±30, then `StopMinigame(true)` shows "You prevented the Nuke from exploding & stored it in your Inventory." `SecondTimer` shows `floor(start + 10 - now)`.

Lunarium's auto-balance (default **on** in the Nuke tab):

- Loop runs every frame while `NukeMinigame.Enabled` is true.
- Reads `Pointer.Rotation`; when `rotation > 12` it presses **Left** (Q, −15° rotation) by invoking the button's `Activated` connection with a fake mouse input table; when `rotation < -12` it presses **Right** (E, +15°).
- With a ±12° deadband the pointer stays around ±13°, far from the ±90° fail edge, and needs only a few presses per second. Verified live end-to-end in a local minigame: completed in 10.1 s, 97 presses, max pointer rotation 12.9°, camera restored afterwards.

## WindUI layout internals (used for top tabs)

WindUI's window object exposes `UIElements.SideBar` (ScrollingFrame), `UIElements.SideBarContainer` (left column, width `SideBarWidth` 200), `UIElements.MainBar` (content, positioned bottom-right with `Size = (1, -SideBarWidth, 1, -Topbar.Height)`), and `TabModule` (`Tabs`, `Containers`, `SelectTab`).

- `Window:Tab(spec)` sets `spec.Parent = SideBar.Frame` and calls `TabModule.New(spec)`, which creates the tab button with `Size = (1, -7, 0, 0)` and a horizontal icon+text `UIListLayout`.
- Our layout function runs after `CreateWindow`:
  1. `SideBarContainer.Visible = false`; `MainBar.Size = (1, 0, 1, -(TopbarHeight + 42))`.
  2. Reparent `SideBar` into `Main.Main` under the top bar, rename it `TopTabs`, set `Size = (1, -64, 0, 42)`, `ScrollingDirection = X`, `AutomaticCanvasSize = X`, `ScrollBarThickness = 3`.
  3. Replace the inner `Frame`'s vertical `UIListLayout` with horizontal, `LayoutOrder` sorting and `AutomaticSize = X`.
  4. For each tab, override the button's size to a compact fixed width (`58 + len(title) * 7.8`, clamped 86–196), `LayoutOrder = tab.Index`, and unwrap the text label.
  5. Add `<` / `>` arrow buttons on the right that shift `CanvasPosition.X` by 190 px, clamped to the scroll range.
- `Window:SelectTab(index)` still works unchanged; we call it once after building tabs so Overview opens by default.

## Other internals worth remembering

- `SharedDataHelper.indexNewFormat(player, {"Rods", "<name>"})` returns a table when the rod is owned and `nil` otherwise.
- `require(ReplicatedStorage.shared.modules.library).fish[name]` gives fish definitions (`Chance`, `Rarity`, `IncomePerSecond`-like prices, `From`, `NonFish`, `WeightPool`, ...); `library.zones[name]` gives zone pools and `RarityLuckFactorBoosts`.
- `Workspace.zones.fishing` holds invisible zone parts used for fishing pools. `Library.zones` keys and `Workspace.zones.fishing` children can be listed live for coordinates.

## New Years 2027 update (Dec 31, 2026 dump)

Dumped and decompiled on 2026-12-31 (4,667 scripts). The update is `NewYears27` in the config and quest modules. A guide version of these notes is on the blog: [Fisch New Years 2027 update guide](/blog/fisch-new-years-2027/).

### Event config (`shared.modules.EventConfig.NewYears27`)

- `StartsAt = DateTime.fromUniversalTime(2026, 12, 31, 17)`, `ExpiresAt = DateTime.fromUniversalTime(2027, 1, 9, 17)` (UTC).
- `RewardStartsAt = DateTime.fromUniversalTime(2026, 12, 31, 23)`, `RewardExpiresAt = DateTime.fromUniversalTime(2027, 1, 2, 5)`.
- `NessieName = "New Year Nessie"`, `NessieRequiredQuestId = "NewYears27_07_MainFuse"`.
- `NessieFirstCatchOdds = 0.006666666666666667` (~1/150), `NessieBaseCatchOdds = 0.001`, `NessieGroupCatchOdds = { 0.001, 0.0011111111111111111, 0.00125, 0.0014285714285714286, 0.0016666666666666668, 0.002, 0.0025, 0.0033333333333333335, 0.005, 0.01 }`.
- `ExclusivesSpinPrice = 1000` Peppermints, `ExclusivesDuplicateRefund = 250` Peppermints, `BottleMessageLength = 200`.
- `LimitedBaitChances`: Bait Crate -> Firecracker 1, Tropical Bait Crate -> Firecracker 1, Quality Bait Crate -> Firecracker 5; `LimitedBaitAmountRange = { 1, 1 }`.
- `Exclusives` (name, type, chance): Party Hat / CompanionHat 35, Super Sparkler / Lantern 25, Disco Ball / Bobber 18, Balloon Husky / CompanionSkin 12, Sparkler Rudolph / CompanionSkin 7, Golden Hour / RodSkin 2, New Year's Wishkeeper / RodSkin 1.

### Boomer questline (`shared.modules.Quests.NewYears27.BoomerQuestline`)

Series `NewYears27/Boomer`, 7 sequential Major quests, `AutoAdvance = true` on some steps, `ExpiresAt = NewYears27.ExpiresAt`, Boomer NPC at `Workspace.world.map.Moosewood.NewYears.NPCs.Boomer` (`370, 134, 218`). Quests in order:

1. `NewYears27_01_Supplies` - "The Workshop Accident": `lib.ObtainItem` Gunpowder Pouch (Roslit Bay), Fuse Spool (Sunstone Island), Shell Casings (Terrapin Island), all `ForNpc = "Boomer"` (so the items are returned to Boomer). `CompletedDescription = "Bring the supplies back to Boomer."` No rewards. After all three items are obtained the quest is finished but stays tracked and `NewYears27_02_LaunchTubes` stays `NotStarted` until the player hands in to Boomer.
2. `NewYears27_02_LaunchTubes` - "Tube Hunt": find Launch Tube 1-6 around Moosewood; reward 25x Firecracker bait.
3. `NewYears27_03_Mutations` - "A Splash of Color": 3 fish with different mutations; no rewards.
4. `NewYears27_04_TestLaunch` - "The Test Launch": light the test firework; reward random Fisch Fireworks (`DisplayOnly`).
5. `NewYears27_05_Committee` - "The Festival Committee": 8 Festival Banners around Moosewood plus `SFQ-Festival Baker`; reward 1000 Peppermints. Festival Baker (`SimpleFetchQuests`, `New Year's 2027: Festival Baker`) wants 5 of `{ "Sugar Cookie", "Molasses Cookie", "Heart Cookie", "Cookie" }` and gives no extra reward.
6. `NewYears27_06_LaunchSpots` - "The Grand Finale": 3 launch spots along the docks; no rewards.
7. `NewYears27_07_MainFuse` - "Light It Up": light the main fuse; rewards `Rod` Countdown Caster, `ItemOrFish` New Year Nessie Firework x5, `Bait` Firecracker x50.

`CollectionService` tag `NewYears27Step` marks the launch tubes, banners, launch spots, test firework and main fuse. `NewYears27StepController` reads `Quest`/`Objective` attributes and drives their visibility and prompts. Side quest steps complete at the Boomer NPC.

#### Tube Hunt - Launch Tube map (`NewYears27_02_LaunchTubes`)

- Six models under `Workspace.world.map.Moosewood.NewYears`: `launchTube1` to `launchTube6`, tagged `NewYears27Step` with `Quest = "NewYears27_02_LaunchTubes"` and `Objective = "1-1"` to `"1-6"`.
- Live positions, December 31, 2026 (model pivot, rounded):
  - Launch Tube 1: `(436.4, 147.6, 204.4)` - prompt `Cube` at `(436.36, 147.81, 204.36)`
  - Launch Tube 2: `(504.0, 148.4, 290.0)`
  - Launch Tube 3: `(606.0, 161.4, 257.0)`
  - Launch Tube 4: `(402.0, 131.8, 332.0)`
  - Launch Tube 5: `(582.0, 161.2, 206.0)`
  - Launch Tube 6: `(462.0, 148.7, 254.0)`
- Prompt layout: `ProximityPrompt` directly under the tube's `Cube` BasePart with `ActionText = "Pick up"`, `ObjectText = "Launch Tube"`, `HoldDuration = 0`, `MaxActivationDistance = 8`, `RequiresLineOfSight = false`.
- Objective values: `QuestShared:GetObjectiveValue(LP, "NewYears27_02_LaunchTubes", "1-N")` returns 0 or 1 per tube, and index `1` returns the main count 0-6. Firing `fireproximityprompt(prompt)` from within 8 studs set `1-1` to 1 and the main objective to 1. Quest state stays `InProgress` (2) while collecting; after all 6 are collected, talking to Boomer sets `NewYears27_02_LaunchTubes` to `RewardClaimed` (4) and starts `NewYears27_03_Mutations` (state 2).
- Boomer prompt: `ProximityPrompt` directly under `Workspace.world.map.Moosewood.NewYears.NPCs.Boomer` (`ActionText = "Talk"`, `ObjectText = "Boomer"`, `HoldDuration = 0`, `MaxActivationDistance = 7`, `RequiresLineOfSight = false`). Stand within 7 studs and fire `fireproximityprompt`; in the live Tube Hunt hand-in the first fire did not flip the quest, the second fire (same automation loop) completed it and started the next quest.
- `lunarium.space` v1.7.0 adds a `New Years` tab with `newYearsAutoTubes` (active toggle, `noFlag`, never saved) and `newYearsAutoHandIn` (default true). It reads `QuestShared`, skips collected tubes, teleports to each remaining tube using the live `Cube` position or fallback coordinates, waits for streaming, fires the prompt, waits for the objective tick, then returns to Boomer and fires his prompt up to 4 times until the quest reaches state 4. Live run: started at 1/6, picked tubes 2-6 in order, fired Boomer prompt twice, ended with Tube Hunt state 4 and A Splash of Color state 2.

### Quest items (`shared.modules.library.items`)

- Gunpowder Pouch: icon `rbxassetid://127765763820903`, Rarity Limited, "Quest Item\nOne of Boomer's missing Firework Supplies. Still dry, somehow.", `Untradeable = true`, `BlockStorage = true`, `OnlyBuyOne = true`.
- Fuse Spool: icon `rbxassetid://113767672143866`, same flags, "Keep it away from open flames."
- Shell Casings: icon `rbxassetid://103294151618226`, same flags, "Launched clean across the sea."
- The client dump does not contain drop percentages (server-only). Live behavior on 2026-12-31: the three items are bonus catches while fishing in the right area, any rod, no Firecracker bait needed. They tick the objective when caught and stay in inventory until handed to Boomer.
- Verified live spots and results (Heaven's Rod; Lunarium Auto Fish for the Sunstone part):
  - Gunpowder Pouch: Roslit inner bay docks at `(-1494, 135, 636)` facing north; dropped on the 5th bay catch (Common Crate, Ribbon Eel, Pufferfish, Clownfish, Translator Core). Outer ocean spot at `(-1436, 134, 742)` gave Roslit Bay Ocean fish only and no drop in 9 casts.
  - Fuse Spool: Sunstone shore at `(-1056, 138, -1132)` facing east; dropped after a long session, alongside Sunstone fish (Longtail Bass, Red Tang, Sweetfish, Glassfish, Trumpetfish, Chinfish, Voltfish, etc.).
  - Shell Casings: Terrapin west beach at `(-270, 142, 1950)` facing west; dropped on the first catch (Largemouth Bass) after ~6.6 s.
- Hand-in: after all three items are in inventory, talk to Boomer in Moosewood (within 7 studs of his prompt). The quest `CompletedDescription` is "Bring the supplies back to Boomer." and the next quest requires `QuestComplete`; in the same live session the account advanced from The Workshop Accident to Tube Hunt, confirming the dialog turn-in. The raw Boomer prompt did not show anything when fired from 8.6 studs (outside his 7-stud `MaxActivationDistance`).

#### Light It Up turn-in and New Year Nessie auto (v1.8.0)

- On the test account the final quest `NewYears27_07_MainFuse` ("Light It Up") reached state 3 (`Finished`) with objective 1 (`Light the main fuse`) at 1/1, reward not collected and Countdown Caster not owned. Firing Boomer's `ProximityPrompt` alone did not finish the turn-in: it opens the legacy dialog option billboard **`PlayerGui.options`** (BillboardGui, `Enabled = true`) containing frames named `1option`, `2option`, ... each with a `TextLabel` named `text` and an `ImageButton` named `button`.
- Boomer's final turn-in option text was `["I saw it."]`. Clicking it with `firesignal(button.MouseButton1Click)` (the button also has a `MouseButton1Click` connection) set `NewYears27_07_MainFuse` to state 4 (`RewardClaimed`), made `IsRewardCollected` true, destroyed the options GUI and granted Countdown Caster (`PlayerDataReplicator:Index({"Rods"})["Countdown Caster"]` became non-nil).
- Boomer prompt: `ActionText = "Talk"`, `ObjectText = "Boomer"`, `HoldDuration = 0`, `MaxActivationDistance = 7`, `RequiresLineOfSight = false`; prompt is directly under the Boomer Model at `(370.04, 134.55, 217.91)`. Firing `fireproximityprompt` or pressing real `E` through `VirtualInputManager` opens the option billboard when within ~5 studs; the option still has to be clicked. `Prompt.Triggered` had 1 client connection.
- New Year Nessie eligibility: `EventConfig.NewYears27.NessieRequiredQuestId = "NewYears27_07_MainFuse"`; patch notes say she can be hooked at **any** fishing location after finishing Boomer's questline. `EventConfig.NewYears27:IsActive()` was true on Jan 1, 2027; `IsRewardActive()` was false (the reward window ended Jan 2, 2027 05:00 UTC and is separate from Nessie fishing).
- Bait live data path: `require(RS.client.modules.legacyLocalPlayerData).fetch():FindFirstChild("Stats"):FindFirstChild("bait")`; children are `bait_<Name>` NumberValue counts and `.Value` on the folder is the equipped bait name (e.g. `"None"`, `"Truffle Worm"`). Equip remote: `ReplicatedStorage.packages.Net:FindFirstChild("RE/Bait/Equip")` (RemoteEvent), `FireServer("Truffle Worm")`. Live: equipped changed from `None` to `Truffle Worm`, count started at 244 and decreased as casts consumed it. Do not fire `RE/BuyBait/Show` or `RE/BoostBaitModifier` as equip remotes.
- Celebration buff live: `require(RS.client.legacyControllers.StatusEffectsController):GetStatusesOfType("Celebration")` returned an array of 1 entry: `{ Id = "Celebration", Data = { ProgressSpeed = 0, Stack = 1, NewYearsNessieMult = 1, LuckMultiply = 1 }, EndTime = 1799514000 }` with no nearby players. `GetAllStatuses()` exposes the same entry. Community patch notes describe the maximum as up to 3x Luck, +10% Progress Speed and higher New Year Nessie odds while fishing near other players; the live panel in the hub shows the exact current `Stack`, `LuckMultiply`, `NewYearsNessieMult` and `ProgressSpeed`.
- Bestiary detection: `require(RS.client.legacyControllers.DataController).BestiaryReplicator.Data.Bestiary["New Year Nessie"]` is `nil` before the catch (397 entries total on the test account); after the catch it should become non-nil. Time of day comes from `game:GetService("Lighting").ClockTime` (night treated as `>= 18` or `< 6`; live 19.2-21.1).
- Moosewood Docks auto spot: stand `(305, 136, 216.5)`, look `(250, 126, 216.5)`; water is west/north/south of the dock (zones: `Moosewood Docks` parts around `(315.5, 110.3, 214.9)` and `(321.8, 109.9, 261.3)`). Live Auto Fish catches there included Sockeye Salmon, Trout, Flounder, Mackerel, Snook and Cataclysm Carp.
- Hub v1.8.0 **Auto Catch New Year Nessie** (`New Years` tab): active toggle `newYearsNessieAuto` (`noFlag`, never saved/auto-started) plus saved `newYearsNessieTruffle` (default true). Flow: check `EventConfig.NewYears27:IsActive()` -> read `NewYears27_07_MainFuse` state; if 3, teleport to Boomer, fire prompt, click positive dialog option (`"I saw it."`) until state 4; if 1/2 notify locked. If `newYearsNessieTruffle` and `bait_Truffle Worm > 0`, equip Truffle Worm via `RE/Bait/Equip` and remember the previous bait; teleport Moosewood Docks; save `fishPreset` / `fishCastDelay` / `fishAutoEquip` / `fishAutoShake`; force `"Blatant (risky)"`, cast delay 0.3, auto-equip and auto-shake on; reset rod remote; `startAutoFish()`. While fishing it polls `fishStats.caught` + `fishStats.lastFish == "New Year Nessie"` and the Bestiary transition, updates Status / Nessie hunt paragraphs every 0.4 s, HUD badge `NESSIE`, STOP/Unload integration. On catch or stop it calls `stopAutoFish`, restores the saved Auto Fish settings and previous bait, and clears the toggle. API: `StartNessieHunt()`, `StopNessieHunt()`, `Nessie`.
- Auto Catch New Year Nessie is a **temporary New Years 2027 event feature** and should be removed after the event ends on January 9, 2027 17:00 UTC along with the rest of the `New Years` tab; removal checklist is in the blog post.
- Live v1.8.0 run on Jan 1, 2027 (client 13988): `StartNessieHunt` (after the final reward was already claimed on the account) saw `IsRewardCollected = true`, confirmed Truffle Worm equipped, moved to Moosewood Docks, started Auto Fish Blatant + Auto shake and caught 43 fish in 44 casts (Trout, Flounder, Sockeye Salmon, Mackerel, Snook, Cataclysm Carp, Anchovy, Red Snapper and others) with Celebration stack 1 / x1 multipliers and the Bestiary still nil. No New Year Nessie appeared in that short run (first-catch odds are about 1/150, so this is expected). `StopNessieHunt` stopped Auto Fish, restored `fishCastDelay` to 1.0 and cleared `newYearsNessieAuto`; Truffle Worm stayed equipped because it was already equipped before the run. The Boomer turn-in helper uses the exact `firesignal(button.MouseButton1Click)` click verified manually above; no second account was available to rerun the state-3 claim automatically end-to-end.

### Countdown Caster (`shared.modules.library.rods`)

- Icon `rbxassetid://102202423502286`, `Unregistered = true`, `Unpurchasable = true`, `From = "New Years"`, Hint "Obtainable during New Years."
- `ProgressEfficiency = 0.27`, `Luck = 127`, `LureSpeed = -27`, `Strength = 2027000`, `LineDistance = 27`, `Resilience = 27`, `Control = 0.27`.
- Description: "Only obtainable during New Years;\nA rod that counts down from 10 as you reel! At 0, fireworks burst across the bar and stun the fish for 2 seconds. All fish have a 25% chance to be Countdown."
- `MutationPool = { Countdown = 25 }`, `ClientFishingPassives.CountdownCaster = { Countdown = 10, BreakThreshold = 0.2, CountThreshold = 0.7, BreakTime = 0.5, CooldownTime = 2, FireworkCount = 7, FireworkInterval = 0.15, CompleteStunTime = 2, CompleteProgress = 15 }`.
- Passive module `LocalPassive.CountdownCaster`: `OnBarDirectionChange` calls `OnClick`; clicks under 0.2 s fail, clicks under 0.7 s (or before countdown starts) decrement the countdown, otherwise fail. At 0, `Complete` stuns the fish, plays 7 firework bursts at 0.15 s intervals, each adding `CompleteProgress / FireworkCount` (15 total), then starts a 2 s cooldown.

### New Year Nessie (`shared.modules.library.fish`)

- `WeightPool = { 20000, 40000 }`, `Chance = 0`, `BlockPassiveCapture = 2`, Rarity Limited, Resilience -20.27, `ForcedProgressEfficiency = 0.27`, `Price = 20270`, `XP = 20270`, Seasons Winter, Weather Clear, `FavouriteBait = "Truffle Worm"`, `FavouriteTime = "Night"`, `AnnounceInChat = true`, `FromLimited = "New Years 2027"`, `From = "New Years 2027"`.
- Hint: "Only obtainable during New Years. Help Boomer put on his firework show first; she's drawn to wherever anglers are celebrating together!"; `NewYears27.NessieRequiredQuestId = "NewYears27_07_MainFuse"`.
- `ClientFishingPassives.NewYearsNessieBehavior = { Countdown = 10, CooldownTime = 2, FireworkCount = 7, FireworkInterval = 0.15, FireworkSize = 0.15, HitProgress = -5 }` - fireworks that overlap the player's bar subtract 5 progress (`LocalPassive.NewYearsNessieBehavior`).
- `shared.modules.library.statuseffects.Celebration`: boosts `LuckMultiply`, `ProgressSpeed` and `New Year Nessie` catch chance via `Generic_BoostFishChances`; text says "Fish near other players to increase!".

### Firecracker bait (`shared.modules.library.bait`)

- `Firecracker`: Limited, Lure 15, PreferredLuck 0, Luck 90, Resilience 15, Disturbance 1, `Limited = true`, `Mutation = "Firecracking"`.
- `ClientFishingPassives.FirecrackerBait = { IntervalMin = 5, IntervalMax = 6, ProgressGain = 2, StunTime = 0.25, IsSlash = true }` (`LocalPassive.FirecrackerBait` launches a firework slash every 5-6 s, adds +2 progress and stuns the fish for 0.25 s).

### Items, fireworks, bottle and remotes

- Fireworks in `library.items`: Fish Skeleton, C$, Fishing Rod, Megalodon, Kraken, Fisch Logo and 2027 Firework all have `Price = 2500`, `Rarity = "Limited"`, `LogEconomy = "Fisch Fireworks"`. New Year Nessie Firework is Limited, unpurchasable (`Price = 1e999`). Legacy New Years Firework is unpurchasable, New Years Firework Rocket is untradeable/unpurchasable.
- Boomer's firework shop: client at `client.legacyControllers.NewYears27Controller.Controllers.BoomerShopController`, remotes `BoomerShop/Open` (RemoteEvent, server sends the firework list, balance and max amount) and `BoomerShop/Purchase` (RemoteFunction, `InvokeServer(selected, amount)` -> `ok, reason, balance`).
- New Years Exclusives: client `client.legacyControllers.NewYearsExclusivesController`, remotes `NewYearsExclusives/Open` (RE), `NewYearsExclusives/Spin` (RF, returns spin index), `NewYearsExclusives/Claim` (RE). Spin costs 1000 Peppermints; duplicate refund 250.
- New Years Message in a Bottle: item `Price = 500`, `OnlyBuyOne = true`, `Untradeable = true`, `BlockStorage = true`; `Requirements.DataValues` path `NewYears27.Bottle` expected nil. Controller `client.legacyControllers.NewYearsBottleController`, remote `NewYearsBottle/Send` (RemoteFunction `InvokeServer(fishId, message)`); dialog warns the fish is gone until next New Year's and its mutation becomes Vintage.
- Firework display cutscene: `client.legacyControllers.CutsceneController.Cutscenes.NewYears27Fireworks` (Boomer line "She's... she's out there somewhere now. Go catch her!"); `NewYears27/TestLaunch` RemoteEvent launches the player at the test firework.
