---
name: Volt CLI
description: Use the Volt CLI (`volt`) on Windows to control Roblox clients - check service/login status, list clients and saved accounts, launch/relaunch/stop instances, send Luau scripts with `volt run`, read or follow client logs, and inspect settings, Volt Files, MCP access, and updates. Use whenever the user mentions volt, volt run, volt logs, volt clients, Volt executor, or automating Roblox scripts from the terminal.
---

# Volt CLI

`volt` is the command-line companion to the Volt Roblox executor on this Windows machine. It talks to the shared Volt background service, which tracks connected Roblox clients, accepts Luau scripts, and retains their console output. Use this skill for any terminal-driven Volt workflow: discovering clients, running scripts, reading logs, launching or stopping accounts, and checking configuration.

For writing/debugging the Luau scripts themselves (Drawing API, ESP patterns, game dumps), see the companion `volt-roblox-script-dev` skill.

## Ground Rules

- **Read-only first.** Start with `volt status` and `volt clients`. Do not stop, relaunch, or launch clients, change settings, or disable the service unless the user asked for it.
- **Never print secrets.** `volt mcp token` and `volt login --password-stdin` handle credentials; do not echo tokens, cookies, or passwords into logs or replies. `volt accounts --json` contains usernames/IDs - only surface what is needed.
- **`volt run` is silent on success.** It prints nothing (without `--json`) and exit code 0 only means the script was delivered. Always read `volt logs` afterward for output and errors.
- **Client IDs are ephemeral.** They change when Roblox relaunches. Always discover the current ID via `volt clients`; never assume a hardcoded ID.
- **Keep test scripts out of the user's project.** Put diagnostics in `$env:TEMP` or `C:\Users\lollygags\AppData\Local\Temp\opencode`, and clean up drawings/instances/UI after live tests.
- **Prefer `--json` when parsing**, and `--no-input` in automation so a missing value errors instead of hanging on a prompt.
- **Respect the shared service.** `volt service stop` disconnects clients (Roblox stays open); `volt stop` closes game processes. Both are disruptive - confirm before using them.

## Environment Map

