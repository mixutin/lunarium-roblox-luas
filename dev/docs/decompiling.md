# Decompilation guide

This page documents how we study Roblox game code to write accurate documentation and automation. It is published for **educational purposes and learning only**. We document mechanics and remote interfaces; we do not redistribute game source code in this repository. Only inspect games you are authorised to analyse.

## Why decompile?

Roblox client scripts on their own only show how the UI reacts; the exact remote names, payload shapes, constants and cooldowns are inside the compiled scripts and shared modules. Reading those gives us:

- exact **remote event/function names and argument formats**
- **state machines and timings** (cooldowns, minigame math, attribute names)
- **config tables** (costs, income, drop pools) so automation can read live values instead of hardcoding

## Tools we use

| Tool | Purpose |
| --- | --- |
| [`dev/tools/dumper.lua`](/dev/tools/) | Dumps the game's replicated tree, properties, attributes, strings and script bytecode when run with a compatible executor |
| [`dev/tools/volt_dump_scripts.luau`](/dev/tools/) | Runs in a live client via `volt run`; writes selected `ModuleScript`/client controller bytecode as base64 files into the Volt workspace using `getscriptbytecode` + `writefile` |
| [`dev/tools/batch_decompile.py`](/dev/tools/) | Reads the `.b64` files, decodes them to `.luac` and calls `https://api.lua.expert/decompile` in parallel, saving readable `.luau` files |
| [`dev/probes/`](/dev/tools/) | Our live probes for inspecting attributes, GUIs, remotes and testing actions safely in small steps |

The full workflow:

1. **List scripts.** A small probe walks `ReplicatedStorage`, `StarterPlayer`, `PlayerScripts` and `PlayerGui`, calls `getscriptbytecode` on each `LuaSourceContainer`, and writes a catalog with class and bytecode size. That tells us where the controllers live (in Knife For Animals they are under `PlayerScripts.Client.Controllers`, ~529 modules).
2. **Dump selected scripts.** Edit `WANT_SHARED` / `WANT_CONTROLLERS` in `volt_dump_scripts.luau` and run it:
   ```powershell
   volt run --client <id> dev/tools/volt_dump_scripts.luau
   ```
   Files appear in `C:\Users\lollygags\AppData\Local\Volt\workspace\kfa_*.b64`.
3. **Batch decompile.**
   ```powershell
   python dev/tools/batch_decompile.py --workspace "C:\Users\lollygags\AppData\Local\Volt\workspace" --out "C:\Users\lollygags\AppData\Local\Temp\kfa_src"
   ```
   Outputs one `.luau` per script (usually ready in seconds with a few parallel requests).
4. **Read the parts you need.** Search decompiled files for `FireServer`, `InvokeServer`, `OnClientEvent`, `GetAttribute`, `SetAttribute` and function exports. Look for the remote names and payload tables.
5. **Verify live.** Never trust decompiled code alone — write a small probe that fires the action once and prints attributes and remote replies.
6. **Document it.** Write a markdown page in `dev/site/content/` and `dev/docs/` describing the mechanics, payloads and timings, without copying large chunks of decompiled source.

## Live module inspection (no decompile needed)

Many games put their configuration in replicated `ModuleScript`s. From a probe or executor you can simply:

```lua
local Shared = game:GetService("ReplicatedStorage").Shared.Game
local CC = require(Shared.ContentConfig)
print(CC.Progression.TreadmillLevels[1].StepReward)
```

For Knife For Animals this immediately gave us every animal's income, all 50 baits, the knife catalog, upgrade costs, treadmill rewards and inventory limits.

## Useful executor helpers in Volt

- `getscriptbytecode(script)` → raw bytecode string
- `base64.encode(data)` / `base64.decode(text)`
- `writefile(path, data)` / `readfile(path)` / `isfile(path)` (relative paths land in `C:\Users\lollygags\AppData\Local\Volt\workspace`)
- `getconnections(signal)` — inspect or invoke UI button handlers when needed
- `firesignal(signal, ...)` — trigger a UI button handler
- `fireproximityprompt(prompt)` — trigger proximity prompts
- `string.dump(fn)` / `getconstants(fn)` / `getupvalues(fn)` — inspect closures directly for small logic

## Example: how Knife For Animals research went

1. `getscriptbytecode` + batch decompile of the client controllers revealed:
   - `KnifeController` sends `KnifeThrow:FireServer("throw", {id, from, to})`
   - `FieldController` exposes `list()`, `get(id)`, `aimPoint(animal)` and receives `KnifeField` events `add/remove/reach/sync`
   - `CatchResult` carries `caught, reason, speciesId, rarity, income, mutationName, size, isNew, autoSold, petId, oneIn, ...`
2. A live probe sent direct throws while standing on the deck and found that the server accepts them **without** entering the aiming stage — which is why the final Auto Farm keeps your character standing still.
3. Another probe caught the `TooSoon` reply between throws, measured the ~3.2 s post-catch cooldown, and the script now adapts its delay automatically.
4. Reading `TreadmillTapController` showed `TreadmillTap:FireServer(offer)` with `TreadmillTapOffer` / `TreadmillTapOfferEndsAt` attributes. A live probe confirmed stepping on `_Treadmill.TrainingCircle.Circle` starts training, and `ExitTreadmill` leaves it.
5. Reading `ProgressionController` showed `ProgressionAction:FireServer("UpgradeTreadmill")`; a live probe showed it only succeeds while standing near the base's Treadmill sign, which the script now does before upgrading.

## Ethics & license

- Use this only on games you are allowed to inspect and for learning/interoperability.
- Do not copy third-party game code into your own projects or redistribute it.
- Publish documentation (names, payload formats, timings, mechanics) like the pages on this site, not raw decompiled code.
- Our tools and docs are free under **0BSD**; you are welcome to copy and adapt them.
