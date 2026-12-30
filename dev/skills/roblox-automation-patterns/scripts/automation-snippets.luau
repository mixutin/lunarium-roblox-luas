-- automation-snippets.luau
-- Copy-paste patterns distilled from the Lunarium Knife For Animals / Fisch automation scripts.
-- For educational purposes and learning only; use at your own risk.

-- 1) Safe remote & module helpers ---------------------------------------------------------
local function safeRequire(inst)
	if not inst then return nil end
	local ok, res = pcall(require, inst)
	return ok and res or nil
end

local function getSnapshot(DataClient)
	if not DataClient then return {} end
	local ok, snap = pcall(DataClient)
	return ok and type(snap) == "table" and snap or {}
end

-- 2) Adaptive cooldown state --------------------------------------------------------------
local cooldown = { gap = 3.25, nextAt = 0, waiting = false, waitDeadline = 0 }

local function onResult(payload, now)
	cooldown.waiting = false
	if type(payload) ~= "table" then return end
	if payload.caught == true then
		-- optional cap; gap is already >= 3.25
		if (cooldown.gap or 3.25) < 3.25 then cooldown.gap = 3.25 end
		cooldown.nextAt = now + cooldown.gap
	elseif payload.reason == "TooSoon" then
		cooldown.gap = math.min(4.5, math.max(3.25, cooldown.gap or 3.25) + 0.2)
		cooldown.nextAt = now + 0.5
	elseif payload.reason == "BackpackFull" then
		cooldown.nextAt = now + 1.0
		-- trigger inventory cleanup here
	else
		cooldown.nextAt = now + 0.8
	end
end

-- 3) Ensure a Tool is in Character --------------------------------------------------------
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local function ensureToolEquipped(toolName)
	local char = LocalPlayer.Character
	if not char then return false end
	if char:FindFirstChild(toolName) then return true end
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	local tool = backpack and backpack:FindFirstChild(toolName)
	local hum = char:FindFirstChildOfClass("Humanoid")
	if tool and tool:IsA("Tool") and hum then
		pcall(function() hum:EquipTool(tool) end)
		local deadline = os.clock() + 1.2
		while os.clock() < deadline do
			if char:FindFirstChild(toolName) then return true end
			task.wait(0.05)
		end
	end
	return char:FindFirstChild(toolName) ~= nil
end

-- 4) Direct throw example (Knife For Animals) ---------------------------------------------
-- Requires: KnifeThrow remote, FieldController.aimPoint(animal), animal.reachable == true
local function buildThrowPayload(char, animal, FieldController)
	local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
	local cam = workspace.CurrentCamera
	local basePos = head and head.Position or Vector3.new()
	local from = cam and (basePos + cam.CFrame:VectorToWorldSpace(Vector3.new(0.6, -0.5, -1.5))) or basePos
	return { id = animal.id, from = from, to = FieldController.aimPoint(animal) }
end

-- 5) Treadmill tick (Knife For Animals) ---------------------------------------------------
local function treadmillTick(Remotes, state)
	local on = LocalPlayer:GetAttribute("OnTreadmill") == true
	if not on then return false end
	local offer = LocalPlayer:GetAttribute("TreadmillTapOffer")
	local endsAt = tonumber(LocalPlayer:GetAttribute("TreadmillTapOfferEndsAt")) or 0
	if type(offer) == "number" and workspace:GetServerTimeNow() < endsAt and state.lastOffer ~= offer then
		local tap = Remotes and Remotes:FindFirstChild("TreadmillTap")
		if tap then
			pcall(function() tap:FireServer(offer) end)
			state.lastOffer = offer
		end
	elseif offer == nil then
		state.lastOffer = nil
	end
	return true
end

-- 6) AFK phase skeleton -------------------------------------------------------------------
-- phases: "progression" -> "train" -> "catch" -> repeat
local afk = { phase = "progression", phaseStart = os.clock(), cycles = 0 }
local cfg = { afkTrainSeconds = 30, afkCatchSeconds = 45 }

local function afkTick(now, handlers)
	if afk.phase == "progression" then
		if handlers.progression then handlers.progression() end
		afk.phase = "train"
		afk.phaseStart = now
	elseif afk.phase == "train" then
		local on = handlers.train and handlers.train(now) or false
		if on and now - afk.phaseStart >= cfg.afkTrainSeconds then
			if handlers.leaveTrain then handlers.leaveTrain() end
			afk.phase = "catch"
			afk.phaseStart = now
		end
	elseif afk.phase == "catch" then
		if handlers.catch then handlers.catch(now) end
		if now - afk.phaseStart >= cfg.afkCatchSeconds then
			-- wait for pending result before switching phases
			if handlers.catchBusy and handlers.catchBusy(now) then return end
			afk.cycles += 1
			afk.phase = "progression"
			afk.phaseStart = now
		end
	end
end

return {
	cooldown = cooldown,
	onResult = onResult,
	ensureToolEquipped = ensureToolEquipped,
	buildThrowPayload = buildThrowPayload,
	treadmillTick = treadmillTick,
	afkTick = afkTick,
}
