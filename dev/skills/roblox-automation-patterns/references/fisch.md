# Fisch — automation recipe

Game: **Fisch** · PlaceId `16732694052` · Lunarium script `games/fisch.lua` v1.6.0

## Auto Fish / money farm

- **Cast:** `ReplicatedStorage.packages.Net["RF/FishingRod/Cast"]:InvokeServer(power, true)` (power 40–100, default 95). Returns `false` if rejected.
- **Reset stuck cast:** `Net["RE/FishingRod/Reset"]:FireServer()`.
- **Rod state:** equipped rod Tool has child folder `values` → `state`:
  `1/2` equipping/unequipping, `3` equipped/idle, `4` casting, `5` waiting for bite, `6` LureShake, `7` hooked, `8` reeling, `9` landed.
- **Reeling:** get controller via `PlayerScripts.Client.Controllers` (`getReelController()`); `controller.ActiveReel` tells whether the minigame is active; `reel.ready` gates Legit input; `reel:InputStarted()` / `reel:InputEnded()` / `CurrentInputDirection` control the reel. Blatant preset finishes the moment the reel is active.
- **Auto shake:** `PlayerGui.shakeui.safezone` has a GuiButton; click with `firesignal(btn.Activated)` at ~0.26-0.32s cadence; never send the stop signal.
- **Equip rod:** `Humanoid:EquipTool(tool)`; detect rods by `values.state` in `Character`/`Backpack`.

## Economy, inventory & money farm

- **Coins:** `require(ReplicatedStorage.client.modules.legacyLocalPlayerData).fetch().Stats.coins` (ValueBase).
- **Inventory:** `require(ReplicatedStorage.client.legacyControllers.DataController).InventoryReplicator.Data.Inventory` — map `uniqueKey → {name, sub = {CaughtBy, Stack, Weight, Mutation?, Favourited?}}`.
- **Session-only selling:**
  - Snapshot keys at farm start (`knownInv`).
  - `ReplicatedStorage.events.SellAll:InvokeServer()` sells only newly caught sellable fish; old inventory fish are not sold (PreviewSellAll was 0 for pre-existing fish in tests).
  - Count only new keys whose `name` exists in `require(ReplicatedStorage.shared.modules.library).fish` (exclude NonFish/items) and not `Favourited`.
  - Final flush in stop: if any unsold new fish remain, call `SellAll` once more.
  - Measure real C$ delta from coin value before/after; rolling 60-second window for C$/hour (show "sampling..." for first 12s).
- **Money spots tested live:** Living Garden `(-2346, -320, -2956)` look `(-2346, -324.5, -2930)`; Castaway Cliffs `(601, 160, -1805)` look `(601, 155, -1859)`; The Depths `(958, -739, 1370)` look `(958, -750, 1442)`. Living Garden is best (Petal Ray, Orchid Anglerfish, Garden Crab, Flower Guardian). Totem tools popped at the spot: `Northstar Borealis Totem`, `Clearcast Totem` (equip retry, Activate + VirtualInputManager click, report used / not consumed).
- Farm config while running: `fishPreset="Blatant (risky)"`, `fishCastDelay=0.3`, `fishAutoEquip=true`; restore previous values on stop.

## Nuke minigame (decompiled algorithm)

Controllers: `ReplicatedStorage.client.legacyControllers.Items.Nukes.*NukeController` (shared logic; Atomic/Cursed/Love/Shady/Northstar variants).

