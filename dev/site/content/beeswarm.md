# Bee Swarm Simulator Script

**Free Lunarium hub script for Bee Swarm Simulator** - starts with **Auto Claim Hive**: finds an unclaimed hive in the Hive Hub, moves your character onto it and claims it with the game's own Claim Hive request. More features will be added as they are built.

**PlaceId:** `1537690962` | **Version:** 1.0.0 | **Menu key:** `RightShift`

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

The hub detects Bee Swarm Simulator and loads the script automatically. You can also run `games/beeswarm.lua` directly.

## What it does

- **Auto Claim Hive:** looks at the 6 hives in the Hive Hub (`workspace.Honeycombs` / `workspace.HivePlatforms`). A hive is free when its `Owner` value and its platform's `PlayerRef` value are both empty. The script picks the nearest free hive, moves your character to that hive's own `SpawnPos` (the game's spawn point on the platform), waits a moment and fires `Events.ClaimHive` with the hive's `HiveID` - the exact same request the game's Claim Hive button sends. Your character stays on the hive and the claim is confirmed by watching the hive's `Owner` value become you.
- **Already have a hive?** If you already own a hive (the game assigns your claimed hive when you join) the script tells you which hive is yours and switches the toggle off - it does not touch anything else.
- **No free hive?** If all 6 hives are taken the script keeps watching and claims the first one that frees up. If a hive gets taken by another player first, or a claim is not confirmed within 1.2 seconds, that hive is skipped for 6 seconds and the next free one is tried.
- **Switches itself off:** once you own a hive the Auto Claim Hive toggle turns itself off and the status shows `Claimed Hive N!`.
- **Live hive readout:** the Hive tab lists every hive in the server with its owner (or `free`), your own hive, how many are unclaimed, how many are claimed by players and your session claims.

## Menu tabs

| Tab | What is inside |
| --- | --- |
| **Overview** | Status, hive summary and quick buttons: "Claim a hive for me" and "Stop" |
| **Hive** | Auto Claim Hive toggle, live status, readout of all 6 hives and who owns them, notes |
| **Settings** | Notifications, config save / reload / reset, Unload script |

## How it works

- **Hives:** each server has 6 hive platforms. `workspace.Honeycombs.Hive1` ... `Hive6` each hold `HiveID` (IntValue), `Owner` (ObjectValue), `SpawnPos` (CFrameValue) and `Phase`. The matching models in `workspace.HivePlatforms` hold `Hive` (ObjectValue pointing at the hive) and `PlayerRef` (ObjectValue with the owning player).
- **The game's own Claim Hive button:** `ReplicatedStorage.Activatables.Hives` calls `Events.ClientCall("ClaimHive", hiveID)`, which is `ReplicatedStorage.Events.ClaimHive:FireServer(hiveID)`. The server checks that you are standing at the hive platform (the shared `Hives` module's `nearHive` check: within 10 studs of the platform and up to 40 studs above it), so the script moves your character onto the hive's own `SpawnPos` with `Character:PivotTo`, waits 0.35 seconds and then fires `ClaimHive` with the hive ID.
- **Verification:** after firing, the script watches the hive's `Owner` value. When it becomes you the claim is done: the session counter goes up, a notification appears, the toggle switches off and the status shows `Claimed Hive N!`.
- **Config:** settings are saved through WindUI's config manager (`WindUI/lunarium/config/beeswarm.json`). The Auto Claim Hive toggle is never saved as active and never auto-starts.

## Public API

`getgenv().LunariumSpace` exposes `StartAutoClaim()`, `StopAutoClaim()`, `GetHives()`, `GetOwnedHive()`, `GetUnclaimedHives()`, `SaveConfig()`, `LoadConfig()`, `ResetConfig()`, `Unload()`, plus `Config`, `Window`, `Elements`, `State` (`runtime`, `lib`) and `Version`.
