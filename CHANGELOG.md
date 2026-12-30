# Changelog

All notable changes to the Lunarium Roblox script hub are listed here.

## 2026-12-30

### Fisch 1.5.1 — Money Farm polish
- Auto-sell now sells only fish caught during the Money Farm session (including rare/expensive Living Garden fish such as Petal Ray, Orchid Anglerfish, Garden Crab and Flower Guardian) and never touches fish already in your inventory.
- Final flush on stop: the last catch is sold before the farm stops.
- C$/hour is now a rolling 60 second window (shows "sampling..." for the first 12 seconds instead of inflated numbers).
- Safer totem use (equip retry + proper not-consumed reporting).
- Window author line now says "Fisch"; loading animation removed (instant menu).

### Hub 1.5.0 — scripts from raw GitHub
- Hub, game scripts and the WindUI mirror are now loaded from `raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/...` so updates are available the moment they are pushed (no Pages build delay).
- New loadstring: `loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()`
- GitHub Pages keeps serving the website only.

### Hub 1.4.0 — Fisch + WindUI mirror
- Added the Fisch hub (`games/fisch.lua`, PlaceId `16732694052`) and the standalone Grandpa Horseshoe Crab ESP script (`games/grandpa_horseshoe_esp.lua`) to the repository and to the hub registry.
- Mirrored WindUI (`windui/main.lua`, `windui/icons.lua`) in the repository; all scripts now load WindUI from the GitHub Pages mirror.
- New Fisch landing page, updated sitemap and docs.

### Hub 1.3.0 — GitHub Pages
- Moved the hub loader and website to GitHub Pages (`mixutin.github.io/lunarium-roblox-luas`).
- New loadstring: `loadstring(game:HttpGet("https://mixutin.github.io/lunarium-roblox-luas/hub.lua"))()`
- Added per-game landing pages, sitemap and robots.txt for search engines.

### Gakuran 1.0.0
- ESP: boxes, fill, names, distance, health bar, combat style, state tags, head dot, snapline, 3D highlight, enemy hitbox view.
- Auto Parry with windup-timed perfect blocks, Rage Parry, hitbox guard, auto evade (with cooldown fallback), anti-stun.
- Auto Attack kill aura, Auto M2, Target Rage orbit kill (auto-picks nearest player), lock-on, retreat & return, auto revive, auto equip.
- Movement: walk speed, jump power, infinite jump, fly, teleport to player.
- Presets: Legit (safe), Semi-legit, Rage, Max parry setup, Panic.

### Rivals 1.1.0
- ESP, silent aim (closest / head / body) with wall check, auto shoot, wallbang, Anti-Katana, gun mods, auto respawn, presets.

### Killstreak 1.0.0
- ESP, aim assist, silent aim, rage tools, presets.

### Saber Simulator 1.0.0
- Auto swing, auto sell, instant sell.
