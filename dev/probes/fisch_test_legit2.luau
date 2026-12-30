local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[ft2]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local runService = game:GetService("RunService")
local lp = game.Players.LocalPlayer
local rc = require(rs.client.legacyControllers.ReelController)
local castRF = rs.packages.Net:FindFirstChild("RF/FishingRod/Cast")

local function isRod(tool)
	return tool:IsA("Tool") and tool:FindFirstChild("values") ~= nil
end

local function equipRod(name)
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then return nil end
	local target = nil
	for _, c in ipairs(lp.Backpack:GetChildren()) do
		if isRod(c) and c.Name == name then target = c break end
	end
	if not target then
		for _, c in ipairs(lp.Backpack:GetChildren()) do
			if isRod(c) then target = c break end
		end
	end
	if not target then
		local cur = char:FindFirstChildOfClass("Tool")
		if cur and isRod(cur) then target = cur end
	end
	if not target then return nil end
	if target.Parent ~= char then
		hum:EquipTool(target)
		task.wait(1.0)
	end
	local cur = char:FindFirstChildOfClass("Tool")
	if cur and isRod(cur) then return cur end
	return nil
end

local function runCast(label, rodName)
	local tool = equipRod(rodName)
	if not tool then
		log(label, "no rod", tostring(rodName))
		return false
	end
	local values = tool:FindFirstChild("values")
	local state = values:FindFirstChild("state")
	log(label, "rod", tool.Name, "state", state.Value)

	local reelRef = nil
	local held = false
	local finishAt = nil
	local lastProgressLog = 0
	local discovered = false
	local chargeBarRef, fillRef
	local result = nil
	local conns = {}

	local function setHeld(rodCore, want)
		if want and not held then
			held = true
			pcall(function() rodCore:InputBegan() end)
		elseif not want and held then
			held = false
			pcall(function() rodCore:InputEnded() end)
		end
	end

	conns[#conns + 1] = rc.OnReelCreated:Connect(function(reel)
		log(label, "OnReelCreated", reel.fish and reel.fish.Name, "rod", tostring(reel.rodName))
		reel.OnMinigameEnd:Connect(function(won, perfect)
			result = { won = won, perfect = perfect }
			log(label, "OnMinigameEnd", tostring(won), tostring(perfect))
		end)
		reelRef = reel
	end)

	local function autoPlay()
		local reel = rc.ActiveReel
		if not reel or not reel.active or not reel.ready or reelRef ~= reel then
			return
		end
		local rodCore = reel.core and reel.core.rod
		if not rodCore then return end
		if not discovered then
			discovered = true
			chargeBarRef = reel.reel_bar.playerbar:FindFirstChild("ChargeBar")
			if chargeBarRef then
				local bar = chargeBarRef:FindFirstChild("Bar")
				fillRef = bar and bar:FindFirstChild("Fill")
			end
			log(label, "auto-play start chargebar=" .. tostring(fillRef ~= nil) .. " barSize=" .. string.format("%.2f", reel.barSize or 0))
		end
		if fillRef then
			local fillScale = fillRef.Size.X.Scale
			if not held then
				if not finishAt then
					finishAt = os.clock() + 0.12 + math.random() * 0.12
				elseif os.clock() >= finishAt then
					setHeld(rodCore, true)
					finishAt = nil
				end
			elseif fillScale >= 0.84 then
				setHeld(rodCore, false)
				finishAt = os.clock() + 0.22 + math.random() * 0.2
			end
		else
			local fish = reel.fishPosition
			local bar = reel.barPosition
			local vel = rodCore.CurrentVelocity or 0
			local pred = bar + vel * 0.16
			local dead = math.min(0.02, (reel.barSize or 0.2) * 0.1)
			if pred < fish - dead then
				setHeld(rodCore, true)
			elseif pred > fish + dead then
				setHeld(rodCore, false)
			end
		end
		if os.clock() - lastProgressLog > 0.5 then
			lastProgressLog = os.clock()
			log(label, string.format("progress=%.1f fish=%.3f bar=%.3f held=%s", reel.progress, reel.fishPosition, reel.barPosition, tostring(held)))
		end
	end

	conns[#conns + 1] = runService.RenderStepped:Connect(function()
		pcall(autoPlay)
	end)

	local ok, res = pcall(function()
		return castRF:InvokeServer(95, true)
	end)
	log(label, "cast", tostring(ok), tostring(res))

	local lastState = state.Value
	local start = os.clock()
	local endedAt = nil
	while os.clock() - start < 70 do
		if state.Value ~= lastState then
			lastState = state.Value
			log(label, string.format("t=%.2f state=%s", os.clock() - start, tostring(lastState)))
			if lastState == 9 then endedAt = os.clock() end
		end
		if endedAt and os.clock() - endedAt > 1.5 then break end
		if result == nil and endedAt == nil and os.clock() - start > 55 then break end
		task.wait(0.03)
	end
	if held and reelRef and reelRef.core and reelRef.core.rod then
		pcall(function() reelRef.core.rod:InputEnded() end)
	end
	for _, c in ipairs(conns) do
		pcall(function() c:Disconnect() end)
	end
	log(label, "done state", state.Value, "result", result and tostring(result.won) or "none")
	return result ~= nil and result.won == true
end

local ok1 = runCast("A", "Maelstrom")
log("Maelstrom result", tostring(ok1))
task.wait(2)
local ok2 = runCast("B", "Fast Rod")
log("Fast Rod result", tostring(ok2))
log("ALL DONE")
