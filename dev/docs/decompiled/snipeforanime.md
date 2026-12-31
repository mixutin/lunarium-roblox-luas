# Snipe For Anime - technical notes

Technical notes from decompiling and live-probing **Snipe For Anime** (PlaceId `119411665146303`) for the Lunarium hub script, published for **educational purposes and learning only**.

The client was dumped with `getscriptbytecode` (984 scripts from ReplicatedStorage, ReplicatedFirst, StarterPlayer, PlayerScripts, PlayerGui and Workspace) and decompiled in batch. Live probes verified every remote below on the live game.

## Client architecture

| Area | What is inside |
| --- | --- |
| `ReplicatedStorage.Shared` | `Config` (zones, biomes, rarities, characters, guns, training targets, prices), `Upgrades`, `CatchOdds`, `Luck`, `LuckyWheel`, `Objectives`, plus `Remotes` folder |
| `ReplicatedStorage.Shared.Remotes` | 14 remotes: `Shoot`, `Fx`, `Sync`, `Act`, `Codes`, `Profile`, `Plaza`, `GoblinShoot`, `Goblin`, `RareCatch`, `AdminCommand`, `AdminBroadcast`, `Pvp`, `Guild` |
| `ReplicatedStorage.LuckyWheelRequest` | RemoteFunction for Lucky Wheel `status` and `spin` |
| `StarterPlayerScripts.Client` | main LocalScript wiring `ClientModules` (154 modules), `UIKit` (33) and `Pvp` (55) |
| Key client modules | `State` (holds `State.data`), `Wanderers` (lane simulation + `pick`), `Scope` (scope + `Shoot` invoke), `Training`, `TrainIntro`, `TapBoost`, `HotbarUI`, `InventoryPanel`, `SellUI`, `GunShopUI`, `ClassUI`, `LuckyWheel` LocalScript, `Tutorial` |

`Remotes.Sync` pushes the whole player save (`State.data`) to the client on every change. Important fields: `Money`, `Range`, `Shots`, `Gun`, `Guns`, `Inv` (uid -> `{c, s, m}`), `Index`, `Hotbar` (slot -> uid), `Placed` (stand -> uid), `Stands`, `BestCatch`, `Best`, `LuckySnipes`, `Ornaments`, `Gifts`, `Daily`, `Mastery`, `Obj`, `Tut` (via player attribute).

## Act remote action names (selected, from client code)

`Act` is a single RemoteEvent carrying an action string as the first argument:

| Action | Arguments | Use |
| --- | --- | --- |
| `enterScope` / `exitScope` | `test` boolean (optional) | enter / leave scope; server sets `Scoping` attribute |
| `train` | `true` / `false` | start / stop plot dummy training |
| `trainPhase` | `"ready"`, `"grab"`, `"toss"`, `"flip"`, `"down"` | training intro + readiness phases |
| `tapBoost` | none | click the purple x2 hand training offer (`TapBubble`) |
| `hold` / `holdUid` | slot number / uid | hold a hotbar character (or egg) |
| `placeHeld` | `Vector3` ground point | place held character on a free pen stand |
| `equipBest` | none | Equip Best for the pen |
| `sellAll`, `sellMany`, `sell`, `pickUp` | none / `{[uid]=count}` / uid | inventory selling |
| `buyGun` | gun id (e.g. `"Bamboo"`) | buy if unowned, equip if owned |
| `signTap` | `"dummy"` / `"stand"` | buy / upgrade training dummy or pen stand |
| `buyStand` | none | same as stand sign |
| `openEgg` | hotbar egg key | open an egg |
| `OpenGift` | gift index | open ready gift box |
| `ClaimDaily`, `ClaimGroupReward` | none | rewards |
| `Purchase`, `classRoll`, `tutPing`, `tutCelebrated`, `introPing` | varies | shops, class rolls, tutorial telemetry |

## Shoot RemoteFunction (snipe protocol)

The scope flow in `ClientModules.Scope`:

```lua
Remotes.Shoot:InvokeServer(zoneIndex, luckyArg, {
    row = target:GetAttribute("Row"),
    k = target:GetAttribute("K"),
    gun = target:GetAttribute("Gun"),
})
```

- `zoneIndex` is the wanderer zone number returned by `Wanderers.pick` (`zi`).
- `luckyArg` is `"snipe"` when the player toggles Lucky Snipes with `LuckySnipes > 0`, otherwise `nil`.
- `enterScope` must succeed first: the server sets the `Scoping` player attribute. **The server only accepts `enterScope` when the character is in the shooting zone near `Workspace.SnipeAnime.ScopeSpot` (0, 1, -30).** Standing at a plot or the wheel returns no `Scoping` attribute and `Shoot` returns `nil`.
- Live result table fields: `char`, `uid`, `slot`, `zone`, `isNew`, `size`, `mutation`, `income`, `luck`, `diceLuck`, `odds`, `luckySnipesLeft`, `maxRange`, `overshoot`, `cards`, `dice`.
- `nil` means rejected: target already taken, out of reach, or stale attributes. Rapid probing showed borderline targets near the reach wall fail first - an adaptive reach margin fixes most of it.
- Result `slot` means the caught character went to that hotbar slot; the normal flow sends `hold <slot>` after the cinematic, or `holdUid <uid>` when no slot was used.

