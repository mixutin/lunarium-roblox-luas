# Volt CLI and Live Testing

## Commands (verified on this machine)

```powershell
volt status
# service  running
# login    <user> (cached)
# clients  1

volt clients
# ID     USER    STATE
# 11116  0x11a7  connected

volt run --client 11116 "C:\path\to\script.luau"
# silent on success; exit 0 means the file was sent

volt logs --client 11116 --tail 60
volt logs --client 11116 --tail 80 2>&1 | Select-String -Pattern '\[diag\]'

volt mcp status        # "MCP disabled" unless enabled in the desktop app
volt run --help        # options: --stdin, --account <ID>, --all, --json, --timeout
volt --help            # login, accounts, clients, run, logs, events, files, settings, service, ...
```

Notes:
- `volt run` sends a `.lua`/`.luau` file (or UTF-8 stdin with `--stdin`) to the selected client. It does not stream script output back.
- `volt logs` reads retained output, including `print`, `warn`, and errors from scripts. Use `--tail N` large enough to include your run; unique prefixes make filtering reliable.
- `volt clients` ID is the client/process identifier used by `--client`. It changes when the game relaunches; do not hardcode it in scripts or skill examples beyond discovery.
- `volt logs --follow` streams until Ctrl+C; use it for watching repeated events, but for one-shot diagnostics prefer run -> sleep -> logs with a prefix filter.
- `volt mcp status` shows access rules and whether MCP is enabled. MCP tools (`list_instances`, `get_game_info`, `take_screenshot`, `read_console`) only exist when MCP is on; do not assume them.

## Run-and-Log Loop (PowerShell)

```powershell
$client = "11116"
$script = "C:\Users\lollygags\AppData\Local\Temp\diag.luau"

volt run --client $client $script
Start-Sleep -Milliseconds 1200
volt logs --client $client --tail 80 2>&1 | Select-String -Pattern '\[diag\]'
```

- Put a unique token in prints if the same prefix is used repeatedly: `print("[diag:ab12] value=", v)`.
- If nothing appears, check `volt clients` (still connected?), run `volt logs --tail 200` for errors, and confirm the file has no syntax errors.
- `scripts/run-and-log.ps1` wraps this loop with parameters.

## Live Diagnostics

- Keep diagnostic scripts in `$env:TEMP`, not the user's project, unless the diagnostic is a deliverable.
- Prefix every print with `[diag]` (or a unique token) so filtering is trivial.
- Store temporary Drawing objects in `getgenv().__diag` so a re-run can clean the previous test, and remove them with `task.delay`.
- For temporary local Instances, parent them to `Workspace` (local-only, created from the executor script), name them clearly (e.g. `__diag_fake`), and destroy them in the same script or on a short `task.delay`.
- Do not fire server remotes or modify server-owned data during diagnostics.

## Screenshots on Windows

- Pillow is available: `from PIL import ImageGrab; ImageGrab.grab().save(path)` captures the primary display (1920x1080 here).
- If another window covers Roblox, bring Roblox to the foreground. With `ctypes.windll.user32`, `ShowWindow(hwnd, 6)` minimizes a covering window, `SetForegroundWindow(roblox_hwnd)` focuses Roblox, screenshot, then `ShowWindow(hwnd, 9)` + `SetForegroundWindow(hwnd)` restores the covering window.
- Enumerate windows with `EnumWindows` + `GetWindowTextW` + `GetWindowThreadProcessId` + `GetWindowRect` to find the Roblox/covering window handles. Handles change between runs.
- When the Roblox window is full-screen at (0,0)-(1920,1080), screen pixels equal `Camera:WorldToViewportPoint` coordinates (with `IgnoreGuiInset = true` on your ScreenGui).
- Verify visual output, not just logs: overlays can load without errors while being invisible (e.g. wrong `Transparency` value).

## Safe Live-Test Checklist

1. Know which client you are targeting (`volt clients`).
2. Run the test script, read logs for `[diag]` and errors.
3. Capture a screenshot while Roblox is foreground if UI/overlay behavior matters.
4. Exercise cleanup (`getgenv().<Name>.Unload()`, destroy fake instances) and confirm the overlay/UI is gone.
5. Leave the user's game as you found it: do not leave test overlays or fake parts loaded unless requested. If the deliverable itself is meant to stay loaded, say so clearly.
