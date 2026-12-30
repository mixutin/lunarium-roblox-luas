# Decompiled game docs — markdown template

Use this structure for every game researched. Publish on the docs site and in `dev/docs/decompiled/`. Keep raw decompiled source out of public docs.

```markdown
# <Game> — technical notes

**Game:** <Name> · **PlaceId:** `<id>` · **Version observed:** <date>

These notes come from live module inspection, client script dumps/decompilation and live probes. They are published for educational purposes and learning only.

## Remote interfaces

| Remote | Kind | Payload / usage |
| --- | --- | --- |
| `Name` | RemoteEvent / RemoteFunction | `FireServer(...)` / `InvokeServer(...)` → result shape; validation notes |

## Result payloads

Observed fields with an example:

```text
caught = true
speciesId = "Chicken"
rarity = "Epic"
income = 52
...
```

Failure shape: `{ caught = false, reason = "TooSoon" }`.

## Core mechanics

- Formulas, state machines, timings and cooldowns measured live (not guessed).
- Where the authoritative state lives (attributes, folders, data snapshot, config modules).

## Config data summary

- Replicated modules used (`require(...)`), counts, sample rows, costs/rewards, limits.

## How the Lunarium script uses this

- Direct protocol details, adaptive delays, safety guards, what was verified live.

## Safety / ethics

Educational purposes only; do not redistribute game source; use at your own risk.
```

## What to include

- Exact **names**, **types**, **argument shapes**, and **field names** from real observations.
- Real example payloads (trimmed) and real response reasons (`TooSoon`, `BackpackFull`, `NotEnoughMoney`, ...).
- Numbers: cooldowns, ranges, costs, XP rewards, multipliers, probabilities.
- How you verified each claim (probe number / live test summary).

## What to leave out

- Full decompiled files, large translated functions, or private/account data.
- Unverified guesses — mark uncertain things as "not verified" or leave them out.
- Internal game security/LiveOps secrets that are not needed for interoperable docs.

## Docs-site integration (Lunarium)

1. Add markdown under `dev/site/content/` (e.g. `decompiled-<game>.md`) and register the page in `dev/site/build_docs.mjs`.
2. Copy markdown to `dev/docs/decompiled/<game>.md`.
3. Run `node dev/site/build_docs.mjs`, commit and push; GitHub Pages rebuilds automatically.
