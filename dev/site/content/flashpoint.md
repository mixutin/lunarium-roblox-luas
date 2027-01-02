# Flashpoint Script

**Free Lunarium hub script for Flashpoint** - full autofarm: defeats mission NPCs (crime scenes, Thugs, Snipers, Runners, Speed Dampeners...), auto claims daily and weekly quests, redeems the daily reward, and **automatically spends skill points balanced** across your upgrades (plus rebirth tokens).

**PlaceId:** `13796645198` | **Version:** 1.0.0 | **Menu key:** `RightShift`

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

The hub detects Flashpoint and loads the script automatically. You can also run `games/flashpoint.lua` directly.

## What it does

- **Auto Farm (crimes + missions):** watches `workspace.NPCs` for live mission NPCs. For client-side crime NPCs (the "Crime in Progress - Defeat the criminals" scenes) it teleports next to them and takes them down, which triggers the game's own mission kill report so the mission pays out Cash, EXP and levels. For server-owned enemies (`ServerSided = true` - Thug, Sniper, Runner, Speed Dampen, ...) it teleports next to them and uses the game's own punch request (`Events["Glimmer;Cedar"]` with `{ Action = "Punch", Target = npc }`) until they go down. It keeps cycling as the game hands out new crimes automatically.
- **Auto claim daily & weekly quests:** reads `PlayerData.QuestsSnapshot` (the JSON list of Daily and Weekly quests) and whenever a quest is finished but unclaimed it sends the game's own claim request (`Events.ClaimQuestRewards:FireServer(category, index)`), so quest rewards (Cash, EXP, candies, V1/V9/V-X) are collected without opening the Quests tab.
- **Auto redeem daily reward:** fires the game's daily reward redeem request (`Events.RedeemDailyReward`) and tells you when the login streak goes up.
- **Auto spend skill points - balanced:** every level gives skill points. With this on, the script checks your `PlayerData.Currency.Skillpoints` (converted to tokens with the game's own `SkillTokens` ratio - 3 skill points per token while "Grouped Skill Points" is on, 1 otherwise) and spends **one token at a time on whichever enabled upgrade is currently the lowest**, so all your stats stay balanced and nothing is wasted on a maxed upgrade (max 50). Purchases use the game's own `Events.BuyUpgrade:FireServer("Upgrade", name, tokens)`.
- **Upgrades included (toggle each):** Health (100 -> 1000 HP), Damage (1x -> 4x), Speed (200 -> 1000 SPS), Boost Duration (500 -> 2000), Boost Speed (200 -> 1000 SPS) and Flashtime Speed (0.666s -> 0.05s).
- **Auto spend rebirth tokens - balanced:** same balanced logic for `RebirthUpgrades` using `Events.BuyUpgrade:FireServer("RebirthUpgrade", name, tokens)` (Flashtime Speed uses the game's token cap). If the server refuses an upgrade it is skipped automatically instead of looping.
- **Live readout:** Cash, Level, Skill points (and tokens), Rebirths, tokens spent, NPCs defeated, punches thrown, quests claimed and the current level + effect of every upgrade.

## Menu tabs

| Tab | What is inside |
| --- | --- |
| **Overview** | Start Auto Farm / Stop Auto Farm / Spend skill points now buttons, live status and session stats |
| **Auto Farm** | Auto Farm toggle, Auto defeat mission NPCs, Delay between hits, Auto claim daily & weekly quests, Auto redeem daily reward, status and mission tips |
| **Upgrades** | Auto Spend Skill Points (balanced) section with per-upgrade toggles (Health, Damage, Speed, Boost Duration, Boost Speed, Flashtime Speed) and live upgrade readout; Auto Spend Rebirth Tokens section with its own readout |
| **Settings** | Notifications, config save/reload/reset, Unload script |

## How it works

- **Mission NPCs:** crimes are client missions - the game's Mission Handler spawns the criminal models locally in `workspace.NPCs` (`NPCType`, `MissionTrackedNPC = true`) and their `Humanoid.Died` handler sends the kill to the server. Damaging them locally (`Humanoid:TakeDamage`) therefore counts for the mission and the server pays the reward. Server-owned enemies have `ServerSided = true`; local damage does not stick, so the script uses the punch ability the same way the game's own `Strike.Land` does: `Events["Glimmer;Cedar"]:FireServer({ Action = "Punch", Target = model })`, which the server validates (range, rate limit - the game's own punch gap is 0.25 s) and applies.
- **Teleport:** the character is moved next to the target with `Character:PivotTo` on a ground point found by a raycast (`~3.5 studs` standoff), so the punch is always in range.
- **Skill point spending:** `SkillTokens` (`ReplicatedStorage.Shared.Util.SkillTokens`) gives the token ratio from the player's `GroupedSkillPoints` setting. Tokens = `floor(Skillpoints / ratio)`. One `BuyUpgrade("Upgrade", name, 1)` request is sent every 0.22 s to the enabled upgrade with the lowest current level below 50 - a round-robin that keeps every stat within one token of the others.
- **Quest claiming:** the snapshot is decoded with `HttpService:JSONDecode`; a quest is claimed when `Progress >= Goal` and `Claimed` is not true (Daily and Weekly lists, 1-based index in the list). Claims are spaced 0.9 s apart.
- **Config:** all settings are saved through WindUI's config manager (`WindUI/lunarium/config/flashpoint.json`). The Auto Farm toggle is never saved as active and never auto-starts.

## Public API

`getgenv().LunariumSpace` exposes `StartFarm()`, `StopFarm()`, `SpendNow()`, `ClaimQuestsNow()`, `GetMissionNpcs()`, `GetUpgradeLevels()`, `SaveConfig()`, `LoadConfig()`, `ResetConfig()`, `Unload()`, plus `Config`, `Window`, `Elements`, `State` (`runtime`, `lib`) and `Version`.
