# Steal An Egg — automation & anti-cheat notes

Game: **Steal An Egg** · PlaceId `107778070777162` · Lunarium script `games/stealanegg.lua` v1.0.0

## Remote protocol

| Action | Call |
| --- | --- |
| Pick up field egg | `EggWorld.AskFieldEggCarry:InvokeServer({Uid, FirstAreaSlotKey = AreaId..":"..NestId})` |
| Drop carried egg | `EggWorld.AskFieldEggDrop:InvokeServer({Reason = "PlayerRequest"})` |
| Plant owned egg | `EggWorld.AskPlaceEgg:InvokeServer({Uid, LocalCFrame = CenterPoint.CFrame:ToObjectSpace(CFrame.new(raycastHitPos)), RejectedPlacements = n})` |
| Hatch | `EggWorld.AskHatch:InvokeServer(uid)` then `EggWorld.AskFinishHatch:InvokeServer(uid)` → returns `(true, nil, grantedAssetUid)` |
| Equip Best | `Haul.WearBest:InvokeServer()` → `true` or `false, "DEBOUNCE"/"LOCKED"` (5 s server/client debounce) |
| Auto-sell rarities | `Haul.WriteAutoSell:InvokeServer({Common = true, ...})`, read with `Haul.FetchAutoSell:InvokeServer()` (returns map) |
| Sell pets | unequip first with `PenRoster.AskDoff:InvokeServer(uid)`, then `PetSatchel.SellSelection:FireServer({Assets = {uid...}, Eggs = {uid...}})` |
| Base upgrade | `Homestead.AskBaseTierRaise:FireServer()` — works anywhere; costs 1k / 1M (9 slots) / 75M (10 slots) / 500M (11) ... |
| Treadmill upgrade | `Treadmill.AskTierRaise:InvokeServer(nextId)` where next from `Treadmills.GetByUpgradeLevel(level + 1)` |
| Treadmill enter/leave | stand on plot `TreadmillBottom` pad (auto `AskWearStill` after ~1.25 s) / `Treadmill.AskDoff:InvokeServer()` |
| Trails | `Trailwear.AskPurchase:InvokeServer(id)` → `AskChoose:InvokeServer(id)`; never buy a trail worse than your best owned one |
| Codex | `Codex.AskRedeemAll:InvokeServer()` |

## Guard escape math (the important part)

Each area publishes `GuardEscapeSpeeds` (Vector2: required Speed Power, walk speed), but those signs are tuned for short exits and are NOT enough for the real 100–400 stud run back to `SeparationLine` (x ≈ 552.2).

- `Data.Guards.Directory[area]` gives `WalkSpeed`, `FlatRadius` (20), `HitDistance`.
- Guard wakes in 0.63 s; chase speed = `base` when distance ≤ FlatRadius, else `base * (1 + (dist/Flat - 1) * 0.5)` capped at `4 * base`.
- With carry speed `v` and guard base `g` (`v > g`), equilibrium gap is `d* = FlatRadius * (2v/g - 1)`. Require `d* >= HitDistance + 4.5` using a conservative `v = 0.9 * SpeedPowerWalkSpeed`.
- Example: Desert sign says 10,000 Speed Power, but guard speed is 62.3 — with 17k Speed Power (carry walk 58.8) the guard caught the player at x≈603 and the egg dropped. With 42k Speed Power + x3 trail + Celebrity treadmill it worked.

## Anti-cheat & movement (tested live)

- **No big teleports**: 52-stud CFrame jump snapped back to origin within ~2 s.
- **Displacement limit**: ground movement up to **1.40×** the allowed SpeedPower walk speed stayed stable over 175–400 stud runs; **1.50×** was rubber-banded back after ~1–2 s; **2.00×** got rolled back and killed.
- **Flying kills**: PlatformStand + velocity at ~9 studs altitude got rolled back and then killed the character repeatedly (`Retrying: dead` ×7). Do not fly.
- **Ground Glide works**: set only horizontal `AssemblyLinearVelocity` every Heartbeat and preserve Y velocity so gravity keeps floor contact. Character stays `Running` / `Plastic`, tested safe at 1.25×, 1.30×, 1.35× and 1.40×. Cap Speed Boost at 1.35–1.40×.
- **PlatformStand at ground** survived 1.2× for 1.7 s, but state was `PlatformStanding` / `FloorMaterial = Air`; ground slide is safer.
- Game re-applies WalkSpeed every frame — reapply boost in a Heartbeat loop while moving and restore on stop.
- **Obby anti-teleport** (`ObbyAntiTPClientController`) only active in the MonsterEvent map (100/150/300 stud thresholds, lagback/kill).
- **Anti-AFK**: idle hop at 1020 s, `TeleportService` at 1080–1110 s; `Humanoid:MoveTo` is not user input.
- **Server AntiCheatService**: `ServerScriptService` module (not replicated) exposing `GetHistoricalPosition` used by bat hit validation.

## WindUI duplicate menus

WindUI normally parents its `ScreenGui`s into `gethui()` (hidden protected CoreGui). `Destroy()` on those screens fails from the game script thread with `lacking capability Plugin`, so every script reload leaks another window. Execute the WindUI chunk in a sandbox env where `gethui`, `protectgui`, `syn`, `cloneref` are disabled and `game:GetService("CoreGui")` returns nil → WindUI parents its screens into `PlayerGui` as normal instances; set `ResetOnSpawn = false` and destroy them on Unload.

## Other notes

- Treadmill gain per step = `1 * treadmillMult * additive(trail, boosts, ...)`. Tiers: x2 free, x5 $15k, x12 $250k, x30 $5M, x80 $120M, x100 $3B ... Trail mults: 1.5, 2, 2.5, 3, 3.5, 4, 5, 7, 10, x14, x20, x25, x30.
- Egg growth: `EggRecords.GrowthDuration(record)` = catalog `Egg.GrowthTime` scaled by AssetScale; check `EggState.IsReadyToHatch(uid)`.
- Planting: raycast down onto `plot.PetArea` (Include filter), use `center.CFrame:ToObjectSpace(CFrame.new(hit.Position))`, try free grid spots; handle `RejectedPlacements` counter.
- Plot layout: `PetArea` z north edge ≈ -464.15, fence at z ≈ -462, treadmill pad at `(528.6, -446)` is a trap that steals you into a treadmill session when crossing it — route via `(cx-18, northZ+7.5) → (cx+0.3, northZ+7.5) → gate → inside`.
- Knocked-down characters (`Ragdoll`, `FallingDown`, `PlatformStanding`) get `"Cannot carry eggs while knocked down"` — wait for Running state before `AskFieldEggCarry`.
