# Knife For Animals — automation recipe

Game: **Knife For Animals** · PlaceId `103535451445` · Researched December 2026 · Lunarium script `games/knifeforanimals.lua` v1.0.0

## Remote interfaces

| Remote | Kind | Payload / use |
| --- | --- | --- |
| `KnifeThrow` | RemoteEvent | `FireServer("throw", { id = animal.id, from = Vector3, to = Vector3 })`; also `("move", {kind, name})`, `("hold", bool)` for visuals. Server echoes `("throw", LocalPlayer, {id, from, to, castId, windup, duration})` |
| `KnifeField` | RemoteEvent | Server: `("add", data)`, `("remove", id, reason)`, `("reach", id, bool)`, `("sync", table)`. Client sends `("ready")` |
| `CatchResult` | RemoteEvent | Server → client catch result: `caught`, `reason`, `speciesId`, `rarity`, `income`, `mutationName`, `size`, `isNew`, `autoSold`, `petId`, `oneIn`, `areaId`, `zone`, `baitId`, `weightKg`, ... |
| `BaitAction` | RemoteFunction | `InvokeServer("Buy", baitId)` / `("Equip", baitId)` → `{ok, reason?}` |
| `PetEquipmentAction` | RemoteEvent | `FireServer("EquipBest")`, `("Upgrade")` (pet capacity), `("Equip", name)`, `("Unequip", name)`, `("Sell", name)`, `("SellAll")` |
| `SellInventoryItems` | RemoteFunction | `InvokeServer({storageIds})` → `{sold, total}` |
| `PlaceInventoryItem` | RemoteEvent | `FireServer("Pets"/"Eggs", storageId, x, z, yaw)` in base pen space |
| `ProgressionAction` | RemoteEvent | `FireServer("UpgradeTreadmill")` / `("UpgradeBase")` — requires standing near the corresponding base upgrade sign |
| `TreadmillTap` | RemoteEvent | `FireServer(offer)` where `offer = LocalPlayer:GetAttribute("TreadmillTapOffer")` and `workspace:GetServerTimeNow() < TreadmillTapOfferEndsAt` |
| `ExitTreadmill` | RemoteEvent | `FireServer()` |
| `TreadmillReward` | RemoteEvent | Server visual reward event `(amount, ...)` |
| `SettingsAction` | RemoteEvent | `FireServer("skipFilms", true)`, `("autoSell", rarity, true/false)`, `("autoSellOff", true)`, `("walkSpeed", n)`, `("graphics", "Low"/"High")`, `("effects", bool)` |
| `PlaytimeAction` | RemoteFunction | `InvokeServer("Claim", seconds)` → `{ok, reward={kind, amount}}` |
| `DailyRewardAction` | RemoteFunction | `InvokeServer("Claim")` → `{ok, reason}` |
| `FreeGiftAction` | RemoteFunction | `InvokeServer("Claim")` (needs proximity — returned `TooFar` from deck) |
| `HatchHeldEgg` | RemoteFunction | `("Hatch", ...)` / `("Done", petId)` |

## State sources

- Attributes: `ThrowLevel`, `ThrowXp`, `ThrowXpNext`, `ThrowPower`, `TreadmillLevel`, `TreadmillStepReward`, `TreadmillTapOffer`, `TreadmillTapOfferEndsAt`, `OnTreadmill`, `EquippedBait`, `EquippedPetCount`, `PetCapacity`, `PetCapacityUpgradeCost`, `PetCapacityUpgradeSlots`, `BackpackFull`.
- `LocalPlayer.PetInventory` / `EquippedPets`: StringValues with `Value = speciesId`; attributes `DisplayName`, `IncomePerSecond`, `Rarity`, `SellValue`, `WeightKg`, `MutationIds`, `Quantity`.
- Base model: `workspace.Map.Bases` child with `OwnerUserId == LocalPlayer.UserId`; attributes `BaseLevel`, `BaseUpgradeCost`, `TreadmillLevel`, `TreadmillStepReward`, `TreadmillUpgradeCost`, `TreadmillUnlocked`; children `_Treadmill` (`TrainingCircle.Circle` at ~(-33,4,-79)), `TreadmillSign.UpgradeButton.ButtonTop` (~(-25,4.4,-69.3)), `BaseSign`.
- Snapshot: `require(ReplicatedStorage.Shared.Game.Data).client()` returns `coins`, `foodsOwned`, `equippedFood`, `settings` (incl. `skipFilms`, `autoSell`), `throwLevel`, `treadmillLevel`, `dailyRewards`, `playtime`, etc. `DataClient.coins()` returns coins.
- `FieldController` (`PlayerScripts.Client.Controllers`): `list()` animals, `get(id)`, `aimPoint(animal)`.
- Config: `ContentConfig.Animals` (216 species: `DisplayName`, `Rarity`, `IncomePerSecond`), `Rarities[rarity].Order`, `Baits[1..50]` (`Id`, `Price`, `Rarity`, `Tier`), `Progression` (`InventoryLimit = 250`, `BaseLevels`, `TreadmillLevels`, `MaxHatchingEggs = 10`), `Catch`. `ThrowPower.reach(level) = 18 + 5 * (level - 1)`; `maxLevel` observed 2283.

