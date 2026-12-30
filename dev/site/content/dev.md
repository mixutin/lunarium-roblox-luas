# How we make the scripts

This page explains the whole pipeline behind Lunarium: how a script goes from an idea to a published, tested hub script, and which tools and conventions we use. Everything described here is open source in this repository and free to copy under **0BSD**.

## 1. Research first

Before writing code we learn how the game actually works, using only what a normal client can see:

1. **Read replicated config modules.** Many Roblox games ship their data as `ModuleScript`s under `ReplicatedStorage.Shared`. In Knife For Animals, `Shared.Game.ContentConfig` contains all 216 animals, 50 baits, knife catalog, upgrade costs, catch rules and progression tables. We require those modules live in the client to read exact values instead of guessing.
2. **Dump client scripts for documentation.** We dump the bytecode of the controllers that handle the systems we need (for example `KnifeController`, `TreadmillTapController`, `ShopController`) and decompile them into readable Luau for study. See [Decompiling](/dev/decompiling/) and the [Knife For Animals technical doc](/dev/decompiled/knifeforanimals/).
3. **Probe the live game.** We write small Luau probes (`dev/probes/`) and run them with Volt (`volt run --client <id> probe.luau`), reading output from `volt logs`. Probes inspect attributes, workspaces, GUIs, remote payloads and test actions one at a time.
4. **Write it down.** Every finding becomes a markdown doc in `dev/docs/`. The docs are published on this site so other developers can learn from them.

## 2. Architecture of a Lunarium script

Every game script follows the same structure:

- **Single Luau file**, no external dependencies except the mirrored **WindUI** library (`windui/main.lua`, `windui/icons.lua`) loaded from `raw.githubusercontent.com`.
- **Instant startup:** no loading animation. The menu appears as soon as WindUI is ready.
- **Wider window + top scrollable tabs:** after `WindUI:CreateWindow`, a layout function moves the old sidebar `ScrollingFrame` under the top bar, flips it to horizontal scrolling, hides the sidebar container, widens `MainBar` to the full window width and compacts every tab button. Two arrow buttons scroll the strip by 190 px. This keeps WindUI's own tab selection and container logic untouched.
- **Blue dark theme ("Lunarium Blue")** with panel, element and accent colors.
- **Sections and paragraphs** for live status. Every script updates status paragraphs from its own loop instead of touching UI from workers.
- **Config** through WindUI's `ConfigManager`, with a per-game config name so Fisch and Knife For Animals do not share flags.
- **Active toggles are never saved.** Start/stop toggles are created with `noFlag = true`, and on config load/apply they are forced off. The one intentional exception is the user-requested `nukeAutoBalance` toggle in Fisch, which defaults to on because it is a passive guard that only runs while the Nuke minigame is active.
- **Public API:** every script exposes helpers and live state on `getgenv().LunariumSpace` (e.g. `StartFarm`, `StopFarm`, `StartAFK`, `StartForgottenFang`).

## 3. Publishing pipeline

The source of truth lives in the development workspace (`OJBS-OPENCODE/*.luau`). `dev/tools/publish_github.mjs` does four things:

1. Reads each source file.
2. Strips all Lua comments (including long-bracket comments and header blocks) while preserving strings.
3. Writes the comment-free file into the public repository (`hub.lua`, `games/*.lua`).
4. We compile-check the published file with `luau-compile`, commit and push to `main`.

All published scripts are loaded from `raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/...`:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

`hub.lua` maps `PlaceId` to a script path under `games/` and fetches it with a cache-busting query. GitHub Pages serves only the documentation website from `docs/`.

## 4. The hub loader (`hub.lua`)

- Keeps a `GAMES` table mapping each supported `PlaceId` to a display name and repository path.
- Cleans up a previous hub instance (`getgenv().LunariumHub.Destroy`) and stores metadata (`Supported`, `Game`, `NoLoader = true`).
- Downloads the matching script with `game:HttpGet(BASE_URL .. path .. "?v=" .. os.time())`, compiles it with `loadstring` and runs it in `pcall`.
- Adding a game is just one new entry in `GAMES` plus the script file and a docs page.

## 5. Testing workflow

We test everything live in a real Roblox client with **Volt** (`https://volt.rs/`, paid) and the scripts are also tested/used with **Project Frost** (`https://projectfrost.live/`, free):

- `volt clients --json` lists connected clients and IDs.
- `volt run --client <id> probe.luau` runs a probe in the game.
- `volt logs --client <id> --tail N --json` returns game logs as JSON; probes print tags like `[kfa]` or `[kf13]` so we can filter.
- For iterative testing we load a script by direct raw URL (or a commit-SHA URL to bypass raw CDN caching) with a tiny loader probe, call the public API, wait, and inspect state and logs.
- Every published script is compile-checked with `luau-compile` before pushing.

## 6. Research → feature examples

### Knife For Animals

- Read `ContentConfig` for animals, baits, progression tables and catch rules.
- Decompiled the client controllers to learn the remote names and payloads: `KnifeThrow:FireServer("throw", {id, from, to})`, `CatchResult.OnClientEvent`, `BaitAction:InvokeServer("Buy"/"Equip", baitId)`, `PetEquipmentAction:FireServer("EquipBest"/"Upgrade"/"SellAll")`, `SellInventoryItems:InvokeServer(ids)`, `ProgressionAction:FireServer("UpgradeTreadmill"/"UpgradeBase")`, `TreadmillTap:FireServer(offer)`, `ExitTreadmill:FireServer()`, `SettingsAction:FireServer("skipFilms", true)` and `("autoSell", rarity, true)`.
- Found that direct throws work without entering the aiming stage, so the character stands still; set `skipFilms = true` so no cutscenes or Continue prompts appear.
- Discovered the ~3.2 second post-catch cooldown by observing `CatchResult {caught=false, reason="TooSoon"}` and made the delay adaptive.
- Built Auto Farm, Auto Train, Auto Equip Best, Auto Buy Knives, Auto Upgrades, Auto Claims and the Full AFK Loop, then verified each live.

### Fisch

- Mapped the money-making loop: `RF/FishingRod/Cast`, rod tool `values.state`, reel controller, `RE/FishingRod/Reset`, `events.SellAll:InvokeServer()`, `legacyLocalPlayerData.fetch().Stats.coins`, inventory via `DataController.InventoryReplicator.Data.Inventory`.
- Decompiled the Nuke controller bytecode to get the exact minigame math (see [Fisch technical doc](/dev/decompiled/fisch/)) and built the auto-balance controller.
- Found the Rod of the Forgotten Fang recipe (`recipes.Rod Of The Forgotten Fang`: Meg's Fang ×2, Meg's Spine ×2, Lunar Thread ×1, 500,000 C$, level 450) and its catch pool in `library.zones["Ancient Isle Ocean"]`, then built the auto-get loop and crafting flow.
- Re-laid out WindUI to move tabs to the top and widen the window.

### Gakuran

- Studied the combat model: victim-confirmed hitboxes, server-side `BlockAck` validation, `CombatActionToken` attack lockout (~0.6 s), 0.5 s block cooldown, 0.125 s parry window and Evasive i-frames only while idle.
- Built the ESP cache, Auto Parry, Rage Parry, Auto Evade cooldown fallback, anti-stun, kill aura, orbit rage, retreat & return and revive flows.

## 7. Open source & license

Everything — scripts, site, tools, probes, docs, OpenCode skills and this pipeline — is **0BSD**. You are free to copy our scripts and features into your own work, with or without attribution. See [License](/disclaimer/#license).
