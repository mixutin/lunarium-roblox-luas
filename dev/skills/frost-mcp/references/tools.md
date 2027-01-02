# Frost MCP - tool reference

Observed on Frost **3.8.44**, 52 tools via `Frost.exe --mcp` (stdio JSON-RPC 2.0). `req` = required arguments, `props` = all accepted arguments. Frost's settings page groups them and lets you toggle each group.

## Clients & accounts (7)

| Tool | req | props | What it does |
| --- | --- | --- | --- |
| `list_clients` | - | - | Running Roblox clients (pid), attached state, active client |
| `set_active_client` | `pid` | `pid` | Choose the client all other tools act on; `0` = automatic |
| `attach` | - | - | Inject Frost into the running client (like the Inject button) |
| `list_accounts` | - | - | Saved Roblox accounts: name, display name, user id (never cookies) |
| `launch_roblox` | - | `account`, `place_id` | Open Roblox as a saved account and/or into a place; wait for start; `attach` after |
| `restart_client` | `confirm` | `account`, `confirm`, `pid`, `place_id`, `relaunch` | Kill and relaunch a client into the same game; nothing saved first |
| `frost_status` | - | `log_lines` | Clients/attachment, Roblox version support, executor identity, freezes/memory/log lines |

## Code execution (4)

| Tool | req | props | What it does |
| --- | --- | --- | --- |
| `execute_script` | - | `source`, `file`, `wait_ms`, `all_clients` | Run Luau with Frost's env; returns value (paths/JSON), prints, error+traceback |
| `script_job` | - | `action`, `source`, `file`, `id`, `name`, `timeout_ms` | `start` / `status` / `cancel` long-running scripts as jobs |
| `check_syntax` | - | `source`, `file` | Compile-only Luau check with error line |
| `get_output` | - | `lines`, `contains`, `level`, `since`, `wait_ms` | Recent Roblox console output (print/warn/error), oldest first |

## Game scripts & memory (6)

| Tool | req | props | What it does |
| --- | --- | --- | --- |
| `list_game_scripts` | - | `limit`, `offset`, `query` | Loaded LocalScripts and ModuleScripts with paths |
| `decompile_script` | `path` | `path`, `start_line`, `end_line`, `outline`, `max_chars` | Decompile to Luau; ranged lines or function outline |
| `search_scripts` | - | `query`, `pattern`, `path_filter`, `limit` | Search decompiled scripts; disk-cached per bytecode |
| `get_script_env` | `path` | `path`, `query` | Globals of a running script (getsenv) |
| `inspect_function` | - | `id`, `path`, `decompile`, `limit` | Parameters, constants, upvalues, nested functions; never calls it |
| `search_gc` | - | `kind`, `keys`, `text`, `limit` | Search Luau heap: tables with keys, or functions by name/constant |

## Instances & world (11)

| Tool | req | props | What it does |
| --- | --- | --- | --- |
| `get_children` | - | `path`, `depth`, `limit` | Children of an instance with classes |
| `get_instance` | `path` | `path`, `props`, `children` | Properties (incl. hidden), attributes, tags, child count; suggestions if missing |
| `find_instances` | - | `root`, `name`, `class`, `where`, `props`, `limit`, `offset`, `max_depth` | Search descendants (class uses IsA); `next_offset` pages |
| `get_players` | - | `query` | Team, position, distance, health, alive, tool, character path; nearest first |
| `raycast` | - | `from`, `to`, `direction`, `path`, `ignore`, `ignore_water` | First hit, distance, normal, material; `reaches` for clear path |
| `wait_for` | `path` | `path`, `where`, `gone`, `timeout_ms` | Wait for existence, property conditions, or removal |
| `snapshot` | `action` | `action`, `path`, `props`, `name`, `against`, `limit`, `max_depth` | `take` then `diff` to see added/removed/moved/changed |
| `set_properties` | `path`, `properties` | `path`, `properties` | Set properties or `@Attribute`s; returns before/after |
| `create_instance` | `class` | `class`, `parent`, `properties` | `Instance.new` on this client only |
| `destroy_instance` | `path` | `path` | Destroy an instance on this client (irreversible) |
| `save_game` | - | `mode`, `name`, `path` | saveinstance to `.rbxl`/`.rbxm` in Workspace in background |

## Remotes (3)

| Tool | req | props | What it does |
| --- | --- | --- | --- |
| `list_remotes` | - | `query`, `include_roblox`, `limit`, `offset` | RemoteEvents, UnreliableRemoteEvents, RemoteFunctions with listener counts |
| `remote_spy` | - | `action`, `remote`, `incoming`, `include_own`, `index`, `since`, `limit` | `start`/`read`/`summary`/`stop`/`clear`/`block`/`unblock`/`replay` game calls |
| `fire_remote` | `path` | `path`, `args`, `invoke`, `local`, `timeout_ms` | FireServer / InvokeServer / local OnClientEvent |

## UI & input (5)

| Tool | req | props | What it does |
| --- | --- | --- | --- |
| `read_screen_text` | - | `query`, `include_hidden`, `include_core`, `limit` | Visible GUI text top to bottom with paths and positions |
| `click` | - | `path`, `x`, `y`, `button` | Click a GUI element by path or window pixel |
| `type_text` | `text` | `text`, `path`, `submit` | Fill a TextBox or send key presses |
| `press_key` | `key` | `key`, `hold_ms` | Press or hold a key |
| `screenshot` | - | `max_width` | Picture of the Roblox window |

## Files & editor scripts (8)

| Tool | req | props | What it does |
| --- | --- | --- | --- |
| `list_files` | - | `path` | Files in Workspace or AutoExecute |
| `read_file` | `path` | `path` | Read text from Workspace or AutoExecute |
| `write_file` | `path`, `content` | `path`, `content`, `append` | Write/append; `.lua` in AutoExecute runs on attach; executables refused |
| `edit_file` | `path`, `old`, `new` | `path`, `old`, `new`, `all` | Exact text replace (unique unless `all`) |
| `rename_file` | `path`, `to` | `path`, `to` | Move/rename within Workspace and AutoExecute; never overwrites |
| `delete_file` | `path` | `path` | Delete permanently |
| `list_scripts` | - | - | Scripts saved in Frost's editor (Scripts, AutoExecute, Hub saved) |
| `read_script` | `name` | `name` | Source of a saved editor script |

## Games & server (3)

| Tool | req | props | What it does |
| --- | --- | --- | --- |
| `find_games` | `query` | `query`, `limit` | Search Roblox games by name (place id, players, likes, creator) |
| `list_servers` | `place_id` | `place_id`, `limit`, `sort` | Public servers: job id, players, ping |
| `teleport` | `action` | `action`, `place_id`, `job_id` | Rejoin, hop, or join a place/server |

## Diagnostics & notes (3)

| Tool | req | props | What it does |
| --- | --- | --- | --- |
| `get_game_info` | - | - | Place/universe id, name, job id, server type, players, executor name/version |
| `get_game_notes` | - | `place_id` | Notes saved for a place by earlier sessions |
| `save_game_note` | `note` | `note`, `place_id` | Persist a finding per place |

## UI libraries (1)

| Tool | req | props | What it does |
| --- | --- | --- | --- |
| `ui_library` | - | `name` | List known UI library loaders, or check one and return loader + working example |
