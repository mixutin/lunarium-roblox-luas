# OpenCode skills

These are our custom **OpenCode** agent skills used to build, research and test the Lunarium scripts with AI. They are free under **0BSD** — copy them into your own project and make AI scripts too.

| Skill | Files | What it teaches the agent |
| --- | --- | --- |
| `roblox-game-decompilation` | `SKILL.md`, `references/{lua-expert-api,remote-probing,documentation-template}.md`, `scripts/{volt_dump_scripts.luau,batch_decompile.py}` | Full decompilation & research workflow: recon, script catalog, `getscriptbytecode` dumping, batch decompile with lua.expert, inspecting replicated modules/remotes, live payload probing, documentation templates, ethics |
| `lunarium-hub-development` | `SKILL.md`, `references/{windui-top-tabs,publish-pipeline}.md`, `scripts/publish_github.mjs` | Build/extend Lunarium hubs: WindUI wide window + top scrollable tabs surgery, config policy (active toggles never saved), comment-stripped publish pipeline, raw GitHub caching & SHA live reload, docs site generator |
| `roblox-automation-patterns` | `SKILL.md`, `references/{knife-for-animals,fisch,gakuran,steal-an-egg}.md`, `scripts/automation-snippets.luau` | Automation patterns: direct remote protocols vs cinematic UI paths, result-event notifications, adaptive cooldowns, treadmill/upgrade/proximity handling, inventory diffing & selling, AFK progression loop orchestration, guard escape math, anti-cheat movement testing (ground glide vs flying), game-specific recipes |
| `volt-cli` | `SKILL.md`, `references/commands.md`, `scripts/volt-run.ps1` | Drive the Volt CLI on Windows: clients, running scripts, logs, launching accounts, settings |
| `volt-roblox-script-dev` | `SKILL.md`, `references/*.md`, `scripts/*` | Develop & debug Roblox Luau scripts with Volt: Drawing ESP, diagnostics, dumps, decompilation, run-and-log helpers |
| `frost-mcp` | `SKILL.md`, `references/tools.md`, `scripts/frost-mcp-probe.ps1` | Connect and drive the Frost executor's built-in MCP server (`Frost.exe --mcp`, 52 tools): attach to a Roblox client, run Luau and background jobs, read/decompile game scripts, inspect instances/players/remotes, spy on and fire remotes, screenshot/click/type, save per-game notes |

## Install

Copy these folders into your project's `.opencode/skills/` (or your global OpenCode skills directory):

```powershell
git clone https://github.com/mixutin/lunarium-roblox-luas
mkdir .opencode\skills -Force
Copy-Item "lunarium-roblox-luas\dev\skills\*" ".opencode\skills\" -Recurse -Force
```

OpenCode automatically offers matching skills to the agent when a task fits. See the rendered docs page: https://mixutin.github.io/lunarium-roblox-luas/dev/skills/
