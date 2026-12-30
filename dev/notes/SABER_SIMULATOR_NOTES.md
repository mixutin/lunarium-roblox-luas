# Saber Simulator — Working Notes (lunarium.space)

> Paused 2026-12-29. Everything learned about **Saber Simulator** (PlaceId `3823781113`),
> the current state of the Saber hub script, and the pending **Auto Buy / Auto Upgrade** feature.
> Nothing has been published or deployed.

---

## 1. Current Files

| File | What it is | Status |
| --- | --- | --- |
| `lunarium.sabersim.luau` | Saber Simulator hub script (~1,571 lines, v1.0.0) | Loaded & live-tested (auto swing, auto sell, instant full sell) |
| `lunarium.hub.luau` | Public hub loader with moon loading animation + feature list + `GAMES` registry | Written, **not live-tested**, not published |
| `lunarium.space.luau` | Fisch harpoon hub | Working (previously live-verified); cleaned up (no "private build", moon icon) |
| `dumper.lua` | Volt game dumper v1.4 | Used to dump the game |

Planned hosting layout (NOT deployed — `/hub.lua` and `/games/sabersim.lua` currently 404):

```
https://lunarium.space/hub.lua          -> lunarium.hub.luau
https://lunarium.space/games/sabersim.lua -> lunarium.sabersim.luau
```

User runs: `loadstring(game:HttpGet("https://lunarium.space/hub.lua"))()`

---

## 2. Saber Hub Script — `lunarium.sabersim.luau`

### UI (WindUI, blue "Lunarium Blue" theme, `RightShift` toggle)

| Tab | Sections / elements |
| --- | --- |
| **Overview** | Hero ("Saber Simulator hub"), Quick Actions (Start auto swing, Stop auto swing, Sell Strength now), Live Status (Auto Swing, Auto Sell, Session, Character) |
| **Auto Swing** | Master toggle `swingEnabled` (never persisted) + status/stats; "Swing · Timing" (`swingUseGameCooldown`, `swingInterval` 0.1–3.0, `swingExtraDelay` 0–1, `swingHumanize`, `swingJitter` 0–0.5); "Swing · Tool" (`swingAutoEquip`) |
| **Auto Sell** | Master toggle `sellEnabled` (never persisted) + status/stats; "Sell · Timing" (`sellWhenFull`, `sellInterval` 5–600, `sellJitter` 0–60, `sellOnlyWhenStrength`, `sellImmediate`); "Sell · Wallet" (wallet readout, Sell Strength now button, "Works anywhere") |
| **Settings** | Menu keybind, Configuration (Save / Reload / Reset), Session → Unload, About |

Icons: window = `moon`, Auto Swing section = `moon`, Swing · Tool = `moon`; no sword icons anywhere.

### Config

- Folder: `lunarium_sabersim`, config name `default`
- Path: `C:\Users\lollygags\AppData\Local\Volt\workspace\WindUI\lunarium_sabersim\config\default.json`
- Active toggles `swingEnabled` / `sellEnabled` are in `NO_FLAG` and **never persisted** — loading a config never starts automation.
- Last verified file contents (values only):

```json
{
  "menuKey": "RightShift",
  "swingUseGameCooldown": true,
  "swingInterval": 0.6,
  "swingExtraDelay": 0.04,
  "swingHumanize": true,
  "swingJitter": 0.05,
  "swingAutoEquip": true,
  "sellWhenFull": true,
  "sellInterval": 60,
  "sellJitter": 5,
  "sellOnlyWhenStrength": true,
  "sellImmediate": true
}
```

(`swingEnabled` / `sellEnabled` are intentionally absent.)

### API — `getgenv().LunariumSaberSim`

```
Start() / Stop() / Toggle()            auto swing
StartSell() / StopSell() / ToggleSell() auto sell
SellNow()                              one manual sell
SaveConfig() / LoadConfig() / ResetConfig()
Unload()
Config   -- live settings table
State    -- { swing = {...}, sell = {...} }
Stats    -- { swings, sells, strengthSold, coinsEarned, errors, lastEarned, lastSellAt, sessionStart }
Elements -- { [flag] = { kind, el, default, ... } }
Window, Version
```

`Elements` keys include: `menuKey, swingEnabled, swingUseGameCooldown, swingInterval, swingExtraDelay, swingHumanize, swingJitter, swingAutoEquip, sellEnabled, sellWhenFull, sellInterval, sellJitter, sellOnlyWhenStrength, sellImmediate`.

### Auto Swing logic

