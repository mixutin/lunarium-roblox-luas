# Ascendia Online Script

**Free Lunarium hub script for Ascendia Online** - Auto Quests with a searchable picker of every repeatable quest (and miniboss quest) in the game, **auto minibosses**, **auto dodge** that teleports you out of telegraphed attacks and back in, auto open chests, and one-click teleports to NPCs like Lazy Dave, quest boards and beacons.

> **Work in progress:** Auto Quests is the first feature of this script and is being tuned in live matches. See the [decompilation notes](/dev/decompiled/ascendia/) for how the game works under the hood.

**PlaceId:** `99739404483021` | **Version:** 1.1.0 | **Menu key:** `RightShift`

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

The hub detects Ascendia Online and loads the script automatically. You can also run `games/ascendia.lua` directly.

## What it does

- **Auto Quests:** takes the quests you picked from the quest boards on your floor, hunts the mobs for each active quest (teleports next to the mob, lets the game's own combat finish it), and repeats. When there is room for another quest it goes back to the right board and takes the next picked quest that is offered there.
- **Auto minibosses:** the hourly miniboss quests (Miniboss: Lazy, Mossback Elder / Kodo, Butcher, Moonfang, Tyrant, Vorgath, ...) are handled too. When **Auto minibosses** is on, Auto Quests checks `Quests.MinibossOffers(Quests.MinibossHour(now), boardId)` for every board on your floor, takes an offered miniboss quest (if you picked it, or automatically when Auto-pick is on) and farms the boss mob just like a normal quest mob. Tanky bosses keep the script engaged while their health is dropping.
- **Auto dodge (teleport out and back in):** the game shows **red attack rings** in `workspace.AttackRings` where mob and miniboss attacks are about to land. When a ring is under you, Auto dodge teleports you to a safe spot just outside every ring, waits until the attack has landed (all rings gone + 0.25 s), then Auto Quests teleports you right back to the mob to keep attacking. If no safe spot is found it falls back to the game's own dodge. Turn **Teleport out of attacks** off to only use the game's dodge button.
- **Quest picker (all repeatable quests + minibosses):** a searchable list of **every repeatable Defeat quest and miniboss quest in the game** (172 quests: 154 repeatable across floors 1-3 and tiers F / C / B / A / S, plus 18 minibosses). Type in the search box to filter by quest name, mob name, tier, floor or "miniboss", then toggle the quests you want Auto Quests to farm. Selections are saved to your config. Miniboss entries are marked `[BOSS]` and quests currently offered on a board on your floor are marked "ON A BOARD NOW".
- **Auto-pick easy quests:** if you have not picked anything, Auto Quests takes any Defeat quest you can accept (level requirement up to your level, no minibosses), preferring low level and low tiers.
- **Works with all boards on your floor:** the script checks the offers of every quest board on your current floor (town square, beach, high plateau) and teleports to the board that offers your picked quest.
- **Uses the game's own combat:** it turns on the game's official **Auto M1** and **Auto skills** settings while farming (turning your weapon swings, facing, weapon equip and skill casts into the game's own AutoFarm controller) and restores your old values when stopped. A "mob stuck timeout" re-positions next to a mob if it is not taking damage or dying (boss health is tracked so tanky minibosses are not interrupted while they lose HP).
- **Auto open chests:** opens your own unopened chests (quest reward chests and drops) - teleports next to your chest and presses open for you.
- **Teleport tab:** one-click teleport next to **Lazy Dave**, the **Merchant** and **Blacksmith** in Town Square, the **Sea Merchant** on the beach, the **quest boards** (Town Square, The Beach, The High Plateau) and the **beacons** (Town, Beach, Plateau).
- **Session stats:** quests completed this session, kills counted, chests opened, picked quests and your level.

## Menu tabs

| Tab | What is inside |
| --- | --- |
| **Overview** | Start Auto Quests / Stop Auto Quests / Open my chests now buttons, live status, session stats (quests completed, kills, chests opened, picked quests, level) |
| **Quests** | Auto Quests section (toggle, Auto-pick easy quests, Use game Auto M1 + Auto skills, Only farm picked quests, Auto minibosses, Mob stuck timeout, status); Chests section (Auto open my chests, status); Auto dodge section (Auto dodge attacks, Teleport out of attacks, status); Quest picker (search box, Select shown, Clear selection, searchable list of every repeatable quest + miniboss) |
| **Teleport** | NPCs (Lazy Dave, Merchant - Town Square, Blacksmith - Town Square, Sea Merchant - The Beach); Quest boards (Town Square, The Beach, The High Plateau); Beacons (Town, The Beach, The High Plateau) |
| **Settings** | Notifications, config info, Save config now / Reload saved config / Reset to defaults / Unload script |

## How it works

- **Quest data:** the game's `ReplicatedStorage.Modules.Data.Quests` module is required directly. It exposes `Definitions` (quest id -> tier, order, name, `Objective = { Kind, Mob, Count }`, `LevelRequirement`, `Floor`, `Miniboss`), `Boards`, `Offers(window, boardId)`, `Window(serverTime)`, `SecondsLeft(serverTime)`, `MaxActive` (3), `BoardReach` (30), `BoardModels()` and `NearestBoard(position)`.
- **Offers:** boards show 9 offers per 15-minute window (`Quests.Offers(Quests.Window(workspace:GetServerTimeNow()), boardId)`), deterministic for each board and window. The script reads the offers of every board on your floor and marks picked quests that are offered now.
- **Taking a quest:** the game's quest board UI talks to the server through NetRay: `NetRay:RegisterRequestEvent("Quests", { timeout = 10 })` -> `:Request({ Action = "Take", Id = questId })` (also `Abandon`, `Pin` with `Pinned = bool`). The script does the same, teleporting within board reach first. Progress is read from `LocalPlayer.Data.Quests.Active.<questId>.Value`, taken windows from `Data.Quests.Taken` (a quest taken in the current window can't be taken again until the next window) and completions from `Data.Quests.Completed`.
- **Killing mobs:** `workspace.Alive.Mobs` holds every live mob model with `MobType` and `Level` attributes and a `Humanoid`. For each active quest the script finds the nearest mob of the quest's `Objective.Mob` type, moves next to it (`Character:PivotTo` with a ground raycast) and lets the game's AutoFarm controller attack it. AutoFarm runs while `LocalPlayer:GetAttribute("AutoM1")` (and `AutoSkills`) is true; the script enables those through the game's own `Modules.Controllers.Settings` controller (`Set("AutoM1", true)`, `Set("AutoSkills", true)` - which sends `{ Action = "Set", Key, Value }` on the `Settings` request event) and restores the previous values on stop.
- **Chests:** when a quest completes, a reward chest spawns in `workspace.QuestChests` with attributes like `ChestId`, `OwnerUserId`, `QuestName`, `Tier`, `SpawnedAt`, `TimeLeft`, `OpenedAt`. The script finds your unopened chests (`OwnerUserId == LocalPlayer.UserId`, no `OpenedAt`), teleports next to them and sends `NetRay:RegisterRequestEvent("QuestChest"):Request({ Id = chestId })` - the same request the chest's open prompt sends.
- **Minibosses:** `Quests.MinibossHour(serverNow)` gives the current hour index and `Quests.MinibossOffers(hour, boardId)` lists the boss quests offered at that board (e.g. MinibossLazy + MinibossKodo at Town Square, MinibossButcher + MinibossMoonfang at the Plateau). A miniboss quest counts as taken when `Data.Quests.Taken[id] == -hour`. They are taken with the same `Quests` request as normal quests and farmed like any quest whose `Objective.Mob` is the boss mob (e.g. `Kodo`, `Lazy`, `Butcher`, `Moonfang`).
- **Auto dodge:** the game's attack telegraph FX (`Client.FX.Mobs.AttackRing`) parents a `Part` named `AttackRing` into `workspace.AttackRings` for each telegraphed attack; its `CFrame` and `Size` are the attack footprint and it lives for the telegraph duration (~1-1.7 s). The dodge loop runs every 0.04 s, checks `part.CFrame:PointToObjectSpace(hrp.Position)` against the ring bounds and, when covered, raycasts a ground point outside all rings (trying outward from the ring centre then 8 directions at increasing distances), teleports there with `Character:PivotTo`, and keeps `escapeActive` set until the rings disappear plus a 0.25 s grace so Auto Quests does not teleport back into the hit. With **Teleport out of attacks** off it instead fires the game's touch Dodge button callback (`PlayerGui.TouchControls.Root.Dodge` InputBegan) which calls the game's `MovementController:Dodge`.
- **Teleport:** targets are resolved live from the workspace (`Workspace.LazyDave`, `Workspace.TownSquare.merchant.Merchant`, `Workspace.TownSquare.blacksmith.Blacksmith`, `Workspace.SeaMerchant.Merchant`), `Quests.BoardModels()` for the boards and `Workspace.Beacons` for the crystals.
- **Config:** settings and the picked quests (custom data `questPicks`) are saved through WindUI's config manager (`WindUI/lunarium/config/ascendia.json`). The Auto Quests toggle is never saved as active and never auto-starts from config (Auto open chests is a preference and is saved).

## Public API

`getgenv().LunariumSpace` exposes:

- `StartAutoQuests()`, `StopAutoQuests()`, `StartChests()`, `StopChests()`, `OpenChestsNow()`, `StartAutoDodge()`, `StopAutoDodge()`
- `SelectQuest(id, value)`, `SetSearch(text)`, `GetQuestCatalog()`, `GetFilteredQuests()`, `GetPickedQuests()`, `GetOffers()` (normal offers, miniboss offers)
- `TeleportToNpc(id)` (`LazyDave`, `Merchant`, `Blacksmith`, `SeaMerchant`), `TeleportToBoard(boardId)`, `TeleportToBeacon(beaconId)`
- `SaveConfig()`, `LoadConfig()`, `ResetConfig()`, `Refresh()`, `Unload()`
- `Config`, `Window`, `Elements`, `State` (`runtime`, `lib`), `Version`
