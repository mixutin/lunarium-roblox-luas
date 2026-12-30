# Changelog

All notable changes to Lunarium. The canonical file is [`CHANGELOG.md`](https://github.com/mixutin/lunarium-roblox-luas/blob/main/CHANGELOG.md) in the repository.

## 2026-12-30

### New OpenCode skills
- Added `roblox-game-decompilation` (research workflow, script dump, batch decompile, live probing, doc templates + helper scripts).
- Added `lunarium-hub-development` (hub architecture, WindUI top-tabs surgery, config policy, publish pipeline, docs generator + `publish_github.mjs`).
- Added `roblox-automation-patterns` (direct remotes, notifications, adaptive cooldowns, inventory safety, AFK loops, game recipes for Knife For Animals / Fisch / Gakuran + snippets).
- All skills published in `dev/skills/` under 0BSD and installed in the workspace `.opencode/skills/`.

### Community board — game requests & feature suggestions
- New [Requests & suggestions board](/board/) powered by GitHub Issues: submits via ready-made GitHub forms (`game-request`, `feature-suggestion`), live open-request list, filters, 👍 vote counts, comments, status labels (`accepted`, `in-progress`, `completed`, `declined`), refresh and caching.
- Issue templates added in `.github/ISSUE_TEMPLATE/`.

### Site assets & fixes
- Added the Lunarium logo, banner and 1280×640 social preview to `docs/assets/`, the README header and the docs home page/top bar/favicon/og:image.
- Versioned CSS/JS URLs (`?v=<hash>`) and hard image dimensions fix stale-cache layout breakage.

### Knife For Animals 1.0.0 — new game
- Added `games/knifeforanimals.lua` (PlaceId `103535523451445`) to the hub, registry and docs.
- **Auto Farm:** direct throw loop against the highest base `$/s` reachable animal, skips all animations and cutscenes (character stands still, no Continue prompts), adaptive cooldown, notifications with rarity, mutation, size and `$/s`, Epic+/new Roblox toasts, game auto-sell for Common/Uncommon, and worst-pet selling when the backpack gets full.
- **Auto Train:** treadmill training with automatic Treadmill Tap boost claims and clean exit.
- **Auto Equip Best** via the game's Equip Best action.
- **Auto Buy Knives/Baits:** best affordable bait (unlocks its knife) and best owned knife always equipped.
- **Auto Upgrades:** pet capacity, Treadmill level and Base level.
- **Auto Claims:** playtime gifts and daily reward.
- **Full AFK Loop:** progression sweep → training phase → catching phase, repeat, with adjustable phase lengths.

### Fisch 1.6.0 — top tabs, wider menu, Rods & Nuke
- Window widened to 760×580; tabs moved into a horizontally scrollable strip under the top bar with arrow buttons and a scrollbar.
- **Rods tab:** auto-get Rod of the Forgotten Fang (Ancient Isle ocean Meg's Fang ×2 / Meg's Spine ×2 → craft at Ancient Archives), Auto-equip rod, Heaven's Rod, Apollo's Song of Light / Apollo's Sunshot, planned-rods note.
- **Nuke tab:** auto-balance Nuke minigame, **on by default**, keeps the pointer centred through the 10-second timer for every Nuke type.
- Overview tab selected on startup.

### Documentation, license & open source
- License changed from MIT to **0BSD (BSD Zero Clause)** — free to copy our scripts, features, tools and skills into your own work, no attribution needed.
- Disclaimers added everywhere: use at your own risk, not responsible for bans, educational purposes and learning only; tested on Project Frost (free, https://projectfrost.live/) and Volt (paid, https://volt.rs/).
- GitBook-style documentation site covering every script, development workflow, decompilation guide, decompiled game notes, tools, OpenCode skills and the blog.
- Published development tools, probes, notes, OpenCode skills, decompilation docs and `BLOG.md` under `dev/`.

### Fisch 1.5.1 — Money Farm polish
- Auto-sell sells only fish caught during the session; final flush on stop; rolling 60-second C$/hour; safer totem use; Author line "Fisch"; loading animation removed.

### Hub 1.5.0 — scripts from raw GitHub
- Hub, game scripts and WindUI mirror load from `raw.githubusercontent.com`, so updates are instant. GitHub Pages serves only the docs site.

### Earlier
- **Hub 1.4.0:** Fisch hub + Grandpa Horseshoe Crab standalone + WindUI mirror.
- **Gakuran 1.0.0:** full combat suite and ESP.
- **Rivals 1.1.0, Killstreak 1.0.0, Saber Simulator 1.0.0.**