- Calls `require(MainClient.ClientTool).Swing()` — the game's real swing path (plays animation, hit detection, fires `SwingSaber:FireServer(hitTable)`).
- Returns `true` when it fired a swing; returns `nil` on internal cooldown / no tool / dead character.
- Delay: `gameCooldown` (`Data.SwingCooldown`, currently 0.6s) + `swingExtraDelay` + jitter/humanize. If `swingUseGameCooldown` is off, uses `max(cooldown, swingInterval)`.
- If no tool is equipped and `swingAutoEquip` is on, equips a tool from Backpack via `Humanoid:EquipTool`.
- Single long-lived `task.spawn` loop keyed on `cfg.swingEnabled`.
- Status strings: `Swinging - next swing in 0.59s`, `Waiting for character...`, `Waiting for the game to load...`, `Waiting for swing cooldown...`, `Swing error: ...`.

### Auto Sell logic

- Calls `ReplicatedStorage.Events.SellStrength:FireServer()` (0 args) — works anywhere on the map (no proximity check).
- Timer mode: first sell `1.0s` after enabling if `sellImmediate`, else `sellInterval`; after each sell `sellInterval + random(0..sellJitter)`.
- **Instant full sell** (`sellWhenFull`): sell loop polls `ClientDataManager.Data` every ~0.1s; when `bigToNumber(Strength) >= bigToNumber(MaxStrength)` and `Strength > 0` (and `fullCooldownUntil` passed, 1s guard), sells immediately bypassing `sell.nextAt`, then resets the timer schedule.
- `isStrengthFull(data)`: `MaxStrength > 0 and Strength >= MaxStrength`.
- Status: `Strength full (X / Y) - selling now`, `Selling Strength...`, `Sold 30 Strength -> +38 Coins`, `Waiting - no Strength to sell yet`, `Armed - waiting for first sell`.

### Big numbers

- `Data.Strength`, `Data.MaxStrength`, `Data.Coins`, `Data.Crowns`, `Data.StrengthGain` are tables `{ [1] = mantissa, [2] = exponent }` = `m * 10^e` (also `.first` / `.second`).
- Helpers in script: `bigParts`, `bigToNumber`, `formatBig` (K/M/B/T/... suffixes).
- Live example: `Strength {1=3, 2=1}` = 30, `MaxStrength {1=3, 2=1}` = 30, `Coins {1=3.811, 2=3}` ≈ 3811.

---

## 3. Live Test Results (client 20068, user `LGLOVESFISCH`)

### Auto swing
- Verified: `ClientTool.Swing()` fires real swings. In the full-sell test, **+14 swings in 8.5s** (~0.6s per swing), Strength rose 4 → 30.

### Auto sell timer
- With `sellImmediate=true`, **first sell at t=1.63s** sold 10 Strength → +12 Coins (swings=3).

### Instant full sell (test `saber_test_full2.luau`)
Config: `sellImmediate=false`, `sellInterval=600`, `sellJitter=0`, `sellWhenFull=true`.

```
before: Strength {1=4,2=0} (4)  MaxStrength {1=3,2=1} (30)  Coins {1=3.811,2=3}
t=2.6s: Strength 12 / 30 | swings=+4  | sells=+0
t=5.1s: Strength 18 / 30 | swings=+8  | sells=+0
t=7.6s: Strength 26 / 30 | swings=+11 | sells=+0
FULL at t=8.52s: Strength 30 / 30
SOLD at t=9.13s: Strength 0 | status=Sold 30 Strength -> +38 Coins | swings +14 | sells +1
full -> sold latency: 0.61s
restored: interval=60 jitter=5 immediate=true whenFull=true swingEnabled=false sellEnabled=false
```

- Earlier "swing stalled after first sell" was a **test-script artifact** (the old test loop `break`ed on the first sell). Not a script bug.
- Config file after test confirmed clean (no `swingEnabled`/`sellEnabled`).

---

## 4. Game Internals — Saber Simulator (PlaceId 3823781113)

### Client modules (`Players.LocalPlayer.PlayerScripts.MainClient`)

| Module | Use |
| --- | --- |
| `ClientDataManager` | `.Data` = live table (Strength, Coins, MaxStrength, etc.) |
| `ClientTool` | `.Swing()` — real swing action (returns `true` when fired, `nil` on cooldown/no tool) |
| `AutoModule` | returns `{ ToggleAutoSell, ToggleAutoSwing }` |
| `Gui.GuiScripts.Shop` | `{ SwitchFrame(name), ToggleShop(bool) }` |
| `Gui.GuiScripts.CrownShop` | `{ SwitchFrame, ToggleCrownShop }` |
| `Gui.GuiScripts.SkillShop` | `{ SwitchFrame, ToggleSkillShop }` |
| `Gui.GuiScripts.DungeonUpgradeShop` | `{ Toggle }` |
| `Gui.GuiScripts.TradePlazaShop` | shop UI for Trade Plaza |
| `Gui.GuiScripts.PetShop`, `PetsInventory`, `EventShop`, `FriendBoost`, `DungeonUpgradeShop`, etc. | other shops |

Note: `MainClient.Gui` is a **ModuleScript**; `GuiScripts` is a child. `PlayerGui.MainGui.OtherFrames.*` holds the actual GUI frames.

### Remotes (`ReplicatedStorage.Events`)

