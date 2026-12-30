---
name: Roblox Automation Patterns
description: Patterns for building reliable Roblox game automation and AFK progression loops - direct remote protocols vs UI paths, skipping animations/cutscenes, result-event notifications, adaptive cooldowns, reading replicated state, treadmill/upgrade/proximity handling, inventory diffing and selling, and orchestrating progression-train-catch AFK cycles. Use when building auto farm, auto train, auto equip, auto buy/upgrades, notifications, or AFK loops for a Roblox game.
---

# Roblox Automation Patterns

Practical, battle-tested patterns from building the Lunarium automation scripts (**Knife For Animals 1.0.0**, **Fisch 1.6.0**, **Gakuran 1.0.0**). Use with `roblox-game-decompilation` (research) and `lunarium-hub-development` (hub/UI/publishing).

## Ground Rules

- Automate normal client-visible actions (remotes, UI signals, tool equips, teleports) with delays. Do not use memory editing or destructive exploits.
- **Active toggles never auto-start from saved config** (see hub skill); add clear stop paths that leave the character in a clean state (leave treadmill, close UI, cancel pending throw).
- Only automate what you have verified live; keep experiments small and reversible.
- Everything here is for educational purposes and learning only — use at your own risk; not responsible for bans.

## 1. Prefer direct protocols once verified

Client code often wraps a remote in a long cinematic/aiming state machine. The server usually only cares about the remote payload and validation rules. Test whether you can skip the wrapper:

- **Knife For Animals:** `KnifeController` goes through `KnifeStage.enterNow()` + camera aiming + windup + CutsceneKit, but the server accepted:
  ```lua
  KnifeThrow:FireServer("throw", { id = animal.id, from = fromPos, to = aimPoint(animal) })
  ```
  sent directly while standing on the deck. Result: character stands still, no animations, no Continue prompts. Also enable the game's own cutscene skip setting: `SettingsAction:FireServer("skipFilms", true)`.
- **Fisch money farm:** calls the game's own cast remote (`RF/FishingRod/Cast:InvokeServer(power, true)`), reads rod state, plays/ends the reel quickly, sells with `events.SellAll:InvokeServer()`.
- **Gakuran:** uses client remotes but respects server locks (`CombatActionToken`, cooldowns) instead of spamming.

**Checklist before bypassing a UI flow:** required tool in `Character`, standing region/deck, `from`/`to` plausibility, rate limits, and whether the server sends result payloads to a remote you can listen to.

## 2. Read authoritative state

| Source | Examples |
| --- | --- |
| `LocalPlayer:GetAttributes()` | `ThrowLevel`, `ThrowXp`, `ThrowXpNext`, `TreadmillLevel`, `TreadmillTapOffer`, `TreadmillTapOfferEndsAt`, `OnTreadmill`, `EquippedBait`, `PetCapacity`, `EquippedPetCount`, `PetCapacityUpgradeCost`, `BackpackFull` |
| Child folders | `PetInventory` / `EquippedPets` (StringValues with `IncomePerSecond`, `Rarity`, `SellValue`, `DisplayName`, `MutationIds`), `EggInventory`, `Backpack` |
| Workspace | `workspace.Map.Bases` child with `OwnerUserId == LocalPlayer.UserId`; base attributes `BaseLevel`, `BaseUpgradeCost`, `TreadmillLevel`, `TreadmillStepReward`, `TreadmillUpgradeCost`; zone parts; `ProgressionAction` target signs |
| Replicated modules | `require(Shared.Game.ContentConfig)` — animals, rarities, baits, progression tables, limits |
| Client data snapshot | `require(RS.Shared.Game.Data).client()` → `{coins, foodsOwned, equippedFood, settings, dailyRewards, playtime, ...}`; `DataClient.coins()` callable |
| Client controllers | `FieldController.list()` animals with `id`, `speciesId`, `reachable`, `root`, `rarity`; `aimPoint(animal)` |

## 3. Notifications from result events

Subscribe once to the game's result remote and build notifications from the real data:

```lua
Remotes.CatchResult.OnClientEvent:Connect(function(payload)
	if type(payload) ~= "table" or payload.caught ~= true then return end
	-- payload: speciesId, rarity, income, mutationName, size, isNew, autoSold, ...
end)
```

