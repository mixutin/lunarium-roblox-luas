# Counter Duels: building an HvH-style hub script (work in progress)

*Posted 2027-01-02 - build log for the Counter Duels script: ESP on parked bodies, silent aim, recoil control, spinbot anti-aim, night mode, kill effects and the HvH / Semi Legit / Legit presets - still a work in progress*

We added **Counter Duels** (`PlaceId 132370404543881`) to the Lunarium hub. It is a first-person tactical shooter, so the goal was an HvH-style toolkit: Player ESP, silent aim, recoil control, third person, spinbot and pitch-down anti-aim, plus the visual extras (custom colours, chams, floating particles, night mode and kill effects).

> **This script is a work in progress.** It is live in the hub and works in real matches, but it is still being tuned: defaults, hooks, aim distances and payload details can change between versions, and some features (like the anti-aim and movement code) are being refined as we play-test. Feedback and bug reports are welcome on the [requests board](/board/).
>
> **Disclaimer:** Lunarium is for **educational purposes and learning only**. Use it at your own risk - we are not responsible for bans. Only use it on accounts you are willing to lose.

## Why Counter Duels was interesting to research

This game does a few things that break naive ESP and aimbots:

- **Enemies are not where their character models are.** Remote characters are "parked" underground (`Parked = true`); the game draws their real bodies through `ReplicatedStorage.Counterstrafe.Bodies` (`Bodies.where(character)` and `Bodies.drawn(character)`). ESP has to project the drawn body's transform, and chams have to be parented to the drawn model (`Workspace.Camera.<player>`), not the parked character.
- **Shots go through the game's own weapon module.** `CounterstrafeClient.Weapon.stepFire(focus, lookVector)` runs every frame and fires `Remotes.Fire` with the look vector. Silent aim wraps `stepFire` and replaces that vector with the direction to the enemy, so recoil, spread, ammo and timing still run on the real game code.
- **Movement commands carry aim yaw and pitch.** `CounterstrafeClient.Movement.step(dt, yaw, frozen)` pushes the yaw into `MotionInput` and `DuelMotion.step` builds the movement vector from it - which is exactly what makes spinbot anti-aim possible, and also what breaks your movement if you only replace the yaw.

## What the script does today (v1.3.0)

- **Player ESP** with boxes, box fill, name tags (colour + dark backdrop), distance, health bar, head dot, tracers and 3D highlight chams, all with colour pickers, plus **floating particles** orbiting enemy boxes.
- **Silent aim** with an FOV circle (Head / Torso / Closest), max distance slider and optional visibility raycast.
- **Auto shoot (visible only)**: fires only when an enemy is actually visible inside the auto shoot circle, using a line-of-sight raycast, so it never shoots walls.
- **Recoil control**: No recoil (steady view) wraps `Weapon.getRecoil` / `contactRoll`; Recoil compensation pre-compensates redirected shots for the recoil pattern.
- **Third person camera**, **spinbot** and **pitch down** anti-aim.
- **No flash**, **night mode** (dark blue lighting + colour correction, restored on unload) and **kill effects** (KILL / HEADSHOT text, burst, shockwave rings and lightning read from the game's `Remotes.Kill` event).
- **Presets** in the new **Configs** tab:
  - **HvH** - the full rage setup (ESP, silent aim FOV 260, visible auto shoot, recoil control, third person, spinbot, pitch down, no flash).
  - **Semi Legit** - silent aim + ESP without the loud stuff (FOV 120, 400 studs, visibility check, no FOV circle, no auto shoot/spinbot/pitch down).
  - **Legit** - subtle setup (small 50px silent aim, minimal ESP, recoil control, no flash, kill effects).

## Bugs found while play-testing (the honest part)

- **Silent aim did nothing at first.** The wrapper checked `type(lookVector) == "Vector3"`, but in this Luau runtime `type()` on a Vector3 returns `"vector"` - the check was always false. Switching to `typeof(lookVector) == "Vector3"` got shots redirecting to the enemy.
- **Max distance was the "silent aim is broken" bug.** A distance slider lower than the enemy's actual distance simply finds no target. Worth knowing: if aim does nothing, raise max distance.
- **ESP "stopped working" after a round.** Enemies only count when the game actually draws their body (`Bodies.where` is non-nil) - between rounds and in the lobby there is nothing to draw.
- **Spinbot + pitch down froze movement.** Movement input is sampled slightly after the frame that pushed the yaw, so counter-rotating W/A/S/D with the current yaw was off by up to 90 degrees while spinning. Keeping a queue pairing each spin yaw with the camera yaw it replaced fixed the counter-rotation.
- **Chams highlighted the underground parked body.** Parenting the `Highlight` to `Bodies.drawn(character)` made chams appear on the body you actually see.
- **Ranked matches had no enemies to draw.** Ranked fills empty slots with `TrainingBot` models parented under `Workspace.Arenas.<MatchId>` (not `Workspace.Camera.<player>`), and the game's own client simply treats any `TrainingBot` in the arena whose `BotTeam` differs from yours as hostile. The enemy list now picks those bots up too (with their `BotNames` / `BotFaces` name), so ESP, silent aim and kill effects work in ranked bot duels.

## Still work in progress

This is not a finished cheat: it is a living script that gets tuned after every play session. Expect changes to aim defaults, anti-aim behaviour, auto shoot timing and more visual options (name tag styles, particle presets, extra kill effect styles) as we keep testing. The hub script, docs page and this post will be updated as it evolves.

- Script: `games/counterduels.lua` (hub `hub.lua` detects Counter Duels automatically)
- Docs: [/counterduels/](/counterduels/)
- Changelog: [/changelog/](/changelog/)
- Requests: [/board/](/board/)
