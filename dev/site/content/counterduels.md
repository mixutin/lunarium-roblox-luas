# Counter Duels Script

**Free Lunarium hub script for Counter Duels** - Player ESP, silent aim with FOV circle, visibility-gated auto shoot, recoil control, third person camera, spinbot, pitch down anti-aim, no flash and a one-click **HvH Preset**.

**PlaceId:** `132370404543881` | **Version:** 1.1.0 | **Menu key:** `RightShift`

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

The hub detects Counter Duels and loads the script automatically. You can also run `games/counterduels.lua` directly.

## What it does

- **Player ESP:** 2D boxes around every enemy in your match (uses the game's own enemy list and its drawn player bodies), optional box fill, name, distance, vertical health bar, head marker, tracer lines and 3D highlight chams.
- **Silent aim (aimbot):** your shots are redirected to the best enemy inside an FOV circle around the middle of the screen while your camera stays exactly where you look. Choose **Head**, **Torso** or **Closest** point to your crosshair, set the FOV radius and max distance, and optionally require line of sight (walls and smoke block the shot).
- **FOV circle:** draws the aimbot area around the centre of the screen.
- **Auto shoot (visible only):** fires automatically when a **visible** enemy is inside the red auto shoot circle. It always runs a line of sight check from your camera to the enemy hit point, so it never fires through walls, crates or other cover - it only shoots when the enemy is actually in view. Adjustable FOV radius and max distance, with its own circle on screen.
- **HvH Preset:** one button on the Overview tab turns on the full HvH setup: ESP (box, name, distance, health, head dot, chams), silent aim (FOV 260, max distance 500, Head, visibility check, FOV circle), auto shoot when visible (FOV 140, max distance 450), recoil control (no recoil + recoil compensation), third person, spinbot (720 deg/s), pitch down anti-aim and no flash.
- **Recoil control:** *No recoil (steady view)* stops the camera from kicking up while spraying, and *Recoil compensation* pre-compensates redirected shots for the game's recoil pattern so they still land while spraying.
- **Third person:** moves the camera behind your character while the game is in first person, with an adjustable camera distance and a wall check so the camera does not clip through walls.
- **Anti-aim (HvH):** **Spinbot** spins your character's yaw rapidly (the server sees the spin while your own camera stays normal), with adjustable spin speed. Your W/A/S/D movement input is counter-rotated while spinning, so you keep moving in the direction you are holding instead of spinning in place. **Pitch down** forces your character's aim pitch straight down.
- **No flash:** hides the flashbang whiteout on your screen.
- **Notifications, config save/load/reset and unload** in Settings, plus one-click **HvH Preset**, **Start Aimbot** and **Panic stop** buttons on the Overview tab.

## Menu tabs

| Tab | What is inside |
| --- | --- |
| **Overview** | HvH Preset, Start Aimbot and Panic stop buttons, live status and session stats (phase, weapon, shots, redirected shots, auto shoot bursts, ESP targets) |
| **Player ESP** | Player ESP toggle, box, box fill, name, distance, health bar, head marker, tracer, 3D highlight chams, max distance and text size |
| **Aimbot** | Silent aim toggle, FOV radius, max distance, hit part (Head / Torso / Closest), visibility check, FOV circle, status; Auto Shoot section (Auto shoot when visible, FOV radius, max distance, circle, status); Recoil Control section (No recoil, Recoil compensation) |
| **Extras** | Third person + camera distance, Anti-Aim (HvH) section: Spinbot + spin speed, Pitch down; Visuals: No flash |
| **Settings** | Notifications, config save/reload/reset, Unload |

## How it works

- **Silent aim:** the game's client weapon module (`PlayerScripts.CounterstrafeClient.Weapon`) calls `Weapon.stepFire(focus, lookVector)` every frame and sends `Remotes.Fire` with `origin` and `aim`. The script wraps `stepFire` on that module table: when silent aim is on it finds the best enemy near the centre of the screen and replaces the `lookVector` argument with the direction to the chosen hit point. The game's own recoil, spread, ammo, timing and network code still run normally, so the shot is a real shot from the game - it just points at the enemy instead of where you were looking.
- **Enemy positions:** Counter Duels parks remote characters underground and draws their real bodies through its `Bodies` module (`Bodies.where(character)` returns the drawn body's root CFrame). ESP and the aimbot use that visual CFrame (the same way the game's own `AimAssist` does), so boxes and shots line up with the enemy you actually see. Enemies hidden by the game's body culling have no drawn body and are ignored.
- **Hit point:** Head uses the drawn body's head position, Torso uses its upper torso position, Closest picks whichever of head / torso / root is nearest the crosshair.
- **Recoil control:** `Weapon.getRecoil()` drives the camera kick in `viewFrom`; the script records the current recoil each frame and returns `0, 0` when No recoil is on (also zeroing `Weapon.contactRoll()`). Recoil compensation subtracts the same recoil offset from the redirected aim vector using the game's pitch/yaw convention (`asin` pitch and `atan2` yaw).
- **Auto shoot:** every tick the script looks for an enemy inside the auto shoot circle with `findAimTarget(..., true)` - the visibility flag forces a `Workspace:Raycast` line of sight from your camera to the chosen hit point (the local character, the target character and the camera are excluded from the ray). When a visible enemy is found it presses the game's own trigger (`Weapon.setTrigger`) - held for automatic weapons (AK-47, M4A1) and pulsed at the weapon's fire interval for semi-automatic ones (Deagle, USP). No target in sight means the trigger is released immediately, so it never fires at walls.
- **Movement while spinning:** the game builds movement direction as `CFrame.Angles(0, yaw, 0):VectorToWorldSpace(Vector3.new(x, 0, z))` where `yaw` is the aim yaw sent in each movement command. Because Spinbot replaces that yaw, the script wraps `Counterstrafe.MotionInput.consume` and rotates the `x, z` movement input by the negative spin offset, so the world-space movement vector is identical to what you are holding and you keep moving normally while the character spins.
- **Third person:** a RenderStep binding at camera priority + 2 runs right after the game's camera update and places the camera behind the player's view position along the current look direction, pulled in by a raycast if a wall is behind you.
- **Anti-aim:** the game's client calls `Movement.step(dt, yaw, frozen)` every frame on the `CounterstrafeClient.Movement` module and sends yaw and pitch to the server in its movement commands. The script wraps `Movement.step`: Spinbot replaces the yaw argument with a continuously rotating angle (so the character and server see the spin while the camera stays at your real look direction), and Pitch down overrides `Movement.pitch` to -89 before the step so commands carry a straight-down pitch.
- **Config:** inactive settings are saved through WindUI's config manager (`lunarium/config/counterduels.json`). Active toggles (Silent aim, Spinbot, Pitch down) are never saved and never auto-start from config.
