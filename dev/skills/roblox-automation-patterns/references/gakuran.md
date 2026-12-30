# Gakuran — combat automation recipe

Game: **Gakuran** · PlaceId `128736949265057` · Lunarium script `games/gakuran.lua` v1.0.0

## Combat model findings

- **Victim-confirmed hits:** the victim's client scans `workspace.Hitboxes` and reports hits; blocking is validated server-side.
- **Block validation:** client sends a block token; server replies `BlockAck` matching the sent token; only matching acks count.
- **Attack lockout:** `CombatActionToken` attribute increments on every accepted M1/M2; block/evade are rejected during the lockout (~0.6s). Always check the token/lock before parry/evade.
- **Block cooldown:** 0.5s after `Deactivated`.
- **Parry window:** 0.125s.
- **Evasive i-frames:** `IFRAMES` for 0.3s, granted only when idle (rejected during attack lock or while blocking).
- **M2 cooldown:** server sets `M2Cooldown` attribute.
- **Rate limits:** `ServerMinInterval` + sustained tables in `CombatRemoteLimits`.

## Automation design

| Feature | Implementation |
| --- | --- |
| ESP | Targets cached 0.45s, 15Hz nearest-12 cap, change-only `Drawing` writes, raycast visibility with per-frame budget |
| Auto Parry | Holds block from `parryLeadMs` (default 40ms) before the hit, releases after parry broadcast; unblocks after lead+90ms; retries on cooldown; clears local `Blocking` attribute |
| Rage Parry | Skips facing check; `safeToSwing` treats only hard CC/parry/calm as unsafe |
| Hitbox Guard | Watches incoming hitboxes and reacts before hits register |
| Auto Evade | Uses Evasive when idle/safe; if locked, schedules fallback with `evadeAt` when the lock expires |
| Anti-stun | Clears `Stunned`, `CantAnything`, `Parried`, `Ragdoll`, `Guarantee…`; restores WalkSpeed 16 and Humanoid state |
| Auto Attack | Kill aura; sends M1 attempts only when lock is free |
| Auto M2 | 0.5s cadence; skipped while `M2Cooldown` is active |
| Target Rage orbit | 30Hz CFrame writes around target; auto-picks nearest player if no target; unseats from classroom seat; restore/safe exit |
| Lock-on | Face target with hysteresis (`dot < 0.995` before turning) |
| Retreat & Return | Teleports to last safe CFrame +3 studs or +400 sky; holds CFrame each frame (Anchored stopped replicating after teleport); returns at HP% threshold or max wait |
| Auto Revive | `Remotes.Revive`, then `KnockedGiveUp` (no-arg, 0, `(0.01, true)` variants) |
| Auto Equip | Equips configured weapon when missing |
| Movement | WalkSpeed, JumpPower, InfiniteJump, Fly, Teleport to player |
| Presets | Legit, Semi-legit, Rage, Rage parry, Panic; API `getgenv().LunariumSpace.Preset("Rage parry")` |

## Performance notes

- 106–120 FPS locally with all features enabled.
- Lag spikes also occurred with features off, caused by shared server / Wi-Fi streaming hitches (teleports force area streaming), not the script.
- Guard per-frame drawing updates with change checks; cache string formatting where possible.

## General lessons

- Timings and locks matter more than raw feature lists: reading `CombatActionToken` and `BlockAck` prevents wasted actions from being rejected.
- Prefer deterministic reaction timing (lead ms before incoming hit) over spam clicking.
- When testing state that moves the character (orbit/retreat), verify CFrame replication rather than assuming `Anchored` works.
