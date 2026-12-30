# Fisch hub — resume notes (paused 2026-12-30)

Hub file: `C:\Users\lollygags\Downloads\OJBS-OPENCODE\lunarium.space.luau` — **v1.5.0** (syntax-clean with luau-lsp).
Live client at pause: Volt client **8356** (user `0x11a7`, level 754, coins ≈ **7.44M C$**). Check `volt clients --json` for the current ID before running anything.

## What is done in the hub (v1.5.0)

### 1. Heaven's Rod automation (v1.3.0) — complete
- Blue/Green/Yellow (auto Avalanche Totem)/Red (Hiker #12 dialog, "Pay C$250,000.") → place 4 shards → wait `NorthFinalPuzzleDoor` → rope (hold E) → Heaven area → buy Heaven's Rod (800,000 C$) → verify via `SharedDataHelper.indexNewFormat(LocalPlayer, {"Rods", "Heaven's Rod"})`.
- Oxygen refills at nearest Refill Station when below 35%, before stops/failures, and on manual toggle-off.
- Rod already on account; starting it reports "Already owned".

### 2. Money Farm (new in v1.4.0/1.5.0) — mostly working
- New tab **Money Farm** (icon banknote) with toggles:
  - `moneyAutoSell` (default true) — auto-sells via `ReplicatedStorage.events.SellAll:InvokeServer()` (verified, works anywhere, returns true, respects favourites).
  - `moneyUseTotems` (default true) — Living Garden pops `Northstar Borealis Totem` + `Clearcast Totem` if in Backpack (see totem note below).
  - Method toggles: `moneyFarmLivingGarden` (method `living`), `moneyFarmCastaway` (`castaway`), `moneyFarmDepths` (`depths`). Enabling one starts farm + auto-sell; others turn off.
- Real stats paragraph + HUD detail: Earned C$, C$/hour (earned / session elapsed), sales, catches, avg/catch, last sale, session time, coins now. Earned is measured from actual coin ValueBase before/after each `SellAll`.
- HUD widened to 520×78 so the money detail line fits (`main` 424, `detail` 326); badge `MONEY` (green). STOP button stops Money Farm too.
- Auto Fish toggle stops Money Farm / Apollo when turned off; Auto Fish gets Blatant preset + cast delay 0.3 + auto-equip on while farming, restored on stop.
- `stopMoneyFarm` fires `RE/FishingRod/Reset` so switching mid-cast doesn't leave the rod stuck (bug found & fixed).
- API: `api.StartMoneyFarm(method)`, `api.StopMoneyFarm()`, `api.MoneyFarm`.

**Verified live:**
- **Living Garden** — stand `(-2346, -320, -2956)`, look `(-2346, -324.5, -2930)` (shore of pond just south of pond center). Casts accepted, bites ~5–6 s, Blatant instant catches, auto-sell works: e.g. Orchid Anglerfish +43,151, Petal Ray +53,114, Leafscale Lemon Shark, Bloomfish Turtle +3,786. ~100k C$ in first 45 s (rate display starts high because session is short; settles over time).
- **Castaway Cliffs** — stand `(601, 160, -1805)`, look `(601, 155, -1859)`. Works, catches & sells (but low-value fish in this pond: ~50–400 C$ each).
- **The Depths** — stand `(958, -739, 1370)`, look `(958, -750, 1442)`. Works, catches & sells (got Deep-sea Dragonfish 136 C$ — low value spot).
- **Removed:** Atlantean Storm (needs boat; open ocean → swimming blocks cast), Enchanted Crevice (teleport killed the player), Forsaken Shores & Grand Reef (casts accepted but no catches observed within 20 s; not reliable).

**Issues / next steps for Money Farm:**
- Totems: `popTotem` equips + `tool:Activate()` + VIM click; logs said "Northstar Borealis Totem not used", "Clearcast Totem not used". Screenshot showed floating text `It is already clear. (×2)` — Clearcast likely fired but wasn't consumed because weather was already clear. Northstar maybe already active or requires Fischmas weather; investigate tool consumption/messages later.
- Castaway/Depths payouts are low; consider replacing with better verified spots or keeping as options with real stats showing their rate.
- Rate is raw earned/elapsed so early values look inflated (e.g. 7–9M C$/hr after 20–45 s); optionally add rolling window or min-elapsed display.
- Player bait shown in game is `Coral [x182]`; no Ember Berries/Truffle Worm etc. owned. `RE/Bait/Equip` exists. `RE/BuyBait/Show` exists. `events.SellAll` is the sell remote (gamepass 901839344 only gates the UI "Sell" button, not the remote).
- Auto-sell sells everything not favourited (user inventory fish were sold for 609,874 C$ during testing).

### 3. Apollo's Song of Light (2nd floor / Apollo) — implemented in v1.5.0, NOT fully live-tested yet
New tab **Apollo** (icon sun), toggles `apolloAutoEnabled` (never auto-starts), `apolloAutoBuy` (default true), status paragraph, Refresh progress button. HUD badge `APOLLO`, STOP stops it. API: `api.StartApollo()`, `api.StopApollo()`, `api.RefreshApollo()`, `api.Apollo`.

Loop (`apolloLoop` in hub):
1. `sealBroken()` check → 2. teleport to Apollo center `(-8802,-2898,741)`, stand `(-8789,-2903,731)` facing pool center `(-8813,-2925,736)` → 3. solve instruments if needed → 4. align mirrors → 5. wait for Solar Chorus (`Workspace:GetAttribute("SolarChorusActive")` timestamp > tick()) or Helios hunt → during Solar Chorus stand on each `ApolloSolarTablet` (State < 2), fish with Blatant Auto Fish up to 20 s until `State >= 2`; when all 8 active fish at center to push Helios hunt; during hunt fish at hunt pos (heuristic) and Blatant `EndMinigame(true)` is expected to win the ApolloGodFight → wait `DivineSealsBroken.Apollo == true` → finish. `tryBuySunshot()` buys `interactables["Apollo's Sunshot"]` when spawned, bestiary 100% and coins ≥ 17.5M.

**Known bug to fix first on resume:** `sealBroken()` uses `Index({"DivineSealsBroken","Apollo"})` which errors ("DivineSealsBroken is not a table"). The correct path is inside WrathOfOlympus: **`{"WrathOfOlympus","DivineSealsBroken","Apollo"}`** (data tree: `WrathOfOlympus.DivineSealsBroken.Bellona = true`, Apollo appears once broken). `apolloProgressData()` `Index({"WrathOfOlympus","Apollo"})` works (InstrumentPuzzleCompleted).

**Live state reached at pause (already applied to account):**
- Instruments solved: order **Drum(3), Banjo(1), Saxophone(5), Cello(2), Harp(4)** = `RF/Apollo/Instrument:InvokeServer(id)` sequence `{3,1,5,2,4}` → last returns `complete`; flag `WrathOfOlympus.Apollo.InstrumentPuzzleCompleted = true`. (Wrong note: earlier probe reset the sequence by playing 2 twice; sequence must be replayed from start after any wrong id.)
- Mirrors aligned: `RF/Apollo/Mirror:InvokeServer(mirrorId, true)` for ids 1–5 returns `aligned` then `all_aligned`; subsequent calls return `already_aligned`. Mirror ids/attrs exist on tagged `ApolloMirror` models. (Client beam visuals don't attach when bypassing prompts; server state is aligned.)
- Solar Tablets: 2/8 already active (`State >= 2`) in live data; 6 remaining. Tagged `ApolloSolarTablet`, attrs `TabletId`, `State` (0/2).
- Divine Seal: still locked (`sealBroken` false); bestiary Apollo: **0/12**; Apollo's Sunshot not owned; coins ≈ 7.44M (needs 17.5M + 100% bestiary + rod spawn).
- SolarChorusActive attr last value `1798630051` (ended before event check ~1798636823) → check `> tick()`. No Helios hunt observed yet.
- Hub v1.5.0 was injected and `StartApollo()` run: it logged instruments done / mirrors already aligned → status **"Waiting for Solar Chorus"** at Apollo center. No event occurred during testing.

**Next steps for Apollo:**
1. Fix `sealBroken()` path and re-inject.
2. Live-test during a Solar Chorus: catch fish at a tablet → check tablet State flips to 2 (need event active; event triggers via server disturbance/fishing in Apollo, not forceable by totems; `debug_force_solarChorus` BindableEvent in `rs.events` does nothing from client).
3. Observe how the Helios Sunray hunt manifests (attribute name like `HeliosRayHuntActive`? zone part in `zones.fishing`? model under `map.WrathOfOlympus.Apollo`?) — `findHeliosHunt()` currently heuristically scans workspace attrs for `helios`/`sunray`, `zones.fishing` names, and direct children of `Apollo`. Hunt spawns via disturbance or catching 25 Legendary fish during Solar Chorus; lasts 15 min.
4. Verify catch of Helios Sunray: fish entry `library.fish["Helios Sunray"]` has `ClientFishingPassives.ApolloGodFight` config (MaxHealth 150, FightDuration 60, rays/strings, `IsGodFight=false` in base entry — server likely injects IsGodFight=true via `InjectedPassives`). Blatant `EndMinigame(true)` calls `BuildEndingData` → EndingData `{IsGodFight, GodName, EndingHealth}`; expected to win with 100% health but MUST be tested. If not, alternative: find active passive in `reel.ActivePassives` (ApolloGodFight) and keep `health` high / call `OnFightComplete()`.
5. Sunshot purchase: verify display spawns in PrizeRoom / `interactables["Apollo's Sunshot"]` after catching Helios with 8/8 tablets; requires Apollo bestiary 100% + 17.5M C$ (auto-buy is gated). Bestiary count helper scans `library.fish` entries with `From == "Apollo's Song of Light"` and checks `BestiaryReplicator.Data.Bestiary[name]`.
6. Note: fishing in Apollo outside light beams gives state 5 "waiting for bite" for 7+ s (lure -100%): at center `(-8789,-2903,731)` and at tablets casts accepted but slow; during Solar Chorus penalty is nullified. 16 static `Lightbeam` ceiling parts in Apollo at y ≈ -2700..-2800 (not moving in 12 s probe); XZ list in `apollo_ref/lightbeams.txt` / `apollo_ref/beams_dump.txt`.

## Useful game facts learned
- Coins: `require(rs.client.modules.legacyLocalPlayerData).fetch():FindFirstChild("Stats"):FindFirstChild("coins").Value`.
- Player data repl: `require(rs.client.legacyControllers.DataController).PlayerDataReplicator:Index({...})`; Bestiary at `dc.BestiaryReplicator.Data.Bestiary`; Inventory at `dc.InventoryReplicator.Data.Inventory` (1502 entries, `v.name` string).
- Rods owned (21): Abyssal Specter Rod, Avalanche Rod, Carbon Rod, Carrot Rod, Challenger's Rod, Cookie Caster, Fischer's Rod, Flimsy Rod, Fortune Rod, Heaven's Rod (Chaotic, 18 caught), Maelstrom (Immortal + Sea Prince, 914 caught), Miku's Melody, No-Life Rod, Plastic Rod, Poseidon Rod, Rapid Rod, Rod Of The Depths, Scurvy Rod, Stone Rod, Volcanic Rod, Zeus Rod. Only **Heaven's Rod** is a Tool in Backpack (state 1) normally; Auto Fish picks it via `LocalPlayer:GetAttribute("CurrentRod")`.
- Backpack totems owned: Sundial, Eclipse, Northstar Borealis, Mutation, Shiny, Sparkling, Clearcast (each ×1) + hunt totems etc. (see `%TEMP%\apollo_probe_gear.luau` output).
- Apollo's Sunshot: Price 17,500,000, LevelRequirement 350, `BestiaryRequirement = {Requirement = 100}` (Apollo bestiary), rod stays 5 min after spawn.
- Zone centers (zones.player): Living Garden (-2405,-254,-2953), Cryogenic Canal (19842,622,5647), Castaway Cliffs (460,236,-1939), Enchanted Crevice (780,-656,-436), The Depths (999,-748,1308), Forsaken Shores (-3016,395,1627), Grand Reef (-3618,268,502), Atlantean Storm (-3497,268,314).
- `SellAll` sold current fish for 609,874 C$; coins progression during session: 6,715,836 → 7,325,710 (sale) → 7,323,710 after death → 7,444,464 after Living Garden test session.

## Reference files
- Dev refs: `C:\Users\lollygags\AppData\Local\Volt\workspace\apollo_ref\` — `ApolloGodFight.lua`, `InstrumentController.lua`, `MirrorController.lua`, `SolarTabletController.lua`, `DivineSeal.lua`, `area_dump.txt`, `beams_dump.txt`, `lightbeams.txt`, `player_zones.txt`, `fishing_zones.txt`, `BackpackUI.lua`, `HuntNames.lua`, `localizedevents.lua`.
- Earlier Heaven's Rod refs: `...\Volt\workspace\fisch_ref\`.
- Temp test scripts: `%TEMP%\money_runner_living.luau`, `money_runner_next.luau`, `money_state.luau`, `stop_all_runner.luau`, `apollo_runner.luau`, `apollo_state.luau`, `apollo_ref` probes, `lg_shore_test.luau`, `shore_test_all.luau`, `apollo_beam_probe.luau`, `opencode\shot.ps1` (screenshot helper: `powershell -File %TEMP%\opencode\shot.ps1 -Out path.png`).
- Screenshots: `%TEMP%\opencode\money_living.png` (first bad teleport), `money_living2.png` (working Living Garden + widened HUD), `money_castaway.png`, `money_depths.png`, `money_forsaken.png`, `money_reef.png`, `apollo_center.png`.
- Other projects: `lunarium.killstreak.luau` (queued: infinite ammo, wallbang-only auto shoot, third person, spinbot), `lunarium.sabersim.luau` (paused, no moon loader yet), `lunarium.hub.luau` registry.

## Paused at
User asked to pause Fisch and work on other games; live automations should be off (ran `stop_all_runner.luau`). Resume by fixing `sealBroken()` then testing Apollo when a Solar Chorus is active / test money farm spots further.
