# lua.expert decompile API & batch workflow

## Endpoint

```
POST https://api.lua.expert/decompile
Content-Type: text/plain
Body: base64-encoded Luau bytecode (.luac)
Response: decompiled Luau source (text/plain)
```

Notes from live use:

- The body is the **base64 of the raw bytecode bytes**, not a JSON object.
- Works well on Roblox client ModuleScript/controller bytecode (11 KB Nuke controller decompiled perfectly; 130 KB controllers decompile in a few seconds).
- Requests can be parallelised (4 workers was fast and reliable).
- Output includes decompiler-added comments like function line numbers and `-- upvalues: ...`; read those to find state captured by closures.
- Some constructs may be imperfect (heavy OOP/metatables, string interning, VM-protected bytecode). Cross-check critical logic live with probes.
- Respect the service: don't send proprietary/private data you're not allowed to share; only decompile code you're authorised to analyse. Keep requests reasonable (our 40–50 selected controllers finished in seconds).

## Getting bytecode in the client (Volt)

```lua
local ok, code = pcall(getscriptbytecode, someScriptInstance)
-- code is a raw bytecode string; encode and save with writefile
writefile("kfa_MyController.b64", base64.encode(code))
```

- `writefile` with a relative path writes into `C:\Users\lollygags\AppData\Local\Volt\workspace`.
- `getscriptbytecode` only works on scripts replicated/accessible on the client. Server-only scripts are not accessible — document only client-visible behaviour.
- Runtime-created Tool scripts (e.g. `Players.X.Backpack.Northstar Nuke.Controller`) often report bytecode size 0 / fail (`sz=0, er="call_err"`), but the module they require (`ReplicatedStorage.client.legacyControllers...`) is usually dumpable.

## Batch script

`scripts/batch_decompile.py` in this skill:

```powershell
python batch_decompile.py `
  --workspace "C:\Users\lollygags\AppData\Local\Volt\workspace" `
  --out "C:\Users\lollygags\AppData\Local\Temp\kfa_src" `
  --prefix kfa_ --workers 4
```

It decodes `<prefix>*.b64` to `.luac`, POSTs each to lua.expert, skips already-decompiled files and writes `<name>.luau`.

## Small closure inspection without the API

For tiny functions in memory (button handlers, minigame loops), Volt exposes:

```lua
local fn = getconnections(button.Activated)[1].Function -- or .func
local info = debug.getinfo(fn)          -- source, currentline, nups
local consts = getconstants(fn)         -- string/number constants in order
local ups = getupvalues(fn)             -- captured values (shapes/names reveal state)
local dumped = string.dump(fn)          -- bytecode if you want to decompile it
```

Use `getupvalues` to read live state names like `{ -90, 90 }`, `{ -30, 30 }`, `{ 70, 40 }`, timers and references. This is often enough to reconstruct exact formulas without decompiling.
