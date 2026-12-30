# Reading Volt Game Dumps

Volt's game dumper writes a folder under `C:\Users\lollygags\AppData\Local\Volt\workspace\volt_game_dumps\`. Dumps can be ~200 MB (this project's Fisch dump: 214k instances, 47k scripts, 159 services). Never read whole large files into context.

## Layout

| Path | Contents |
| --- | --- |
| `manifest.json` | placeId, game name, localPlayer, counts, dumper version |
| `tags.txt` | `CollectionService` tags and their instances - best first stop |
| `services\<Service>.jsonl` | one JSON object per instance: `p` path, `c` class, `n` name, `at` attributes, `pr` properties, `ch` children (varies) |
| `tree.txt` | full hierarchy text (10+ MB) - grep only |
| `remotes\` | remote/event inventory |
| `runtime.json` | localPlayer, loaded modules |
| `scripts\index.jsonl` | `{"sz":...,"p":"ReplicatedStorage.path","c":"ModuleScript","f":"scripts/bytecode/NNNNN_Name.luac"}` |
| `scripts\strings.txt` | strings grouped under `==== <script path> ====` headers (line lengths can be 10k+) |
| `scripts\bytecode\*.luac` | Luau bytecode; source capture may be 0, so decompile with Volt when source is needed |

## Search Recipes (PowerShell)

```powershell
$d = "C:\Users\lollygags\AppData\Local\Volt\workspace\volt_game_dumps\<dump>"

# Find tagged instances (tags.txt is line-oriented)
Select-String -Path "$d\tags.txt" -Pattern 'MyTag' -Context 0,5

# Find attribute/property mentions in one service
Select-String -Path "$d\services\Workspace.jsonl" -Pattern 'RoamingFishHitbox' |
  Select-Object -First 5 | ForEach-Object {
    $l = $_.Line; if ($l.Length -gt 800) { $l.Substring(0,800) + '...' } else { $l }
  }

# Find scripts by path/name in index.jsonl
Select-String -Path "$d\scripts\index.jsonl" -Pattern 'HarpoonGun|Rarit' |
  ForEach-Object { if ($_.Line -match '"p":"([^"]+)"') { $Matches[1] } } | Select-Object -First 20

# Find the strings block for a specific script
$idx = (Select-String -Path "$d\scripts\strings.txt" -Pattern '==== ReplicatedStorage.shared.modules.library.harpoonGuns ====').LineNumber
$line = (Get-Content "$d\scripts\strings.txt")[$idx]   # 0-based next line holds the strings
$line.Substring(0, [Math]::Min(3000, $line.Length))
```

Tips:
- `scripts\strings.txt` headers use `==== <full script path> ====`; the following line(s) contain pipe-separated strings/keys. This reveals module keys, remote names, attribute names, UI text, and function names even without source.
- Bytecode string lists do not include numeric constants reliably; for values (ranges, prices, chances) require the module live or decompile the bytecode.
- `services\*.jsonl` lines can be huge; slice with `.Substring(...)` or parse JSON with `ConvertFrom-Json` for specific lines.
- Use `rg` if available; otherwise `Select-String` with tight patterns. Avoid `Get-Content` without `-TotalCount` on huge files.

## From Evidence to Script

1. **Tags:** `tags.txt` / `CollectionService` strings show which instances are tagged for gameplay systems (e.g. `RoamingFishHitbox`).
2. **Attributes:** inspect the tagged instance's JSON line for `"at":{...}` (e.g. `FishName`, `UID`). Use `GetAttribute` rather than parsing names when available; keep name parsing as fallback.
3. **Hierarchy:** confirm the parent folder/rarity path and whether containers are `Folder` or `Model`.
4. **Behavior:** find the controller script in `scripts\index.jsonl`, then its strings block (Highlight names, remote names, tags, property names). Decompile bytecode if you need exact logic.
5. **Values:** for live module tables (weapon stats, fish data), `require` the ModuleScript from a diagnostic script in the executor and print scalar fields.

## Script / Module Offline Reading

- `luau-lsp.exe` can analyze local `.luau` files with Roblox definitions:
  `luau-lsp analyze --platform=roblox --definitions "@roblox=C:\Users\lollygags\AppData\Local\Volt\lsp\globalTypes.d.lua" <file>`
- Volt's decompiler can turn `.luac` bytecode into source if needed (see Volt docs/CLI); strings are often enough for names and structure.
- Do not modify dumps; treat them as read-only evidence.
