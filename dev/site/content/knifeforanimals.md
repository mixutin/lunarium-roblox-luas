# Knife For Animals Script

**Free Lunarium hub script for Knife For Animals** — auto farm, auto train, auto equip best, auto buy knives, auto upgrades and a full AFK progression loop. Loadstring works with the hub; direct script: `games/knifeforanimals.lua`.

**PlaceId:** `103535523451445` · **Version:** 1.1.0 · **Menu key:** `RightShift`

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

The hub detects Knife For Animals and loads the script automatically. You can also run `games/knifeforanimals.lua` directly.

## What it does

- **Auto Farm (with notifications):** throws at the best reachable animal, skips every throw/catch animation and cutscene, keeps your character standing still on the deck and never asks you to click Continue. Every catch shows a notification with **animal name, rarity, mutation, size and $/s income** — plus a native Roblox toast for Epic+ or new species.
- **Auto Train:** teleports to your base treadmill circle, stays on the treadmill to train Throw Level and claims every **Treadmill Tap** boost the moment it appears.
- **Auto Equip Best:** uses the game's Equip Best action to keep your pen filled with the highest-income animals you own.
- **Auto Buy Knives / Baits:** buys the best affordable bait from the bait shop (each bait unlocks its matching knife and multiplier) and always equips your best owned knife.
- **Auto Upgrades:** upgrades **pet capacity** (+1 equip slot), **Treadmill level** (more Throw XP per step) and **Base level** (+1 pen slot, deeper pen) whenever affordable. It teleports to your base signs only when needed.
- **Auto Sell & bad pet cleanup (new in 1.1.0):** turns on the game's auto-sell for Common and Uncommon catches, and continuously sells the **lowest-income pets from PetInventory** to keep free space. It starts at **55%** full by default and sells down to **35%** (both configurable), sells immediately when the game reports **BackpackFull** so throwing never gets stuck, sorts by `IncomePerSecond` (lowest first), skips favorites and special Gift Egg / Limited pets, and batches up to 200 pets per `SellInventoryItems` call with the game's 0.4s rate limit.
- **Auto Claim Rewards:** claims ready **playtime gifts** (cash, animals, boosts, Throw XP) and the **daily reward** automatically.
- **Skip Cutscenes:** applies the game's Skip Cutscenes setting so nothing interrupts automation.
- **Full AFK Loop:** one toggle that cycles **progression sweep → treadmill training → best-animal catching** forever, with adjustable phase lengths. It forces **Auto-sell bad pets from inventory** on, sells bad pets before the catch phase, between catches and immediately whenever **BackpackFull** blocks a throw, and shows **Sold N bad pets for +$X** on the AFK status line.

## Menu tabs

| Tab | What is inside |
| --- | --- |
| **Overview** | Start/Stop Full AFK Loop buttons, live status and session stats (coins, income, Throw Level, pets, catches) |
| **Auto Farm** | Enable Auto Farm toggle, status, session stats, Go to deck button, catch options (notifications, Roblox toasts, auto-sell Common/Uncommon, **Auto-sell bad pets from inventory**, start % slider, keep % slider, **Sell bad pets now** button) |
| **Auto Train** | Enable Auto Train toggle, status, Throw Level progress, tap boost counter, Go to Treadmill button |
| **Progression** | Auto-buy knives/baits, Auto Upgrades, Auto Equip Best, Auto claim playtime, Auto claim daily, Skip cutscenes, Run progression check now |
| **AFK Loop** | Enable Full AFK Loop, status, current phase, training phase length slider (10–180s), catching phase length slider (15–240s) |
| **Settings** | Menu keybind, config save/load/reset, Unload, About & credits |

## How Auto Farm works

Every cycle the script asks the game's `FieldController` for the current list of reachable animals, ranks them by base income per second (from `ContentConfig.Animals`) and picks the best one. It then sends a single throw to `KnifeThrow` with the animal id, a position near your character's head and the animal's aim point.

