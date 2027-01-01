# Knife For Animals — technical notes

**Game:** Knife For Animals · **PlaceId:** `103535523451445` · **Version observed:** December 2026

These notes come from live module inspection (`require` on replicated modules), dumping and decompiling selected client controllers (`KnifeController`, `FieldController`, `TreadmillTapController`, `ProgressionController`, `ToolbarController`, `HudController`, `PlacementController`, `SellAnimalsPanel`, `BaitShopController`, `SettingsController`, `PlaytimeController`, `DailyRewardController`, `FusePodController`, `FusionHudController`) and live probes.

## Remote interfaces

All remotes live in `ReplicatedStorage.Remotes` (71 remotes total).

| Remote | Kind | Payload / usage |
| --- | --- | --- |
| `KnifeThrow` | RemoteEvent | Client → server: `("throw", { id = number, from = Vector3, to = Vector3 })`; also `("move", {kind, name})`, `("hold", bool)` for view. Server → client: broadcast `("throw", player, {id, from, to, castId, windup, duration})` and `("miss", {id, off})` |
| `KnifeField` | RemoteEvent | Server → client: `("add", animalData)`, `("remove", id, reason)`, `("reach", id, bool)`, `("sync", table)`. Client → server: `("ready")` |
| `CatchResult` | RemoteEvent | Server → client catch result (see payload below) |
| `CatchToast` | RemoteEvent | Server → client visual catch toast data |
| `BaitAction` | RemoteFunction | `InvokeServer("Buy", baitId)` or `("Equip", baitId)` → `{ok = bool, reason?}`. Buying the next bait unlocks its matching knife |
| `PetEquipmentAction` | RemoteEvent | `FireServer("EquipBest")`, `("Upgrade")` (pet capacity), `("Equip", Name)`, `("Unequip", Name)`, `("Sell", Name)`, `("SellAll")` |
| `SellInventoryItems` | RemoteFunction | `InvokeServer(arrayOfStorageIds)` → `{sold = n, total = cash}`. Storage ids are child names of `Player.PetInventory` |
| `PlaceInventoryItem` | RemoteEvent | `FireServer(category, storageId, x, z, yaw)` — category `"Pets"` or `"Eggs"`, coordinates in base pen space |
| `ProgressionAction` | RemoteEvent | `FireServer("UpgradeTreadmill")` or `("UpgradeBase")`; requires being near the matching upgrade sign at your base |
| `TreadmillTap` | RemoteEvent | `FireServer(offer)` where `offer = LocalPlayer:GetAttribute("TreadmillTapOffer")` and `workspace:GetServerTimeNow() < TreadmillTapOfferEndsAt` |
| `ExitTreadmill` | RemoteEvent | `FireServer()` — leaves treadmill training |
| `TreadmillReward` | RemoteEvent | Server → client visual reward popup (`amount, ...`) |
| `SettingsAction` | RemoteEvent | `FireServer(key, ...)`: `("skipFilms", bool)`, `("autoSell", rarity, bool)`, `("autoSellOff", true)`, `("walkSpeed", n)`, `("graphics", "Low"/"High")`, `("effects", bool)`, `("hotbar", ...)`, `("throwPower", pick)` |
| `PlaytimeAction` | RemoteFunction | `InvokeServer("Claim", seconds)` → `{ok, reward = {kind, amount}}`; `InvokeServer("Seen")` |
| `DailyRewardAction` | RemoteFunction | `InvokeServer("Claim")` → `{ok, reason?, readyAt?, day?}` |
| `FreeGiftAction` | RemoteFunction | `InvokeServer("Claim")` (requires proximity to the gift — returned `{ok=false, reason="TooFar"}` from the deck) |
| `HatchingEggAction`, `InstantHatch`, `HatchHeldEgg`, `HoldInventoryEgg`, `HoldInventoryPet`, `FusePets`, `OpenFuseMachine` | mixed | Egg hatching, holding items, pet fusion |
| `ShopAction`, `PackAction`, `FreeAnimalAction`, `DailyMissionAction`, `Gacha/Index` remotes | mixed | Robux shop, packs, index rewards, missions |

## Catch result payload (`CatchResult`)