### Lane, zones and reach

- `Config.LANE_ORIGIN_Z = -28`, `LANE_WIDTH = 78`, `LANE_FLOOR = -15`.
- 22 zones, each 96 studs (192 for the last few) along -Z with gate Z positions in `Config.GATES`. Zone range requirements start at 0, 500, 15,000, 96,000, 384,000 ... (`ZONE_RANGE_GROWTH = 4`).
- `Config.reachZ(Config.reachRange(data))` converts your `Range` stat into the reachable Z line. Targets with `pivot.Z >= reachZ - 0.5` are in reach.
- `RangeCap.pick(LocalPlayer, range)` can clamp reach when the player attribute `RangeCap` is lower (events); client `Scope.wallZ` honours it.
- Wanderer models live in `Workspace.Wanderers` with attributes `Zone`, `Row`, `K`, `Gun`, `Rarity`, `RestSlot`. Resting pool models sit at Y around 14,000; active lane models sit around Y -15.

## Training protocol

- `Act("train", true)` starts training when on your plot pad; `Training`, `TrainReady`, `TrainAnim`, `TrainPhase` and `TrainGun` are player attributes replicated by the server.
- The first time (`TrainAnim = true`) the client cinematic (`TrainIntro`) sends `trainPhase` `grab -> toss -> flip -> down`, then retries `ready` every second until the server sets `TrainReady`.
- While `Training` and `TrainReady` are true, server training hits pay `Range` and cash equal to the dummy tier's `perHit`:

| Tier | perHit | Price |
| --- | --- | --- |
| Straw | 10 | 5 |
| Timber | 35 | 250 |
| Jade | 120 | 2,500 |
| Stone | 400 | 20,000 |
| Iron | 1,400 | 100,000 |
| Gilded | 5,000 | 1,500,000 |
| Frost | 18,000 | 20,000,000 |
| Samurai | 65,000 | 240,000,000 |

- The dummy sign (`SA.DummySign`) and stand sign (`SA.SlotSign`) expose their next `Price` as an attribute; `Act("signTap", "dummy" | "stand")` buys / upgrades them.
- **Tap boost (x2 hand):** `TapBoost` module shows the purple hand bubble while `LocalPlayer:GetAttribute("TapBubble")` is a future server timestamp. Tapping the button sends `Remotes.Act:FireServer("tapBoost")`; the module only fires once per `TapBubble` value. The hub sends the same action whenever `TapBubble` changes and is still active.

## Lucky Wheel

- `LuckyWheelRequest:InvokeServer("status")` -> `{ canBuy, credits, ornaments, ready, ... }`; `ready` is the next free-spin server time, `credits` are free spin credits, `ornaments` are gems (`SpinCost = 2`).
- `LuckyWheelRequest:InvokeServer("spin")` returns the prize or `{ error = "Step closer to the wheel" }` when the character is not near the wheel (face part at about `-107.7, 8.3, -14.7`). Teleporting next to the wheel face works; the wheel check is skipped while `Training` is active because the training module pins the character to the pad.

## Tutorial states

`LocalPlayer:GetAttribute("Tut")` walks through:
`ENTER_SHOOT_ZONE -> OBTAIN_CHARACTER -> EQUIP_CHARACTER -> PLACE_CHARACTER -> BUY_DUMMY -> EARN_CASH -> TRAIN -> BUY_UPGRADE / EQUIP_GUN -> USE_UPGRADE -> COMPLETED`, with `TutInfo` JSON giving `step`, `total`, `price`, `kind`, `gun`, `gunName`, `slot`, `money`.

- `ENTER_SHOOT_ZONE`, `OBTAIN_CHARACTER`, `USE_UPGRADE`: one successful `Shoot` invoke advances the step.
- `EQUIP_CHARACTER`: `Act("hold", slot)` (or `holdUid`), then `PLACE_CHARACTER`: `Act("placeHeld", groundPointInsidePen)`.
- `BUY_DUMMY`: `Act("signTap", "dummy")`; `TRAIN`: auto training; `BUY_UPGRADE` / `EQUIP_GUN`: `Act("buyGun", TutInfo.gun)`.

## Gun shop & progression data

- `Config.Guns` has 24 entries with `id`, `name`, `model`, `price`, `rarity`, `cards`, `scoped`, `pistol`. Buying / equipping both use `Act("buyGun", id)`; the button label decides whether it becomes owned or equipped.
- `State.data.Guns` is a map of owned gun ids, `State.data.Gun` is the equipped id.
- Money / Range / Income are mirrored on player attributes (`Money`, `Range`, `Income`) so UI updates are instant.

## Anti-cheat notes (live probe)

- No local `Kick` or heap-monitor trap was found in the dumped client scripts (unlike some other games).
- Server-side validation seen live: `enterScope` needs the shooting zone position, `Shoot` validates zone / row / spawn key / gun against live lane spawns and reach, `spin` needs proximity to the wheel. Rejections simply return `nil` / an error table; no kicks were observed during probing.

## Files

- Script catalogue and map: `sfa_map.txt` (990 entries, 984 dumped scripts) in the Volt workspace during research.
- Hub script: `games/snipeforanime.lua` (source `lunarium.snipeforanime.luau`, comment-stripped on publish).
