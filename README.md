<p align="center">
  <img src="docs/assets/banner.png" alt="lunarium.space — Roblox Script Hub" width="100%">
</p>

<p align="center">
  <img src="docs/assets/logo.png" alt="lunarium logo" width="96">
</p>

# Lunarium — Free Roblox Scripts Hub & Documentation

**Free, open-source Roblox scripts for anyone to use — and free software you can copy.** Lunarium is a multi-game Roblox script hub with loadstring scripts for **Knife For Animals**, **Fisch**, **Steal An Egg**, **Gakuran**, **Rivals**, **Killstreak**, **Saber Simulator** and **Snipe For Anime**. No key system, no ads, hosted on GitHub Pages, and every update is committed to this public repository. A mirror of **WindUI** is included so the scripts load fast and reliably.

[![GitHub Pages](https://img.shields.io/badge/docs-GitHub%20Pages-3ddc84)](https://mixutin.github.io/lunarium-roblox-luas/)
[![License: 0BSD](https://img.shields.io/badge/license-0BSD-blue)](LICENSE)
[![Free software](https://img.shields.io/badge/free%20software-copy%20anything-2563eb)](LICENSE)
[![Language: Luau](https://img.shields.io/badge/language-Luau-2c2d72)](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua)

**Website / docs:** https://mixutin.github.io/lunarium-roblox-luas/

> **You are free to copy our scripts and features into your own work.** Everything here is released under the **BSD Zero Clause License (0BSD)** — copy, modify, redistribute, or build your own scripts and AI tooling from it, no attribution required. See [LICENSE](LICENSE).

> **Tested on:** [Project Frost](https://projectfrost.live/) (free) and [Volt](https://volt.rs/) (paid). Both executors are supported; use whichever you prefer.

## Loadstring

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

Run it in any supported game. The hub reads your game's `PlaceId` and downloads the matching script straight from this repository. Every script opens instantly (no loading animation) and uses a WindUI menu with **scrollable tabs at the top** (`RightShift` toggles the window).

## Supported games

| Game | Place IDs | Script | Highlights |
| --- | --- | --- | --- |
| **Knife For Animals** | `103535523451445` | [`games/knifeforanimals.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/knifeforanimals.lua) | Auto Farm with notifications (rarity + $/s), skip animations (stand still, no Continue prompts), Auto Train on the treadmill, Auto Equip Best, Auto Buy Knives/Baits, Auto Upgrades (pet slots, treadmill, base), Auto Claim playtime/daily rewards, Full AFK progression loop |
| **Fisch** | `16732694052` | [`games/fisch.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/fisch.lua) | Auto Fish (Legit / Blatant), Money Farm with auto-sell, Grandpa Horseshoe Crab ESP + harpoon automation, Rods tab (auto-get Rod of the Forgotten Fang, Tryhard Rod with saved fishing spot + Hasty/Tryhard enchanting + Megalodon Hunt, Heaven's Rod, Apollo's Sunshot), New Years 2027 tab with Auto Tube Hunt (finds all 6 Launch Tubes and hands Tube Hunt in to Boomer) and Auto Catch New Year Nessie (turn-in, Truffle Worm, Moosewood Docks, stops on catch) - temporary, removed after January 9, 2027 17:00 UTC - Nuke auto-balance (on by default), Teleport, Forsaken Shores levers, HUD |
| **Fisch (standalone)** | `16732694052` | [`games/grandpa_horseshoe_esp.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/grandpa_horseshoe_esp.lua) | Standalone Grandpa Horseshoe Crab ESP + harpoon helper |
| **Steal An Egg** | `107778070777162` | [`games/stealanegg.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/stealanegg.lua) | Auto Steal best egg (real guard-chase escape check), Ground Glide + Speed Boost (1.25–1.40× tested safe, capped at 1.40×), Auto Treadmill Speed Power, Auto Place & Hatch, Auto Equip Best, auto-sell rarities, weak pet cleanup, Auto Upgrade base/treadmill, Auto Buy Trails, Codex redeem, Full AFK Loop |
| **Gakuran** | `128736949265057` | [`games/gakuran.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/gakuran.lua) | ESP, Auto Parry, Rage Parry, hitbox guard, Auto Evade, anti-stun, Auto Attack (kill aura), Target Rage orbit kill, lock-on, retreat & return, auto revive, fly, teleport to player |
| **Rivals** | `17625359962`, `117398147513099` | [`games/rivals.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/rivals.lua) | ESP, silent aim, auto shoot, wallbang, Anti-Katana, gun mods (rapid fire, infinite ammo, no recoil, no spread, fast reload, instant equip, fast projectiles), auto respawn, presets |
| **Killstreak** | `138485390344924` | [`games/killstreak.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/killstreak.lua) | ESP, aim assist, silent aim, rage tools, presets |
| **Saber Simulator** | `3823781113` | [`games/sabersim.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/sabersim.lua) | Auto swing, auto sell, instant sell |
| **Snipe For Anime** | `119411665146303` | [`games/snipeforanime.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/snipeforanime.lua) | Auto Snipe with catch notifications, Auto Train with automatic x2 tap boost, Auto Equip Best, dummy/stand/gun upgrades, Auto Place, Auto Sell, Lucky Wheel, gifts, Auto Tutorial and Full AFK Loop with training + sniping times |
| **Drag a Zombie Home** | `110301899020581` | [`games/dragazombie.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/dragazombie.lua) | Zombie ESP coloured by danger, safe Auto Fight (guard parry, weapon abilities, crit finishers, fly to safe zombies), drag KO'd zombies home, smart pen replacement (sell worst when pen is full), auto collect money on the base coin pad, auto buy pen slots / weapon skills / weapons, auto sell, heart auto-click revive, Full AFK Loop |
| **Counter Duels** | `132370404543881` | [`games/counterduels.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/counterduels.lua) | Player ESP (boxes, name tags, health, tracers, chams) with custom colours and floating particles, silent aim with FOV circle (Head / Torso / Closest), visibility check, visible-only auto shoot, recoil control, third person camera, spinbot + pitch down anti-aim, no flash, night mode, kill effects, HvH / Semi Legit / Legit presets, works in ranked bot duels too (work in progress) |
| **Ascendia Online** | `99739404483021` | [`games/ascendia.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/ascendia.lua) | Auto Quests with a searchable picker of every repeatable quest and miniboss quest in the game (172 quests), auto minibosses (Lazy, Kodo, Butcher, Moonfang...), auto dodge that teleports you out of telegraphed attacks and back in, uses the game's own Auto M1 + Auto skills to defeat quest mobs, auto open chests, one-click teleports to NPCs (Lazy Dave, Merchant, Blacksmith, Sea Merchant), quest boards and beacons |
| **Flashpoint** | `13796645198` | [`games/flashpoint.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/flashpoint.lua) | Full autofarm: defeats mission NPCs (crime scenes, Thugs, Snipers, Runners, Speed Dampeners) with teleport + punch, auto claims daily & weekly quests, redeems the daily reward, auto spends skill points + rebirth tokens balanced across upgrades |
| **Bee Swarm Simulator** | `1537690962` | [`games/beeswarm.lua`](https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/beeswarm.lua) | Auto Claim Hive: finds an unclaimed hive in the Hive Hub, moves your character onto its spawn point and claims it with the game's own ClaimHive event, with a live readout of every hive and its owner (more features coming) |

## Script documentation

Full docs with feature lists, how-it-works notes and technical notes are on the website:

- [Knife For Animals script](https://mixutin.github.io/lunarium-roblox-luas/knifeforanimals/) - auto farm, auto train, auto equip best, auto-sell bad pets from inventory to clear space, auto buy knives, upgrades, full AFK loop
- [Fisch script](https://mixutin.github.io/lunarium-roblox-luas/fisch/) — auto fish, money farm, Grandpa Crab ESP, Rods tab, Nuke auto-balance
- [Steal An Egg script](https://mixutin.github.io/lunarium-roblox-luas/stealanegg/) — auto steal best egg, Ground Glide, Speed Boost, treadmill Speed Power, place & hatch, upgrades, AFK loop
- [Gakuran script](https://mixutin.github.io/lunarium-roblox-luas/gakuran/) — ESP, Auto Parry, Rage Parry, Target Rage orbit, fly
- [Rivals script](https://mixutin.github.io/lunarium-roblox-luas/rivals/) — ESP, silent aim, auto shoot
- [Killstreak script](https://mixutin.github.io/lunarium-roblox-luas/killstreak/) — ESP, aim assist, silent aim
- [Saber Simulator script](https://mixutin.github.io/lunarium-roblox-luas/sabersim/)
- [Snipe For Anime script](https://mixutin.github.io/lunarium-roblox-luas/snipeforanime/) - auto snipe, auto train with x2 tap boost, auto equip best, upgrades, lucky wheel, full AFK loop
- [Bee Swarm Simulator script](https://mixutin.github.io/lunarium-roblox-luas/beeswarm/) - Auto Claim Hive: finds an unclaimed hive, moves to its platform and claims it with the game's own ClaimHive event
- [Flashpoint script](https://mixutin.github.io/lunarium-roblox-luas/flashpoint/) - full autofarm (mission NPCs, daily/weekly quest claims, daily reward) and balanced auto skill point + rebirth token spending
- [Ascendia Online script](https://mixutin.github.io/lunarium-roblox-luas/ascendia/) - Auto Quests with a searchable quest picker (every repeatable quest), auto open chests, teleports to NPCs like Lazy Dave, quest boards and beacons
- [Counter Duels script](https://mixutin.github.io/lunarium-roblox-luas/counterduels/) - player ESP with custom colours, chams, name tags and floating particles, silent aim, visible-only auto shoot, recoil control, third person, spinbot + pitch down anti-aim, night mode, kill effects and HvH / Legit presets
- [Drag a Zombie Home script](https://mixutin.github.io/lunarium-roblox-luas/dragazombie/) - zombie ESP, safe auto fight with guard parry and abilities, drag home, smart pen replacement, auto collect money, automatic upgrades, heart auto-click, full AFK loop

## Documentation for developers

Everything we use to build, research and test the scripts is open source in this repository under [`dev/`](dev/):

- **[How we make the scripts](https://mixutin.github.io/lunarium-roblox-luas/dev/)** — architecture, hub loader, publish pipeline, WindUI layout surgery, config policy, testing with Project Frost & Volt
- **[Decompilation guide](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiling/)** — how we dump client scripts, inspect remotes and document game mechanics without redistributing game code
- **[Decompiled game docs](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/)** — technical write-ups for [Knife For Animals](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/knifeforanimals/), [Fisch](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/fisch/) (including the [New Years 2027 update](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/fisch/#new-years-2027-update-dec-31-2026-dump)), [Gakuran](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/gakuran/), [Steal An Egg](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/stealanegg/) (remote map, guard escape math, anti-cheat movement tests) , [Snipe For Anime](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/snipeforanime/) (Shoot protocol, training phases, tap boost, Lucky Wheel) and [Ascendia Online](https://mixutin.github.io/lunarium-roblox-luas/dev/decompiled/ascendia/) (1,880 client scripts, NetRay request protocol, quest offers and chests, AutoM1/AutoSkills)
- **[Tools](https://mixutin.github.io/lunarium-roblox-luas/dev/tools/)** — `publish_github.mjs`, script dumper, batch decompiler, probe scripts
- **[OpenCode skills](https://mixutin.github.io/lunarium-roblox-luas/dev/skills/)** — our AI agent skills: `roblox-game-decompilation`, `lunarium-hub-development`, `roblox-automation-patterns`, `volt-cli`, `volt-roblox-script-dev` — free to copy into your own AI workflow
- **[Blog: Fisch New Years 2027 update guide](https://mixutin.github.io/lunarium-roblox-luas/blog/fisch-new-years-2027/)** — how to get the Gunpowder Pouch, Fuse Spool and Shell Casings, all 6 Launch Tube locations, Auto Tube Hunt and Auto Catch New Year Nessie instructions, plus the saved **temporary event feature removal checklist** for after January 9, 2027 17:00 UTC (markdown copy: [`BLOG-FISCH-NEW-YEARS-2027.md`](BLOG-FISCH-NEW-YEARS-2027.md))
- **[Blog: how we made everything](BLOG.md)** — the full story and engineering notes

## Features

- **Modern WindUI menu** with a blue dark theme, wider window and a horizontally scrollable tab strip at the top (tabs moved out of the sidebar)
- **Knife For Animals:** auto throw loop that skips animations and cutscenes, targets the highest-income reachable animal, notifies you with rarity, mutation, size and `$/s` on every catch, auto-sells junk rarities, auto-sells bad pets from inventory (lowest income first, configurable start/keep %, clears BackpackFull immediately so AFK throwing never gets stuck), equips best pets, buys best affordable knives/baits, upgrades pet capacity/treadmill/base, claims playtime and daily rewards, trains Throw Level on the treadmill (with tap boosts), and a Full AFK Loop that cycles all of it forever
- **Fisch:** Auto Fish with Legit / Blatant presets, Money Farm auto-sell (session catches only, rolling 60s C$/hour), Rods tab with Rod of the Forgotten Fang automation, Heaven's Rod, Apollo's Song of Light / Sunshot, temporary New Years 2027 tab with Auto Tube Hunt (finds all 6 Launch Tubes around Moosewood and hands Tube Hunt in to Boomer) and Auto Catch New Year Nessie (claims the final Boomer turn-in, equips Truffle Worm, fishes at Moosewood Docks with the Celebration buff and stops on catch; removed after January 9, 2027 17:00 UTC), Nuke auto-balance on by default, Grandpa Horseshoe Crab ESP + harpoon automation, teleports, Forsaken Shores levers
- **Steal An Egg:** Auto Steal picks the highest-value egg from areas your Speed Power + carry speed can really escape (guard chase-speed check, not just the sign), Ground Glide slides on the ground at tested-safe speeds (1.25–1.40× with optional Speed Boost), Auto Treadmill trains Speed Power, Auto Place & Hatch places owned eggs and hatches grown ones, Equip Best keeps your pen full, auto-sell Common/Uncommon/Rare/Epic and weak unequipped pets, upgrades base and treadmill tiers, buys & equips the best affordable trail, redeems codex rewards, and a Full AFK Loop cycles progression → place & hatch → stealing → place & hatch → treadmill training
- **Gakuran:** ESP, auto parry, rage parry, hitbox guard, auto evade, anti-stun, kill aura, M2, target rage orbit, lock-on, retreat & return, auto revive, movement tools, presets
- **Rivals / Killstreak / Saber Simulator:** ESP overlays, aim tools, combat mods, presets
- **Saved config** per game: settings persist; active automation toggles never auto-start from config
- **0BSD free software:** copy any script, feature or dev tool into your own projects

## Repository layout

```
hub.lua                          loadstring hub loader (picks the script by PlaceId)
games/knifeforanimals.lua        Knife For Animals script
games/fisch.lua                  Fisch script
games/grandpa_horseshoe_esp.lua  Fisch - standalone Grandpa Horseshoe Crab ESP
games/stealanegg.lua             Steal An Egg script
games/gakuran.lua                Gakuran script
games/rivals.lua                 Rivals script
games/killstreak.lua             Killstreak script
games/sabersim.lua               Saber Simulator script
games/snipeforanime.lua          Snipe For Anime script
games/ascendia.lua               Ascendia Online script
games/flashpoint.lua             Flashpoint script
games/beeswarm.lua               Bee Swarm Simulator script
windui/main.lua                  WindUI mirror (UI library)
windui/icons.lua                 WindUI icons mirror
docs/                            GitBook-style documentation site (GitHub Pages)
docs/assets/                     logo, banner, social-preview and site assets
dev/                             open-source development tools, decompile pipeline, probes
dev/skills/                      our OpenCode skills (decompilation, hub dev, automation patterns, volt-cli, volt-roblox-script-dev)
dev/docs/                        decompilation & engineering documentation (source markdown)
dev/tools/                       publish script, script dumper, batch decompiler
dev/probes/                      live research probes used for game documentation
BLOG.md                          blog: how we made the scripts and docs
CHANGELOG.md                     version history
CONTRIBUTING.md                  contribution guidelines (PRs welcome)
LICENSE                          0BSD (free to copy, no attribution needed)
```

## FAQ

### Is Lunarium free?

Yes. Every script, feature, tool and doc in this repository is free and open source under the **0BSD license**. There is no key system and nothing to pay. You are also free to copy our scripts and features into your own work.

### How do I load the scripts?

Copy the loadstring above into your executor while a supported game is open. The hub detects the game by `PlaceId` and loads the matching script automatically. Direct script URLs work too (`games/<game>.lua`).

### Which executors are the scripts tested on?

Project Frost (free — https://projectfrost.live/) and Volt (paid — https://volt.rs/).

### Can I use these scripts to build my own hub or AI scripts?

Yes. The scripts, dev tools, decompilation docs and OpenCode skills are all open source under 0BSD. Copy anything you find useful.

### Where are the docs?

On the GitBook-style site: https://mixutin.github.io/lunarium-roblox-luas/ — including script docs, development docs, decompilation notes and the blog.

## Community board — request a game or suggest a feature

Have a game you want added or an idea for an existing script? Post it on the **[Requests & suggestions board](https://mixutin.github.io/lunarium-roblox-luas/board/)**. It is powered by **GitHub Issues** in this repository:

- [Request a game](https://github.com/mixutin/lunarium-roblox-luas/issues/new?template=game-request.yml) — uses the `game-request` form and label
- [Suggest a feature](https://github.com/mixutin/lunarium-roblox-luas/issues/new?template=feature-suggestion.yml) — uses the `feature-suggestion` form and label
- Vote on existing requests with a 👍 reaction on GitHub; the most upvoted open requests rise to the top of the board.
- Status labels: `accepted`, `in-progress`, `completed`, `declined`.

## Contributing

**Pull requests are welcome!** Add features to existing scripts, contribute new games, improve the docs/website, add tools or fix bugs. See [CONTRIBUTING.md](CONTRIBUTING.md).

## Disclaimer

**Use at your own risk. We are not responsible for bans or any account penalties.**

This project is made for **educational purposes and learning only**. Using scripts in Roblox may violate Roblox's Terms of Service and the rules of the games you play. You are solely responsible for how you use these scripts and for any consequences, including account bans or other penalties. Decompilation documentation published here is provided for education and interoperability research; we do not redistribute game source code.

## License

[0BSD](LICENSE) © lunarium — free to copy, modify and redistribute, with or without attribution.