- Because the throw is sent directly instead of going through the aim/cinematic controller, **your character stays standing still** and no draw, flight or catch cutscene is played.
- The throw cooldown adapts automatically: it starts at 3.25 seconds and increases by 0.2 seconds whenever the server replies `TooSoon`.
- When the server sends `CatchResult`, the script reads the actual species, rarity, mutation, size, `$/s` income, `isNew` flag and `autoSold` value and turns it into a notification.
- A catch with `autoSold` (Common/Uncommon via the game's auto-sell setting) is reported as sold in the same notification.
- When no animal is reachable (for example at very low Throw Level) it waits on the deck and retries; raising Throw Level with Auto Train extends your range and unlocks better zones.

## How Auto Train works

1. The script finds your base (`Map.Bases` child with `OwnerUserId == LocalPlayer.UserId`), reads the `_Treadmill.TrainingCircle.Circle` position and teleports your character onto it.
2. Once `OnTreadmill` becomes true the game starts awarding Throw XP every step.
3. Whenever the server publishes `TreadmillTapOffer` with `TreadmillTapOfferEndsAt` in the future, the script fires `TreadmillTap:FireServer(offer)` once and counts the claimed boost.
4. On stop (or at the end of an AFK training phase) it fires `ExitTreadmill` and waits until you are off the treadmill.

## How Progression works

| System | Remote used | Details |
| --- | --- | --- |
| Knives / baits | `BaitAction:InvokeServer("Buy", baitId)` / `("Equip", baitId)` | Uses the game's own `Bait.bestToBuy` logic; buys the most expensive affordable upgrade, equips best owned bait, re-equips the Knife tool |
| Equip Best | `PetEquipmentAction:FireServer("EquipBest")` | Fills free pen slots and places better pets from `PetInventory` |
| Pet capacity | `PetEquipmentAction:FireServer("Upgrade")` | Costs `PetCapacityUpgradeCost`; adds `PetCapacityUpgradeSlots` |
| Treadmill level | `ProgressionAction:FireServer("UpgradeTreadmill")` near the Treadmill sign | Doubles XP per step each level; costs from `ContentConfig.Progression.TreadmillLevels` |
| Base level | `ProgressionAction:FireServer("UpgradeBase")` near the Base sign | +1 pen slot and deeper pen; base upgrades are expensive so they trigger only when affordable |
| Auto-sell bad pets | `SellInventoryItems:InvokeServer(ids)` | Sorts `PetInventory` by `IncomePerSecond` ascending, skips favorites and Gift Egg / Limited pets, sells lowest-income pets in batches of 200 when the backpack reaches the start % (default 55% of `InventoryLimit` = 138/250) or immediately on `BackpackFull`, down to the keep % (default 35% = 87/250). Protected favorites/special pets are counted when calculating how many sellable pets to remove |
| Playtime / daily | `PlaytimeAction:InvokeServer("Claim", seconds)` / `DailyRewardAction:InvokeServer("Claim")` | Claims ready rewards and notifies you |
| QoL settings | `SettingsAction:FireServer("skipFilms", true)` and `("autoSell", rarity, true)` | Makes the game itself skip cutscenes and auto-sell Common/Uncommon |

## Full AFK Loop

The Full AFK Loop toggle starts by switching on every helper (notifications, auto-sell, sell worst, auto tap, Auto Equip Best, auto knives, auto upgrades, playtime/daily claims, Skip Cutscenes) and then repeats:

1. **Progression sweep** — claims rewards, equips best pets, sells bad pets down to the keep % whenever the backpack is above the start %, buys pet capacity / treadmill / base upgrades and the best affordable knife.
2. **Training phase** — goes to the treadmill, claims tap boosts and trains for the configured number of seconds (default 30s).
3. **Catching phase** — goes to the deck, keeps checking `PetInventory` after every catch (selling bad pets when the start % is reached, and immediately if `BackpackFull` is set so throws cannot get stuck), catches the highest-income reachable animal for the configured number of seconds (default 45s) with notifications for each catch.

Stopping the loop exits the treadmill, cancels any pending throw and turns the AFK toggle off.

## Presets & API

Everything is automatic, and the script exposes `getgenv().LunariumSpace` for your own scripts:

```lua
local api = getgenv().LunariumSpace
api.StartFarm()        api.StopFarm()        api.ToggleFarm()
api.StartTrain()       api.StopTrain()       api.ToggleTrain()
api.StartAFK()         api.StopAFK()         api.ToggleAFK()
api.RunProgression(true)   -- buy/equip/upgrade/sell bad pets now
api.EquipBest()            -- Equip Best pets now
api.SellBadPets()          -- sell lowest-income non-favorite pets down to the keep % now
api.Refresh()              -- non-teleport progression check
api.SaveConfig()  api.LoadConfig()  api.ResetConfig()  api.Unload()
-- State: api.Farm, api.Train, api.AFK, api.Progression, api.FarmStats, api.Session, api.Config
```

## FAQ

### Does the throw loop really skip animations?

Yes. The script sends the throw directly to the server's `KnifeThrow` remote and turns on the game's Skip Cutscenes setting, so your character stays where it is and there is no Continue prompt. The catch result is read from the `CatchResult` remote and shown as a notification.

### Why do I sometimes see "missed: TooSoon"?

The server enforces a short cooldown between throws (about 3.2 seconds after a successful catch). The script adapts its delay automatically when it sees `TooSoon`.

### Which animals does it catch?

The reachable animal with the highest base income per second from `ContentConfig.Animals`. As your Throw Level goes up from treadmill training, more zones and better animals become reachable.

### Will it sell my good pets?

It keeps the best ones. In-game auto-sell is only enabled for Common and Uncommon rarities. **Auto-sell bad pets from inventory** always sells the **lowest `IncomePerSecond` pets first**, skips favorited pets and Gift Egg / Limited pets, and stops once the backpack is down to the **Keep best pets down to %** target (default 35% = about 87 of 250 pets; your top pets stay). You can change the start % (default 55%) and keep % sliders or turn the toggle off in the Auto Farm tab.

### Why was I stuck on "Backpack full" and could not throw?

`BackpackFull` makes the game refuse throws. In v1.1.0 the Full AFK Loop forces **Auto-sell bad pets from inventory** on: it prunes bad pets during the progression sweep, after catches in the catch phase, and **immediately when BackpackFull is detected**, then resumes throwing. If every pet in the backpack is favorited or a special Gift Egg / Limited animal there is nothing safe to sell; the status line tells you that instead of silently looping. Use the **Sell bad pets now** button or `api.SellBadPets()` to clear space manually.

### Is it safe to leave AFK?

The script performs normal game actions (throws, treadmill, shop, claims) with human-like delays and no memory editing. Use it at your own risk — see the [disclaimer](/disclaimer/).
