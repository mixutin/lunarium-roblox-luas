# Steal An Egg — technical notes

Technical notes from decompiling and live-probing **Steal An Egg** (PlaceId `107778070777162`) for the Lunarium hub script, published for **educational purposes and learning only**. We describe mechanics and remote interfaces; we do not redistribute game source code.

## Remote map (selected)

| Remote | Kind | Use |
| --- | --- | --- |
| `EggWorld.AskFieldEggCarry` | RemoteFunction | `{Uid, FirstAreaSlotKey}` — pick up a field egg |
| `EggWorld.AskFieldEggDrop` | RemoteFunction | `{Reason}` — drop a carried egg |
| `EggWorld.AskFieldEggSnapshot` / `AskLiveSnapshot` / `AskEggRecord` | RemoteFunction | field / owned egg snapshots |
| `EggWorld.AskPlaceEgg` | RemoteFunction | `{Uid, LocalCFrame, RejectedPlacements}` — plant an owned egg |
| `EggWorld.AskHatch` / `AskFinishHatch` | RemoteFunction | start / finish hatching a grown egg (returns granted asset UID) |
| `EggWorld.AskWearTool` / `AskDoffTool` / `AskLockEgg` | RemoteFunction | egg tool and lock actions |
| `EggWorld.*` events | RemoteEvent | `FieldEggShifted`, `FieldEggGone`, `FieldEggBatchShifted`, `FieldEggCarry`, `FieldEggRedeemVerdict`, `OwnerShifted`, `OwnerDropped` |
| `PenRoster.AskWear` / `AskDoff` | RemoteFunction | equip / unequip a pet asset in your pen |
| `PenRoster.AskWearLimit` | RemoteFunction | current pen slot limit (7 at base 0/1, 9 at base 2, 10 at base 3 ...) |
| `Haul.WearBest` | RemoteFunction | Equip Best (server has a debounce; returns `DEBOUNCE` / `LOCKED`) |
| `Haul.WriteAutoSell` / `FetchAutoSell` | RemoteFunction | auto-sell rarity map `{Common = true, ...}` |
| `PetSatchel.SellSelection` | RemoteEvent | `{Assets = {uid...}, Eggs = {uid...}}` — sell selected pets/eggs |
| `Homestead.AskBaseTierRaise` | RemoteEvent | raise base tier; works anywhere (no proximity check) |
| `Treadmill.AskTierRaise` | RemoteFunction | buy next treadmill tier by id |
| `Treadmill.AskWearStill` / `AskDoff` | RemoteFunction | enter / leave treadmill |
| `Treadmill.AssignedBeltShifted` | RemoteEvent | `(treadmillId, speedMultiplier, nextAwardAt, feedState)` — nil when leaving |
| `Treadmill.AskRenderSnapshot` | RemoteFunction | map of active treadmill sessions (values are userIds) |
| `Trailwear.AskPurchase` / `AskChoose` / `AskDoff` | RemoteFunction | buy / equip / unequip trails |
| `Codex.AskRedeemAll` | RemoteFunction | redeem all codex / index rewards |
| `GuardPatrol.AskEnabled`, `Roster`, `Rouse`, `ForestStrike`, `ForestHandoff`, `SpeedTollOffer` | mixed | guard area runtime |

## Egg lifecycle

- Field egg records (`EggState.ReadFieldEggs().Records`): `Uid, AreaId, NestId, AssetCategory, AssetScale, Mutations, BaseMutation, NestScale, BottomCFrame, BoundsCFrame, BoundsSize, State, CarrierUserId, Version`.
- States: `Slot → Carried → Claimed` (stolen) or `Carried → Dropped → GuardCarried → Slot` when a guard catches you.
- The first five Forest eggs for a player are `FirstAreaEgg_<userId>_<server>_Forest:Slot_00X` and are owned records used by the tutorial.
- `EggState.FieldClaimed` fires when the carried egg crosses the safe line (`Workspace.World.Areas.SeparationLine`, x ≈ 552.2, look vector +X). It carries `AssetCategory, DisplayName, Rarity, Color, Position`.
- Owned egg records add `Placement = {LocalCFrame, PlacedAt, GrowthDuration, GrowthCreditSeconds, NightGrowthCreditSeconds}`. `EggRecords.GrowthDuration` is the catalog `Egg.GrowthTime` scaled by a growth curve over `AssetScale` (Chicken 10 s, Dog 15 s, rarer pets longer; night cycles grant extra growth credit).

