# OpenCode skills

We build these scripts with an AI coding agent (**OpenCode**) and a set of **agent skills** — markdown instructions plus helper scripts that teach the agent how to research games, build hubs and automate safely. All of our skills are published in this repository under [`dev/skills/`](https://github.com/mixutin/lunarium-roblox-luas/tree/main/dev/skills) so anyone can copy them into their own AI workflow and make AI scripts too.

## Published skills

### `roblox-game-decompilation`

*Decompile games, inspect remotes, verify payloads and write technical docs.*

Files: `dev/skills/roblox-game-decompilation/SKILL.md`, `references/lua-expert-api.md`, `references/remote-probing.md`, `references/documentation-template.md`, `scripts/volt_dump_scripts.luau`, `scripts/batch_decompile.py`

What it teaches the agent:

- **Recon** a game read-only: PlaceId, remotes, replicated `Shared` modules, player attributes, folders, GUIs, workspace containers
- **Catalog and dump client scripts** with `getscriptbytecode` + `base64` + `writefile` into the Volt workspace
- **Batch decompile** bytecode with the `lua.expert` API (parallel Python script), and inspect small closures with `getconnections` / `getconstants` / `getupvalues` / `string.dump`
- **Verify live**: probe skeleton with tagged prints, fake input tables for `firesignal`, `getconnections` handler calls, `fireproximityprompt`, streaming/model-load retries
- **Common validation rules** (`TooSoon`, proximity-required upgrades, tool-in-character checks, BackpackFull)
- **Write decompilation docs** from a template — mechanics, payload formats, timings, formulas — without redistributing game source code

### `lunarium-hub-development`

*Build and publish Lunarium-style hub scripts.*

Files: `dev/skills/lunarium-hub-development/SKILL.md`, `references/windui-top-tabs.md`, `references/publish-pipeline.md`, `scripts/publish_github.mjs`

What it teaches the agent:

- Hub script architecture (single Luau file, WindUI mirror, per-game config name, public API, instant startup)
- **WindUI wide window + horizontally scrollable top tabs** layout surgery (full code + pitfalls)
- **Config policy**: active start/stop toggles never saved, never auto-started; passive default-on exception handling
- **Publish pipeline**: comment stripping, mapping source → repo files, compile checks, no "AI" mentions, hub registry entry, docs/changelog updates
- **Raw GitHub caching gotchas** and testing via commit-SHA URLs, loading the real hub loadstring, live probes
- GitBook-style docs generator, cache-busted assets (`?v=<hash>`), GitHub Pages build verification, issue board

### `roblox-automation-patterns`

*Reliable Roblox automation and AFK progression loops.*

Files: `dev/skills/roblox-automation-patterns/SKILL.md`, `references/knife-for-animals.md`, `references/fisch.md`, `references/gakuran.md`, `references/steal-an-egg.md`, `scripts/automation-snippets.luau`

What it teaches the agent:

- When and how to use **direct remote protocols** instead of cinematic UI paths (stand still, skip animations/cutscenes)
- **Notifications from result events** (rarity, mutation, size, $/s, new, auto-sold) + native Roblox toast for rare catches
- **Adaptive cooldowns** using server result reasons (`TooSoon` backoff) and single pending requests
- **Target selection**, tool re-equip handling, proximity-sensitive upgrades and treadmill tap offers
- **Inventory-safe selling** (session-only inventory diffing in Fisch; sell-worst-pets + auto-sell rarities in Knife For Animals)
- **AFK loop orchestration**: progression sweep → train phase → catch phase, with clean stop paths
- Concrete recipes for Knife For Animals (remotes, AFK loop, upgrades), Fisch (rod states, money farm, Nuke math, Forgotten Fang crafting) and Gakuran (combat locks, parry timing, evade i-frames)

### `volt-cli`

Files: `dev/skills/volt-cli/SKILL.md`, `references/commands.md`, `scripts/volt-run.ps1`

Drive the Volt CLI on Windows: check service/login, list clients, run scripts with `volt run`, read logs with `volt logs`, launch/relaunch/stop accounts, inspect settings, Volt Files, MCP and updates.

### `volt-roblox-script-dev`

Files: `dev/skills/volt-roblox-script-dev/SKILL.md`, `references/drawing-and-esp.md`, `references/dump-analysis.md`, `references/fisch-roaming-fish.md`, `references/volt-cli.md`, `scripts/diag-template.luau`, `scripts/run-and-log.ps1`

Develop, test and debug Roblox Luau scripts with Volt: clean executor scripts, Drawing ESP patterns, diagnostics, dump analysis, run-and-log helpers and lessons from Fisch research.

### `frost-mcp`

*Connect to Project Frost's built-in MCP server and drive a Roblox client from an AI agent.*

Files: `dev/skills/frost-mcp/SKILL.md`, `references/tools.md`, `scripts/frost-mcp-probe.ps1`

What it teaches the agent:

- **Connect Frost MCP**: `C:\Users\Rasmus\AppData\Local\Frost\Frost.exe --mcp` over stdio, the OpenCode global `mcp.servers.frost` config, Frost app Settings -> MCP server page (per-app Set up, Test server, per-tool toggles)
- **Session start**: `list_clients`, `attach`, `get_game_info`, `get_game_notes`, `frost_status`
- **Run code**: `execute_script` (return values as paths/JSON, prints, tracebacks), `script_job` background loops, `check_syntax`, `get_output`
- **Explore the game**: `get_children` / `get_instance` / `find_instances`, `list_game_scripts`, `decompile_script`, `search_scripts`, `get_script_env`, `search_gc`, `inspect_function`, `get_connections`, `get_players`, `raycast`, `wait_for`, `snapshot`
- **Remotes**: `list_remotes`, `remote_spy` (record, summary, incoming, block, replay), `fire_remote`
- **UI and input**: `read_screen_text`, `click`, `type_text`, `press_key`, `screenshot`, client-side `create_instance` / `set_properties` / `destroy_instance`, `ui_library`
- **Files, accounts, games**: Workspace/AutoExecute file tools, saved editor scripts, `list_accounts` / `launch_roblox` / `restart_client`, `find_games` / `list_servers` / `teleport`, `save_game`, `save_game_note`
- Full 52-tool reference grouped by section with required/property names, plus a PowerShell stdio probe script that verifies the handshake and lists tools

## How to use them

Copy the skill folders into your project's `.opencode/skills/` directory (or your global OpenCode skills folder). OpenCode automatically offers matching skills to the agent when a task fits:

```powershell
git clone https://github.com/mixutin/lunarium-roblox-luas
mkdir .opencode\skills -Force
Copy-Item "lunarium-roblox-luas\dev\skills\*" ".opencode\skills\" -Recurse -Force
```

Our workspace uses these exact skills under `.opencode/skills/` while building Lunarium. Everything under `dev/skills/` is licensed **0BSD** — free to copy, edit and redistribute, with or without attribution.

## Other skills used in this workflow

Alongside our custom skills, the OpenCode environment provides general skills we use while building Lunarium, including the Roblox development suite (`roblox-game`, `roblox-luau`, `roblox-architecture`, `roblox-networking`, `roblox-security`, `roblox-performance`, `roblox-testing`, `roblox-ui`, `roblox-user-interfaces`, `roblox-vfx`, `roblox-animation`, `roblox-audio`, `roblox-camera`, `roblox-data`, `roblox-datastores`, `roblox-npc-ai`, `roblox-physics`, `roblox-tooling`, `roblox-rojo`, `roblox-open-cloud`, `roblox-mcp`, `roblox-studio-mcp`, `roblox-publish-checklist`, `roblox-monetization`, `roblox-gamepasses`, `roblox-analytics`, `roblox-growth`, `roblox-text`, `roblox-building`, etc.) plus `browser`, `opencode`, `video-editing` and `report`.

## Making your own AI scripts

With the published skills + tools you can set up an agent to:

1. Recon a game's replicated modules and dump client scripts.
2. Batch decompile controllers and find remote names/payloads.
3. Probe live in Volt and read tagged logs.
4. Build a WindUI hub script, publish it comment-stripped and test it live.
5. Apply proven automation patterns (notifications, adaptive cooldowns, AFK loops) and write docs.

That is exactly the workflow described in [How we make the scripts](/dev/), the [Decompilation guide](/dev/decompiling/) and the [Blog](/blog/).