Observed live fields:

```
areaId = "Area1"
baitId = "Shrimp"
castId = 22030.011489410885
caught = true
depth = 0.1965
income = 52
isNew = false
luck = 1
mutation = "Ruby"            (optional)
mutationName = "Galaxy"      (optional display mutation)
oneIn = 1200
petId = "114303cc-..."
rarity = "Epic"
size = "BIG", sizeUps = 1    (optional)
skippable = true
speciesId = "Chicken"
weightKg = 10.125
zone = 1, zoneLuck = 1.4966
```

On failure: `{ castId = ..., caught = false, reason = "TooSoon" }` (also `"BackpackFull"`). Other possible reasons seen in controllers include `"TooFar"`, `"Missed"` etc.

`income` is the final computed income after mutation and size multipliers, so it can be much higher than the base value (a `Chicken` has base 25 $/s but a caught `[GALAXY] Koala`-style mutated pet can show hundreds or thousands).

## Animal field & targeting

Client `FieldController` (`PlayerScripts.Client.Controllers.FieldController`) exposes:

- `list()` → array of active animals with fields: `id`, `speciesId`, `rarity`, `index`, `order`, `reachable`, `model`, `root`, `height`, `ground`, `scale`, `pos`, etc.
- `get(id)` → animal by id, `all()` → all active entries
- `aimPoint(animal)` → world `Vector3` target (root position + half height)
- `hold(id)`, `release(id, ...)`, `focus(id)`, `setAside(bool)` — visual/hold helpers

Server sends `KnifeField("reach", id, bool)` when an animal enters/leaves your throw range. Range is computed from `ThrowLevel`:

```
ThrowPower.BASE = 18, PER_LEVEL = 5, ORIGIN = 5
reach(level) = 18 + 5 * (level - 1)
ThrowPower attribute on the player equals reach(ThrowLevel)
```

`KnifeField.reach(level, pick)` adds `ThrowMeter.MAX_BONUS - ORIGIN`. `ContentConfig.ThrowPower.maxLevel()` returned **2283** at the time of research; treadmill StepRewards make leveling fast early on.

## Throw protocol & cooldown

1. `KnifeController` sends `KnifeThrow:FireServer("throw", { id, from, to })`:
   - `from` = Head position + `camera.CFrame:VectorToWorldSpace(Vector3.new(0.6, -0.5, -1.5))` (or `HumanoidRootPart.Position + (0,1.5,0)` when no Head)
   - `to` = `FieldController.aimPoint(animal)`
2. The server broadcasts the throw to everyone and replies to the thrower with the same remote (`"throw", LocalPlayer, { id, from, to, castId, windup, duration }`); the official `KnifeController` matches this against its pending throw.
3. `CatchResult` then arrives with `caught = true` or `false`.
4. The server rejects throws that come too quickly with `reason = "TooSoon"`. In live probes, throws 2.2 s after a successful catch returned `TooSoon`, while ~3.2 s worked consistently. Our hub starts at a **3.25 s** gap and adds `+0.2 s` on every `TooSoon`.

**Standing still:** the official client goes through `KnifeStage` (aiming camera, windup animation, flying knife, catch cinematic), and sets `skipFilms` to skip cutscenes. Our hub bypasses `KnifeStage` entirely and sends the throw remote directly, so the character never leaves the deck and no Continue prompt appears. With `SettingsAction("skipFilms", true)` the game also suppresses throw/catch films.

## Treadmill training

- Step onto `Base._Treadmill.TrainingCircle.Circle` (world coordinates tested: `(-33, 7.2, -79)`; circle at `(-33, 4, -79)`). The server sets `LocalPlayer:GetAttribute("OnTreadmill") == true` and starts awarding Throw XP on a timer.
- Attribute `TreadmillStepReward` on your base = XP per step (12,000 at level 1, 28,000 at level 2 in our test). `ContentConfig.Progression.TreadmillLevels` lists StepRewards doubling per level: `10000, 20000, 40000, 80000, 160000, 320000, 640000, ...` with growing `CashCost` (`45, 1800, 10800, 90000, 540000, 5400000, ...`).
- Throw XP needed increases with level (`ThrowXp`, `ThrowXpNext`). A single playtime reward gave ~36 million XP in testing.
- Tap boosts: the server sets `TreadmillTapOffer` (a numeric token) and `TreadmillTapOfferEndsAt` (server time). While `workspace:GetServerTimeNow() < TreadmillTapOfferEndsAt`, `TreadmillTap:FireServer(offer)` claims the boost. `TreadmillTapController` also guards repeated claims with the offer value.
- Leaving: `ExitTreadmill:FireServer()` teleports you to `TreadmillExit` (near the treadmill).

