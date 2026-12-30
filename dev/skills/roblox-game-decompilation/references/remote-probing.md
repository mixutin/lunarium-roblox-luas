# Live remote probing patterns

Use a unique print tag per probe, e.g. `[kf14]`, `[ru5]`, `[nkt]`, so `volt logs --json` can filter your output from game logs.

## Probe skeleton

```lua
local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[mytag]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
if getgenv().__myProbeRunning then log("busy") return end
getgenv().__myProbeRunning = true
task.spawn(function()
	-- ... probe body ...
	getgenv().__myProbeRunning = false
end)
```

- Always guard against double-runs and always clean up connections (`conn:Disconnect()`).
- Compile-check every probe: `& "$env:TEMP\opencode\luau\luau-compile.exe" probe.luau` (exit 0).
- Send with `volt run --client <id> probe.luau`, wait, then:
  ```powershell
  $raw = volt logs --client <id> --tail 800 --json | ConvertFrom-Json
  $raw.data.entries | Where-Object { $_.content -match '\[mytag\]' } | Select-Object -Last 20 | ForEach-Object { $_.content }
  ```

## Inspecting remotes & payloads

```lua
local rem = RS:FindFirstChild("Remotes")
for _, c in ipairs(rem:GetChildren()) do
	log(c.Name, c.ClassName, c:IsA("RemoteFunction") and "RF" or "RE")
end
```

Listen before firing, and flatten payloads (avoid printing raw tables):

```lua
rem.SomeResult.OnClientEvent:Connect(function(a, b, c)
	log("result", typeof(a), type(b) == "table" and flat(b) or tostring(b))
end)
```

For server → client results, connect `.OnClientEvent` and fire the action once, then print fields.

## Calling remotes

- **RemoteFunction:** `local res = remote:InvokeServer(...)` — wrap in `pcall`; it usually returns a table like `{ok=true}` or `{ok=false, reason="NotEnoughMoney"}`.
- **RemoteEvent:** `remote:FireServer(...)`.
- **UI buttons:** `firesignal(button.Activated)` (no args works for most). If a handler reads `input.UserInputType`, pass a fake table:
  ```lua
  local fake = { UserInputType = Enum.UserInputType.MouseButton1 }
  firesignal(button.Activated, fake)
  ```
  If `firesignal` drops args, call the connection directly:
  ```lua
  local conns = getconnections(button.Activated)
  local fn = conns[1].Function or conns[1].func
  pcall(fn, fake)
  ```
- **Proximity prompts:** `fireproximityprompt(prompt)`; if the prompt's model hasn't streamed in yet, loop for a few seconds and retry (e.g. `RodCrafting` after teleporting to Ancient Archives).
- **Tool activation:** `Humanoid:EquipTool(tool)` then `tool:Activate()` or fire the tool's remote; if the item is consumed it disappears from the character/backpack.

## Reading state

Prefer authoritative live sources over guesses:

- `LocalPlayer:GetAttributes()` — progression state (`ThrowLevel`, `ThrowXpNext`, `OnTreadmill`, `EquippedBait`, `BackpackFull`, `TreadmillTapOffer`, ...)
- Child folders: `PetInventory`, `EquippedPets`, `EggInventory`, `Backpack`, `leaderstats`
- Replicated config modules (`require(Shared.Game.ContentConfig)`)
- Client data wrappers: `require(RS.Shared.Game.Data).client()` returns a full save snapshot; `DataClient.coins()` returns coins
- Workspace structures: base models, zone parts, prompts, `GetAttribute` on parts

## Validation rules you will commonly hit

| Symptom | Likely rule |
| --- | --- |
| `reason = "TooSoon"` | Server cooldown between throws/actions. Measure the gap; make delays adaptive instead of spamming. |
| Request silently does nothing | Wrong payload, missing tool in `Character`, not in required region/deck, or character dead. |
| Upgrade remote fails from far away | Proximity check to base sign/NPC. Teleport near the button/prompt first. |
| `"BackpackFull"` | Inventory limit reached; sell/free space before retrying. |
| UI handler error with fake input | Handler expects an `InputObject`; supply a table with `UserInputType`. |
| Item/egg/rod not found after teleport | Streaming delay; wait and re-scan, retry for up to ~5 seconds. |

## Example findings (Knife For Animals)

- `KnifeThrow:FireServer("throw", {id, from, to})` worked directly from the deck **without** entering `KnifeStage` aiming — kept the character standing still and skipped animations.
- `CatchResult.OnClientEvent` delivered rich catch data: `caught`, `reason`, `speciesId`, `rarity`, `income`, `mutationName`, `size`, `isNew`, `autoSold`, `oneIn`.
- Post-catch cooldown showed up as `{caught=false, reason="TooSoon"}` at 2.2 s gaps; ~3.2 s worked. Automation starts at 3.25 s and adds +0.2 s on each `TooSoon`.
- `BaitAction:InvokeServer("Buy"/"Equip", id)` and `PetEquipmentAction:FireServer("EquipBest")` worked anytime.
- `ProgressionAction:FireServer("UpgradeTreadmill")` only worked after teleporting next to `Base.TreadmillSign.UpgradeButton.ButtonTop`.
- Stepping onto `Base._Treadmill.TrainingCircle.Circle` set `OnTreadmill = true`; `TreadmillTap:FireServer(offer)` claimed the offer while `workspace:GetServerTimeNow() < TreadmillTapOfferEndsAt`.

## Safety & cleanup

- Read-only first. Fire destructive/economy remotes only if explicitly needed and reversible.
- Wrap every remote call and state read in `pcall`.
- Disconnect listeners and reset test state (leave treadmill, close UIs, restore camera, clear temporary global flags).
- Do not leave test issues, messages, or purchases behind.
