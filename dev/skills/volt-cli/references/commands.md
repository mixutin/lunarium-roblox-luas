# Volt CLI Command Reference

Captured from `volt --help` and `volt <command> --help` on Volt 2.0.54 (Windows). Re-check with `--help` after updates.

## Global

```
Usage: volt.exe [OPTIONS] <COMMAND>

Options:
  -v, --verbose            Extra details, including paths, versions, setting descriptions
      --json               One structured result on stdout, including errors. Disables prompts
      --no-input           Error instead of asking for missing input or confirmation
      --yes                Confirm the requested action (such as settings reset)
      --timeout <TIMEOUT>  Limit requests/reads (default 45s), or whole installation (default 10m)
  -h, --help               Print help
  -V, --version            Print version
```

`--json` envelope (schemaVersion 1):

```json
{ "data": { }, "error": null, "ok": true, "schemaVersion": 1 }
```

## status / whoami / login / logout

```powershell
volt status            # service running|stopped, login cached state, client count
volt status -v         # + version, channel, data/workspace/scripts/autoexec/Roblox paths
volt whoami            # verifies the session ("lollygags") or reports offline
volt login [--username <U>] [--password-stdin] [--json]
volt logout
```

## clients

```powershell
volt clients [CLIENT_ID] [--json]
```

```json
{"data":{"clients":[{"displayName":"0x11a7","id":"11116","name":"0x11a7","state":"connected","userId":"2486121186","username":"0x11a7"}]},"error":null,"ok":true,"schemaVersion":1}
```

## accounts

```powershell
volt accounts [ACCOUNT_ID] [--json]
volt accounts import | check | set | remove | config
```

- `accounts --json` returns `data.accounts[]` with `id` (UUID), `username`, `displayName`, `alias`, `group`, `notes`, `cookieStatus` (e.g. `alive`), `connectionStatus`, `activePid`, `autoRelaunch`, `assignedPrivateServerId`, timestamps.
- Treat account data as private; never print cookies or tokens.

## launch / relaunch / wait / stop

```powershell
volt launch [ACCOUNT_IDS...] [--all] [--place <PLACE>] [--private-server <ID|none>] [--wait] [--timeout N]
volt relaunch <ACCOUNT_ID> [--wait] [--timeout N]
volt wait [ACCOUNT_ID] [--client <CLIENT>] [--timeout N]
volt stop [ACCOUNT_IDS...] [--all] [--client <CLIENT>] [--wait] [--timeout N]
```

- `launch --wait` waits for the client to connect within `--timeout`.
- `stop` on accounts stops tracked processes and pending relaunches; `--client` stops a specific connected client.

## run

```powershell
volt run (--client <CLIENT> | --account <ACCOUNT> | --all) [FILE] [--stdin] [--json] [--timeout N]
```

- Sends a `.lua`/`.luau` file within the service request limit, or UTF-8 stdin up to 16 MiB.
- Without `--json`, success is silent (exit 0). "sent" confirms delivery, not successful execution.
- `--json` result: `{"data":{"results":[{"clientId":"11116","status":"sent","success":true,"error":null,"consoleCursor":"..."}]},"ok":true}`.
- Stdin example (PowerShell): `'print("[diag] hi")' | volt run --client 11116 --stdin --json`.

## logs

```powershell
volt logs [--client <CLIENT> | --account <ACCOUNT>] [--tail <0-10000>] [--follow] [--json]
```

- Default `--tail` is 100. `--follow` streams until Ctrl+C.
- `--json` result `data.entries[]`: `{accountId, clientId, content, severity, timestampMs, type}`.
- `--client` (or `--account`) is **required** in practice; omitting it returns `INVALID_ARGUMENTS: the following required arguments were not provided: --client <CLIENT>`. There is no `--all` flag - loop over client IDs from `volt clients --json` to read several clients.

Example parsing:

```powershell
$entries = (volt logs --client 11116 --tail 200 --json | ConvertFrom-Json).data.entries
$entries | Where-Object { $_.content -match '\[diag\]' } | Select-Object -ExpandProperty content
```

## events

```powershell
volt events [--json] [--timeout N]
```

Watches account, client, settings, and update changes until Ctrl+C.

## files

```powershell
volt files
volt files install | uninstall | restore
```

- Shows installed Volt Files (`emulator`, `dll`, `bin` observed installed).
- `uninstall` restores Roblox's original files and leaves games open; `restore` uses the existing cache without downloading.

## mcp

```powershell
volt mcp status
volt mcp enable
volt mcp disable
volt mcp token                 # secret bearer token - do not print
volt mcp access
volt mcp preset <safe|balanced|full> [--expected-revision N]
volt mcp permission <PERMISSION> <allow|deny> [--expected-revision N]
volt mcp folders [add|remove] ...
```

Observed disabled state output:

```
MCP disabled
Access: Balanced (revision 0)
status.read: allow
accounts.read: allow
accounts.manage: deny
accounts.secrets: deny
instances.read: allow
instances.control: allow
scripts.run: allow
console.read: allow
settings.read: allow
settings.write: deny
installations.read: allow
installations.manage: deny
updates.read: allow
updates.manage: deny
auth.manage: deny
service.control: deny
files.read: allow
files.write: deny
Approved folders:
```

- Permission changes switch access to Custom.
- For unattended MCP access: `volt service start --background`.
- Folder approvals are separate from file permissions.

## settings

```powershell
volt settings [-v]
volt settings get <key>
volt settings set <key> <value>        # JSON values; plain strings may be unquoted
volt settings import <file>
volt settings export [--file <file>]    # stdout when --file omitted
volt settings reset [--yes]
```

- Nested keys use dots: `decompilerOptions.formatterOptions.indentWidth`.
- `-v` lists every key with type/default/description.
- Unknown names and invalid values are rejected.

## service

```powershell
volt service                    # inspect
volt service start [--background]
volt service stop
```

- Default service exits 60s after the last desktop/CLI/follow session closes.
- `--background` keeps Volt running until explicitly stopped.
- `service stop` disconnects clients but leaves Roblox processes running.

## update / roblox

```powershell
volt update [--check]
volt update all | files | roblox | status | rollback | cancel
volt roblox [install | use <folder> | launch]
```

- `--check` only checks the desktop package.
- Package updates close this installation's desktop app and stop its service; Roblox stays open.

## Local folders (observed)

- `C:\Users\lollygags\AppData\Local\Volt\scripts\*.luau` - scripts shown in the Volt desktop list (one-line loaders like `loadstring(game:HttpGet("..."))()`).
- `C:\Users\lollygags\AppData\Local\Volt\autoexec\` - autoexec folder (empty except `.ignore`).
- `C:\Users\lollygags\AppData\Local\Volt\workspace\` - workspace, game dumps under `volt_game_dumps\`.
- `C:\Users\lollygags\AppData\Local\Volt\lsp\` - `luau-lsp.exe`, `globalTypes.d.lua`.
