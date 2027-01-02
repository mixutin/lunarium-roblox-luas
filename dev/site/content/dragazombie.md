# Drag a Zombie Home Script

**Free Lunarium hub script for Drag a Zombie Home** - Zombie ESP, Auto Fight (guard-parry, weapon abilities, crit finishers, fly to safe zombies, drag KO'd zombies home), Pen & Sell with smart replacement, auto collect money, automatic upgrades, heart auto-click for the death minigame and a full AFK loop.

**PlaceId:** `110301899020581` | **Version:** 1.0.0 | **Menu key:** `RightShift`

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

The hub detects Drag a Zombie Home and loads the script automatically. You can also run `games/dragazombie.lua` directly.

## What it does

- **Zombie ESP:** highlights every zombie with a label showing kind, level, money per second and distance. Colours follow the game's danger rating: **green = safe** (danger 1), **yellow = medium**, **red = deadly**. Pens can be hidden and the ESP can show safe zombies only.
- **Auto Fight (safe by default):** only picks zombies that are safe to fight (`Progress.danger == 1`), prefers the highest money per second, and by default only fights **Walker and Runner** zombies (Tank, Bruiser, Spewer, Jumper, Splitter, Trapper and SuperSense are skipped so special attacks never catch you off guard). Targets are also skipped if a deadly zombie is close by.
- **Guard & Parry:** watches the zombie's `LockAt` hit timer and raises the game's own guard just before the hit lands. A perfect parry makes the zombie `open` (parried) with zero damage taken, then the script uses the game's own critical finisher (`critStart` -> grab -> hits -> release) to knock it out.
- **Weapon abilities:** drives your equipped weapon's real module (`GameClient.Knuckles`, `Axe`, etc.) and casts your unlocked skills (Spinning Kick, Leaping Kicks, Suplex, Rising Kick for Knuckles) when the zombie is staggered, so you never get locked into an animation while an attack is incoming.
- **Never dies (built-in safety):** HP is watched every tick. Below the **Retreat below HP %** slider the script stops fighting, teleports to your pen to heal out of combat and only resumes above the **Resume at HP %** slider. If you do get knocked, the **Heart auto-click** revives you in the death minigame by tapping every heart the instant it appears.
- **Drag zombies home:** after a KO, waits for the grab window, grabs the zombie with the same action the game uses (`LetGo "grab"`), carries it to your pen and lets the pen take it automatically.
- **Smart pen replacement:** when the pen is full, the script compares the zombie it just caught with your **lowest income penned zombie**. If the new one is better it teleports to the worst zombie, sells it (freeing a slot) and pens the new one. If the new one is not better it is left alone and the script only hunts for zombies that beat your worst penned zombie. Your money per second keeps going up as you play.
- **Auto collect money:** income accumulates on your base coin pad (`CoinFace`). The script teleports to the pad to collect it after every pen delivery and every **Collect every** seconds while idle.
- **Automatic upgrades:** buys the next **pen slot** (`Remotes.Pen "buySlot"`) whenever you can afford it (more slots = more money per second), the next **weapon skill** for your best weapon (`Remotes.Shop "skill"`), and optionally the next money weapon (Dagger, Greatsword) with the **Auto buy next weapon** toggle.
- **Pen & Sell:** sells penned zombies under your **Sell income limit** automatically and auto equips your strongest owned weapon.
- **Full AFK Loop:** one toggle that fights, drags home, collects, sells, replaces and repeats forever with adjustable fight and sell phases.

## Menu tabs

| Tab | What is inside |
| --- | --- |
| **Overview** | Start/Stop Full AFK Loop buttons, live status and session stats (money, income, level, kills, penned, abilities cast) |
| **Zombie ESP** | Zombie ESP toggle, safe-only filter, show penned, level/income/distance label toggles, max distance slider, tracked counter |
| **Auto Fight** | Auto Fight toggle, Fly to zombies, Use weapon abilities, Drag KO zombies home, Only Walker and Runner, Avoid deadly neighbours, Max danger (1-3), Neighbour check radius, Retreat below HP %, Resume at HP %, Ability delay, Find target and fly once, status |
| **Pen & Sell** | Auto Pen & Sell toggle, Sell bad penned zombies, Replace worse zombies, Auto equip best weapon, Sell income limit, Sell bad zombies now, Set/Clear pen spot, pen status with full indicator and worst penned income |
| **Pen & Sell - Money & Upgrades** | Auto collect money, Collect every slider, Auto buy pen slots, Auto buy weapon skills, Auto buy next weapon, live "Next upgrade" costs |
| **AFK Loop** | Full AFK Loop toggle, fight phase length, sell phase length, status and cycle counter |
| **Settings** | Heart auto-click, notifications, config save/reload/reset, Unload |

## Safety rules

Use at your own risk. Not responsible for bans. Educational purposes only.

- Default **Max danger** is `1` (green zombies only). Raising it lets Auto Fight attack harder zombies.
- **Only Walker and Runner** is on by default. Heavy and special zombies have slams, leaps and ranged attacks that are not safe to parry with the basic guard, so they are skipped unless you turn this off.
- **Avoid deadly neighbours** refuses targets that have a deadly zombie within the neighbour radius.
- **Retreat below HP %** (default 50%) teleports home to heal; **Resume at HP %** (default 80%) waits for HP regeneration out of combat.
- **Heart auto-click** taps every heart target in the knocked death minigame and revives you automatically.

## How it works

- **Combat uses the game's own weapon modules.** The script requires `PlayerScripts.GameClient.<Weapon>` (the same module the game uses for your equipped tool) and calls its `moves.m1()`, `moves[skillId]()` and `guard(true/false)` functions. All hit detection, combo timing, critical finishers, grab hits and releases are therefore executed by the game's real code instead of guessed remote timings.
- **Parry timing:** the script reads the zombie's `LockAt` server-time attribute and raises the guard when the hit is about to land, then releases it after the parry. The game's guard parry opens the zombie (`State=open`, `OpenHow=parried`) so the module's critical attack triggers.
- **KO, grab, pen:** a KO zombie is grabbed with `Remotes.LetGo:FireServer("grab")` after its `GrabBy` attribute appears; the pen auto-accepts the zombie when the dragged zombie is brought to the pen centre (average position of your penned zombies) with a free slot.
- **Selling / replacing:** `Remotes.Pen:FireServer("handIn", zombie)` is used both for selling penned zombies and freeing a slot when replacing a worse zombie. The server requires you to be close to that zombie, so the script teleports to the worst penned zombie first.
- **Money collection:** the base `CoinFace` part (tag `CampCoins`) is the collection pad - standing on it collects accumulated income. The script finds the pad that belongs to your plot base (`World.Camp.Bases.Base<Plot>`).
- **Upgrades:** pen slots use `Remotes.Pen "buySlot"` and prices from `Economy.penPrice(SlotsLevel)`; weapon skills use `Remotes.Shop:InvokeServer("skill", weaponId)` with prices from `Economy.skillPrice`; weapons use `Remotes.Shop:InvokeServer("weapon", weaponId)` with `Economy.weaponPrice`.
- **Heart minigame:** requires the game's `GameClient.HeartLook` module; the script calls `HeartLook.touched(target)` for every active heart target, which is the same handler the game uses for mouse clicks.
- **Config:** inactive settings are saved through WindUI's config manager (`lunarium/config/dragazombie.json`). Active toggles (Auto Fight, Auto Pen & Sell, Full AFK Loop) are never saved and never auto-start from config.
