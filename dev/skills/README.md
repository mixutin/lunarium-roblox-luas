# OpenCode skills

These are our custom **OpenCode** agent skills used to build and test the Lunarium scripts with AI. They are free under **0BSD** — copy them into your own project and make AI scripts too.

| Skill | Files | What it teaches the agent |
| --- | --- | --- |
| `volt-cli` | `SKILL.md`, `references/commands.md`, `scripts/volt-run.ps1` | Drive the Volt CLI on Windows: clients, running scripts, logs, launching accounts, settings |
| `volt-roblox-script-dev` | `SKILL.md`, `references/*.md`, `scripts/*` | Develop & debug Roblox Luau scripts with Volt: Drawing ESP, diagnostics, dumps, decompilation, run-and-log helpers, lessons from Fisch |

## Install

Copy both folders into your project's `.opencode/skills/` (or your global OpenCode skills directory):

```powershell
git clone https://github.com/mixutin/lunarium-roblox-luas
mkdir .opencode\skills -Force
Copy-Item "lunarium-roblox-luas\dev\skills\*" ".opencode\skills\" -Recurse -Force
```

OpenCode automatically offers matching skills to the agent when a task fits. See the rendered docs page: https://mixutin.github.io/lunarium-roblox-luas/dev/skills/