## Recipes

### Auto Farm (stand still, no animations)

1. Teleport to deck `(x = average of deck.x0/x1, y = deck.y + 3, z = deck.z0 + 6.5)` (~`11.5, 7, -24.5` when deck bounds x -28.5..51.5, z -31..-19, y 4) when not on deck; call `KnifeStage.stop()` first if the aiming stage is active.
2. Enable `SettingsAction:FireServer("skipFilms", true)`.
3. Loop: if not `waiting` and `now >= nextThrowAt`: ensure `Knife` tool is equipped in `Character`; pick reachable animal with highest base `IncomePerSecond` (tie-break rarity order, distance); send `KnifeThrow:FireServer("throw", {id, from = head.Position + camera.CFrame:VectorToWorldSpace(Vector3.new(0.6,-0.5,-1.5)), to = FieldController.aimPoint(animal)})`; set `waiting = true`, `waitDeadline = now + 2.6`.
4. On `CatchResult`:
   - `caught=true`: notify `rarity`, `speciesId` display name, `income` `$/s`, `mutationName`, `size`, `isNew`, `autoSold`; set `nextThrowAt = now + gap` (gap starts 3.25s); schedule EquipBest.
   - `TooSoon`: `gap = min(4.5, max(3.25, gap) + 0.2)`, retry in 0.5s.
   - `BackpackFull`: sell worst pets then resume.
5. Live result: 5 catches in 16s, character never moved from `20.5,7,-24.5`; e.g. `Shoebill Rare $266K/s Rainbow`, `Cow Uncommon $774K/s autoSold=15,496,400`.

### Auto Train

- Teleport to `base._Treadmill.TrainingCircle.Circle.Position + Vector3.new(0, 3.2, 0)`, wait ~1s → `OnTreadmill` true; the game awards Throw XP automatically.
- Every tick: if `TreadmillTapOffer` is a number and `now < TreadmillTapOfferEndsAt` and offer ~= lastOffer → `TreadmillTap:FireServer(offer)`. Clear lastOffer when nil.
- Stop: `ExitTreadmill:FireServer()`, wait until `OnTreadmill` false.
- Live: 6s on treadmill took Throw Level 125→128; earlier test 6→10 in 8s; tap boosts claimed.

### Auto Equip / Sell / Knives / Upgrades / Claims

- EquipBest: `PetEquipmentAction:FireServer("EquipBest")` when `PetInventory` has children (after catches).
- Sell worst: when backpack count ≥ 65% of 250 or `BackpackFull`: sort `PetInventory` by `IncomePerSecond`, keep best ~50%, `SellInventoryItems:InvokeServer(lowestIds)` (skip favourites). Auto-sell Common/Uncommon via `SettingsAction("autoSell", rarity, true)`.
- Knives: `Bait.bestToBuy(snapshot)` → `BaitAction:InvokeServer("Buy", id)` (notify + equip if needed); if `equippedFood ~= bestOwnedId` → `InvokeServer("Equip", bestId)`; then re-ensure Knife tool in character.
- Pet capacity: `PetEquipmentAction:FireServer("Upgrade")` when `PetCapacityUpgradeCost <= coins`.
- Treadmill/Base: teleport to `UpgradeButton.ButtonTop + (0,4,0)` (find within `TreadmillSign`/`BaseSign`), wait 0.5s, `ProgressionAction:FireServer("UpgradeTreadmill"/"UpgradeBase")`, wait 0.8s, verify attribute level increased. Costs from `ContentConfig.Progression.TreadmillLevels/BaseLevels`.
- Playtime: `PlaytimeGifts.state(snapshot, serverNow)` → for ready gifts `PlaytimeAction:InvokeServer("Claim", gift.seconds)`; space claims ~1.2s (otherwise `Busy`). Daily: `DailyRewards.state(snapshot.dailyRewards, serverNow).ready` → `DailyRewardAction:InvokeServer("Claim")`.
- Rewards observed: cash (330k, 670k, ...), Animal, Lucky casts, XP (36,667,400).

### Full AFK Loop

- Start: turn on every helper preference toggle, then repeat cycle: **progression sweep** (claims, EquipBest, sell worst, upgrades, knife) → **train phase** (`afkTrainSeconds` default 30, tap boosts) → **catch phase** (`afkCatchSeconds` default 45, auto EquipBest after catches, adaptive cooldown) → repeat.
- Live test with 10s/12s phases: train 64→70 (+2 taps), catch 3 in 12s, cycle 2 training 70→75, stop left treadmill and all toggles off.

## Pitfalls

- `KnifeStage.stop()` before teleporting to deck if the use was aiming manually.
- Ensure Knife tool is actually in `Character`; after knife/bait changes the old tool may be gone for a moment.
- Server cooldown is real: don't fire again before result; adapt on `TooSoon`.
- Teleporting for upgrades requires proximity to sign; from the deck the call silently failed.
- `freeGift` requires proximity to the gift location (`TooFar` from deck).
- Raw GitHub caching can serve old script during live tests — use commit-SHA URL.
