# Steal An Egg Script

**Free Lunarium hub script for Steal An Egg** — auto steal the best egg you can survive, Ground Glide travel, Speed Power treadmill training, auto place & hatch, auto equip best pets, trails, upgrades and a full AFK loop.

**PlaceId:** `107778070777162` · **Version:** 1.0.0 · **Menu key:** `RightShift`

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

The hub detects Steal An Egg and loads the script automatically. You can also run `games/stealanegg.lua` directly.

## What it does

- **Auto Steal (best egg you can):** picks the highest-value egg from every guard area your Speed Power can actually escape from, walks to the nest on the ground, carries the egg back across the safe line and repeats.
- **Real guard escape check:** it does not blindly trust the area sign. It compares your carry walk speed against the guard's chase speed (`WalkSpeed`, `FlatRadius`, `HitDistance`) so it never sends you to an area where the guard will catch you.
- **Ground Glide travel:** slides your character along the floor in a straight line (normal Running state, stays grounded) instead of walking. Flying in the air gets you killed by the game, so travel is ground-level only.
- **Speed Boost (risky):** optional multiplier on the ground glide / walk speed. Tested safe up to **1.40×**; 1.50× gets rubber-banded back and 2.0× gets you killed. Slider is capped at 1.40× and defaults to 1.35×.
- **Auto Train (Treadmill):** stands on your plot treadmill and farms Speed Power every step. Speed Power raises your allowed WalkSpeed and unlocks more areas.
- **Auto Place & Hatch:** places owned eggs on your plot's pet area at free spots, waits for growth, walks next to grown eggs and hatches them with the game's hatch + finish hatch sequence.
- **Auto Equip Best:** uses the game's Equip Best to keep your pen filled with your highest-income pets.
- **Auto Sell:** turns on the game's own auto-sell for Common / Uncommon / Rare / Epic (your choice) and can sell weak unequipped pets up to a rarity rank. Equipped and favourited pets are never sold.
- **Auto Upgrades & Trails:** upgrades your base (more pet slots), treadmill tier (faster Speed Power gain), buys & equips the best trail you can afford, and redeems codex rewards.
- **Full AFK Loop:** one toggle that cycles progression sweep → place & hatch → steal best eggs → place & hatch → treadmill training forever.

## Menu tabs

| Tab | What is inside |
| --- | --- |
| **Overview** | Start/Stop Full AFK Loop, Steal best egg once, Place & hatch now, live status and session stats |
| **Auto Steal** | Enable Auto Steal, status, session stats, Steal one egg now, stolen egg notifications, place & hatch between steals, Ground Glide and Speed Boost section |
| **Treadmill** | Enable Auto Train, status, Speed Power / WalkSpeed / treadmill tier stats, Go to treadmill & train, Exit treadmill, stop at Speed Power slider |
| **Hatch & Pets** | Enable Auto Place & Hatch, Place & hatch now, Equip best now, pet options (Auto Equip Best, auto-sell rarities, sell weak unequipped pets up to rank) |
| **Upgrades** | Auto-upgrade base, Auto-upgrade treadmill, Auto-buy & equip best trail, Auto-redeem codex, Run progression check now, next upgrade info |
| **AFK Loop** | Enable Full AFK Loop, status, current phase, steal phase length (20–600 s), training phase length (0–600 s) |
| **Settings** | Menu keybind, config save/load/reset, About, Unload |

## How Auto Steal works

1. **Pick the best eligible egg.** The hub reads every field egg (`EggState.ReadFieldEggs`) and keeps eggs in `Slot` state whose area passes two checks:
   - the game's published `GuardEscapeSpeeds` requirement (Speed Power and walk speed), and
   - a real chase check: your carry walk speed must beat the guard's base `WalkSpeed` with enough equilibrium distance (`FlatRadius` and `HitDistance` from `Data.Guards`).
   Among eligible areas it ranks eggs by expected pet income: base `EarningRate` × size payout factor × mutation multiplier.
2. **Walk / ground glide to the nest.** If you are inside your plot it leaves through the gate first and routes around the treadmill pad. Long legs use Ground Glide; short or indoor moves walk with obstacle jumping and side steps.
3. **Carry the egg.** Requests the egg with `EggWorld.AskFieldEggCarry` (`Uid`, `FirstAreaSlotKey = AreaID:NestID`). If the server says to get closer, it steps onto the egg and retries. If you are knocked down it waits for recovery first.
4. **Escape to the safe line.** Runs west past the separation line (`x < 552.2`) while listening for `EggState.FieldClaimed`. When the claim arrives the egg is yours.
5. **Hatch loop.** With "Place & hatch between steals" on (and in the AFK loop) it returns to your plot, places the egg on a free raycast spot on your pet area, hatches any grown eggs and repeats.

If a guard ever catches you the egg drops back to `Dropped`, the failure is logged, and the hub retries or trains more Speed Power.

## Ground Glide & Speed Boost test results

Tested live on a flat corridor (~175 studs per run) with Speed Power 42,594 (allowed walk speed 74.8):

| Method | Multiplier | Result |
| --- | --- | --- |
| In-air PlatformStand glide (high) | 1.8× | Rubber-banded after ~0.7 s, later killed in the air |
| Ground Glide (floor velocity, normal Running state) | 1.25× | Stable, health 100, `Running` / `Plastic`, no rollback |
| Ground Glide | 1.30× | Stable |
| Ground Glide | 1.35× | Stable |
| Ground Glide | 1.40× | Stable, no rollback after stopping |
| WalkSpeed trick on foot | 1.50× | Rubber-banded back to the start |
| WalkSpeed trick on foot | 2.00× | Rolled back and the character was killed |
| PlatformStand at ground level | 1.20× | Survived a short run but `FloorMaterial = Air` / `PlatformStanding`; not used because the grounded slide is safer |