- **Start:** `Net:RemoteEvent("Nuke").OnClientEvent` → `StartMinigame()`. GUI: `PlayerGui.NukeMinigame` (`Center.Marker.Pointer`, `Center.Left`=Q, `Center.Right`=E, `Center.SecondTimer`, `Timer`, `Finished`, `Background`).
- **State:** hidden angle starts 0, clamped `[-30, 30]`. `Pointer.Rotation = -90 + 180 * ((angle + 30) / 60) = 3 * angle`.
- **Inputs:** Q / Left → `angle -= 5`; E / Right → `angle += 5` (touch with `|angle| > 10` gives ±10). Keys: `Enum.KeyCode.Q/E`; gamepad L2/R2.
- **Drift tick:** `interval = 0.2` initially, `speed = 0.22`. Each tick after `interval`: `dt = now - lastTick`; `speed += 0.01 * dt`; `lastTick = now`; `interval = clamp(interval - 1.5 * dt, 0.001, 0.2)`; `angle = clamp(angle + sign(angle or random) * speed, -30, 30)`. After the first 0.2s tick the interval collapses to 0.001s, so drift runs nearly every frame and slowly accelerates.
- **Fail:** angle hits ±30 → client sends `Net:RemoteEvent("Nuke"):FireServer()` and StopMinigame(false) "You've triggered the Nuke!".
- **Success:** survive 10 seconds (`ServerTimeNow - start >= 10`) → StopMinigame(true) "You prevented the Nuke from exploding & stored it in your Inventory."
- **Auto-balance:** loop every frame while `NukeMinigame.Enabled`; read `Pointer.Rotation`; if `> 12` press Left (Q), if `< -12` press Right (E). Press by calling the button's `Activated` connection with fake `{ UserInputType = Enum.UserInputType.MouseButton1 }` (via `getconnections(btn.Activated)[1].Function`, fallback `firesignal(btn.Activated, fake)`). Deadband ±12° rotation keeps pointer around ±13° with ~8 presses/s; live local test succeeded in 10.1s, 97 presses, max rotation 12.9°, camera restored. Toggle defaults ON in Fisch (`nukeAutoBalance = true`).

## Rod of the Forgotten Fang auto-get

- **Recipe:** `require(ReplicatedStorage.shared.modules.library.recipes)["Rod Of The Forgotten Fang"]`: Meg's Fang ×2, Meg's Spine ×2, Lunar Thread ×1, Cost 500,000, Level 450, CraftOnce true.
- **Materials:** Meg's Fang / Meg's Spine are `library.fish` entries (`NonFish=true`, `Rarity="Mythical"`, `Chance=0.05`) found in pools `Ancient Isle Ocean` and `Livyatan Hunt`. Lunar Thread is an item (treasure chests/quests; already owned in tests).
- **Spot:** zone part `Workspace.zones.fishing["Ancient Isle Ocean"]` at `(5927, 98, 311)` size `(1109, 57, 1509)`. Shore fishing spot `(5565, 128.5, -195)` facing away from `(5927, 128.5, 311)`. Live catches: Ancient Isle fish and Meg's Fang ×2 within 3 catches in first test.
- **Crafting:** anvil `Workspace.RodCrafting.InteractPart.prompt` (prompt at part `(-3160,-743,1679)`, stand `(-3158,-741,1682)`). Wait up to ~7s for `RodCrafting` to stream in. `fireproximityprompt(prompt)` → UI `PlayerGui.hud.safezone.crafting` visible. Recipe buttons under `items.Rods` (ImageButton named `Rod Of The Forgotten Fang`); select with `firesignal(btn.Activated)` and verify `preview.itempreview.rodtitle.Text` contains name. Material rows under `preview.list` with `amount.Text` like `"0/2"`, `"1/1"`; cost `preview.Cost.Text`. Click `preview.Craft` with `firesignal(craftBtn.Activated)` (also try MouseButton1Down/Up/Click on retries). Confirm owned via `require(SharedDataHelper).indexNewFormat(LocalPlayer, {"Rods", "Rod Of The Forgotten Fang"})` (returns table when owned, nil otherwise).
- **Other rods noted:** Verdant Oath interactable `(-2168,-320,-3047)` prompt `"View [12,500,000 C$]"`; Ruinous Oath Legendary in `library.rods` tied to Chapel/Passage of Oaths (`zones.player["Passage of Oaths"]` at `(4313,-2463,-4683)`).

## WindUI modifications in Fisch 1.6.0

- Window `Size = UDim2.fromOffset(760, 580)`; top scrollable tabs layout surgery (see `lunarium-hub-development` skill); Rods tab groups Forgotten Fang, Auto-equip rod, Heaven's Rod, Apollo, planned rods; Nuke tab has auto-balance toggle (default ON) + live status.
