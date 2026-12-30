# Lunarium — Free Roblox Scripts Hub

**Free Roblox scripts for anyone to use.** Lunarium is an open-source Roblox script hub with loadstring scripts for **Gakuran**, **Rivals**, **Killstreak** and **Saber Simulator**. No key system, no ads — hosted for free on GitHub Pages and every update is committed to this repository.

[![GitHub Pages](https://img.shields.io/badge/hosted-GitHub%20Pages-3ddc84)](https://mixutin.github.io/lunarium-roblox-luas/)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue)](LICENSE)
[![Language: Lua](https://img.shields.io/badge/language-Lua%20%2F%20Luau-2c2d72)](games/)

**Website / script hub:** https://mixutin.github.io/lunarium-roblox-luas/

## Loadstring

```lua
loadstring(game:HttpGet("https://mixutin.github.io/lunarium-roblox-luas/hub.lua"))()
```

Run it in any supported game. The hub reads your game's `PlaceId` and downloads the matching script straight from this repository.

## Supported games

| Game | Place IDs | Script | Highlights |
| --- | --- | --- | --- |
| **Gakuran** | `128736949265057` | [`games/gakuran.lua`](games/gakuran.lua) | ESP, Auto Parry, Rage Parry, hitbox guard, Auto Evade, anti-stun, Auto Attack (kill aura), Target Rage orbit kill, lock-on, retreat & return, auto revive, fly, teleport to player |
| **Rivals** | `17625359962`, `117398147513099` | [`games/rivals.lua`](games/rivals.lua) | ESP, silent aim, auto shoot, wallbang, Anti-Katana, gun mods (rapid fire, infinite ammo, no recoil, no spread, fast reload, instant equip, fast projectiles), auto respawn, presets |
| **Killstreak** | `138485390344924` | [`games/killstreak.lua`](games/killstreak.lua) | ESP, aim assist, silent aim, rage tools, presets |
| **Saber Simulator** | `3823781113` | [`games/sabersim.lua`](games/sabersim.lua) | Auto swing, auto sell, instant sell |

## Script pages

- [Gakuran script](https://mixutin.github.io/lunarium-roblox-luas/gakuran/) — ESP, auto parry, target rage orbit, fly
- [Rivals script](https://mixutin.github.io/lunarium-roblox-luas/rivals/) — ESP, silent aim, auto shoot
- [Killstreak script](https://mixutin.github.io/lunarium-roblox-luas/killstreak/) — ESP, aim assist, silent aim
- [Saber Simulator script](https://mixutin.github.io/lunarium-roblox-luas/sabersim/) — auto swing, auto sell

## Features

- Clean **WindUI** menus with a blue dark theme (`RightShift` toggles the window)
- **ESP** overlays: boxes, fill, names, distance, health bars, combat style, state tags, snaplines, 3D highlight, enemy hitbox view
- **Combat tools**: auto parry with perfect-block timing, hitbox guard, auto evade, anti-stun, kill aura / auto attack, target orbit rage, auto M2
- **Presets** for every game: Legit (safe), Semi-legit, Rage and a panic switch
- **Saved config** per game: settings persist between sessions; active automation always starts off
- **Zero dependencies at runtime** other than the WindUI release (cached on disk after the first run)

## FAQ

### Is Lunarium free?
Yes. Every script in this repository is free and open source under the MIT license. There is no key system and nothing to pay.

### How do I load the scripts?
Copy the loadstring above into your executor while the supported game is open. The hub loader picks the right script for the game automatically.

### Which games are supported?
Gakuran, Rivals, Killstreak and Saber Simulator. More games get added over time.

### Where are the scripts hosted?
On GitHub Pages, straight from this repository: `hub.lua` and `games/*.lua`. Every script is published without comments.

## Contributing

**Pull requests are welcome!** We love contributions from the community:

- Add new features to existing scripts (Gakuran, Rivals, Killstreak, Saber Simulator)
- Contribute new games to the hub (add an entry to `GAMES` in `hub.lua` and the script under `games/`)
- Improve the website, docs, or fix bugs

Open a pull request with a short description of what you changed and why. See [CONTRIBUTING.md](CONTRIBUTING.md) for the quick guidelines.

## Repository layout

```
hub.lua                  loadstring hub loader (picks the script by PlaceId)
games/gakuran.lua        Gakuran script
games/rivals.lua         Rivals script
games/killstreak.lua     Killstreak script
games/sabersim.lua       Saber Simulator script
docs/                    website served by GitHub Pages (index, game pages, sitemap)
CHANGELOG.md             version history
LICENSE                  MIT
```

## Disclaimer

This project is for educational and research purposes only. Use it in accordance with the rules of the games you play and at your own risk.

## License

[MIT](LICENSE) © lunarium