- Show **animal name, rarity, $/s income, mutation/size, NEW and auto-sold amount** in a WindUI `Notify`.
- Add a native Roblox toast (`StarterGui:SetCore("SendNotification", ...)`) only for rare/new catches to avoid spam.
- In Knife For Animals the `income` field is final (after mutation & size multipliers) and `autoSold` is a number when the game's auto-sell sold the catch; log/notify both.
- WindUI notify signature: `WindUI:Notify({ Title=..., Content=..., Icon="trophy", Duration=3 })`.

## 4. Adaptive cooldowns (never fixed spam)

Servers reject fast actions with result reasons rather than silent errors. Measure and adapt:

```lua
-- caught:
farm.nextThrowAt = now + (farm.gap or 3.25)      -- gap starts at 3.25s after live measurement
-- result caught=false, reason="TooSoon":
farm.gap = math.min(4.5, math.max(3.25, farm.gap or 3.25) + 0.2)
farm.nextThrowAt = now + 0.5                      -- retry shortly with a larger gap
```

- Track a single pending request (`waiting`, `waitDeadline`); clear it on the result event or timeout.
- Wait for the result between throws; do not queue multiple requests.
- If `reason == "BackpackFull"`: trigger inventory cleanup and pause throws.
- For other misses, wait a short delay and re-pick target.

## 5. Target selection & actions

- Rank reachable animals by `ContentConfig.Animals[speciesId].IncomePerSecond` (tie-break: rarity order from `ContentConfig.Rarities[r].Order`, then distance).
- Ensure required tool is equipped before each action:
  ```lua
  local tool = char:FindFirstChild("Knife") or backpack:FindFirstChild("Knife")
  if tool and tool.Parent ~= char then humanoid:EquipTool(tool) end
  ```
  After buying/equipping a new bait, wait ~0.4s, check the tool, and re-equip if needed.
- Build payload vectors like the client does: `from = head.Position + camera.CFrame:VectorToWorldSpace(Vector3.new(0.6, -0.5, -1.5))`, `to = FieldController.aimPoint(animal)`.
- For UI-only actions, use `firesignal(btn.Activated)` (with a fake input table if the handler reads `UserInputType`), `fireproximityprompt(prompt)` for prompts, `getconnections(btn.Activated)` fallback.

## 6. Proximity & position-sensitive actions

- **Upgrades:** `ProgressionAction:FireServer("UpgradeTreadmill")` works only after teleporting near `Base.TreadmillSign.UpgradeButton.ButtonTop`; base upgrade near `Base.BaseSign...`. Teleport (`char:PivotTo(CFrame.new(button.Position + Vector3.new(0,4,0)))`), wait ~0.5s, fire, wait ~0.8s, re-read the attribute to confirm.
- **Treadmill:** teleport to the `_Treadmill.TrainingCircle.Circle` position + `(0, 3.2, 0)`, wait ~1s, verify `OnTreadmill == true`. Fire `TreadmillTap:FireServer(offer)` when `offer` is a number and `workspace:GetServerTimeNow() < TreadmillTapOfferEndsAt`, tracking `lastOffer` to avoid duplicate claims. Leave with `ExitTreadmill:FireServer()` and wait for `OnTreadmill == false`.
- **Anvils/benches:** wait for streamed models (retry prompt discovery for up to ~5–7s); select recipe via button `Activated`; verify preview text/counts before pressing Craft.
- **After teleport:** re-check character alive; re-face camera if needed; re-ensure tool.

## 7. Inventory management that never destroys user items

- **Fisch money farm:** snapshot inventory keys at start (`knownInv`). Only sell/count new entries created during the session. `SellAll:InvokeServer()` sells only newly caught sellable fish; pre-existing fish are untouched. Final flush on stop sells the last catch.
- **Knife For Animals:**
  - Enable the game's own `SettingsAction:FireServer("autoSell", "Common", true)` / `"Uncommon"` to keep the backpack free.
  - When `PetInventory` reaches ~65% of `ContentConfig.Progression.InventoryLimit` (or `BackpackFull` attribute is true), sort StringValue children by `IncomePerSecond` and call `SellInventoryItems:InvokeServer(ids)` on the lowest ones; skip `Favorite`/`Favourite` attributes; keep the best half.
  - Equip best automatically with `PetEquipmentAction:FireServer("EquipBest")` (emptied backpack into free pen slots and ranked by income in live tests).