`SwingSaber`, `SellStrength`, `UIAction`, `UpdateClientData`, `ClientNotifierEvent`, `RequestClientData`, `GetAdminCommands` (InvokeServer), etc.

- `UIAction` is the universal shop/action remote: `UIAction:FireServer(actionName, ...)`.
- `SellStrength:FireServer()` — sells all Strength anywhere.

### `ReplicatedStorage.Modules`

- `ItemInfo` — tables `Swords`, `DNAs`, `Classes`, `Auras`, `PetAuras`, `BossBoosts`, `JumpBoosts`; each with `*_Order` arrays and `*_Sort` functions. Entry fields vary: `Price` (number or big number `{1,2}`), `AmountPerClick`, `Boost`, `CrownBoost`, `Image`, `TitleColor`, `CoinMulti`, `StrengthMulti`, `SpeedMulti`, `HealthMulti`, `CrownMulti`, `MaxStorage`, etc.
- `DungeonUpgradeShop` — upgrade type tables + `UpgradeTypes` array.
- `EventUpgradeShop` — upgrade type tables + `UpgradeTypes` array.
- `TradePlazaShop` — `Listings` upgrade table + `UpgradeTypes`.
- `NumberFormatModule`, etc.

### `Data` fields (live values at pause)

```
Strength {1=0..,2=0}, MaxStrength {1=3,2=1}=30, Coins {1=86,2=0} (after DNA test), Crowns {1=0,2=0}
SwingCooldown=0.6, StrengthGain {1=2,2=0}, StrengthMulti=1.275, Settings.SellingStrength=true
Saber="Pink", Best_Saber_Index=7
DNA="Blue DNA", Best_DNA_Index=7          (after BuyAllDNAs test)
Class="Noob", Best_Class_Index=1
Aura="None", Best_Aura_Index=1
PetAura="None", Best_PetAura_Index=1
BossBoost="None", Best_BossBoost_Index=1
Diamonds=0, DungeonShards=0, EventCoins=0, EventCoinsMulti=1
DungeonUpgrades={}, EventUpgrades={}, TradePlazaUpgrades={}
DungeonHealth=100, DungeonDamage=1, DungeonEggSlots=1, DungeonShardMulti=1
CrownsMulti=1.8025, CrownsSpent={1=0,2=0}
EventWeekId="2026-4", LastEvent="Christmas", EventStats={CrownMulti=0,EventSellMulti=0,Luck=0}
```

Live before shop tests: `Coins=1.524e3, Saber=Pink, DNA=Basic (Best_DNA_Index=2)`.

### GUI structure (`PlayerGui.MainGui.OtherFrames`)

- `Shop` (children: `TopBar`, `BKG`, `Frames`, `TopButtons`)
  - `TopButtons`: `Sabers`, `DNAs`, `Classes` (each has `.Button` ImageButton — click via `firesignal(btn.MouseButton1Click)`)
  - `Frames.Sabers / DNAs / Classes` each: `ScrollingFrame` (children `Example` hidden + `1`..`15` page items, each item has `.Button`), `BottomBar` (`Back`, `Forward`, `BackAll`, `ForwardAll`, `BuyAll`), `InfoFrame` (`Frame.BuyButton.Button`, labels)
  - To populate the frame properly use `require(gs.Shop).SwitchFrame("Classes")` (clicking TopButtons works but `SwitchFrame` was reliable in probes).
  - `ScrollingFrame` item `1` = Noob, `2` = Apprentice, ...
  - Buying an unaffordable class opens `PopupFrame2Choice` with `Option1` = "Sell", `Option2` = "Buy Coins" (not enough coins popup). With enough coins the Buy button shows a `YesNoPopup` warning:
    `"WARNING, unlocking a new class resets all coins, strength, & shop progress! Are you sure?"`
- `CrownShop`: `TopButtons.Auras`, `TopButtons.PetAuras`; `Frames.Auras`, `Frames.PetAuras` (same layout: `ScrollingFrame`, `BottomBar.BuyAll`, `InfoFrame.Frame.BuyButton`)
- `SkillShop`: `Frames.BossHit` (`ScrollingFrame`, `BottomBar.BuyAll`, `InfoFrame.Frame.BuyButton`)
- `DungeonUpgradeShop`: `Frame.ScrollingFrame.<UpgradeName>.BuyButton.Button` — nodes: `DungeonHealth`, `DungeonDamage`, `DungeonCritChance`, `DungeonEggSlots`, `IncubatorSpeed`, `DungeonCoins`, `DungeonCrowns`, `DungeonSprint`
- `TradePlazaShop` (Diamonds) — upgrade `Listings` (`+1 Booth Listings`)
- `EventUpgradeShop` — `BuyEventUpgrade`
- `PopupFrame` (YesNoPopup: `Button` Yes/No/Close inside), `PopupFrame2Choice`, `BackpackFull` (Frame, hidden unless Strength full), `PopupFrameInfo`, `PetShop`, `PetsInventory`, `Settings`, etc.