## Guard & escape mechanics

- Guard models live under `Workspace.World.Areas.GuardAreas.<Area>`. Each area has `GuardEscapeSpeeds` (Vector2): `X` = required Speed Power, `Y` = required walk speed (rounded via `TreadmillUtil.WalkSpeedToSpeedPower` × 1.05).
- `Data.Guards.Directory[area]` gives `WalkSpeed`, `FlatRadius` (usually 20), `HitDistance` (2.5–7), and for some areas `EggPickupDistance`.
- Guards wake on the client when you carry an egg registered to them (`GuardComponent:RegisterStolenEgg`). Waking lasts `WAKING_DURATION = 0.63 s`. Chase speed (`GuardChasePolicy.ResolveWalkSpeed`):
  - `speed = base` while distance ≤ `FlatRadius`
  - `speed = base × (1 + (distance/FlatRadius − 1) × 0.5)` out to `4 × base`
- Attack fires inside `HitDistance` (distance is horizontal XZ only). `ForestStrike` is sent to the server and the egg drops to `Dropped`; the guard then walks to it, attaches it and deposits it back at the nest using `GuardHandoff` events.
- **Escape math used by the hub:** for carry speed `v` and guard base speed `g`, the guard can only be held at an equilibrium distance `d* = FlatRadius × (2v/g − 1)` when `v > g`. The hub requires `d* ≥ HitDistance + 4.5` (with `v = 0.9 × baseWalk`, a conservative carry slowdown) in addition to the sign's requirements, so it doesn't try long escapes where a guard will eventually catch up.

Measured guard base walk speeds: Forest 16, Lake 35.1, Desert 62.3, Jungle 82.4, Snow 98.5, Volcano 113.6, Abyss Ocean 130.7, Prehistoric 152.8, Stormlands 180.2, Cosmic 201, Cherry Blossom 223, Titan Temple 230.7, Light Dark variants 246.1, Enchanted Forest 251, Krampus 266, Alien 271.8, Tundra 275.1.

## Treadmill & Speed Power

- Speed Power maps to WalkSpeed through `TreadmillUtil.SpeedPowerToWalkSpeed` (base 10 → 16 walk; progression curve 100 base XP, 1.15 growth, 2 speed per level, remapped to 16–400 walk).
- Gain per treadmill tick = `1 × treadmillSpeedMultiplier × (additive multipliers: speed boost tier, temporary boost, trail)`. Treadmill tiers: 2, 5, 12, 30, 80, 100, 200, 500, 1000, 2000, 3000, 8500, 12750, 19125. Trails: 1.5, 2, 2.5, 3, 3.5, 4, 5, 7, 10, 14, 20, 25, 30.
- Award interval starts at 0.25 s and drops to 0.10 s as progression walk speed rises towards 100 (`ResolveWalkSpeedPowerAwardInterval`), so the early game gains ~2–8 Speed Power/s and later tiers gain hundreds per second.
- The client controller `TreadmillStaticController.tryEnterStaticTreadmill` checks if your HRP is inside the `Bottom` part region and then invokes `Treadmill.AskWearStill` after ~1.25 s. The pad is north of the plot gate around `(528.6, 67.7, -446.0)` and can be entered accidentally when walking near the gate.

## Anti-cheat findings

