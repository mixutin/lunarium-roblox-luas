# Lunarium

**Free, open-source Roblox scripts — and free software you can copy.**

Lunarium is a multi-game Roblox script hub with loadstring scripts for **Knife For Animals**, **Fisch**, **Steal An Egg**, **Gakuran**, **Rivals**, **Killstreak**, **Saber Simulator**, **Snipe For Anime**, **Drag a Zombie Home**, **Counter Duels**, **Ascendia Online**, **Flashpoint** and **Bee Swarm Simulator**. Every script opens instantly with a WindUI menu, wider window and a horizontally scrollable tab bar at the top. No key system, no ads, no waiting.

> **You are free to copy our scripts and features into your own work.** Everything is released under the **0BSD license** — copy, modify, redistribute or build your own tools from it, with or without attribution.

**Tested on:** [Project Frost](https://projectfrost.live/) (free) and [Volt](https://volt.rs/) (paid).

## Loadstring

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

Run it in any supported game. The hub reads your game's `PlaceId` and downloads the matching script from `raw.githubusercontent.com`. Press `RightShift` to open or close the menu.

## Supported games

| Game | Place IDs | Script | What it does |
| --- | --- | --- | --- |
| **Knife For Animals** | `103535523451445` | `games/knifeforanimals.lua` | Auto Farm with rarity + $/s notifications, skips animations, Auto Train, Auto Equip Best, Auto Buy Knives, Auto Upgrades, reward claims and a Full AFK Loop |
| **Fisch** | `16732694052` | `games/fisch.lua` | Auto Fish, Money Farm, Grandpa Crab ESP + harpoon, Rods tab (Forgotten Fang auto-get, Heaven's Rod, Apollo), Nuke auto-balance (on by default), teleport, levers |
| **Steal An Egg** | `107778070777162` | `games/stealanegg.lua` | Auto Steal best egg with real guard escape checks, Ground Glide + capped Speed Boost, Auto Treadmill Speed Power, Auto Place & Hatch, Auto Equip Best, auto-sell, trails, base/treadmill upgrades and a Full AFK Loop |
| **Gakuran** | `128736949265057` | `games/gakuran.lua` | ESP, Auto Parry, Rage Parry, Auto Evade, anti-stun, Auto Attack, Target Rage orbit, lock-on, retreat & return, revive, fly |
| **Rivals** | `17625359962`, `117398147513099` | `games/rivals.lua` | ESP, silent aim, auto shoot, wallbang, Anti-Katana, gun mods, presets |
| **Killstreak** | `138485390344924` | `games/killstreak.lua` | ESP, aim assist, silent aim, rage tools, presets |
| **Saber Simulator** | `3823781113` | `games/sabersim.lua` | Auto swing, auto sell, instant sell |
| **Snipe For Anime** | `119411665146303` | `games/snipeforanime.lua` | Auto Snipe wanderers with catch popups, Auto Train with automatic x2 tap boost, Auto Equip Best, dummy/stand/gun upgrades, Auto Place, Auto Sell, Lucky Wheel, gifts, Auto Tutorial and a Full AFK Loop with configurable training and sniping times |
| **Drag a Zombie Home** | `110301899020581` | `games/dragazombie.lua` | Zombie ESP coloured by danger, safe Auto Fight (guard parry, weapon abilities, crit finishers), drag KO'd zombies home, smart pen replacement, auto collect money, automatic upgrades, heart auto-click, full AFK Loop |
| **Counter Duels** | `132370404543881` | `games/counterduels.lua` | Player ESP with custom colours, name tags, chams and floating particles, silent aim with FOV circle (Head / Torso / Closest), visible-only auto shoot, recoil control, third person camera, spinbot and pitch down anti-aim, no flash, night mode, kill effects, HvH / Semi Legit / Legit presets, ranked bot duels supported (work in progress) |
| **Ascendia Online** | `99739404483021` | `games/ascendia.lua` | Auto Quests with a searchable picker of every repeatable quest and miniboss quest (172 quests), auto minibosses (Lazy, Kodo, Butcher, Moonfang...), auto dodge that teleports you out of telegraphed attack rings and back in, uses the game's own Auto M1 + Auto skills to defeat quest mobs, auto open chests, teleports to NPCs (Lazy Dave, Merchant, Blacksmith, Sea Merchant), quest boards and beacons |
| **Flashpoint** | `13796645198` | `games/flashpoint.lua` | Full autofarm: defeats mission NPCs (crime scenes, Thugs, Snipers, Runners, Speed Dampeners), auto claims daily & weekly quests, redeems the daily reward, and auto spends skill points + rebirth tokens balanced across upgrades |
| **Bee Swarm Simulator** | `1537690962` | `games/beeswarm.lua` | Auto Claim Hive: finds an unclaimed hive in the Hive Hub, moves to its spawn point and claims it with the game's own ClaimHive event, with a live readout of all 6 hives and their owners (more features coming) |

## Explore the docs

- **Script docs:** [Knife For Animals](/knifeforanimals/) · [Fisch](/fisch/) · [Steal An Egg](/stealanegg/) · [Gakuran](/gakuran/) · [Rivals](/rivals/) · [Killstreak](/killstreak/) · [Saber Simulator](/sabersim/), [Snipe For Anime](/snipeforanime/), [Drag a Zombie Home](/dragazombie/), [Counter Duels](/counterduels/), [Ascendia Online](/ascendia/), [Flashpoint](/flashpoint/), [Bee Swarm Simulator](/beeswarm/)
- **Development:** [How we make the scripts](/dev/) · [Decompilation guide](/dev/decompiling/) · [Decompiled game docs](/dev/decompiled/) · [Tools](/dev/tools/) · [OpenCode skills](/dev/skills/)
- **Community:** [Requests & suggestions board](/board/) — send game requests and feature ideas, vote with 👍 on GitHub
- **Blog:** [Drag a Zombie Home build log - interrupted by a ban](/blog/drag-a-zombie-home/) · **Blog:** [Fisch New Years 2027 update guide](/blog/fisch-new-years-2027/) · [How we made everything](/blog/)
- **Project:** [Changelog](/changelog/) · [Contributing](/contributing/) · [Disclaimer](/disclaimer/)

## Why Lunarium?

- **Free software (0BSD):** copy any script, feature, dev tool or skill into your own project. No attribution required.
- **No loading screens:** scripts run instantly and open the menu right away.
- **Clean WindUI:** blue dark theme, wide window, scrollable tabs across the top with arrow buttons.
- **Config per game:** settings persist between sessions while active automation never starts by itself.
- **Open development:** all tools, decompile documentation, probe scripts and OpenCode skills live in the [GitHub repository](https://github.com/mixutin/lunarium-roblox-luas).

## Disclaimer

**Use at your own risk. We are not responsible for bans or any account penalties.** These scripts are made for **educational purposes and learning only**. Using scripts in Roblox may violate Roblox's Terms of Service and the rules of the games you play. You are solely responsible for how you use them. See [Disclaimer](/disclaimer/).