---

## 5. Shop / Upgrade Actions — `UIAction:FireServer(...)`

### Verified live (direct calls)

| Action | Args | Result |
| --- | --- | --- |
| `BuyWeapon` | `name` e.g. `"Pink"` | Buys saber, deducts Coins, equips it (`Saber` → Pink), updates `Best_Saber_Index` |
| `BuyAllWeapons` | none | Buys all affordable sabers (did nothing when next saber Poison=2150 > Coins) |
| `EquipWeapon` | `name` e.g. `"Pink"`, `"Green"` | Equips owned saber (Saber changes) |
| `BuyDNA` | `name` e.g. `"Boost DNA"` | Coins −15, DNA auto-equips, `Best_DNA_Index` 1→2 |
| `BuyAllDNAs` | none | Buys all affordable DNAs (Coins 1524→86), auto-equips best (`Blue DNA`), `Best_DNA_Index`→7 |
| `EquipDNA` | `name` e.g. `"Boost DNA"`, `"Basic"` | Equips owned DNA |
| `EquipClass` | `name` e.g. `"Noob"` | Equips owned class (no error) |
| `BuyAllAuras` | none | Called with Crowns=0 → no change, no error |
| `BuyAllPetAuras` | none | Called with Crowns=0 → no change, no error |
| `BuyAllBossBoosts` | none | Called with Crowns=0 → no change, no error |

### Captured from UI click (hook on `UIAction:FireServer`)

- Saber Buy button → `"BuyWeapon" | "Pink"`
- Saber Buy All → `"BuyAllWeapons"`
- DNA Buy button (item 2) → `"BuyDNA" | "Boost DNA"`
- DNA Buy All → `"BuyAllDNAs"` (opens YesNoPopup first in UI)
- (Aura Buy All → `"BuyAllAuras"`, PetAura Buy All → `"BuyAllPetAuras"`, BossBoost Buy All → `"BuyAllBossBoosts"` — same pattern, captured earlier in probe)
- BossBoost Buy button → `"BuyBossBoost" | ...` (captured in `saber_probe_capture.luau`; pattern `BuyBossBoost` + name)
- Aura Buy button → `"BuyAura" | ...` (same pattern)

### Likely but NOT yet captured/verified live

| Action | Likely args | Notes |
| --- | --- | --- |
| `BuyClass` | `("BuyClass", className)` | UI shows YesNoPopup warning first (resets Coins, Strength & shop progress). Could not capture because Coins too low (Apprentice = 2,000,000). **Verify next session.** |
| `BuyAura` / `BuyPetAura` / `BuyBossBoost` | `("BuyAura", name)` etc. | same pattern as BuyDNA/BuyWeapon |
| `EquipAura` / `EquipPetAura` / `EquipBossBoost` | `("EquipAura", name)` etc. | same pattern as EquipDNA |
| `BuyDungeonUpgrade` | `("BuyDungeonUpgrade", upgradeName)` | upgradeName ∈ `DungeonHealth, DungeonDamage, DungeonCritChance, DungeonEggSlots, IncubatorSpeed, DungeonCoins, DungeonCrowns, DungeonSprint`; paid with `DungeonShards` (0 currently) |
| `BuyEventUpgrade` | `("BuyEventUpgrade", upgradeName)` | upgradeName ∈ `Luck, EventCoinsMulti, CrownMulti, EventSellMulti, BossHits, EventStrengthMulti, EventSecretChance`; paid with `EventCoins` (0 currently) |
| `TradePlazaShopBuyItem` | `("TradePlazaShopBuyItem", "Listings")` | paid with `Diamonds` (0 currently) |
| `EquipBestPets`, `UnequipAllPets`, `CombineAllPets`, `CraftAll` | pet actions | not needed for auto-buy |

### Fast way to confirm remaining arg shapes

Volt executor has **`decompile(script)`** — verified on the live `MainClient.Gui.GuiScripts.Shop` ModuleScript (returned 39,789 chars of Lua source). Next Saber session:

```lua
local mc = game.Players.LocalPlayer.PlayerScripts:FindFirstChild("MainClient")
local src = decompile(mc.Gui.GuiScripts:FindFirstChild("Shop"))
-- search for "BuyClass", "BuyAllDNAs", "EquipClass", "UIAction" to see exact FireServer args
```

Also `getscriptbytecode`, `getscriptfunction`, `getconstants`, `getprotos`, `getupvalues`, `firesignal`, `getconnections`, `getrawmetatable`, `hookmetamethod`, `newcclosure` are available. `writefile`/`makefolder` were NOT verified (the dump script did not run because the client was quit).

---

## 6. Shop / Upgrade Reference Data

### Currencies
- **Coins** — Sabers, DNAs, Classes (big number `{1,2}`)
- **Crowns** — Auras, Pet Auras, Boss Boosts (big number `{1,2}`)
- **DungeonShards** — Dungeon upgrades (plain number)
- **EventCoins** — Event upgrades (plain number, e.g. Candy Canes)
- **Diamonds** — Trade Plaza upgrades (plain number)