| Item | Path / Value |
| --- | --- |
| CLI binary | `volt` on PATH (`C:\Users\lollygags\AppData\Local\Volt\volt.exe`) |
| Data root | `C:\Users\lollygags\AppData\Local\Volt` |
| Workspace | `C:\Users\lollygags\AppData\Local\Volt\workspace` |
| Saved scripts (Volt desktop list) | `C:\Users\lollygags\AppData\Local\Volt\scripts` |
| Autoexec | `C:\Users\lollygags\AppData\Local\Volt\autoexec` |
| Game dumps | `...\Volt\workspace\volt_game_dumps\<Name>_<placeId>_<timestamp>\` |
| Luau LSP + Roblox types | `...\Volt\lsp\luau-lsp.exe`, `...\Volt\lsp\globalTypes.d.lua` |
| Shell | PowerShell on Windows; quote paths (often contain spaces) |

Run `volt --help` or `volt <command> --help` any time for the authoritative flags on the installed version (observed: Volt 2.0.54, schemaVersion 1 JSON).

## Command Map

| Command | Purpose |
| --- | --- |
| `volt status [-v]` | Service state, login state, connected client count, paths/versions with `-v` |
| `volt whoami` | Verify the logged-in Volt user (status only shows cached login) |
| `volt clients [ID] [--json]` | List connected Roblox clients (`id`, `username`, `displayName`, `state`, `userId`) |
| `volt accounts [ID] [--json]` | List saved Roblox accounts (cookies, launch defaults, connection status) |
| `volt launch [ID...] [--all] [--place P] [--private-server S\|none] [--wait]` | Launch saved account(s), optionally waiting for the client to connect |
| `volt relaunch <ACCOUNT_ID> [--wait]` | Stop an account's tracked instance and launch it again |
| `volt wait [ACCOUNT_ID] [--client ID]` | Block until a client connects (use `--timeout`) |
| `volt stop [ACCOUNT_ID...] [--client ID] [--all] [--wait]` | Stop tracked accounts or selected connected clients |
| `volt run (--client ID \| --account ID \| --all) [FILE] [--stdin] [--json]` | Send a `.lua`/`.luau` file (or UTF-8 stdin up to 16 MiB) to client(s) |
| `volt logs [--client ID \| --account ID] [--tail N] [--follow] [--json]` | Read retained output (`--tail` 0-10000, default 100) or follow live |
| `volt events [--json]` | Watch account/client/settings/update changes until Ctrl+C |
| `volt files [install\|uninstall\|restore]` | Show/install/restore Volt Files (`emulator`, `dll`, `bin`) |
| `volt mcp status\|enable\|disable\|token\|access\|preset\|permission\|folders` | Control the local MCP endpoint and shared permissions |
| `volt settings [get\|set\|import\|export\|reset]` | Read/change shared client settings (nested keys like `decompilerOptions.formatterOptions.indentWidth`) |
| `volt service [start [--background]\|stop]` | Inspect/start/stop the shared background process |
| `volt update [--check\|all\|files\|roblox\|status\|rollback\|cancel]` | Update desktop/CLI, Volt Files, or Roblox |
| `volt roblox [install\|use\|launch]` | Show/select/launch the Roblox installation |
| `volt login [--username U --password-stdin]` / `volt logout` | Manage the Volt account session |

Global options: `-v/--verbose`, `--json` (one structured result, disables prompts), `--no-input`, `--yes`, `--timeout <SECONDS>` (default 45s for requests, 10m for installs), `-h/--help`, `-V/--version`.

## Core Workflows

### 1. Discover what is connected

```powershell
volt status
volt clients
# or structured:
$clients = (volt clients --json | ConvertFrom-Json).data.clients
$id = $clients[0].id
```

`volt clients --json` shape: `{"data":{"clients":[{"id":"11116","username":"...","displayName":"...","state":"connected","userId":"..."}]},"error":null,"ok":true,"schemaVersion":1}`.

### 2. Run a script and read its output

```powershell
$client = "11116"   # from volt clients
volt run --client $client "C:\path\to\script.luau"
Start-Sleep -Milliseconds 1500
volt logs --client $client --tail 80 2>&1 | Select-String -Pattern '\[diag\]'
```

- Use a unique print prefix per test run (e.g. `[diag:ab12]`) so old retained log lines don't match.
- Add `--json` to `run` to confirm delivery: `{"data":{"results":[{"clientId":"11116","status":"sent","success":true,...}]},"ok":true}`.
- Pipe a script through stdin instead of writing a file:

```powershell
'print("[diag] hello")' | volt run --client $client --stdin --json
```

- `scripts/volt-run.ps1` wraps discovery + run + filtered log read (see below).

### 3. Read logs reliably

```powershell
# Plain text, last 100 entries (default)
volt logs --client 11116 --tail 100

# Structured entries: data.entries[] with content, severity, type, timestampMs, clientId
$logs = (volt logs --client 11116 --tail 200 --json | ConvertFrom-Json).data.entries
$logs | Where-Object { $_.content -match '\[diag\]' } | ForEach-Object { $_.content }

# Live stream until Ctrl+C
volt logs --client 11116 --follow
```

- Logs are retained across script runs; `--tail` max is 10000.
- `volt logs` **requires** `--client <ID>` (or `--account`). Omitting it fails with `INVALID_ARGUMENTS: --client <CLIENT>`; there is no `--all` flag. Loop over `volt clients --json` IDs to read multiple clients.
- If a run produces nothing, check `volt clients` (still connected?), `volt status` (service running?), then read a larger tail for script errors.

### 4. Helper script (run + filtered logs)

This machine's PowerShell execution policy blocks `.ps1` files when invoked directly (`PSSecurityException: running scripts is disabled`), so launch the helper with `-ExecutionPolicy Bypass`:

```powershell
$helper = ".\.opencode\skills\volt-cli\scripts\volt-run.ps1"

# Explicit client
powershell -NoProfile -ExecutionPolicy Bypass -File $helper -ScriptPath .\diag.luau -ClientId 11116 -Pattern '\[diag\]'

# Auto-pick the only connected client
powershell -NoProfile -ExecutionPolicy Bypass -File $helper -ScriptPath .\diag.luau -Pattern '\[diag\]'

