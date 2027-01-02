# Drag a Zombie Home: pretty sure I got manually banned - will test private servers later

*Posted 2027-01-02 - quick update on the Drag a Zombie Home ban, and the plan to test on a private server if the game has them*

Small update on **Drag a Zombie Home**: the account I was using to live-test the script got banned while working on it, and honestly I'm **pretty sure it was a manual ban** - not an automatic anti-cheat detection.

Why I think it was manual:

- The script was only doing what the game's own client code does (calling the weapon modules, guard parry, dragging zombies) - nothing that should trip a simple client-side check.
- The ban landed right in the middle of a play-testing session, after a long run of automated fighting, penning and collecting - the kind of pattern a moderator reviewing reports or server logs would spot.
- No warning, no kick message with a detection reason, just a straight ban.

I don't have proof either way, so I'm not going to claim it was 100% manual - that's just what it looks like from the outside.

## What happens now

I'm **not testing on the main account again**. The plan is to check later whether Drag a Zombie Home **supports private servers**:

- If it does, all further testing will happen in a private server (just me + the script), which is safer for everyone involved and doesn't bother real players.
- If it doesn't, live testing stays paused for this game. The script is already published, so nothing is being taken down - I just won't be running it in public servers to test changes.

The script itself is unchanged and stays available:

- Hub: `hub.lua` version **1.9.0**, `PlaceId 110301899020581` -> `games/dragazombie.lua`
- Docs page: [/dragazombie/](/dragazombie/)
- Build log: [/blog/drag-a-zombie-home/](/blog/drag-a-zombie-home/)
- Changelog: [/changelog/](/changelog/)

I'll post an update once I've checked private server support.

> **Disclaimer:** Lunarium is for **educational purposes and learning only**. Use it at your own risk - we are not responsible for bans. Only use it on accounts you are willing to lose, and never on an account you care about.