### Sabers (`ItemInfo.Swords_Order`, 1,387+ entries)
1 Starter (0), 2 Green (15), 3 Pink (45), 4 Yellow (190), 5 Cyan (315), 6 Blue (600), 7 White (1200), 8 Poison (2150), 9 Bubble, 10 Cursed, ... families: base, Dual, Tri, Quad, *Blade, *Scythe, *Slayer, *Splitter, *Axe, *Crusher, *Fury, *Rage, *Excalibur, *WarSaber, *Cleaver, *Claw, *Slasher, *Edge, *Slicer, *Annihilator, *Skewer, *Mallet, *Mace, *Slit, *Gasher, *Reaper, *Obliterator, *Berserker, *Demlisher, *Chaos, *Scorpion, *Destroyer, *Revenge, *Gavel, *Despair, *Havoc, *Paralyzer, *Wraith, *Spectre, *Phantasm, *Demise, *Eclipse, *Fantasy, *Wrath, *Devourer, *Club, *Emperor, *Wither, *Tomahawk, *Collider, *Bonk, *Bonkers, *Triton, *Dragon, *Rupture, *Rod, ...
- Fields: `AmountPerClick`, `Price`, `Image` etc.

### DNAs (`ItemInfo.DNAs_Order`, 352 entries)
1 Basic (0), 2 Boost DNA (15), 3 Yellow DNA (25), 4 Pink DNA (75), 5 Green DNA (163), 6 Red DNA (375), 7 Blue DNA (800), 8 Golden DNA (2125), 9 Green DNA 2, ... 352 total.
- Fields: `Image`, `MaxStorage`, `Price`.

### Classes (`ItemInfo.Classes_Order`, 222 entries)
1 Noob (0, Boost x1), 2 Apprentice (2,000,000, Boost x2), 3 Soldier (150,000,000), 4 Paladin (11,250,000,000), 5 Assassin (843,750,000,000), 6 Warrior (63,281,250,000,000), 7 Warlord, 8 Berserker, 9 Saber, 10 Cyborg, 11 Master, 12 Titan, ... 222 total (prices grow to ~1e439+).
- Fields: `Boost`, `CrownBoost`, `Image`, `Price` (number or big number), `TitleColor`.
- **Buying a new class resets all Coins, Strength, and shop progress** (in-game warning). Auto class upgrade must be opt-in with that warning shown in the UI.

### Auras (`ItemInfo.Auras_Order`, 428 entries, Crowns)
1 None (0), 2 Fire (1500), 3 Ice (3000), 4 Abyss (6000), 5 Scorch (12000), 6 Chaotic (24000), ...
- Fields: `CoinMulti`, `HealthMulti`, `Image`, `Price`, `SpeedMulti`, `StrengthMulti`.

### Pet Auras (`ItemInfo.PetAuras_Order`, 416 entries, Crowns)
1 None (0), 2 Pet Fire (96,000,000,000), 3 Pet Ice (192,000,000,000), 4 Pet Abyss, 5 Pet Scorch, 6 Pet Chaotic, ...
- Fields: `CoinMulti`, `CrownMulti`, `Image`, `Price`, `StrengthMulti`.

### Boss Boosts (`ItemInfo.BossBoosts_Order`, 15 entries, Crowns)
1 None (0), 2 Boss Hit +1 (5000), 3 Boss Hit +2 (60000), 4 Boss Hit +3 (720000), 5 Boss Hit +4 (8,640,000), 6 Boss Hit +5 (103,680,000), ...
- Fields: `Boost`, `Image`, `Price`.

### Dungeon upgrades (`Modules.DungeonUpgradeShop`, DungeonShards)
| Key | DisplayName | Levels | Prices (level 1 →) |
| --- | --- | --- | --- |
| `DungeonHealth` | (health) | ? | (from strings: `%s extra health in Dungeons!`) |
| `DungeonDamage` | Damage | 13 | 300, 600, 1000, 1500, 2000, 2700, 3500, 5800, 8500, 11000, 14000, 18000, 24000 |
| `DungeonCritChance` | Crit Chance | 10 | 1500, 3000, 4500, 6000, 7500, 10000, 15000, 22500, 32000, 44000 |
| `DungeonEggSlots` | Incubator Slots | 4 | 2500, 5000, 10000, 25000 |
| `IncubatorSpeed` | Incubator Speed | 10 | 1500, 3000, 4500, 6000, 7500, 10000, 12500, 15000, 18000, 25000 |
| `DungeonCoins` | (coins) | ? | |
| `DungeonCrowns` | Crowns Boost | 10 | 500, 1000, 1500, 2200, 3500, 5000, 7000, 10000, 15000, 22000 |
| `DungeonSprint` | Walk Speed | 10 | 100, 250, 600, 1000, 1500, 2000, 2750, 3600, 4700, 6000 |