# Send to every connected client (reads logs per client)
powershell -NoProfile -ExecutionPolicy Bypass -File $helper -ScriptPath .\diag.luau -All -Pattern '\[diag\]'
```

The script resolves the path, checks the JSON `ok`/`success` fields, waits `-WaitMs` (default 1500), then prints timestamped entries from each targeted client. Use `-Follow` with a single client to stream live after sending.

### 5. Launch / wait / stop accounts

```powershell
volt accounts                                  # find account ID and state
volt launch <ACCOUNT_ID> --wait --timeout 120  # launch and wait for connect
volt relaunch <ACCOUNT_ID> --wait              # restart tracked instance
volt wait --account <ACCOUNT_ID> --timeout 120
volt stop --client 11116                       # stop one connected client
```

- `launch --place <placeId>` overrides the place for one launch; `--private-server <id|none>` picks server.
- Only launch/stop/relaunch when the user asked; these affect their real game sessions.

### 6. MCP endpoint (when enabled)

```powershell
volt mcp status
volt mcp access
volt mcp enable          # or: volt service start --background (for unattended access)
volt mcp preset safe|balanced|full
volt mcp permission scripts.run allow
volt mcp folders add "C:\path\to\folder"
volt mcp token           # secret - only for configuring an MCP client, never print in replies
```

When MCP is disabled, CLI `run`/`logs` remain fully usable. MCP tools (`list_instances`, `take_screenshot`, `read_console`, ...) exist only when the endpoint is enabled.

### 7. Settings, files, updates

```powershell
volt settings get decompilerOptions.formatterOptions.indentWidth
volt settings set enableMultiInstance true
volt settings export --file settings-backup.json
volt files                       # installed state: emulator, dll, bin
volt update --check              # check only, no install
```

Do not change settings or update components without the user's go-ahead.

### 8. Saved scripts folder

Scripts the user runs from the Volt desktop list live in `C:\Users\lollygags\AppData\Local\Volt\scripts\*.luau` (many are one-line `loadstring(game:HttpGet("..."))()` loaders). Copying a finished `.luau` there makes it show up in the desktop list; running it immediately is still done with `volt run --client <ID> <path>`. Do not overwrite the user's existing scripts.

## Gotchas

- **Silent success:** `volt run` prints nothing by default. Exit 0 + no logs usually means the script ran without printing, or its output is outside `--tail`.
- **JSON envelope:** every `--json` response is `{"data": ..., "error": null|..., "ok": true|false, "schemaVersion": 1}`. Check `ok` before indexing into `data`.
- **PowerShell quirks:** `2>&1 | Select-String ...` is needed to capture error streams; quote paths with spaces; `ConvertFrom-Json` works on `volt` output in Windows PowerShell 5.1.
- **`--follow` blocks:** it streams until Ctrl+C. In automation use one-shot `logs --tail N` after a short sleep, or run follow in a background process.
- **`logs` needs a target:** always pass `--client <ID>` (or `--account`). There is no implicit "all clients" mode and no `--all` flag on `logs`.
- **Execution policy:** `.ps1` helpers must be run via `powershell -NoProfile -ExecutionPolicy Bypass -File <script> ...` on this machine.
- **Stdin:** use `--stdin` with piped UTF-8 text; stdin max is 16 MiB, and it cannot be combined with a `FILE` argument.
- **Login:** `volt status` shows cached login state; `volt whoami` actually verifies it. Passwords are never passed as arguments - only via interactive prompt or `--password-stdin`.
- **Timeouts:** default request timeout is 45s; long launches/updates need `--timeout 120` or more.
- **Service lifetime:** by default the background service exits 60s after the last desktop/CLI/follow session closes; `volt service start --background` keeps it running.

## Supporting Files

- `references/commands.md` - per-command flags and JSON shapes captured from `volt <cmd> --help`.
- `scripts/volt-run.ps1` - send a script to one/all clients, wait, and print filtered log lines.

Related skill: `volt-roblox-script-dev` (script authoring, Drawing/ESP patterns, game dumps, live testing recipe for the Fisch ESP project).