## Upgrades

| Upgrade | How | Cost source |
| --- | --- | --- |
| Pet capacity (+ equip slots) | `PetEquipmentAction:FireServer("Upgrade")` | `LocalPlayer:GetAttribute("PetCapacityUpgradeCost")` (36,000,000 at start), `PetCapacityUpgradeSlots` |
| Treadmill level | Near `Base.TreadmillSign.UpgradeButton.ButtonTop`, then `ProgressionAction:FireServer("UpgradeTreadmill")` | `ContentConfig.Progression.TreadmillLevels[level+1].CashCost` and `Base:GetAttribute("TreadmillUpgradeCost")` |
| Base level | Near `Base.BaseSign.UpgradeButton.ButtonTop`, then `ProgressionAction:FireServer("UpgradeBase")` | `ContentConfig.Progression.BaseLevels[level+1].CashCost` (36M, 1.8e13, ...); adds +1 pen slot and deeper pen |
| Knives / baits | `BaitAction:InvokeServer("Buy", id)` / `("Equip", id)` | `ContentConfig.Baits[i].Price`; `KnifeCatalog.byBait(id)` gives knife, `KnifeMultiplier.ofBait(id)` gives multiplier |

Progression controller shows the sign prompts in-world and fires `ProgressionAction("UpgradeTreadmill" / "UpgradeBase")`. Firing from far away did not upgrade in our test; teleporting next to `UpgradeButton.ButtonTop` worked.

## Knives, baits and multipliers

`Shared.Game.KnifeCatalog` has 28 knives (slots 1–28), each linked to a bait id. `KnifeMultiplier.BY_SLOT` values:

```
1, 1.2, 1.4, 1.6, 1.8, 2, 2.5, 3, 3.5, 4, 4.5, 5, 6, 7, 8, 9, 10, 12, 14, 16, 18, 20, 25, 30, 35, 40, 45, 50
```

- Slots 1–3: Hunting Knife, Combat Knife, Camo Knife (Common, prices 0 / 30 / 150).
- Slots 4–6: Bayonet, Gut Hook, Flip Knife (Uncommon, 67,500 / 180,000 / 6,750,000).
- Example top-end: Void Dragon Karambit slot 28 (×50) linked to bait `AngelPeach` at 6e35.
- Baits 29–50 exist (Sunflower … Cosmic Worm) but have no matching knife in the catalog; `KnifeMultiplier.ofBait` returns 1 for them. Buying them raises luck tiers for catches (`Bait.aim(level)` → `CatchRoll.AreaBaitBase` + `ownBaits`) rather than knife multiplier.

`Shared.Game.Bait` helpers: `owns(save, baitId)`, `equipped(save)`, `price(baitId)` (nil if not on sale), `bestToBuy(save)` (highest-priced affordable upgrade), `upgrades(save)`. The client data snapshot (`require(Shared.Game.Data).client()`) has `coins`, `foodsOwned`, `equippedFood` — exactly the shape these helpers expect.

## Pets, inventory and progression data

