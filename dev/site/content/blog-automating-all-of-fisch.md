# Automating all of Fisch so I never have to play to get good

*Posted 2027-01-01 - a progress log on the goal of automating the entire Fisch grind*

I'm trying to automate basically the **entirety of Fisch** - not just one money glitch or one quest, but every grind that stands between a fresh account and an account that has all the good rods, money, levels, bestiary and quest rewards. The goal is simple: open the Lunarium hub, AFK, and come back to an account that got good without me playing the game.

This post is an honest progress log for that goal: what the hub already automates, what just worked live, what is still missing, and where it is going next.

> **Disclaimer:** Lunarium is for **educational purposes and learning only**. Use it at your own risk - we are not responsible for bans. Only use it on accounts you can afford to lose.

## The goal: "play" without playing

Fisch is a progression game built out of time gates:

- **Money** from selling fish, crates and relics
- **Levels** from XP, which gate rods, areas and quests
- **Rods** from quests, secrets, events and RNG drops
- **Bestiary** entries and rare catches
- **Enchanting** on the Keepers Altar, plus the Keeper Warden quest chain
- **Weather and events** that only show up for a few minutes at a time
- **Daily and weekly** shops, totems and timed quests

Most of that is just repeating the same clicks for hours. That is exactly what a hub is for. The long-term plan is for each of those columns to be handled by automation in the **Fisch** script: turn it on, let it work, and step in only when a one-off puzzle or boss needs a human.

## What already runs by itself

The Fisch hub already covers a good chunk of the core loop:

- **Auto Fish Blatant** - perfect casts, instant shake, auto catch and loot, with Auto Sell and a money HUD.
- **Money Farm** - an AFK money loop around Moosewood that fishes, sells and restocks without input.
- **Nuke minigame** - the math and automation for the money nuke.
- **Rod of the Forgotten Fang** - the quest chain is walked automatically.
- **New Years 2027** - the seasonal Boomer quest, Tube Hunt and New Year Nessie helpers (temporary, removed after the event ends on January 9, 2027 at 17:00 UTC).

## The live test: The True Tryhard and the Keepers Altar

The biggest test right now is **RoRed's Tryhard Rod questline**, because it is not one grind - it is five different systems chained together:

1. **Parts 1 and 2** - 10 perfect catches, then 25 perfect casts + catches, both with the **Flimsy Rod**. The hub talks to RoRed, accepts each part, fishes at a saved spot with Auto Fish Blatant and hands them in automatically. Both parts are **done** on the live account.
2. **Keeper Warden chain** - the Cosmic pillar on the Keepers Altar only wakes up at **Keeper Level 2**, so the auto also runs the "Keepers Guidance" quests: talks to the five miners in the Enchanted Crevice, catches 5 crevice fish from a safe floor spot, hands in, and accepts First Ritual.
3. **First Ritual** - this was the step that needed the most research. The ritual is not a normal enchant roll: you offer another relic on a pillar, hold a **Sovereign Relic**, stand at the altar during **Night + Power Burst**, and complete the ritual. The auto now does exactly that on a spare rod (the ritual turns that rod Keeperbound, so the Flimsy Rod stays normal), then hands it in for **Keeper Level 2**. That worked live - Keeper level went from 1 to 2.
4. **Hasty + Tryhard enchanting** - the auto offers Enchant Relics to the raised pillar, holds a relic, calls `EnchantAltar/Interact` and rolls until the Flimsy Rod has primary **Hasty**. As soon as Hasty appears it stops rolling primary enchants. It then offers Enchant + Cosmic relics and rolls Cosmic relics until the secondary is **Tryhard** (1 of 7 Cosmic enchants).
5. **Megalodon Hunt** - with Hasty + Tryhard on the Flimsy Rod, it equips **Tryhard Worm** bait, uses a **Megalodon Hunt Totem** at a saved spot behind Ancient Isle when needed and fishes the red hunt pool until the Megalodon is caught, then turns in to RoRed for the **Tryhard Rod**.

Two parts of that pipeline have already been automated and verified live: the Parts 1-2 streaks, and the Keeper Warden chain + First Ritual. The Hasty and Cosmic rolls are running now during Power Bursts.

## What is watching it

An AFK automation is only useful if someone notices when it gets stuck. For the Tryhard run we added two layers:

- An **in-client watcher** that logs every enchant change, Power Burst, Keeper level, hub stop, Hasty reroll, zone ping-pong or death to the executor's log every few seconds.
- **Scheduled check-ins** that read those logs and the live account state during bursts, so any stuck state can be fixed and the hub reloaded without waiting for a human to notice.

While building this we also fixed two very "AFK" bugs: the auto was bouncing between the Enchanted Crevice and the altar while waiting for a burst, and it was building burst chance with the Flimsy Rod instead of a strong rod. Now it fishes the crevice with Seraphic Rod (or the rod you started with), and switches back to Flimsy only when the altar actually needs it.

## What is still on the list

The truthful answer is that Fisch is not fully automated yet. Still on the roadmap:

- **Onirifalx** - Nick's Charred Boot (Zeus Rod thunderstorm), Wrath Scylla including the chessboard statue puzzle and Scylla boss fight, and a Shiny + Sparkling + Wrath Floppy.
- **Ruinous Oath** and **Verdant Oath** - the other planned rods in the Rods tab.
- **Bestiary completion** and rare-catch targeting - making the hub choose spots, bait and rods per fish instead of a single general fishing loop.
- **More Keeper altitude** - more pillars, Keeperbound rods and higher Keeper levels.
- **Events and weather** - automatically reacting to weather, seasonal quests and limited shops.
- **One-tap "do everything" mode** - a single start that decides what to grind next based on your account.

## The end game

The idea is that you load the hub, hit one button, and Fisch plays itself: quests accepted, spots chosen, rods enchanted, hunts started, fish sold, money and levels going up while you are doing something else. Everything will stay open source under the 0BSD license, with the research notes and decompiled-game docs published alongside it.

If you want to follow the progress, the [Fisch docs](/fisch/) and [changelog](/changelog/) are updated every time a new piece lands. If you want to try the current build, use it at your own risk and remember it is for learning only.