`UpgradeTypes = { "DungeonHealth", "DungeonDamage", "DungeonCritChance", "DungeonEggSlots", "IncubatorSpeed", "DungeonCoins", "DungeonCrowns", "DungeonSprint" }`
Each type = `{ DisplayName, Image, Text (function), Upgrades = { [level] = { Amount, Price } } }`. Current level lives in `Data.DungeonUpgrades[key]` (0/nil = none).

### Event upgrades (`Modules.EventUpgradeShop`, EventCoins)
`UpgradeTypes = { "Luck", "EventCoinsMulti", "CrownMulti", "EventSellMulti", "BossHits", "EventStrengthMulti", "EventSecretChance" }`
| Key | DisplayName | Levels | Price range |
| --- | --- | --- | --- |
| `Luck` | Event Egg Luck | 40 | 40 → 800,000,000 |
| `EventCoinsMulti` | More Candy Canes | 20 | 100 → 3,700,000,000 |
| `CrownMulti` | More Crowns | 40 | 100 → 800,000,000 |
| `EventSellMulti` | Sell Boost | 40 | 100 → 800,000,000 |
| `BossHits` | Event Boss Hits | 20 | 60 → 7,800,000,000 |
| `EventStrengthMulti` | Strength Boost | 40 | 100 → 800,000,000 |
| `EventSecretChance` | Event Egg Secret Luck | 20 | 100 → 3,700,000,000 |

Current levels live in `Data.EventUpgrades[key]`.

### Trade Plaza upgrades (`Modules.TradePlazaShop`, Diamonds)
- `Listings` — "+1 Booth Listings", 10 levels: 10, 20, 30, 45, 60, 75, 100, 125, 150, 200 Diamonds. Level in `Data.TradePlazaUpgrades.Listings`.

---

## 7. Pending Feature — Auto Buy / Auto Upgrade (user request, NOT implemented yet)

User request: **"add auto buy new sabers dna everything related to upgrades so auto upgrade and class upgrade etc"**

### Research completed
- All shop actions go through `UIAction:FireServer(action, ...)`.
- `BuyAllWeapons`, `BuyAllDNAs`, `BuyAllAuras`, `BuyAllPetAuras`, `BuyAllBossBoosts` exist and buy everything affordable in one call; `BuyAllDNAs` verified to auto-equip the best.
- Individual buys: `BuyWeapon`, `BuyDNA`, `BuyClass`, `BuyAura`, `BuyPetAura`, `BuyBossBoost` + name.
- Equip actions: `EquipWeapon`, `EquipDNA`, `EquipClass`, `EquipAura`, `EquipPetAura`, `EquipBossBoost` + name.
- Upgrades: `BuyDungeonUpgrade`, `BuyEventUpgrade`, `TradePlazaShopBuyItem` + upgrade key.
- `Best_*_Index` fields track the best owned item (`Best_Saber_Index`, `Best_DNA_Index`, `Best_Class_Index`, `Best_Aura_Index`, `Best_PetAura_Index`, `Best_BossBoost_Index`).
- Class purchase resets Coins, Strength & shop progress — needs a warning + opt-in toggle.
- Coins 86 / Crowns 0 / Shards 0 / EventCoins 0 / Diamonds 0 at pause — live verification of purchases that cost Crowns/Shards/EventCoins/Diamonds needs earning currency first.

### Planned design (new "Auto Buy" tab in `lunarium.sabersim.luau`)
- **Auto Buy Sabers** — buy next affordable saber(s) (loop `BuyWeapon` for `Classes_Order`-style next in `Swords_Order` when `Price <= Coins`, or simply `BuyAllWeapons` periodically) + auto-equip best (`EquipWeapon(Swords_Order[Best_Saber_Index])`).
- **Auto Buy DNA** — `BuyAllDNAs` / next affordable `BuyDNA` + auto-equip best (`EquipDNA(DNAs_Order[Best_DNA_Index])`).
- **Auto Buy Classes** — buy next class when `Coins >= Price` of `Classes_Order[Best_Class_Index + 1]` (with warning "resets Coins, Strength and shop progress"), then `EquipClass`.
- **Auto Buy Auras** (Crowns) / **Pet Auras** (Crowns) / **Boss Hit** (Crowns) — `BuyAllAuras`, `BuyAllPetAuras`, `BuyAllBossBoosts`.
- **Auto Upgrade Dungeon** — spend DungeonShards on next affordable upgrade across `DungeonUpgradeShop.UpgradeTypes` (`BuyDungeonUpgrade`).
- **Auto Upgrade Event** — spend EventCoins across `EventUpgradeShop.UpgradeTypes` (`BuyEventUpgrade`).
- **Auto Upgrade Trade Plaza** — Diamonds (`TradePlazaShopBuyItem`).
- **Auto Equip Best** — equip best owned in every category.
- Config flags for auto-buy toggles (persisted), active loops keyed on `cfg.autoBuyEnabled` etc., stats counters (purchases, spent), status paragraph, notifications, API Start/Stop functions.
- Keep public text short (no technical "how it works" explanations).

