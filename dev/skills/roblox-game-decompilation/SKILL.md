---
name: Roblox Game Decompilation & Research
description: Research and document how a Roblox game works for automation or interoperability - dump client scripts with getscriptbytecode, batch-decompile Luau bytecode with lua.expert, inspect replicated Shared modules and remotes, verify payloads with live probes, and write technical docs. Use when the user asks to decompile a game, dump scripts, inspect remotes, reverse engineer mechanics, understand cooldowns/payloads, or write decompilation documentation.
---

# Roblox Game Decompilation & Research

A repeatable workflow for learning how a Roblox game works using only client-accessible information: replicated modules, client script bytecode, live probes and careful documentation. Built from our work documenting **Knife For Animals**, **Fisch** and **Gakuran**.

## Ground Rules

- **Only inspect games you are authorised to analyse** (your own game, or games where the user is studying mechanics for educational/interoperability purposes). Follow the game's and Roblox's rules.
- **Document mechanics, do not redistribute game code.** Publish technical notes (remote names, payload shapes, timings, formulas, config data) — never paste large chunks of decompiled third-party source into a public repo or site. See the docs section below.
- **Read-only first, verify live second, automate last.** Never trust decompiled code alone: servers often validate differently than the client implies (missing proximity, tool, cooldown, rate limits, attribute checks).
- **Keep test actions small and reversible.** Prefer read-only probes; when firing a remote, do it once, print before/after, and avoid spending rare currency, deleting items, or triggering global events. Use local-only test instances where possible.
- **Keep secrets out of logs.** Do not dump cookies, tokens or account IDs into shared output.
- **Executors / test setup used here:** Project Frost (free, https://projectfrost.live/) and Volt (paid, https://volt.rs/) with its CLI (`volt run`, `volt logs`). Load the `volt-cli` / `volt-roblox-script-dev` skills for CLI details.

## Environment Map (this machine)

| Item | Path / Command |
| --- | --- |
| Volt CLI | `volt` (`volt clients --json`, `volt run --client <id> file.luau`, `volt logs --client <id> --tail N --json`) |
| Volt workspace (writefile target) | `C:\Users\lollygags\AppData\Local\Volt\workspace` |
| Game dumps (from Volt dumper) | `...\Volt\workspace\volt_game_dumps\<Name>_<placeId>_<timestamp>\` |
| Local Luau compiler | `%TEMP%\opencode\luau\luau-compile.exe` (or Volt LSP: `C:\Users\lollygags\AppData\Local\Volt\lsp\luau-lsp.exe`) |
| Decompiler API | `POST https://api.lua.expert/decompile` (base64 Luau bytecode body) |
| Scratch / probes | `%TEMP%\opencode` or `C:\Users\lollygags\AppData\Local\Temp` |
| Reference implementation | `dev/tools/volt_dump_scripts.luau`, `dev/tools/batch_decompile.py`, `dev/docs/` in the lunarium-roblox-luas repo |

## Research Workflow

### 1. Recon (minutes, read-only)

Write a probe that prints:

- `game.PlaceId`, `game.JobId`, game name (`MarketplaceService:GetProductInfo`)
- `ReplicatedStorage` children (remotes folder, `Shared` / `Packages` / config modules)
- Every `RemoteEvent` / `RemoteFunction` name and type under `ReplicatedStorage.Remotes` and `ReplicatedStorage.events`
- `LocalPlayer` attributes (`GetAttributes()`) — games often store progression state here
- `leaderstats`, folders like `PetInventory`, `EquippedPets`, `EggInventory`, `Backpack`, `PlayerGui` screen names
- `workspace` top-level containers (map, spawns, interactables, zones.fishing, etc.)

Run it with `volt run --client <id> probe.luau`, wait a few seconds, then read tagged lines from `volt logs --client <id> --tail 600 --json | ConvertFrom-Json`.

**Always `require` replicated `ModuleScript`s directly** when possible — config tables give exact numbers without decompiling:

```lua
local Shared = game:GetService("ReplicatedStorage").Shared
local CC = require(Shared.Game.ContentConfig)
print(CC.Progression.InventoryLimit, #CC.Animals)
```

### 2. Catalog client scripts

Walk `ReplicatedStorage`, `ReplicatedFirst`, `StarterPlayer`, `PlayerScripts`, `PlayerGui` and collect every `LuaSourceContainer` with its class and `#getscriptbytecode(script)`. In modern Roblox games the real client logic lives in `PlayerScripts.Client.Controllers.*` (hundreds of modules), while `ReplicatedStorage.Shared.Game.*` holds shared config/data modules. Write the catalog to `kfa_scripts.txt` via `writefile` so you can search it from disk:

```lua
for _, d in ipairs(root:GetDescendants()) do
    if d:IsA("LuaSourceContainer") then
        local ok, code = pcall(getscriptbytecode, d)
        lines[#lines + 1] = string.format("%s\t%d\t%s", d.ClassName, ok and #code or -1, d:GetFullName())
    end
end
writefile("kfa_scripts.txt", table.concat(lines, "\n"))
```

### 3. Dump the scripts you need

Use `scripts/volt_dump_scripts.luau` (edit `WANT_SHARED` and `WANT_CONTROLLERS`). It calls `getscriptbytecode`, base64-encodes the bytecode and writes `kfa_<label>.b64` files into the Volt workspace with `writefile`. A dump log `kfa_dump_log.txt` records sizes and failures.

Which controllers to pick: search the catalog by keywords from step 1 — e.g. `Knife`, `Throw`, `Catch`, `Treadmill`, `Progression`, `Shop`, `Bait`, `Inventory`, `Hud`, `Toolbar`, `Settings`, `Playtime`, `Daily`, `Fuse`, `Placement`, `Sell`.

### 4. Batch decompile

```powershell
python scripts/batch_decompile.py `
  --workspace "C:\Users\lollygags\AppData\Local\Volt\workspace" `
  --out "C:\Users\lollygags\AppData\Local\Temp\kfa_src"
```

It decodes the `.b64` files to `.luac`, POSTs the bytecode to `lua.expert` with a small thread pool and saves readable `.luau` files (typically under a second per script). Details, API format and troubleshooting: [references/lua-expert-api.md](references/lua-expert-api.md).

### 5. Read efficiently

Do not read 130 KB decompiled files top to bottom. Use targeted searches:

- `rg -n "FireServer|InvokeServer|OnClientEvent|GetAttribute\(|SetAttribute\(" file.luau`
- Find exported table functions near the bottom: `function t1.list()`, `return t1`
- Look for the client data wrapper: `require(ReplicatedStorage.Shared.Game.Data).client()` returns a snapshot table (`coins`, `foodsOwned`, `settings`, ...). `DataClient.coins()` is callable.
- For tiny closures (UI button handler, minigame step) use executor introspection on the live instance: `getconnections(signal)`, `string.dump(fn)`, `getconstants(fn)`, `getupvalues(fn)` — or read the module directly.

Record exact remote payloads and formulas as you go. Typical findings:
- Client → server requests with argument tables: `KnifeThrow:FireServer("throw", {id, from, to})`
- Server → client result events: `CatchResult.OnClientEvent` with fields `caught`, `reason`, `speciesId`, `rarity`, `income`, `isNew`, `autoSold`, ...
- Validation reasons in result payloads: `reason = "TooSoon"`, `"BackpackFull"`, `"TooFar"`, `"Tutorial"`
- Config tables in `Shared.Game`: `KnifeCatalog`, `KnifeMultiplier`, `Bait`, `CatchRoll`, `ContentConfig.Progression`, `ContentConfig.Animals`

### 6. Verify live (most important step)

Write small probes with a unique tag (`print("[kf14]", ...)`); compile-check with `luau-compile`; run via `volt run`; read tags from `volt logs --tail ... --json`.

- **Test one action at a time**, print state before and after (attributes, folders, coin balance, counts).
- **Listen to result/broadcast events** with `.OnClientEvent:Connect` to capture payloads exactly as the server sends them.
- **Measure cooldowns** by repeating with different gaps; watch for `TooSoon` reasons instead of guessing.
- **Check positional requirements**: some remotes silently fail unless you stand near an object/prompt/anvil. Teleport with `char:PivotTo(CFrame.lookAt(pos, look))`, wait for streaming (models like `RodCrafting` can take a second to load), then retry in a loop.
- **Check tool requirements**: after switching equipment/bait, the tool in `Character` may temporarily be missing; re-equip from `Backpack` and verify.
- **Check caching**: raw GitHub URL caches can lag; for live script tests load via a commit-SHA raw URL (`.../<owner>/<repo>/<full-sha>/path?...`) to guarantee the latest code.
- **Leave no trace**: stop loops, disconnect connections, restore UI/camera, exit treadmill-like states, delete test issues/data you created.

See [references/remote-probing.md](references/remote-probing.md) for patterns and examples.

### 7. Write documentation

Use [references/documentation-template.md](references/documentation-template.md). Good docs include:

- Game name + PlaceId + date observed
- Remote table: name, kind (`RemoteEvent` / `RemoteFunction`), direction, payload shape, notes on validation
- Key payload examples (real field names and values)
- Formulas / timelines (e.g. Nuke pointer math, parry window, cooldowns)
- Config table summaries (counts, costs, sample entries)
- How the game's client logic is structured (controller names) and what our automation uses
- Safety/ethics note and "educational purposes only"

Publish docs as markdown/HTML in the docs site, but **never publish raw decompiled game source** or large translated snippets. Names, formats, constants, timings and explanations are fine.

## Quick Checklist

- [ ] PlaceId, remotes, Shared modules, attributes, PlayerGui catalogued
- [ ] Script catalog written and relevant controllers dumped as `.b64`
- [ ] Batch decompiled to readable `.luau`
- [ ] Remote payloads found in controllers and verified live
- [ ] Cooldowns/position/tool requirements measured, not guessed
- [ ] Config tables read via `require` where possible
- [ ] Findings written up with the doc template; no raw game source published
- [ ] Test probes/connections cleaned up