## Treadmill & Speed Power

Speed Power converts into allowed WalkSpeed and is the intended way to unlock areas.

| Treadmill tier | Price | Speed multiplier |
| --- | --- | --- |
| Treadmill | Free | 2× |
| Sci-Fi | $15,000 | 5× |
| Flame | $250,000 | 12× |
| Celebrity | $5,000,000 | 30× |
| Golden | $120,000,000 | 80× |
| The Freeze | $3,000,000,000 | 100× |
| Lucky Block | $75,000,000,000 | 200× |
| Hacker | $2,000,000,000,000 | 500× |

| Trail | Price | Speed gain multiplier |
| --- | --- | --- |
| Grey | $100 | 1.5× |
| Green | $5,000 | 2× |
| Purple | $1,500,000 | 3× |
| Golden | $30,000,000 | 3.5× |
| Red | $750,000,000 | 4× |
| Galaxy | $20,000,000,000 | 5× |
| Secret | $500,000,000,000 | 7× |
| Eternal | $12,500,000,000,000 | 10× |

Area guard requirements (Speed Power): Forest 11, Lake 900, Desert 10,000, Jungle 40,000, Snow 170,000, Volcano 700,000, Abyss Ocean 2.5M, Prehistoric 18M, Stormlands 150M, Cosmic 700M, Cherry Blossom 2.5B, Titan Temple 7B, Light Dark 20B, Enchanted Forest 50B, Alien 150B, Tundra 300B. Winter biome: Nutcracker Kingdom 2.5M, Candycane Forest 250M, Christmas Village 2B, Krampus Castle 150B.

The hub's own guard chase check is stricter than those signs for long escape runs: for example the Desert guard walks at 62.3, so with carry slowdown you want a base walk speed comfortably above that before stealing there.

## How Auto Place & Hatch works

- Unplaced eggs are planted with `EggState.PlantEgg(uid, localCFrame, rejectedCount)` where `localCFrame` is found by raycasting down onto your plot's `PetArea` from a grid of free spots (avoiding already placed eggs), converted with `CenterPoint.CFrame:ToObjectSpace`.
- Grown eggs are detected with `EggState.IsReadyToHatch(uid)`.
- The hub walks next to the egg, calls `EggWorld.AskHatch`, waits briefly, then calls `EggWorld.AskFinishHatch` (with retries) until the new pet asset is granted.
- After hatching, Equip Best runs and the new pet joins your inventory or is auto-sold if its rarity is enabled.

## Full AFK Loop

The Full AFK Loop toggle turns on every progression helper and repeats:

1. **Progression sweep** — redeem codex rewards, upgrade base, upgrade treadmill, buy & equip the best affordable trail, Equip Best, sell weak unequipped pets.
2. **Place & hatch** — place owned eggs and hatch every grown egg.
3. **Steal phase** — repeatedly steal the best eligible egg (default 120 s, adjustable 20–600 s) until nothing safe is left or the time runs out.
4. **Place & hatch** — place the freshly stolen eggs and hatch grown ones.
5. **Train phase** — walk onto your plot treadmill and train Speed Power (default 90 s, adjustable 0–600 s).

Stopping the loop leaves the treadmill, stops your character and turns the AFK toggle off.

## API

```lua
local api = getgenv().LunariumSpace
api.StartSteal()   api.StopSteal()   api.ToggleSteal()   api.StealOnce()
api.StartTrain()   api.StopTrain()   api.ToggleTrain()
api.StartHatch()   api.StopHatch()   api.ToggleHatch()   api.HatchNow()
api.StartAFK()     api.StopAFK()     api.ToggleAFK()
api.EquipBest()    api.UpgradeBase() api.UpgradeTreadmill() api.BuyBestTrail()
api.RedeemCodex()  api.SellWeakPets()
api.ChooseBestEgg()   -- returns the egg record, value, rank, distance and area
api.EligibleAreas()   -- returns the list of areas you can currently escape from
api.SaveConfig()  api.LoadConfig()  api.ResetConfig()  api.Unload()
-- State: api.Config, api.Steal, api.Train, api.Hatch, api.AFK, api.Treadmill, api.Session
```

## Config

The script saves to `WindUI/lunarium/config/stealanegg.json`. Active automation toggles (Auto Steal, Auto Train, Auto Place & Hatch, Full AFK Loop, Speed Boost) are **never saved and never auto-start** — you turn them on yourself each session. Passive preferences (sliders, helper options, menu key) are saved.

## FAQ

### Why did Auto Steal pick a worse egg than the area I expected?

The hub checks whether you can actually outrun that area's guard while carrying. If your carry walk speed is not comfortably above the guard's chase speed, that area is skipped until you train more Speed Power.

### Why does flying get me killed?

The game validates movement on the server. Flight in the air is detected and kills the character; ground-level sliding at the same speed stays in the normal `Running` state on `Plastic` floor and tested safe up to 1.40×. Keep Speed Boost at or below 1.35× for safety.

### Why do I have two menus?

Fixed. The WindUI library is now loaded into `PlayerGui` (normal instances) and the previous window is destroyed on every reload, so only one menu exists. If an older build left extra windows, reload the script once or rejoin.

### Is it safe to leave AFK?

The hub walks on foot, uses normal in-game remotes and stays well inside the movement tolerance. Use it at your own risk — see the [disclaimer](/disclaimer/). Tested on Project Frost (free) and Volt (paid).
