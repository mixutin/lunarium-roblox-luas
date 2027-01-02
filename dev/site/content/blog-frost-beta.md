# Testing the Project Frost beta - it's going to be a lot of fun if it keeps adding dev features

*Posted 2027-01-02 - trying the Project Frost beta for Lunarium development, and what development features I'd love to see*

Quick dev-log post: I'm **testing the Project Frost beta** right now as the executor I use to build and live-test Lunarium scripts. I already switched the hub's dev workflow from Volt to Frost for free-executor compatibility - and the Frost beta is honestly pretty exciting, because the direction it's going is *developer tooling*, not just another injector.

> **Disclaimer:** Lunarium is for **educational purposes and learning only**. Use it at your own risk - we are not responsible for bans.

## What Frost already makes fun

- **Attach to a running client** instead of relaunching the game every time. Test in the same match you were already in.
- **An MCP server** (`Frost.exe --mcp`) so my OpenCode agent can drive it directly: run Luau snippets, long-running `script_job` loops, read prints/errors back, and take screenshots of the Roblox window without me alt-tabbing.
- **Development introspection** built in: `getscriptbytecode`, `decompile`, `getsenv`, `debug.getupvalue` / `setupvalue`, `dumpstring`, `getconnections` - everything the decompilation workflow needs to poke at a game's client controllers safely and read-only first.
- **It runs the hub scripts as a real free executor would** - `Drawing`, `getgenv`, `loadstring`, `writefile` / `readfile` - so if a script works on Frost it'll almost certainly work for everyone on free executors.

For Ascendia Online and Counter Duels that meant I could dump the client scripts, batch-decompile them, check the remote payloads live, and then verify the auto-quest / silent aim logic in real minutes. That workflow is already fun.

## If the Frost beta keeps adding development features, it's going to be great

The beta is interesting because it has room to grow into a proper **development environment** for Roblox scripting. Things I'd be hyped to see (some of these may already be in the works - the beta is a beta):

- **A proper remote spy** - live list of every RemoteEvent / RemoteFunction call with decoded arguments, with replay buttons.
- **Better script dumping** - bulk bytecode export for all client scripts with names as paths, and a built-in decompiler / source viewer.
- **Live instance explorer** with attribute and ValueBase watching (so you can see a game's internal state change in real time instead of writing probe scripts).
- **Instance / function hook helpers** - safe wrapper APIs for logging calls and return values, upvalue inspectors and function dumpers in the same panel.
- **Multi-client support** for testing two players at once (great for duels, trading, party systems).
- **File sync / hot reload** - edit a local source file and have the in-game script reload automatically while you play.
- **Structured console** - filterable prints/warnings/errors per script, with timestamps and tag search.
- **Configurable profiles** - different executors/feature sets to test compatibility on.

If even half of that lands, Frost won't just be an executor to run scripts - it'll be a tool you can actually develop with, and that makes scripts like the Lunarium hub better (and faster to ship) for everyone on free executors.

## Meanwhile

The hub is still loading and working fine on Frost, and development keeps going: Counter Duels is live in the hub and Ascendia Online auto-quests is in the works.

- Hub: `loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()`
- Counter Duels: [/counterduels/](/counterduels/)
- Changelog: [/changelog/](/changelog/)
