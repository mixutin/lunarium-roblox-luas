# Drag a Zombie Home: building the hub script until a ban interrupted testing

*Posted 2027-01-02 - how the Drag a Zombie Home script was researched, built and published, and why the work stopped with a ban*

We added a new game to the Lunarium hub: **Drag a Zombie Home** (`PlaceId 110301899020581`). This post is the build log for that script - what it automates, how it was tested live - and the honest ending: **the testing account got banned while working on it, so development was interrupted there**. The script itself is already published in the hub.

> **Disclaimer:** Lunarium is for **educational purposes and learning only**. Use it at your own risk - we are not responsible for bans. Only use it on accounts you are willing to lose, and never on an account you care about.

## What the script does

- **Zombie ESP** with kind, level, money per second and distance, coloured by the game's own danger rating (green = safe, yellow = medium, red = deadly).
- **Safe Auto Fight**: flies to zombies that are safe to beat (`Progress.danger == 1`), prefers the highest $/s, and by default only fights Walker and Runner zombies so heavy and special attacks (Tank, Bruiser, Spewer, Jumper, Splitter, Trapper, SuperSense) never catch you off guard.
- **Guard parry and critical finishers**: watches the zombie's `LockAt` hit timer and raises the game's own guard just before the hit lands, then triggers the critical finisher through the game's own weapon module.
- **Weapon abilities**: casts unlocked weapon skills (for Knuckles: Spinning Kick, Leaping Kicks, Suplex, Rising Kick) while the target is staggered.
- **Drag zombies home**: grabs KO'd zombies through the same action the game uses and carries them to the pen.
- **Smart pen replacement**: when the pen is full, compares the new zombie with the lowest income penned zombie, sells the worst one to free a slot and pens the new one - but only if the new one is better.
- **Auto collect money**: income accumulates on the base coin pad (`CoinFace`), so the script teleports to the pad to collect it after every delivery and every few seconds while idle.
- **Automatic upgrades**: buys pen slots, weapon skill tiers and optionally the next money weapon whenever it can afford them.
- **Heart auto-click**: during the knocked death minigame it taps every heart that appears and revives automatically.
- **Full AFK Loop**: fight, drag home, collect, sell and repeat.

## How it was built

The game's client scripts were dumped and decompiled, then the important behaviours were probed live with Volt. A few things were very different from what the first draft assumed:

- Zombies have infinite Humanoid health. You beat them by breaking their posture, parrying their attacks or clashing with them until they become `open`, then landing a critical finisher to knock them out (`ko`, `down`, `crawl`).
- Parrying is timed against the zombie's `LockAt` server-time attribute - raise the guard about 0.2 seconds before the hit lands and the zombie opens up with zero damage taken.
- The most reliable way to fight was to stop hand-rolling remote timings and instead call the game's own weapon modules (`GameClient.Knuckles`, `Axe`, ...: `moves.m1()`, `moves[skillId]()`, `guard(true/false)`), so hit detection, combos, crits and ability follow-ups run on the game's real code.
- Penning happens automatically when a dragged zombie is brought to the pen with a free slot. Selling uses `Remotes.Pen "handIn"`.
- Money does not tick into your balance by itself - it collects on the base coin pad. Finding that pad and standing on it made auto collect possible.
- The death minigame hearts can be tapped through the game's own `HeartLook.touched` handler, which revived the test account in about one second.

Live testing confirmed the full loop: kill a safe zombie with no damage taken, grab it, carry it to the pen, replace a worse penned zombie when the pen is full, collect the money from the coin pad, buy pen slots and weapon skills automatically, and auto-revive when knocked.

## The ban

Partway through testing, the Roblox account used for the live tests was **banned**. Work on Drag a Zombie Home stopped at that point - no further live testing was done on the banned account, and the session was shut down.

The script was already finished and published before that happened, so it stays available:

- Hub: `hub.lua` version **1.9.0**, `PlaceId 110301899020581` -> `games/dragazombie.lua`
- Docs page: [/dragazombie/](/dragazombie/)
- Changelog: 2027-01-02 entry in [/changelog/](/changelog/)

Use it at your own risk. If you are going to try it, read the safety notes on the script page first: keep **Max danger** at 1, keep **Only Walker and Runner** on, and keep the **Retreat below HP %** and **Heart auto-click** safety options enabled.