- **Server `AntiCheatService`**: required server-side in `ReplicatedStorage.Shared.Modules.BatController.Server` from `ServerScriptService.Controllers.AntiCheatService`. It exposes `GetHistoricalPosition(player, sampleTime)` used for lag-compensated bat hit validation (ping + padding clamped by config). The module is not replicated to clients.
- **Teleport correction**: a 52-stud CFrame jump from inside the plot was snapped back to the original position within ~2 s while a ~15-stud hop was tolerated. Use `Humanoid:MoveTo` or velocity movement, not big teleports.
- **Speed validation**: movement displacement is validated against your Speed Power walk speed (and carry multiplier while carrying).
  - Sustained ground speed 1.25×–1.40× was stable over 175–400 stud runs with no rollback.
  - 1.50× was rubber-banded back to the origin after ~1–2 s.
  - 2.00× produced repeated flag spikes, a rollback and the character was killed (health 0).
  - Walking speed is re-applied by the game every frame, so a speed boost must be re-applied in a Heartbeat loop while moving.
- **In-air flight**: `PlatformStand = true` plus horizontal velocity at ~1.8× was rolled back after ~0.7 s; sustained flight at ~9 studs above ground killed the character repeatedly (`Retrying: dead` × 7) around `(650, 78.9, -416)`. Flying is not viable.
- **Ground-level slide**: setting only horizontal `AssemblyLinearVelocity` (preserving Y velocity so gravity keeps floor contact) keeps `Humanoid:GetState() == Running` and `FloorMaterial == Plastic`. Tested stable at 1.25×, 1.30×, 1.35× and 1.40×. This is the method the hub uses for "Ground Glide".
- **`PlatformStand` at ground level**: a 1.20× ground-hug run survived ~1.7 s and stopped with no drift, but `FloorMaterial` became `Air` and state `PlatformStanding`; the ground slide is safer and was chosen instead.
- **Obby anti-teleport** (`Controllers.Game.ObbyAntiTPClientController`): client-side only inside the MonsterEvent map; horizontal movement thresholds 100/150/300 studs, six flags in 5 s or 300 studs/150 up kills; uses `Workspace:GetAttribute("AnticheatSuspendedRegion")` / `ClientObbyAntiTp` toggles.
- **Anti-AFK** (`Controllers.Game.AntiAFKController`): reports idle state after 60 s, requests an idle rescue hop at 1020 s (variant) and teleports the player via `TeleportService` at 1080–1110 s. Movement done with `Humanoid:MoveTo` does not count as user input; input simulation (key press / mouse) is needed for very long sessions.
- **Rate limiters**: `RateLimiter`, `ActionThrottle` and `TokenBucket` modules exist; throttling remote calls (≥0.3–1 s between egg actions, 5+ s between WearBest calls) avoids `DEBOUNCE`/`TooSoon` style rejections.

## Live verification log

- Stole Forest Dog with 17.7 carry walk speed while the Forest guard (16) chased; claim fired at x≈552.
- First automatic Desert attempt (before the real guard check) was caught by the Desert guard at x≈603 and the egg dropped: the sign said 10,000 Speed Power was enough, but the actual chase over ~400 studs was not.
- With Speed Power 42,594 + trail x3 + treadmill Celebrity x30, Ground Glide + 1.35× stole Mythic Sand Spiders and Deathstalker Scorpions from Desert and Lake eggs repeatedly, hatched pets, auto-sold Commons/Uncommons, upgraded treadmill to level 4 and hatched pets while staying at health 100.
- `Haul.WearBest` debounces for 5 s; automatic equip loop waits 6 s. `PenRoster.AskDoff` must be called before `PetSatchel.SellSelection` will sell an equipped pet (the hub only sells unequipped pets).

## WindUI duplicate-menu fix

WindUI normally parents its ScreenGuis into `gethui()` (protected hidden UI). Instances inside hidden UI refused `Destroy()` from the game thread with `lacking capability Plugin`, so each reload left another window behind. The hub executes the WindUI library in a small sandbox whose `game:GetService("CoreGui")` returns nil, `gethui`/`protectgui`/`syn` are disabled, so WindUI parents its screens into `PlayerGui` as normal instances that can be destroyed on reload. `ResetOnSpawn = false` is set on every WindUI screen.
