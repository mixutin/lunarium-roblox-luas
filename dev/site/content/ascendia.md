# Ascendia Online Script

**Free Lunarium hub script for Ascendia Online** - Auto Quests with a searchable picker of every repeatable quest in the game, auto open chests, and one-click teleports to NPCs like Lazy Dave, quest boards and beacons.

> **Work in progress:** Auto Quests is the first feature of this script and is being tuned in live matches. See the [decompilation notes](/dev/decompiled/ascendia/) for how the game works under the hood.

**PlaceId:** `99739404483021` | **Version:** 1.0.0 | **Menu key:** `RightShift`

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

The hub detects Ascendia Online and loads the script automatically. You can also run `games/ascendia.lua` directly.

## What it does

- **Auto Quests:** takes the quests you picked from the quest boards on your floor, hunts the mobs for each active quest (teleports next to the mob, lets the game's own combat finish it), and repeats. When there is room for another quest it goes back to the right board and takes the next picked quest that is offered there.
- **Quest picker (all repeatable quests):** a searchable list of **every repeatable Defeat quest in the game** (154 quests across all floors and tiers F / C / B / A / S). Type in the search box to filter by quest name, mob name, tier or floor, then toggle the quests you want Auto Quests to farm. Selections are saved to your config. Quests currently offered on a board on your floor are marked "ON A BOARD NOW".
- **Auto-pick easy quests:** if you have not picked anything, Auto Quests takes any Defeat quest you can accept (level requirement up to your level, no minibosses), preferring low level and low tiers.
- **Works with all boards on your floor:** the script checks the offers of every quest board on your current floor (town square, beach, high plateau) and teleports to the board that offers your picked quest.
- **Uses the game's own combat:** it turns on the game's official **Auto M1** and **Auto skills** settings while farming (turning your weapon swings, facing, weapon equip and skill casts into the game's own AutoFarm controller) and restores your old values when stopped. A "mob stuck timeout" re-positions next to a mob if it is not dying.
- **Auto open chests:** opens your own unopened chests (quest reward chests and drops) - teleports next to your chest and presses open for you.
- **Teleport tab:** one-click teleport next to **Lazy Dave**, the **Merchant** and **Blacksmith** in Town Square, the **Sea Merchant** on the beach, the **quest boards** (Town Square, The Beach, The High Plateau) and the **beacons** (Town, Beach, Plateau).
- **Session stats:** quests completed this session, kills counted, chests opened, picked quests and your level.

## Menu tabs

| Tab | What is inside |
| --- | --- |
| **Overview** | Start Auto Quests / Stop Auto Quests / Open my chests now buttons, live status, session stats (quests completed, kills, chests opened, picked quests, level) |
| **Quests** | Auto Quests section (toggle, Auto-pick easy quests, Use game Auto M1 + Auto skills, Only farm picked quests, Mob stuck timeout, status); Chests section (Auto open my chests, status); Quest picker (search box, Select shown, Clear selection, searchable list of every repeatable quest) |
| **Teleport** | NPCs (Lazy Dave, Merchant - Town Square, Blacksmith - Town Square, Sea Merchant - The Beach); Quest boards (Town Square, The Beach, The High Plateau); Beacons (Town, The Beach, The High Plateau) |
| **Settings** | Notifications, config info, Save config now / Reload saved config / Reset to defaults / Unload script |

## How it works

- **Quest data:** the game's `ReplicatedStorage.Modules.Data.Quests` module is required directly. It exposes `Definitions` (quest id -> tier, order, name, `Objective = { Kind, Mob, Count }`, `LevelRequirement`, `Floor`, `Miniboss`), `Boards`, `Offers(window, boardId)`, `Window(serverTime)`, `SecondsLeft(serverTime)`, `MaxActive` (3), `BoardReach` (30), `BoardModels()` and `NearestBoard(position)`.
- **Offers:** boards show 9 offers per 15-minute window (`Quests.Offers(Quests.Window(workspace:GetServerTimeNow()), boardId)`), deterministic for each board and window. The script reads the offers of every board on your floor and marks picked quests that are offered now.
- **Taking a quest:** the game's quest board UI talks to the server through NetRay: `NetRay:RegisterRequestEvent("Quests", { timeout = 10 })` -> `:Request({ Action = "Take", Id = questId })` (also `Abandon`, `Pin` with `Pinned = bool`). The script does the same, teleporting within board reach first. Progress is read from `LocalPlayer.Data.Quests.Active.<questId>.Value`, taken windows from `Data.Quests.Taken` (a quest taken in the current window can't be taken again until the next window) and completions from `Data.Quests.Completed`.
- **Killing mobs:** `workspace.Alive.Mobs` holds every live mob model with `MobType` and `Level` attributes and a `Humanoid`. For each active quest the script finds the nearest mob of the quest's `Objective.Mob` type, moves next to it (`Character:PivotTo` with a ground raycast) and lets the game's AutoFarm controller attack it. AutoFarm runs while `LocalPlayer:GetAttribute("AutoM1")` (and `AutoSkills`) is true; the script enables those through the game's own `Modules.Controllers.Settings` controller (`Set("AutoM1", true)`, `Set("AutoSkills", true)` - which sends `{ Action = "Set", Key, Value }` on the `Settings` request event) and restores the previous values on stop.
- **Chests:** when a quest completes, a reward chest spawns in `workspace.QuestChests` with attributes like `ChestId`, `OwnerUserId`, `QuestName`, `Tier`, `SpawnedAt`, `TimeLeft`, `OpenedAt`. The script finds your unopened chests (`OwnerUserId == LocalPlayer.UserId`, no `OpenedAt`), teleports next to them and sends `NetRay:RegisterRequestEvent("QuestChest"):Request({ Id = chestId })` - the same request the chest's open prompt sends.
- **Teleport:** targets are resolved live from the workspace (`Workspace.LazyDave`, `Workspace.TownSquare.merchant.Merchant`, `Workspace.TownSquare.blacksmith.Blacksmith`, `Workspace.SeaMerchant.Merchant`), `Quests.BoardModels()` for the boards and `Workspace.Beacons` for the crystals.
- **Config:** settings and the picked quests (custom data `questPicks`) are saved through WindUI's config manager (`WindUI/lunarium/config/ascendia.json`). The Auto Quests toggle is never saved as active and never auto-starts from config (Auto open chests is a preference and is saved).

## Public API

`getgenv().LunariumSpace` exposes:

- `StartAutoQuests()`, `StopAutoQuests()`, `StartChests()`, `StopChests()`, `OpenChestsNow()`
- `SelectQuest(id, value)`, `SetSearch(text)`, `GetQuestCatalog()`, `GetFilteredQuests()`, `GetPickedQuests()`
- `TeleportToNpc(id)` (`LazyDave`, `Merchant`, `Blacksmith`, `SeaMerchant`), `TeleportToBoard(boardId)`, `TeleportToBeacon(beaconId)`
- `SaveConfig()`, `LoadConfig()`, `ResetConfig()`, `Refresh()`, `Unload()`
- `Config`, `Window`, `Elements`, `State` (`runtime`, `lib`), `Version`