- `LocalPlayer.PetInventory` — unplaced caught pets (StringValue children, child `Name` is storage id, `Value` is speciesId; attributes: `DisplayName`, `IncomePerSecond`, `Rarity`, `SellValue`, `WeightKg`, `MutationIds`, `Quantity`).
- `LocalPlayer.EquippedPets` — pets placed in your pen (same value/attributes). `EquippedPetCount` and `PetCapacity` attributes track slots.
- `PetEquipmentAction("EquipBest")` moved all backpack pets into free pen slots in our test (e.g. 7→10 capacity) and picked high-income pets first.
- `SellInventoryItems:InvokeServer({storageId, ...})` sells backpack pets and returns `{sold, total}`; the official panel sends up to 200 ids per request with spacing.
- `ContentConfig.Progression.InventoryLimit = 250`, `MaxHatchingEggs = 10`; `BackpackFull` attribute becomes true at the limit. `PetCapacity` starts at 10; `PetInventory` pets do not generate income until equipped.
- Data snapshot via `require(ReplicatedStorage.Shared.Game.Data).client()` includes: `coins`, `foodsOwned`, `equippedFood`, `inventory`, `collectibles`, `discoveredSpecies`, `baseLevel`, `treadmillLevel`, `throwLevel`, `throwXp`, `settings` (with `skipFilms`, `autoSell`, `walkSpeed`, `graphics`, `effects`, ...), `dailyRewards`, `playtime`, `freeGiftClaimed`, `packsBought`, `claimedIndexRewards`, etc.
- `DataClient.coins` is a callable table that returns the current coins number; `DataClient()` returns the whole snapshot table.

## Content config summary

- **216 animals** across rarities: Common, Uncommon, Rare, Epic, Legendary, Mythic, Secret, Divine, Celestial, Eternal, Supreme, Sovereign, Cosmic. Each entry: `DisplayName`, `Rarity`, `IncomePerSecond`, `AverageWeightKg`, `Base`, optional `AsArea`.
- **19 areas** (`Area1`…`Area19`) with eggs; `SeaLane` defines area lengths along the lane and `ZonesPerArea`.
- **Catch rules** live in `ContentConfig.Catch` (`AreaBaitBase`, `AreaRolls`, `BaseOdds`, `LuckPower`, `MutationRolls`, `SizeRolls`, `RecentDivisors`, ...). Mutations: Emerald, Fused, Golden, Rainbow, Ruby, Shocked, Silver.
- **Fusion:** `FusePets:InvokeServer(...)` with logic in `FusionHudController` / `FusePodController`, costs a fee in seconds of income with mutation factors (`ContentConfig.Fusion.FeeMutationFactors`).
- **Mutations and size** multiply income; a caught pet's `IncomePerSecond` attribute already includes them.

## How the Lunarium script uses this

- **Auto Farm:** selects reachable animals from `FieldController.list()` and targets the highest `ContentConfig.Animals[speciesId].IncomePerSecond` with tie-break on rarity order and distance. Fires `KnifeThrow` directly, keeps `Knife` Tool equipped, and reacts to `CatchResult` for notifications and cooldown adaptation.
- **Auto Train:** teleports to the training circle, fires `TreadmillTap` offers and calls `ExitTreadmill` when done.
- **Auto Buy Knives:** uses `Bait.bestToBuy(snapshot)` and `BaitAction` Buy/Equip, then re-equips the Knife tool.
- **Auto Upgrades:** checks `PetCapacityUpgradeCost`, Treadmill/Base `CashCost` vs coins; teleports to signs for `ProgressionAction`.
- **Auto Equip / Sell (v1.1.0):** `EquipBest` after catches, game `autoSell` for Common/Uncommon, and **Auto-sell bad pets from inventory** via `SellInventoryItems` in batches of up to 200 with 0.4s spacing. It sorts `PetInventory` by `IncomePerSecond` ascending, skips favorites (`Shared.Game.Favorite.on` plus attribute fallbacks) and special pets (`GiftEgg.entry`, `LimitedAnimal.is`), starts at 55% of `InventoryLimit` (138/250), sells down to 35% (87/250, counting protected pets against the target) and runs immediately when `BackpackFull` is true. It runs in the progression sweep, proactively after catches in the catch phase and on every `farmTick`; the Full AFK Loop forces `farmSellWorst` on. Both percentages are saved sliders (`farmSellTriggerPct`, `farmSellKeepPct`), with a manual `SellBadPets` API/button.
- **Rewards:** `PlaytimeGifts.state(snapshot, serverTime)` → claim each ready gift with `PlaytimeAction("Claim", seconds)`; `DailyRewards.state(...)` → `DailyRewardAction("Claim")`.