### Next Saber session TODO
1. Re-open Saber client (`volt clients` → `volt run`), confirm `decompile(Shop)` output for exact `BuyClass`, `BuyDungeonUpgrade`, `BuyEventUpgrade`, `TradePlazaShopBuyItem` argument shapes (and whether `BuyAll*` are gated by `IsInShop`).
2. Implement the Auto Buy / Auto Upgrade tab + logic in `lunarium.sabersim.luau`.
3. Live-test: buy next saber with earned Coins (Poison 2150), verify DNA/sabers purchases & equips; earn some Crowns/Shards/EventCoins if feasible to test other categories.
4. Syntax check with `luau-lsp analyze` (expect only benign `game.HttpGet` arg-count error).
5. Live-load & screenshot the updated UI.

---

## 8. Hub Loader — `lunarium.hub.luau` (not live-tested, not published)

- `GAMES` registry keyed by PlaceId:

```lua
[3823781113] = {
  Name = "Saber Simulator",
  Features = {
    { "Auto Swing", "Swings automatically for you" },
    { "Auto Sell", "Sells Strength from anywhere" },
    { "Instant Sell", "Sells the moment Strength is full" },
  },
  Path = "/games/sabersim.lua",
}
```

- Moon loading screen: CanvasGroup fade, crescent moon disc + glow rings + craters, orbiting sparkles, twinkling starfield, rising particles, gradient loading bar with shimmer + percentage, live status text, game name + feature list (`RichText`: blue feature name · description at y=322+21*(i-1); `featureOffset = #features*21+8` shifts caption/percent/bar/status labels).
- Stages: Contacting host (0.16) → Downloading (0.52) → Downloaded/compiling (0.7) → Starting (0.84) → Loaded/enjoy (1.0) → wait ≥0.995 → "Ready" → FadeOut(0.5); unsupported game shows Fail "This game is not supported yet · PlaceId N" for 2.8s then fades.
- Auto-detects PlaceId, downloads `BASE_URL .. Path`, compiles with `loadstring`, runs, fades out. `getgenv().LunariumHub` controller.
- **TODO when resuming hub:** live-test moon animation + feature list without publishing (temporary local HTTP server + test copy with `BASE_URL` pointing at localhost), add new Auto Buy features to the `Features` list once implemented, then publish when user says so.
- Syntax check: only benign `game.HttpGet` arg-count error.

---

## 9. Fisch Hub — `lunarium.space.luau` (next focus)

