---
name: Frost MCP
description: Connect and drive the Frost Roblox executor MCP server (`Frost.exe --mcp`) from OpenCode or any stdio MCP client - attach to a running Roblox client, execute Luau scripts and background jobs, read and decompile the game's scripts, inspect instances, players and remotes, spy on and fire remotes, screenshot and click the Roblox window, and save per-game notes. Use whenever the user mentions Frost, Project Frost, Frost MCP, frost tools, or wants an AI agent to control a Roblox client through Frost.
---

# Frost MCP

Frost (Project Frost, https://projectfrost.live/) ships a built-in MCP server over **stdio** with 52 tools. It lets an MCP client see and control a Roblox client Frost is attached to: run Luau, read the game's scripts/instances/memory, spy on and fire remotes, take screenshots, click and type, and remember findings per game.

This is the Frost counterpart to `volt-cli` / `volt-roblox-script-dev`. For research methodology see `roblox-game-decompilation`; for hub scripts see `lunarium-hub-development`.

## Environment Map

| Item | Path / Value |
| --- | --- |
| Frost app | `C:\Users\Rasmus\AppData\Local\Frost\Frost.exe` |
| MCP command | `"C:\Users\Rasmus\AppData\Local\Frost\Frost.exe" --mcp` |
| Transport | MCP stdio (newline-delimited JSON-RPC 2.0), 52 tools |
| Frost data / Workspace | `C:\Users\Rasmus\AppData\Local\Frost\data` (also mirrored in `%APPDATA%\Frost`) |
| OpenCode global config | `C:\Users\Rasmus\.config\opencode\opencode.json` |
| Settings page | Frost app -> Settings -> **MCP server** -> Frost MCP **Ready**, per-tool toggles (8/8 per group) |

The `--mcp` child process only exposes tools; the running **Frost desktop app** does the attaching, launching as saved accounts, and holds the Roblox client state. Keep the app open.

## Connect (OpenCode)

Global config, V2 schema (`mcp.servers`, `type: "local"`):

```json
{
  "$schema": "https://opencode.ai/config.json",
  "mcp": {
    "servers": {
      "frost": {
        "type": "local",
        "command": [
          "C:\\Users\\Rasmus\\AppData\\Local\\Frost\\Frost.exe",
          "--mcp"
        ]
      }
    }
  }
}
```

OpenCode reloads config live; the server appears as namespace `frost` and its tools are callable through `execute` as `tools["frost"]` (`codemode: true` by default). Set `"codemode": false` to expose tools directly instead.

Raw config for other stdio clients (Claude Desktop / Cursor / VS Code style):

```json
{
  "mcpServers": {
    "frost": {
      "command": "C:\\Users\\Rasmus\\AppData\\Local\\Frost\\Frost.exe",
      "args": ["--mcp"]
    }
  }
}
```

Frost's Settings -> MCP server page has per-app **Set up** buttons (Claude Desktop, Claude Code, Cursor, VS Code, Windsurf, Gemini CLI) that write that client's config for you, plus a **Test server** button. In-app tool toggles gate which of the 52 tools the server advertises.

### Verify the handshake without a client

`scripts/frost-mcp-probe.ps1` spawns `Frost.exe --mcp`, sends `initialize` and `tools/list`, and prints the tool count and names. Use it when a client shows the server as failed or a tool set looks short.

```powershell
pwsh -File scripts\frost-mcp-probe.ps1
```

## First moves in a session

1. `list_clients` - pids and which client is active. `not attached` means Frost has not injected yet.
2. `attach` - same as the Inject button. `set_active_client { pid }` when several clients are open (`0` = automatic first attached).
3. `get_game_info` - place/universe id, name, job id, players, executor name/version.
4. `get_game_notes` - notes saved by earlier sessions for this place. Read first.
5. `frost_status` - supported vs running Roblox version, attached clients, recent freezes/memory warnings/log lines.

Only after attach should you expect `execute_script` to work. `launch_roblox { place_id, account }` opens the client through the running app and returns when it starts; call `attach` after. `restart_client` needs `confirm: true` and loses unsaved state in that client.

## Core loop

### Run code

- `execute_script { source }` (or `file`) - runs Luau with Frost's full environment. Returns the chunk's return value (Instances as paths, tables as JSON), captured prints, and error + traceback. `wait_ms` bounds the wait; the script keeps running after it and later prints show in `get_output`.
- `script_job { action: "start" | "status" | "cancel", source, file, timeout_ms }` - background jobs for loops and anything longer than `execute_script` waits. `start` returns an id; `status` returns result/error; `cancel` stops the chunk (but **not** threads it started with `task.spawn` - stop those with a flag your script checks).
- `check_syntax { source }` - compile-only check with the error line.
- `get_output { lines, contains, level, since, wait_ms }` - Roblox console output (print/warn/error), oldest first.

### Explore the game

- `get_children { path, depth, limit }`, `get_instance { path, props, children }`, `find_instances { root, name, class, where, props, limit, offset }` (class uses `IsA`, so `BasePart` matches every part; paged via `next_offset`).
- `list_game_scripts { limit, offset, query }` - loaded LocalScripts/ModuleScripts with paths.
- `decompile_script { path, start_line, end_line, outline, max_chars }` - full, ranged, or function-outline Luau source.
- `search_scripts { query, pattern, path_filter, limit }` - decompile-and-grep across scripts; cached on disk per bytecode hash, so repeat searches and rejoins are fast.
- `get_script_env { path, query }` - globals of a running script (getsenv): names, types, values.
- `inspect_function { id | path, decompile }` - parameters, constants, upvalues, nested functions; never calls the function.
- `search_gc { kind, keys, text, limit }` - Luau heap search for tables with given keys (game configs) or functions by name/string constants.
- `get_connections { path, signal, limit }` - listeners on an event with source script/line; feed ids into `inspect_function`.
- `get_players { query }` - team, position, distance, health, alive, held tool, character path, nearest first.
- `raycast { from, to | direction, path, ignore, ignore_water }` - first hit, distance, normal, material; `reaches` for a clear path.
- `wait_for { path, where, gone, timeout_ms }` - wait on existence, property conditions, or removal.
- `snapshot { action: "take" | "diff", path, ... }` - capture instance state, act, then diff added/removed/moved/changed.

### Remotes

- `list_remotes { query, include_roblox, limit, offset }` - RemoteEvents, UnreliableRemoteEvents, RemoteFunctions with paths and client listener counts.
- `remote_spy { action }` - `start` / `read` (`since`, `index`, `remote`, `limit`, `incoming`, `include_own`) / `summary` / `stop` / `clear` / `block` / `unblock` / `replay`. Records the game's own FireServer/InvokeServer calls, optionally incoming OnClientEvent/OnClientInvoke, and can replay a recorded call.
- `fire_remote { path, args, invoke, local, timeout_ms }` - FireServer / InvokeServer (waits for reply) / `local: true` fires OnClientEvent on this client only.

### UI, input, screen

- `read_screen_text { query, include_hidden, include_core, limit }` - visible TextLabel/TextButton/TextBox text top to bottom with path and position.
- `click { path | x, y, button }` - click a GUI element by path or window pixel.
- `type_text { path, text, submit }` or `type_text { text }` - fill a TextBox or send key presses.
- `press_key { key, hold_ms }` - press/hold a key (e.g. `W` for 2000 ms).
- `screenshot { max_width }` - picture of the Roblox window; read it to verify visual state.
- `create_instance` / `set_properties { path, properties, "@Attribute" }` / `destroy_instance` - client-side edits; `set_properties` returns before/after so changes can be reverted.
- `ui_library { name }` - lists known Roblox UI library loaders or checks one; with a name returns loader + working window/tab/button/toggle/slider example.

### Files, editor, accounts, games

- `list_files { path }`, `read_file`, `write_file { path, content, append }`, `edit_file { path, old, new, all }`, `rename_file`, `delete_file` - scoped to Frost's Workspace and AutoExecute. `.lua` in AutoExecute runs on every attach. Program files (`.exe`, `.bat`, ...) are refused.
- `list_scripts`, `read_script { name }` - scripts saved in Frost's editor (Scripts, AutoExecute, Hub saved).
- `list_accounts` - saved accounts (name, display name, user id; never cookies). `launch_roblox { account, place_id }` launches through the app.
- `find_games { query, limit }`, `list_servers { place_id, limit, sort }`, `teleport { action, place_id, job_id }` - search places, list public servers, rejoin/hop/join.
- `save_game { mode, name, path }` - saveinstance to `.rbxl`/`.rbxm` in Workspace in the background; poll with `script_job status`.
- `get_game_notes { place_id }`, `save_game_note { note, place_id }` - cross-session memory per place.

## Recipes

**Recon a game before writing a hub script**

```
list_clients -> attach -> get_game_info -> get_game_notes
list_game_scripts -> search_scripts { query: "RemoteEvent" } / search_scripts { query: "FireServer" }
list_remotes -> remote_spy { action: "start" }
... play the action ...
remote_spy { action: "summary" } -> remote_spy { action: "read" }
save_game_note { note: "Remote path + args + timings" }
```

**Test a Luau snippet live**

```
check_syntax { source }
execute_script { source, wait_ms: 5000 }
get_output { lines: 50 }
screenshot { max_width: 1280 }
```

**AFK / loop code**

```
script_job { action: "start", source: "...loop with a stop flag in getgenv()...", timeout_ms: 60000 }
script_job { action: "status", id }
script_job { action: "cancel", id }
```

**Find a config table in memory**

```
search_gc { kind: "table", keys: ["Cooldown", "Duration"], limit: 20 }
inspect_function { id }   -- for function hits, or get_connections ids
```

## Pitfalls

- **`not attached`** on every tool: call `attach`. After `launch_roblox`/`restart_client`, wait for the client then `attach` again.
- **Multiple clients**: tools act on the active one; always confirm with `list_clients` and switch with `set_active_client { pid }`.
- **`script_job cancel`** does not stop `task.spawn` threads started by the script. Keep a stop flag in `getgenv()` and have loops check it; clear client UI/instances you created when done.
- **`execute_script` timeout is not a stop.** Scripts keep running after `wait_ms`; use `script_job` for anything longer than a few seconds.
- **`restart_client` is destructive** - it needs `confirm: true`, nothing in the client is saved, and it drops the current session.
- **Frost updates Roblox**: `frost_status` reports supported vs running version; a mismatch breaks attach/injection until Frost updates.
- **`search_scripts` first run is slow** (decompiles the corpus); later runs hit the per-bytecode disk cache. Use `path_filter` to narrow.
- **`screenshot` images are large** - pass `max_width` (e.g. 1280) and only capture when visual state matters.
- **In-app toggles**: turning a group off on the MCP settings page removes those tools from `tools/list`. If a tool is missing, check the Frost MCP page toggles.
- **Versions**: tool set observed on Frost 3.8.44 (52 tools). If tools are renamed or added, trust `tools/list` over this document and update `references/tools.md`.
- **No live client?** `Frost.exe --mcp` still starts and answers `initialize`/`tools/list`; `list_clients` simply reports none attached.

## Reference

- `references/tools.md` - all 52 tools grouped by section with argument names and required fields.
- `scripts/frost-mcp-probe.ps1` - stdio handshake + tool listing from the command line.
