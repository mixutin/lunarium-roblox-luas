---
name: Volt Roblox Script Development
description: Develop, test, and debug Roblox Luau scripts with the Volt executor and CLI - ESP/Drawing overlays, game-dump analysis, live diagnostics, and clean unload. Use for Volt/Roblox exploit scripts, Drawing-based UI, game dumps, or when the user mentions Volt, luau-lsp, volt run, or volt logs.
---

# Volt Roblox Script Development

Practical workflow for writing Roblox client scripts that run in the **Volt** executor on this Windows machine, with emphasis on ESP/overlay scripts, game-dump research, live testing through the Volt CLI, and clean teardown.

## Ground Rules

- Work on the user's own game/account and respect the game's rules. Never run destructive or disruptive scripts in a live game; prefer local-only test instances and private servers.
- Do not leave test drawings, UI, highlights, connections, or fake instances behind. Unload test scripts when done unless the user asked to keep them running.
- Keep secrets out of logs. Redact tokens, cookies, and account identifiers when sharing output.
- Read-only investigation first: locate the authoritative game data (tags, attributes, remotes, modules) before writing detection logic.

## Environment Map (this machine)

| Item | Path / Command |
| --- | --- |
| Volt CLI | `volt` (on PATH; `C:\Users\lollygags\AppData\Local\Volt\volt.exe`) |
| Volt workspace | `C:\Users\lollygags\AppData\Local\Volt\workspace` |
| Game dumps | `...\Volt\workspace\volt_game_dumps\<Name>_<placeId>_<timestamp>\` |
| Saved Volt scripts | `C:\Users\lollygags\AppData\Local\Volt\scripts\` |
| Luau LSP | `C:\Users\lollygags\AppData\Local\Volt\lsp\luau-lsp.exe` |
| Roblox definitions | `C:\Users\lollygags\AppData\Local\Volt\lsp\globalTypes.d.lua` |
| Project skills | `<project>\.opencode\skills\<skill-id>\SKILL.md` |
| Global skills | `~/.config/opencode/skills/<skill-id>/SKILL.md` |
| Temp scratch | `C:\Users\lollygags\AppData\Local\Temp\opencode` (or `$env:TEMP`) |

Shell is PowerShell on Windows; paths often contain spaces. Use dedicated file tools over shell for edits.

## Core Workflow

1. **Identify the client** - `volt clients` lists connected Roblox clients and IDs.
2. **Inspect the game dump first** (if one exists) - find the real tags, attributes, folders, remotes, and module tables. Do not guess names from memory. See `references/dump-analysis.md`.
3. **Design for streaming and respawns** - prefer `CollectionService:GetTagged(tag)` + `GetAttribute` with a folder-scan fallback and periodic rescan; anchor ESP on the part that actually tracks the target.
4. **Write the script** - idempotent `getgenv()` registration, `pcall` around game calls, Drawing wrappers that tolerate missing `Drawing`, and one `Unload()` path that removes everything.
5. **Static check** - run `luau-lsp analyze` with the Roblox definitions. Treat syntax errors as blockers; executor globals (`Drawing`, `getgenv`, `isfile`, `readfile`, `writefile`) are not in Roblox definitions, so ignore "Unknown global" for those or provide a definitions file.
6. **Live test through the CLI** - `volt run`, then read output with `volt logs`. `volt run` is silent; `print` output goes to the logs.
7. **Verify visually and interactively** - capture a screenshot while Roblox is foreground, test with local fake instances where possible, and exercise `Unload()` to confirm zero leftovers.
8. **Report** - file path, how to run, hotkeys/API, what was verified live, and any caveats.

## Volt CLI Quick Reference

```powershell
volt status                         # service, login, connected client count
volt clients                        # ID, USER, STATE - grab the client ID here
volt run --client <ID> <file.luau>  # send a script; silent on success (exit 0 = sent)
volt logs --client <ID> --tail 80   # prints + warnings + errors from the client
volt logs --client <ID> --tail 80 2>&1 | Select-String -Pattern '\[diag\]'
volt mcp status                     # MCP endpoint/access; may be disabled
volt run --help                     # also supports --account <ID>, --all, --stdin
```

- `volt run` does **not** print script output. Always follow with `volt logs`.
- Use a unique prefix such as `[diag:<token>]` in test prints so `Select-String` finds the right run in retained logs.
- If MCP is enabled in the desktop app, `list_instances`, `get_game_info`, `take_screenshot`, and `read_console` are available; when it is disabled, use CLI + local screenshots.
- Full command notes and live-test recipes: `references/volt-cli.md`.
- For the complete CLI reference (accounts, launch/stop, MCP, settings, JSON output, helper script), load the `volt-cli` skill.

## Roblox/Volt Scripting Essentials

- **Services:** `local Players = game:GetService("Players")`, `RunService`, `CollectionService`, `UserInputService`, `TweenService`, `HttpService`, `ReplicatedStorage`, `StarterGui`. Cache `LocalPlayer = Players.LocalPlayer`, `Workspace = workspace`.
- **Persistent global state:** `getgenv()` survives script re-execution. Store the public API there and unload any previous copy before installing a new one.
- **Filesystem:** `isfile`, `readfile`, `writefile` operate in the Volt workspace. Wrap in `pcall`; JSON-encode config with `HttpService:JSONEncode` and debounce writes.
- **Volt Drawing API:** `Drawing.new("Line"|"Circle"|"Square"|"Triangle"|"Text"|"Image"|"Quad")`; objects are external overlays, not Roblox Instances. Always set `Visible`; call `:Remove()` (fallback `:Destroy()`) on teardown. `cleardrawcache()` clears all drawings (avoid unless intended).
- **Transparency semantics (Volt 2.0.54, verified live):** `Transparency` is **opacity**: `1` = fully visible, `0` = invisible, `0.2` = faint fill. Text with `Transparency = 1` is visible; `0` is invisible.
- **Drawing basics:**
  - `Square`: `Position` is top-left, `Size` is `Vector2`, `Filled` + `Thickness`; `Line`: `From`/`To`; `Triangle`: `PointA/B/C`.
  - `Text`: `Text`, `Position`, `Size` (number), `Font = Drawing.Fonts.UI`, `Center = true`, `Outline = true`, `OutlineColor`, `Color`.
  - `Drawing.Fonts.UI/System/Plex/Monospace` are `0/1/2/3`.
- **Per-frame drawing:** `DrawingImmediate.GetPaint(zIndex):Connect(fn)` with `DrawingImmediate.Line/Rectangle/Text/...`; persistent `Drawing` objects are simpler for ESP and are preferred unless thousands of primitives per frame are needed.
- **3D highlight:** `Instance.new("Highlight")` with `DepthMode = Enum.HighlightDepthMode.AlwaysOnTop`, `Adornee = model`, parented to the model. Highlighting an invisible `Hitbox` part draws nothing - adorn the whole fish/character model, then destroy the Highlight on unload.
- **UI:** build a `ScreenGui` with `ResetOnSpawn = false`, `IgnoreGuiInset = true`, high `DisplayOrder`; store it so `Unload()` destroys it. Use `UserInputService.InputBegan/InputChanged/InputEnded` for hotkeys, dragging, and slider drags.
- **Cleanup checklist:** disconnect every connection; remove every Drawing; destroy Highlights and UI; stop `while running` loops; clear `getgenv()[NAME]`; remove any local test instances.

## Reliable ESP Pattern

1. **Detection:** prefer game tags/attributes, e.g. `CollectionService:GetTagged("Tag")`, `inst:GetAttribute("Name")`. Add a fallback scan of the known container folder and a 0.5-1s periodic rescan for streaming safety. Verify `inst:IsA("BasePart")` before using `.Position`/`.CFrame`.
2. **Anchor:** use the part that tracks the target (e.g. welded hitbox), not a stale `Model:GetPivot()`/`WorldPivot`. Check the dump to confirm which part is welded/moving.
3. **2D box:** project the 8 corners of `cframe * size` with `Camera:WorldToViewportPoint`; reject boxes if any corner is behind the camera (`sp.Z <= 0.05`); take min/max; clamp padding; skip/hide if fully off-screen. Add a center-based fallback box for very close targets whose corners cross the near plane.
4. **Off-screen indicator:** project the target direction onto `Camera.CFrame.RightVector`/`UpVector`; normalize and place an arrow on an ellipse inside the viewport, pointing outward, with name + distance.
5. **Name/rarity/distance:** read directly from attributes/folder names; show `Name [Rarity]` above the box and distance below. Compute distance from `Camera.CFrame.Position`.
6. **Range tint:** if relevant, read the real value from the game (for Fisch harpoon guns, `Range` in `harpoonGuns`) rather than inventing a default; auto-detect owned/equipped tools, allow a manual slider override, and only auto-apply when the user has not overridden.
7. **State/lifecycle:** create Drawing objects once per tracked entry, update properties each `RenderStepped`, hide when disabled/out of range, remove on despawn. Handle `Drawing == nil` gracefully (still allow Highlight fallback).
8. **UI:** keep the panel compact enough for 768p height (~700px total) if it has many rows; verify at the actual screen size. Include a toggle hotkey and a floating pill when minimized.

## Reading Game Dumps

Dumps come from Volt's dumper and can be ~200 MB. Do not dump entire files into context.

| File | Use |
| --- | --- |
| `manifest.json` | placeId, game name, localPlayer, counts, tool version |
| `tags.txt` | tagged instances by tag - fastest way to find targets |
| `services/*.jsonl` | one instance per line: `p` path, `c` class, `n` name, `at` attributes, `pr` properties |
| `tree.txt` | hierarchy (huge - grep only) |
| `scripts/index.jsonl` | maps script path to `scripts/bytecode/*.luac` |
| `scripts/strings.txt` | strings per script, grouped under `==== <path> ====` headers |
| `scripts/bytecode/` | Luau bytecode; `sourceCaptured: 0` means decompile with Volt if source is needed |
| `runtime.json` | local player and loaded modules |

Search with tight patterns (`Select-String -Pattern '...' -Context 0,2` or `rg`), and slice long lines with `.Substring(...)`.

## Live Testing Recipe

- **Diagnostics:** write a temp `.luau` with prints prefixed `[diag]`, run it via `volt run --client <ID> <file>`, wait ~0.8-1.5s, then `volt logs ... | Select-String '\[diag\]'`. For temporary Drawing objects, store them in `getgenv().__diag` and clean up with `task.delay`.
- **Fake target test (ESP):** create a local-only model with a `Hitbox` BasePart, tag it with the game's real tag, set the same attributes, place it in front/behind/off-screen, and move it. The tag-added signal should trigger detection and alerts. Destroy it and unload the script afterward.
- **Screenshots:** `PIL.ImageGrab` is available. If another window covers Roblox, bring the Roblox window to the foreground (or temporarily minimize the covering window and restore it afterward). Screenshot pixel coordinates = viewport pixels when the Roblox window is full-screen.
- **Screenshot check list:** overlay actually visible (not just no errors); name/distance correct; box aligned; panel fits screen; off-screen arrow appears; green range tint follows real harpoon range; toggles work; `Unload()` removes UI + drawings + highlights.
- **Avoid:** changing user settings, closing their windows permanently, firing remotes that affect the server, or leaving a test script loaded without saying so.

## Common Pitfalls

- **Drawing Transparency is inverted relative to Roblox GUI:** on Volt, `1` = opaque, `0` = invisible. Fills need small values like `0.15-0.2`; boxes/text/tracers need `1`. Verify on a new executor version with a quick live test.
- **Drawing objects survive script exit:** they are not garbage-collected with the Lua state. Track and `:Remove()` all of them; don't call `Drawing.new` inside `RenderStepped`.
- **`volt run` is silent:** no output does not mean failure. Check logs.
- **`luau-lsp analyze` unknown globals:** executor APIs are not Roblox globals; pass `--definitions "@roblox=...\globalTypes.d.lua"` and distinguish syntax errors from missing executor definitions.
- **Stale model pivot:** `Model:GetPivot()`/`WorldPivot` can lag behind moving/welded parts in dumps; use the welded hitbox `CFrame`/`Position`.
- **Invisible hitbox Highlight:** `Highlight` on a `Transparency = 1` part renders nothing. Adorn the parent fish/character model.
- **Streaming/despawn:** tags may appear before attributes are set. Parse the model name as fallback and rescan periodically; remove tracked entries when parts leave `Workspace`.
- **Folder class assumptions:** rarity/container folders are often `Folder`, not `Model`; check both when deriving names, and exclude `Workspace` and the container folder itself.
- **UI height:** a long toggle list can overflow 1080p or 768p; compact row heights (26-28 px toggles, 42 px sliders) and verify in a screenshot.
- **Auto-detected values:** wrap `require(gameModule)` in `pcall`, handle missing modules/tools, and respect manual slider overrides across sessions (e.g. a `rangeAuto` config flag set false when the slider moves).
- **Config races:** debounce `writefile` and use a token so rapid slider moves write once; clamp numeric values on load.

## Fisch Notes

For this project's Fisch dump findings (roaming fish structure, `RoamingFishHitbox` tag, attributes, harpoon gun ranges, module paths), read `references/fisch-roaming-fish.md`. The worked ESP example is `fisch-grandpa-crab-esp/grandpa_horseshoe_esp.luau` in this workspace.

## Supporting Files

- `references/volt-cli.md` - CLI commands, run/logs loop, MCP/screenshot notes, temp-test cleanup.
- `references/drawing-and-esp.md` - Volt Drawing API property reference, verified semantics, ESP/UI/unload code patterns.
- `references/dump-analysis.md` - dump layout, PowerShell search recipes, how to trace tags/attributes/modules.
- `references/fisch-roaming-fish.md` - Fisch roaming fish + harpoon gun facts from the live dump.
- `scripts/diag-template.luau` - copyable live diagnostic template with cleanup and unique log prefix.
- `scripts/run-and-log.ps1` - run a script through the Volt CLI and print matching log lines.
