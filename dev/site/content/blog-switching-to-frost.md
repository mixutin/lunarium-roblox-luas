# I switched from Volt to Frost - so the scripts work better on free executors

*Posted 2027-01-02 - why Lunarium development moved from Volt to Project Frost, and what that means for compatibility*

A quick dev update: **all new Lunarium Roblox work is now tested and developed on Project Frost instead of Volt.** Not because Volt is bad - it is a great executor - but because the people actually using free scripts mostly are not on Volt. They are on mobile/PC free executors, and Frost is what my test client runs now, so testing on it keeps the hub honest for those users.

> **Disclaimer:** Lunarium is for **educational purposes and learning only**. Use it at your own risk - we are not responsible for bans.

## Why switch to Frost?

- **Compatibility with free executors.** Frost is a solid stand-in for what a free executor gives you: a plain `Drawing` library, `getgenv`, `getscriptbytecode` / `decompile`, `debug.getupvalue`, `hookfunction`-free table wrapping, `loadstring` and `request` / `HttpGet`. If a script works on Frost, it almost always works on free executors. Volt's extra APIs can hide bugs that a free executor would hit (or just crash on).
- **Live testing on a real client.** Frost attaches to the running Roblox client (through an MCP server, so my OpenCode agent can run Luau, read the console and take screenshots directly), which makes it easy to test ESP, silent aim, spinbots and config saving in real matches without restarting anything.
- **No executor-specific shortcuts.** Lunarium scripts are written against the lowest common denominator on purpose:
  - `Drawing.new` only when `Drawing` exists (with safe fallbacks),
  - `getgenv()` with `_G` fallback,
  - no `hookmetamethod` tricks or executor-only libraries,
  - plain `loadstring` / `game:HttpGet` so the raw `raw.githubusercontent.com` files load everywhere.
- **Zero impact on your experience.** The hub scripts themselves do not care which executor you use - `hub.lua` loads straight from GitHub raw with `loadstring(game:HttpGet(...))()`. Frost is just what the dev side is tested on now.

## What does this mean for the scripts?

Nothing changes on the download side: same hub URL, same `games/*.lua` files, same WindUI menu. Over time you can expect a few practical improvements:

- fewer "works on one executor, errors on another" bugs,
- safer feature detection (Drawing fallbacks, optional APIs guarded with `pcall`),
- more live testing on a client that behaves like a free executor.

The Counter Duels script and the rest of the hub are already tested this way - ESP, silent aim, ranked bot duels, night mode, kill effects and the presets all run fine on Frost, which is a good sign for free executors as well.

## Work in progress

As always, the hub is a work in progress and gets updated as we test. If a script breaks on your executor, drop a note on the [requests board](/board/) with your executor name and the console error - that is exactly the feedback that makes compatibility better.

- Hub: `hub.lua` - `loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()`
- Changelog: [/changelog/](/changelog/)
- Requests: [/board/](/board/)