- Tabs: Overview / Grandpa Crab / Harpoon / Settings; config folder `lunarium`; `getgenv().LunariumSpace`.
- Previously live-verified. Consistency edits already applied: removed "PRIVATE BUILD" mentions, `Author = "lunarium.space"`, `Icon = "moon"`, hero title "Fisch harpoon hub", Harpoon "Notes" short description.
- Config file: `C:\Users\lollygags\AppData\Local\Volt\workspace\WindUI\lunarium\config\default.json` (separate from Saber's folder — do not share).
- Next: continue work on the Fisch script as requested.

---

## 10. Workflow / Tooling Notes

- **Volt client (last):** ID `20068`, user `LGLOVESFISCH`, place `3823781113` — **user quit the Saber client at pause**; no client currently needed until we resume Saber.
- `volt run --client <id> <file>` is silent and returns before the script finishes loading WindUI (~2–3s); wait/retry before reading `getgenv().LunariumSaberSim`.
- Logs: `volt logs --client <id> --tail N --json | ConvertFrom-Json` → `.data.entries[].content`.
- Syntax check: `& "C:\Users\lollygags\AppData\Local\Volt\lsp\luau-lsp.exe" analyze --definitions="C:\Users\lollygags\AppData\Local\Volt\lsp\globalTypes.d.lua" "<file>"`
  - Benign expected errors: `game.HttpGet` arg count, `Key 'Unload' not found in table 'api'`, `configLoading` LocalUnused.
- Screenshots: PowerShell `System.Windows.Forms`/`System.Drawing` `CopyFromScreen` → `%TEMP%\opencode\<name>.png`. Existing: `windui_smoke.png`, `saber_sell_tab.png`, `lunarium_live1/2.png`, `lunarium_auto_tab.png`, `lunarium_grandpa_tab.png`, `lunarium_exec.png`.
- WindUI facts: `Toggle:Set(value, callbackFlag, instant)`; `Slider:Set` fires callback if changed; `Section` starts collapsed unless `Opened = true`; `Window:SelectTab(index)` numeric; `Window:Destroy()`; `CreateConfig(name, true)` auto-loads ~0.5s later; keep `suppress` balanced. Verified icons include `moon`, `moon-star`, `cloud-moon`, `zap`, `coins`, `hand-coins`, `wallet`, `timer`, `house`, `settings`, `power`, `save`, `refresh-cw`, `rotate-ccw`, `folder-open`, `triangle-alert`, `info`, `circle-play`, `circle-pause`.
- Dump: `C:\Users\lollygags\AppData\Local\Volt\workspace\volt_game_dumps\Ugc_3823781113_20261229_144107`
  - `scripts\strings.txt` (per-script string constants, `==== path ====` headers), `scripts\index.jsonl` (42,804 scripts with bytecode paths), `remotes\remotes.txt`, `tree.txt`, `manifest.json`, `runtime.json`.
  - `StarterPlayer.StarterPlayerScripts.MainClient.*` mirrors `Players.<user>.PlayerScripts.MainClient.*` (same scripts).
- Temp probe/test files (`C:\Users\lollygags\AppData\Local\Temp\`):
  - `saber_test_full2.luau` (latest auto swing + instant full sell test — passed)
  - `saber_test_full.luau`, `saber_test1.luau`, `saber_test2.luau`
  - `saber_probe_shop.luau`, `saber_probe_ui.luau`, `saber_probe_ui2.luau`, `saber_probe_ui3.luau`, `saber_probe_buy1.luau`, `saber_probe_capture.luau`, `saber_probe_capture2.luau`, `saber_probe_shop3.luau`, `saber_probe_shop4.luau`, `saber_probe_upg.luau`, `saber_probe_class.luau`, `saber_probe_fn.luau`, `saber_dump_decomp.luau`
  - older `saber_probe1..8.luau`, `saber_probe_clean.luau`, `saber_probe_full.luau`
  - `windui_release.lua` (cached WindUI v1.6.65 source), `windui_lucide_icons.lua` (verified icon list)
- `saber-sim-reference/` folder was **not created** (decompile dump script didn't run before the client was quit). Re-run `saber_dump_decomp.luau` (or an updated version) on the next Saber session to save decompiled Shop/Upgrade modules.

---

## 11. Live Test / Probe Log (chronological, abbreviated)

1. Loaded `lunarium.sabersim.luau` on client 20068 → `[lunarium.sabersim] Loaded v1.0.0`, config ready.
2. First auto swing + auto sell test: SELL #1 at t=1.63s (10 Strength → +12 Coins), swings=3; test broke early.
3. Probed Data & GUI: found `MaxStrength`, `BackpackFull` frame, `StrengthFull`/`ShowBackpackFull` strings.
4. Added `sellWhenFull` + `isStrengthFull` + full-status UI.
5. `saber_test_full2.luau`: FULL at 8.52s, SOLD at 9.13s (0.61s latency), Strength 30/30 → 0, +38 Coins, +14 swings; restored defaults.
6. Probed shops:
   - `Shop` module → `{ SwitchFrame, ToggleShop }`; `CrownShop` → `{ SwitchFrame, ToggleCrownShop }`; `SkillShop` → `{ SwitchFrame, ToggleSkillShop }`; `DungeonUpgradeShop` → `{ Toggle }`.
   - ItemInfo tables & prices dumped.
   - UI capture: `BuyWeapon|Pink`, `BuyAllWeapons`, `BuyDNA|Boost DNA`, `BuyAllDNAs`, `BuyAllAuras`, `BuyAllPetAuras`, `BuyAllBossBoosts`, `BuyBossBoost|...`.
   - Direct tests: `BuyDNA` (−15 Coins, DNA→Boost DNA), `EquipDNA` (Boost/Basic), `EquipClass` Noob, `EquipWeapon` Pink/Green/Pink, `BuyAllWeapons` (no-op, next 2150 > 1524), `BuyAllDNAs` (Coins 1524→86, DNA→Blue DNA, BestDNA→7), `BuyAllAuras/PetAuras/BossBoosts` (Crowns 0, no-op).
   - Classes UI: item 1 = Noob, item 2 = Apprentice (2M); Buy → `PopupFrame2Choice` (Sell / Buy Coins) because insufficient Coins; warning popup text captured from strings.
   - DungeonUpgradeShop: 8 upgrade keys; UI nodes listed; EventUpgradeShop: 7 keys; TradePlazaShop: `Listings`.
7. `decompile(Shop)` verified working in Volt executor (39,789 chars); decompile dump script written but not executed (client quit).

---

## 12. Important Cautions

- **Nothing is published/deployed** — keep it that way until the user explicitly says to publish.
- Public-facing text in scripts must stay short feature descriptions; no "how it works" / technical details (no remote names, payloads, module names, etc.).
- No "private build" mentions; moon icons (`moon`) instead of swords.
- Active automation toggles (`swingEnabled`, `sellEnabled`, and future auto-buy toggles if they start automation) must never auto-start from a loaded config.
- Class purchase resets Coins, Strength, and shop progress — keep it opt-in with a clear warning.
- The user's Saber client was closed at pause; re-open only when resuming Saber work.
