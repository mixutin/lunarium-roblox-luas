# Gakuran Script

**Free Lunarium hub script for Gakuran** — ESP, Auto Parry, Rage Parry, hitbox guard, Auto Evade, anti-stun, Auto Attack (kill aura), Auto M2, Target Rage orbit kill, lock-on, retreat & return, auto revive, movement tools and presets.

**PlaceId:** `128736949265057` · **Version:** 1.0.0 · **Menu key:** `RightShift`

## Load

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

Direct script: `games/gakuran.lua`.

## Features

- **ESP:** boxes, fill, names, distance, health bar, combat style, state tags, head dot, snapline, 3D highlight and enemy hitbox view; cached target refresh with visibility raycast budget and change-only overlay updates.
- **Auto Parry:** windup-timed perfect blocks (`parryLeadMs` default 40 ms; holds block for lead + 90 ms), releases when a parry is broadcast, retries on cooldown and tracks the local `Blocking` attribute.
- **Rage Parry:** skips the facing check and only treats hard CC/parry/calm as unsafe to swing.
- **Hitbox Guard & Auto Evade:** guards incoming hitboxes and evades with cooldown-fallback scheduling (`evadeAt`).
- **Anti-stun:** clears `Stunned`, `CantAnything`, `Parried`, `Ragdoll` and similar states and restores WalkSpeed 16 and Humanoid state.
- **Auto Attack (kill aura)** with lock-gated attempts, **Auto M2** (0.5 s cadence, skipped while `M2Cooldown` is active).
- **Target Rage orbit kill:** orbits the target at 30 Hz CFrame writes, auto-picks the nearest player when no target is selected and unseats from classroom seats.
- **Lock-on:** faces the target with hysteresis (`dot < 0.995` before turning).
- **Retreat & Return:** teleports to the last safe position +3 studs or +400 into the sky (per-frame CFrame hold instead of Anchored so it replicates) and returns when HP% recovers or after max wait.
- **Auto Revive:** calls the game's revive flow (`Revives.Revive` then `KnockedGiveUp` variants).
- **Auto Equip, Fly, WalkSpeed / JumpPower / Infinite Jump, Teleport to player.**
- **Presets:** Legit (safe), Semi-legit, Rage, Rage parry and Panic; also `getgenv().LunariumSpace.Preset("Rage parry")`.

## How Auto Parry works

The game uses victim-confirmed hits: the victim's client scans `workspace.Hitboxes` and reports hits. Block validation happens on the server (`BlockAck` equals the sent block token), and a `CombatActionToken` attribute increments on every accepted M1/M2. That starts an attack lockout of about 0.6 seconds during which block and evade are rejected, so the script checks that token before attempting to parry or evade.

- Block cooldown is 0.5 seconds after `Deactivated`.
- The parry window is 0.125 seconds, so Auto Parry starts holding block `parryLeadMs` before the incoming hit lands and releases after 90 ms.
- Evasive grants `IFRAMES` for 0.3 seconds only while idle (not during attack lock or block), which is why Auto Evade checks the lock state first.
- Server rate limits (`ServerMinInterval` and sustained tables) live in the game's `CombatRemoteLimits`.

## FAQ

### Is Gakuran free to copy?

Yes. The script and all of its features are open source under **0BSD** — copy them into your own projects with or without attribution.

### Why does my parry sometimes fail during spam?

The game rejects blocks and evades while the server-side attack lock (`CombatActionToken`) is active. The script waits for the lock to clear before retrying. Use Rage Parry if you want to ignore facing checks.

### Disclaimer

Use at your own risk — not responsible for bans. Educational purposes and learning only. See [Disclaimer](/disclaimer/).
