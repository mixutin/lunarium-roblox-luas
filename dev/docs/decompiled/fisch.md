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
