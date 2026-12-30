# OpenCode skills

We build these scripts with an AI coding agent (**OpenCode**) and a set of **agent skills** — markdown instructions plus helper scripts that teach the agent how to use tools safely and consistently. Our custom skills are published in this repository under [`dev/skills/`](https://github.com/mixutin/lunarium-roblox-luas/tree/main/dev/skills) so anyone can copy them into their own AI workflow and make AI scripts too.

## Published skills

### `volt-cli`

Files: `dev/skills/volt-cli/SKILL.md`, `references/commands.md`, `scripts/volt-run.ps1`

Teaches the agent how to drive the Volt CLI on Windows:

- Check service/login state and list connected Roblox clients (`volt clients --json`)
- Send Luau scripts to a client (`volt run --client <id> script.luau`)
- Read and follow logs (`volt logs --client <id> --tail N --json`)
- Launch, relaunch and stop tracked accounts; inspect updates and settings
- Run scripts through the helper wrapper `scripts/volt-run.ps1`

### `volt-roblox-script-dev`

Files: `dev/skills/volt-roblox-script-dev/SKILL.md`, `references/drawing-and-esp.md`, `references/dump-analysis.md`, `references/fisch-roaming-fish.md`, `references/volt-cli.md`, `scripts/diag-template.luau`, `scripts/run-and-log.ps1`

Teaches the agent how to develop, test and debug Roblox Luau scripts with Volt:

- Writing clean executor scripts (ESP with `Drawing`, diagnostics, safe `pcall` boundaries, clean unload and connection cleanup)
- Sending scripts with `volt run`, waiting, filtering JSON logs by tag
- Dumping and analysing game scripts, base64 bytecode and decompilation
- Diagnostic templates and run-and-log helpers
- Lessons learned from Fisch research (roaming fish / hitbox scanning)

## How to use them

Copy a skill folder into your project's `.opencode/skills/` directory (or your global OpenCode skills folder). OpenCode automatically offers matching skills to the agent when a task fits. Example:

```powershell
git clone https://github.com/mixutin/lunarium-roblox-luas
mkdir .opencode\skills -Force
Copy-Item "lunarium-roblox-luas\dev\skills\*" ".opencode\skills\" -Recurse -Force
```

Everything under `dev/skills/` is licensed **0BSD** — free to copy, edit and redistribute, with or without attribution.

## Other skills used in this workflow

Alongside our custom Volt skills, the OpenCode environment provides general skills that we use while building Lunarium, including:

- **Roblox development suite:** `roblox-game`, `roblox-luau`, `roblox-architecture`, `roblox-networking`, `roblox-security`, `roblox-performance`, `roblox-testing`, `roblox-ui`, `roblox-user-interfaces`, `roblox-vfx`, `roblox-animation`, `roblox-audio`, `roblox-camera`, `roblox-data`, `roblox-datastores`, `roblox-npc-ai`, `roblox-physics`, `roblox-tooling`, `roblox-rojo`, `roblox-open-cloud`, `roblox-mcp`, `roblox-studio-mcp`, `roblox-publish-checklist`, `roblox-monetization`, `roblox-gamepasses`, `roblox-analytics`, `roblox-growth`, `roblox-text`, `roblox-building`, etc.
- **Tooling skills:** `browser` (in-app browser), `opencode` (how OpenCode works and how to extend it), `video-editing`, and `report` (issue reporting).

The two custom skills we wrote and use every day on this project are the ones shipped in `dev/skills/`.

## Making your own AI scripts

With the published skills + tools you can set up an agent to:

1. Inspect a game's replicated modules and dump client scripts.
2. Decompile and read specific controllers for remote names and payloads.
3. Run probes live in Volt and read tagged logs.
4. Build a WindUI hub script, compile-check it, publish it comment-stripped and test it live.

That is exactly the workflow described in [How we make the scripts](/dev/) and the [Blog](/blog/).
