# Counter Duels with the hub script is honestly really fun

*Posted 2027-01-02 - a quick, not-so-serious post about why the Counter Duels script is a blast to use*

Okay, this one is not a deep technical post. It is just me saying it: **Counter Duels with the Lunarium script is really fun lmao.**

It started as a "can we even do silent aim in this game" experiment - Counter Duels parks enemy bodies underground, draws them through its `Bodies` module, and shoots through its own `Weapon.stepFire`. A few decompiles and a lot of live testing later, it turned into a full HvH-flavoured toolkit... and then we actually played with it.

> **Disclaimer:** Lunarium is for **educational purposes and learning only**. Use it at your own risk - we are not responsible for bans. Only use it on accounts you are willing to lose.

## Why it is so much fun

- **Silent aim feels illegal (in a good way).** You keep looking wherever you want, hold the trigger, and the game's own shots just happen to go to the enemy's head. You get the kill feed, the hitmarkers and the real gun audio - it just works.
- **The kill effects are pure serotonin.** Every elimination pops a **KILL** or **HEADSHOT** with the victim's name, a particle burst, shockwave rings and lightning bolts around the kill spot. It is over the top in the best way, and you can recolor it to whatever you like.
- **Night mode completely changes the vibe.** The maps are bright and blue by default; flipping on Night mode turns the whole thing into a moody dark-blue neon match. It restores the lighting cleanly when you turn it off, so it never feels like a one-way trip.
- **ESP with chams + floating particles looks cool.** Boxes, name tags with a dark backdrop, health bars, tracers, chams on the actual drawn enemy body, and sparkles orbiting around them. Half the fun is just customizing the colors in the Configs/Player ESP tabs.
- **Ranked bot duels finally work too.** Ranked fills empty slots with `TrainingBot` models under `Workspace.Arenas.<MatchId>`. Now the bots get ESP, silent aim, auto shoot and kill effects just like real players - farming ranked bots with the HvH preset is hilarious.
- **The presets make it a one-click thing.** HvH for full chaos (silent aim, visible-only auto shoot, spinbot, pitch down, third person), Semi Legit for silent aim + ESP without the loud stuff, Legit for a subtle 50px-FOV setup. Swap between them and the whole loadout changes instantly.
- **Spinbot + pitch down + third person = comedy.** Spinning wildly while your camera stays perfectly calm, walking around with counter-rotated movement so you don't freeze, and watching everyone miss you... it is peak HvH nonsense and it is great.

## Work in progress

It is still a work in progress - we keep tweaking the aim, anti-aim movement, auto shoot and visuals after every play session, so expect updates and new options. If you try it and something feels off, tell us on the [requests board](/board/) or just enjoy it as is.

Load it up:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

- Script: `games/counterduels.lua` (hub `hub.lua` detects Counter Duels automatically)
- Docs: [/counterduels/](/counterduels/)
- Build log: [/blog/counter-duels/](/blog/counter-duels/)
- Changelog: [/changelog/](/changelog/)
