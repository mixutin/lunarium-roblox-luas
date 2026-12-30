# Fisch Roaming Fish and Harpoon Notes (from the Dec 2026 dump)

Dump: `C:\Users\lollygags\AppData\Local\Volt\workspace\volt_game_dumps\Ugc_16732694052_20261229_122218` (placeId 16732694052, game "Ugc").

## Roaming Fish Structure

```
Workspace.active.roamingFish.<Rarity>.<FishName>_<UID>      (Model)
├── Fish        (Model - visible parts: Union, Cube, Eyes, Handle, ...)
├── Hitbox      (Part - Transparency 1, CanCollide false, CanQuery true, welded to fish)
└── Center      (anchored transparent Part welded to all parts)
```

- Tag on the hitbox: `RoamingFishHitbox`
- Attributes on the hitbox: `FishName` (string, e.g. `"Grandpa Horseshoe Crab"`), `UID` (string, e.g. `"658d"`)
- Model name: `<FishName>_<UID>`; rarity is the parent folder name.
- Rarity folders seen: Seed, Unusual, Divine Secret, Exotic, Extinct, Relic, Trash, Gemstone, Apex, Fragment, Mythical, Special, Rare, Limited+, Secret, Limited, Common, Legendary, Uncommon.
- Use the **Hitbox** `CFrame`/`Position` as ESP anchor. `Model:GetPivot()` / `WorldPivot` was stale in the dump (off by ~30 studs).
- `Highlight` must adorn the parent model (the Hitbox is invisible). The game's own `RoamingFishController` uses a `Highlight` named `RadarHighlight` with `DepthMode = AlwaysOnTop` and billboards.
- Dump had 81 `RoamingFishHitbox` fish, including one `Grandpa Horseshoe Crab` in `Secret` (`Workspace.active.roamingFish.Secret.Grandpa Horseshoe Crab_658d`, UID `658d`) and 9 regular `Common` `Horseshoe Crab_*`.
- The game's own controller is `ReplicatedStorage.client.legacyControllers.RoamingFishController`; remotes include `RoamingFish/Update` and `RoamingFish/ContactDamage`.

## Harpoon Guns

Module: `ReplicatedStorage.shared.modules.library.harpoonGuns` (a table keyed by tool name; scalar fields include `Range`, `Power`, `Velocity`, `Reload`, `Strength`, `Accuracy`, `Resilience`, `Price`, ...).

Ranges observed (live `require`, Dec 2026):

| Harpoon gun | Range |
| --- | --- |
| Flimsy Harpoon Gun | 10 |
| Plastic Harpoon Gun | 12 |
| Steady Harpoon Gun | 64 |
| Fungal Harpoon Gun | 64 |
| Scrap-Cannon | 64 |
| Frost Biter | 80 |
| Snowman's Carrot Cannon | 80 |
| Relic Piercer | 90 |
| Ornament Launcher | 90 |
| Sightless Oracle | 100 |
| Trident Striker | 100 |
| Crystal Crasher | 110 |
| Breeze Guster | 120 |
| Great Dream Waker | 128 |
| Titanic Scalder | 128 |
| Cusk-Shot | 150 |
| Clickbait Chaser | 200 |
| Halibut Harpoon Gun | (entry present; stats not printed) |

- Auto-detect range by scanning `LocalPlayer.Character` (equipped) and `LocalPlayer:FindFirstChildOfClass("Backpack")` for `Tool` instances whose `.Name` exists in `harpoonGuns`; read `data.Range`. Prefer equipped harpoon, else highest owned range.
- Owned harpoon guns can be in the Backpack, not equipped (e.g. Snowman's Carrot Cannon was in Backpack while a fishing rod was equipped).
- Worked example: `fisch-grandpa-crab-esp/grandpa_horseshoe_esp.luau` - ESP for Grandpa Horseshoe Crab with auto-detected harpoon range, UI, alerts, highlight, off-screen arrows, and `getgenv().GrandpaCrabESP.Unload()`.

## Rarity / Fish Data Modules

- `ReplicatedStorage.shared.modules.library.rarities` - rarity definitions (colors, order, chance groups, names like Secret, Divine Secret, ...).
- `ReplicatedStorage.shared.modules.library.fish` / `Bestiary` / `FishModel` - fish data/model helpers (search `scripts/index.jsonl` for exact paths).
- `ReplicatedStorage.client.legacyControllers.BestiaryController` - bestiary UI/controller.
