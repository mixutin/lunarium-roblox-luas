# Snipe For Anime Script

**Free Lunarium hub script for Snipe For Anime** - Auto Snipe wanderers, Auto Train with automatic x2 tap boost, Auto Equip Best, dummy / stand / gun upgrades, Lucky Wheel, rewards, Auto Tutorial and a full AFK loop with configurable training and sniping times.

**PlaceId:** `119411665146303` | **Version:** 1.0.1 | **Menu key:** `RightShift`

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

The hub detects Snipe For Anime and loads the script automatically. You can also run `games/snipeforanime.lua` directly.

## What it does

- **Auto Snipe:** steps onto the shooting zone (ScopeSpot), enters scope and fires the game's own `Shoot` remote at the best reachable wanderer on the lane. No camera snapping, no cinematic wait - catches are instant.
  - Target priority: **Best Zone**, **Highest Rarity**, **New (Index)** or **Closest**.
  - Filters: minimum rarity, min / max zone, reach margin, adaptive margin after rejected shots, shot interval.
  - Lucky Snipes: optional flag when you own Lucky Snipes and the target zone is at or above your chosen minimum zone.
  - Auto hold new catches so they land in your hotbar like the normal scope flow.
- **Catch notifications:** every catch pops a WindUI notification with character name, rarity, Zone, size, mutation, NEW tag, income and hotbar slot - so you always see what you got.
- **Auto Train:** teleports to your plot training pad, sends the intro phases (`ready / grab / toss / flip / down`), keeps requesting `TrainReady` and keeps training active. The dummy pays **Range and cash on every hit**.
  - **Auto tap boost (x2 hand):** clicks the purple x2 hand bubble automatically whenever the server offers a new `TapBubble` during training.
- **Auto Equip Best:** sends the game's `equipBest` action on a timer so your pen always runs your best characters.
- **Progression:**
  - Auto upgrade dummy (next dummy tier pays far more Range and cash per hit).
  - Auto buy stands (more pen slots = more income).
  - Auto buy guns (best affordable or next in order) and auto equip them; guns give more cards / dice on catches.
  - Auto place: holds unplaced characters from your hotbar and places them on free pen stands.
  - Auto sell: `sellAll` when your inventory reaches the threshold, on a timer.
- **Extras:**
  - Auto spin Lucky Wheel (walks next to the wheel, checks `status`, spins when a free / credit spin is ready, optional ornaments / gems spending).
  - Auto open gift boxes when ready, auto claim daily reward, auto claim group reward.
  - **Auto Tutorial:** completes every tutorial step automatically (shoot, hold, place, buy dummy, train, buy gun, shoot again).
- **Full AFK Loop (Knife For Animals style):** one toggle that runs everything:
  1. **Progression sweep:** upgrades, guns, stands, Equip Best, sell, place, Lucky Wheel, gifts, daily / group claims.
  2. **Training phase:** goes to the pad, trains, clicks the x2 tap boost bubble. Length configurable in seconds.
  3. **Sniping phase:** enters scope and snipes wanderers with catch popups. Length configurable in seconds.
  4. Repeat forever while enabled.
- **Config:** `snipeforanime.json` via WindUI ConfigManager. Active automation toggles are never auto-started from a saved config and are never saved as active.

## Menu tabs

| Tab | What is inside |
| --- | --- |
| **Overview** | Presets (Full AFK, Snipe & Sell, Train & Upgrade, Extras, Clear), live account status, session stats, quick actions (Snipe Once, Sell All, Spin Wheel, Equip Best, Start / Stop Full AFK Loop) |
| **Auto Snipe** | Auto Snipe, Auto hold, catch notifications, priority, minimum rarity, zone range, reach margin, shot interval, Lucky Snipes, status / stats |
| **Auto Train** | Auto Train, teleport to pad, intro phases, Auto tap boost (x2 hand), TrainReady retry interval, status / stats |
| **Progression** | Auto upgrade dummy, Auto buy stands, Auto buy guns + mode, Auto Equip Best + interval, Auto place, Auto sell + threshold / interval, Equip Best Now, Sell All Now, account info |
| **Extras** | Auto spin Lucky Wheel, use ornaments, interval, Spin Wheel Now, Auto open gifts, Auto daily, Auto group reward, Auto Tutorial, status / details |
| **AFK Loop** | Enable Full AFK Loop toggle, status, current phase + time left, session stats, training phase length (10 - 300 s), sniping phase length (10 - 300 s), help |
| **Settings** | Menu keybind, config save / load / reset, About, Unload |

## How Auto Snipe works

1. The hub reads the live lane state from `Workspace.Wanderers` (every active model has `Zone`, `Row`, `K`, `Gun`, `Rarity` attributes) and your current reach from `Config.reachRange` / `Config.reachZ`.
2. It filters targets in reach (with a safety margin and extra margin after rejections), inside your zone / rarity rules, sorted by your chosen priority.
3. It moves to `Workspace.SnipeAnime.ScopeSpot` (the server only accepts `enterScope` in the shooting zone), sends `enterScope`, then invokes the game's `Shoot` RemoteFunction with `(zone, luckyFlag, { row, k, gun })`.
4. A table result means the catch landed: character, size, mutation, rarity, income, NEW flag, uid and hotbar slot are shown in a notification. `nil` means the shot was rejected (target moved out of reach or was already taken) - that target is skipped and the loop retries.

## Auto Train and the x2 tap boost

- Standing on your plot pad and sending `train` makes the server start training; `TrainReady` is granted after the intro phases (`ready / grab / toss / flip / down`).
- While `Training` and `TrainReady` are active, every training hit pays Range and cash based on your dummy tier:

| Dummy tier | Cash per hit | Upgrade price |
| --- | --- | --- |
| Straw | 10 | 5 |
| Timber | 35 | 250 |
| Jade | 120 | 2,500 |
| Stone | 400 | 20,000 |
| Iron | 1,400 | 100,000 |
| Gilded | 5,000 | 1,500,000 |
| Frost | 18,000 | 20,000,000 |

- The purple **x2 hand** button that pops up during training is a tap boost offer. The on-screen button only sends `Remotes.Act:FireServer("tapBoost")`; Auto tap boost sends the same action once for every new `TapBubble` timestamp the server sets on your player.

## AFK Loop timings

- **Training phase length:** 10 - 300 seconds (default 45 s).
- **Sniping phase length:** 10 - 300 seconds (default 45 s).
- Every cycle starts with a short progression sweep (about 1.3 s) before the training phase, then snipes, then increments the cycle counter. Progression and extras also keep running in the background during the phases.
- Stopping the loop (toggle or Stop Full AFK Loop) turns off Auto Snipe / Auto Train, sends `train false` and `exitScope` cleanly.

## Notes

- **1.0.1 UI fix:** the game's `UIJuice` module used to attach hover tilt, glint and click-squash scaling to WindUI buttons (toggles tilted off screen on hover and shrank on click). All WindUI buttons are now marked `NoJuice` + `NoTilt` before `UIJuice` can attach, existing `JuiceScale` / `JuiceGlint` artifacts are removed, and new elements are guarded automatically.
- Tested on **Project Frost** (free, https://projectfrost.live/) and **Volt** (paid, https://volt.rs).
- Free and open source under the **0BSD license** - copy, modify and reuse anything.
- **Use at your own risk. Not responsible for bans. For educational purposes and learning only.**
- Technical write-up from decompiling the game: [Snipe For Anime technical notes](/dev/decompiled/snipeforanime/).
