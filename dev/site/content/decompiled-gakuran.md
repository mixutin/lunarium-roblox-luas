# Gakuran — technical notes

**Game:** Gakuran · **PlaceId:** `128736949265057` · Lunarium Gakuran hub 1.0.0 research notes.

These notes describe the combat model we observed and how the Gakuran script's automation is designed around it. They were written alongside the script for learning and documentation.

## Combat model

- **Victim-confirmed hits:** the victim's client scans `workspace.Hitboxes` itself and reports being hit; hit registration is not taken from the attacker's word alone.
- **Block validation:** the server validates blocks with `BlockAck` equal to the block token the client sent. A block only counts if the acknowledgement matches.
- **Attack lockout:** a `CombatActionToken` attribute increments on every accepted M1/M2. During the lockout (about **0.6 s**) block and evade actions are rejected. The script reads the token and waits for the lock to clear before trying to parry or evade.
- **Block cooldown:** **0.5 s** after `Deactivated` specified in `CombatRemoteLimits`.
- **Parry window:** **0.125 s**. Rage Parry can skip facing checks and treats only hard CC/parry/calm as unsafe to swing.
- **Evasive i-frames:** Evasive grants `IFRAMES` for **0.3 s** only when idle; it is rejected during attack lock or while blocking. Auto Evade therefore checks lock and block state and has a cooldown-fallback scheduled via `evadeAt`.
- **Rate limits:** `ServerMinInterval` and sustained-action tables live in `CombatRemoteLimits`.
- **M2:** the server sets an `M2Cooldown` attribute; Auto M2 uses a 0.5 s cadence and skips when the attribute is active.

## Automation design (Gakuran 1.0.0)

| Feature | How it works |
| --- | --- |
| ESP | Targets cached for 0.45 s, 15 Hz updates, nearest 12 cap, change-only `Drawing` writes, raycast visibility with a per-frame budget |
| Auto Parry | Starts blocking `parryLeadMs` (default 40 ms) before the hit lands, holds for lead + 90 ms, releases on parry broadcast, retries when on cooldown, reads local `Blocking` attribute and clears it |
| Rage Parry | Skips the facing check and only considers hard CC/parry/calm as unsafe |
| Hitbox Guard | Watches incoming hitboxes and reacts before hits register |
| Auto Evade | Uses `Evasive` when idle and safe; if locked, schedules a fallback evade as soon as the lock expires |
| Anti-stun | Clears `Stunned`, `CantAnything`, `Parried`, `Ragdoll`, `Guarantee…` etc. and restores `WalkSpeed = 16` and Humanoid state |
| Auto Attack (kill aura) | Sends M1 attempts only when the combat token lock is not active |
| Auto M2 | 0.5 s cadence, skipped while `M2Cooldown` is set |
| Target Rage orbit | 30 Hz CFrame writes around the target, auto-picks nearest player when no target is locked, removes your character from classroom seats first |
| Lock-on | Faces the target with hysteresis (only turns when facing dot < 0.995) |
| Retreat & Return | Teleports to last safe CFrame + 3 studs or + 400 into the sky and holds CFrame every frame (Anchored did not replicate after teleports); returns when HP% crosses the return threshold or max wait expires |
| Auto Revive | Calls `Remotes.Revive`, then `KnockedGiveUp` variants (no-arg, `0`, `(0.01, true)`), with the exact flow verified live where possible |
| Auto Equip | Equips the configured weapon when missing |
| Movement | WalkSpeed, JumpPower, InfiniteJump, Fly, Teleport to player |
| Presets | Legit (safe), Semi-legit, Rage, Rage parry, Panic — plus `getgenv().LunariumSpace.Preset("Rage parry")` |

## Performance notes

- Local frame rate measured 106–120 FPS with every feature enabled.
- Lag spikes also occurred with all features off; they traced to shared server / Wi-Fi streaming hitches (teleports force area streaming), not to the script.
- Cloudflare was not involved in gameplay.

## Using the script

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua"))()
```

See the [Gakuran script page](/gakuran/) for the feature overview. Use at your own risk; not responsible for bans; educational purposes only.
