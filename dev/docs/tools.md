# Tools & probes

Everything we use to build, publish, dump, decompile and test the scripts is in this repository under `dev/`. All of it is free under **0BSD** — use it, modify it, ship it.

## Publishing

| File | What it does |
| --- | --- |
| `dev/tools/publish_github.mjs` | Builds the published repo files: reads each Luau source, strips all comments (including long-bracket headers) while preserving strings, writes `hub.lua` / `games/*.lua` and compile-checks them. Run `node publish_github.mjs` from your source workspace, then commit + push. |

The source of truth lives in a separate development folder; the repo contains the comment-free published scripts. In the generator mapping, `games/knifeforanimals.lua` is built from `lunarium.knifeanimals.luau`, `games/fisch.lua` from `lunarium.space.luau`, and so on.

## Dumping & decompiling

| File | What it does |
| --- | --- |
| `dev/tools/dumper.lua` | Standalone game dumper config (tree, properties, attributes, tags, bytecode, strings, assets). Run with a compatible executor to produce a `volt_game_dumps` folder. |
| `dev/tools/volt_dump_scripts.luau` | Runs live via `volt run --client <id> dev/tools/volt_dump_scripts.luau`. Dumps selected `Shared.Game` modules and client controllers with `getscriptbytecode`, encodes them in base64 and writes `kfa_*.b64` to the Volt workspace. Edit `WANT_SHARED` / `WANT_CONTROLLERS` for your target game. |
| `dev/tools/batch_decompile.py` | Reads `kfa_*.b64` from the Volt workspace, decodes to `.luac`, sends them to `https://api.lua.expert/decompile` with a thread pool and saves readable `.luau` files. |

```powershell
# 1. In the Roblox client (via Volt):
volt run --client 12345 dev/tools/volt_dump_scripts.luau

# 2. On your PC:
python dev/tools/batch_decompile.py `
  --workspace "C:\Users\you\AppData\Local\Volt\workspace" `
  --out "C:\Users\you\AppData\Local\Temp\kfa_src"
```

See the [Decompilation guide](/dev/decompiling/) for the full workflow and ethics notes.

## Probe scripts

`dev/probes/` contains the probe scripts we wrote during research, including:

- **Knife For Animals:** `kfa_probe1.luau` … `kfa_probe18.luau` (game info, remotes, attributes, HUD, equipping, treadmill, bench/crafting UI, direct throw tests, CatchResult + EquipBest, upgrades + auto-sell) and the dump scripts `kfa_dump.luau`, `kfa_dump2.luau`.
- **Fisch:** `fisch_probe_*.luau` (fishing rod, money farm, inventory/sell, Apollo, Heaven's Rod, Grandpa Crab ESP, nuke minigame, Ruinous Oath, Rod of the Forgotten Fang recipe/crafting bench, fishing spot and zone probing) and loaders (`fisch_load.luau`, `fisch_unload.luau`, `fisch_reset.luau`).

Probes print tagged lines (for example `[kf17]`, `[ru5]`, `[nk9]`) so results can be filtered from `volt logs --json`. Some probes are exploratory and reference specific player names or coordinates from the test session; they are shared as learning material.

## Notes

`dev/notes/` keeps longer research notes such as `FISCH_RESUME_NOTES.md` (Fisch API facts, money spots, rod state, etc.) and `SABER_SIMULATOR_NOTES.md`.

## Testing

- **Project Frost** — free executor: https://projectfrost.live/
- **Volt** — paid executor with CLI, workspace files, script dumping and logs: https://volt.rs/

Typical loop:

```powershell
volt clients --json
volt run --client <id> <probe.luau>
volt logs --client <id> --tail 500 --json | ConvertFrom-Json
```

We compile-check every source and published Lua file with `luau-compile` before committing. Load published scripts with `loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()`.