- When adding a toggle for auto-sell, remember the rarities you enabled so turning it off restores them.

## 8. Purchases & upgrades helpers

- Use the game's own helper modules when available (e.g. `Bait.bestToBuy(snapshot)` for Knife For Animals) and invoke the remote with the returned id; after Buy, Equip if the snapshot isn't already equipped.
- Check balances before buying; throttle purchases (cooldown 1.2–2.5s) and notify on success.
- Claim rewards via `PlaytimeGifts.state(snapshot, serverTime)` → `PlaytimeAction:InvokeServer("Claim", seconds)` with ~1.2s spacing (otherwise `Busy`), and `DailyRewards.state(...)` → `DailyRewardAction:InvokeServer("Claim")`.
- Upgrade priority: pet capacity (boosts income) → treadmill (faster XP) → base → knives; or let actions happen in sequence every few seconds.

## 9. Orchestrating a Full AFK Loop

Use a single coordinator tick plus phase state machine rather than many independent workers that fight over the character/tools:

```
init/progression phase:
  apply QoL settings; equip best; sell worst if needed;
  upgrade pet capacity / treadmill / base when affordable; buy best affordable knife/equip
train phase:
  go to treadmill circle; tap offers; train for afkTrainSeconds; exit treadmill
catch phase:
  teleport to deck; throw loop for afkCatchSeconds; auto EquipBest after catches;
  adaptive cooldown; notifications
repeat (increment cycle counter)
```

- Store `afk.phase`, `afk.phaseStart`, `afk.cycles`, `afk.catchBaseline`.
- Before switching phases, wait for any pending throw result (max 2.6s) so the last catch isn't lost.
- On stop: exit treadmill, clear pending waits, turn toggle off programmatically (`setToggleProgrammatic(flag, false)` without firing callbacks).
- When starting the AFK loop, force-enable helper preference toggles (notifications, auto-sell, sell worst, auto tap, equip best, auto buy, auto upgrades, claims, skip films) so the loop truly "does everything".
- Provide manual toggles too (Auto Farm, Auto Train) that stop AFK/other mode first to avoid conflicts.

## 10. UI, status and testing

- Forward-declare `startFarm`, `stopFarm`, `startAFK`, etc. before building UI callbacks.
- Update status paragraphs in a dedicated 0.3s loop from state tables; never block the automation tick with UI calls.
- Log with prefixes (`[farm]`, `[train]`, `[catch]`, `[knife]`, `[upgrade]`, `[claim]`, `[afk]`) so probes/logs can be filtered.
- Test each piece separately with probes before combining:
  1. read attributes/snapshot; 2. one manual remote call; 3. simple loop for 15–20s; 4. manual toggle start/stop; 5. AFK cycle with short phases (10s/12s); 6. full hub loadstring reload.
- Verify positions stay stable (character standing still while catching), toggles reset cleanly, coins/catches increase, no `loop error` or `Stack Begin` in logs.

## References

- [references/knife-for-animals.md](references/knife-for-animals.md) — complete KFA remotes, payloads, AFK loop, upgrade/treadmill/knife details.
- [references/fisch.md](references/fisch.md) — fishing state machine, money farm inventory diffing, Nuke minigame balancing math, rod auto-crafting.
- [references/gakuran.md](references/gakuran.md) — combat timings (token lockout, parry window, evade i-frames) and script architecture.
- [references/steal-an-egg.md](references/steal-an-egg.md) — guard escape math, Speed Power treadmill formulas, anti-cheat movement tests (ground glide safe up to 1.40×, flying kills, 1.50× rollback, 2.0× kill), remote map and WindUI duplicate-menu fix.
- [scripts/automation-snippets.luau](scripts/automation-snippets.luau) — copy-paste patterns: adaptive cooldown, result notifications, tool equip, treadmill tick, AFK phase skeleton.
