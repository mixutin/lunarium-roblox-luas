local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[flegit]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local runService = game:GetService("RunService")
local lp = game.Players.LocalPlayer
local char = lp.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")

local function isRod(tool)
	return tool:IsA("Tool") and tool:FindFirstChild("values") ~= nil
end
local function findRod()
	local tool = char:FindFirstChildOfClass("Tool")
	if tool and isRod(tool) then
		return tool
	end
	for _, c in ipairs(lp.Backpack:GetChildren()) do
		if isRod(c) and c.Name == "Maelstrom" then
			return c
		end
	end
	for _, c in ipairs(lp.Backpack:GetChildren()) do
		if isRod(c) then
			return c
		end
	end
	return nil
end
local rod = findRod()
if rod and rod.Parent ~= char then
	hum:EquipTool(rod)
	task.wait(1.0)
end
local tool = char:FindFirstChildOfClass("Tool")
if not tool or not isRod(tool) then
	log("no rod equipped")
	return
end
local values = tool:FindFirstChild("values")
local state = values:FindFirstChild("state")
log("tool", tool.Name, "state", state.Value)

local ReelController = require(rs.client.legacyControllers.ReelController)
local mode = "auto"
local reelRef = nil
local held = false
local finishAt = nil
local lastProgressLog = 0

local function setHeld(rodCore, want)
	if want and not held then
		held = true
		pcall(function()
			rodCore:InputBegan()
		end)
	elseif not want and held then
		held = false
		pcall(function()
			rodCore:InputEnded()
		end)
	end
end

local conn
ReelController.OnReelCreated:Connect(function(reel)
	local fishName = reel.fish and reel.fish.Name
	log("OnReelCreated", tostring(fishName), "rod", tostring(reel.rodName))
	reel.OnMinigameEnd:Connect(function(won, perfect)
		log("OnMinigameEnd won=" .. tostring(won) .. " perfect=" .. tostring(perfect))
	end)
	reel.OnFishEnterBar:Connect(function()
		log("OnFishEnterBar")
	end)
	reel.OnFishExitBar:Connect(function()
		log("OnFishExitBar")
	end)
	reelRef = reel
end)

-- discover chargebar presence once ready
local discovered = false
local fillRef = nil
local chargeBarRef = nil

local function autoPlay(dt)
	local reel = ReelController.ActiveReel
	if not reel or not reel.active or not reel.ready then
		if held and reelRef and reelRef.core and reelRef.core.rod then
			setHeld(reelRef.core.rod, false)
		end
		return
	end
	if reelRef ~= reel then
		return
	end
	local rodCore = reel.core and reel.core.rod
	if not rodCore then
		return
	end
	if not discovered then
		discovered = true
		local names = {}
		for _, d in ipairs(reel.reel_bar:GetDescendants()) do
			if d.Name == "ChargeBar" or d.Name == "Fill" or d.Name == "playerbar" then
				names[#names + 1] = d:GetFullName():gsub("^.*PlayerGui%.", "")
			end
		end
		log("ui nodes", table.concat(names, " | "))
		chargeBarRef = reel.reel_bar.playerbar:FindFirstChild("ChargeBar")
		if chargeBarRef then
			local bar = chargeBarRef:FindFirstChild("Bar")
			fillRef = bar and bar:FindFirstChild("Fill")
			log("chargebar found", tostring(fillRef ~= nil))
		end
	end

	if chargeBarRef and fillRef then
		local fillScale = fillRef.Size.X.Scale
		if not held then
			if not finishAt then
				finishAt = os.clock() + 0.15
			elseif os.clock() >= finishAt then
				setHeld(rodCore, true)
				finishAt = nil
			end
		else
			if fillScale >= 0.84 then
				setHeld(rodCore, false)
				finishAt = os.clock() + 0.25 + math.random() * 0.25
			end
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
		log(string.format("progress=%.1f fish=%.3f bar=%.3f held=%s fill=%s", reel.progress, reel.fishPosition, reel.barPosition, tostring(held), fillRef and string.format("%.2f", fillRef.Size.X.Scale) or "-"))
	end
end

conn = runService.RenderStepped:Connect(function(dt)
	pcall(autoPlay, dt)
end)

local castRF = rs.packages.Net:FindFirstChild("RF/FishingRod/Cast")
local t0 = os.clock()
local ok, res = pcall(function()
	return castRF:InvokeServer(95, true)
end)
log("cast", tostring(ok), tostring(res))

local lastState = state.Value
local start = os.clock()
local endedAt = nil
while os.clock() - start < 60 do
	if state.Value ~= lastState then
		lastState = state.Value
		log(string.format("t=%.2f state=%s", os.clock() - start, tostring(lastState)))
		if lastState == 9 then
			endedAt = os.clock()
		end
	end
	if endedAt and os.clock() - endedAt > 2.5 then
		break
	end
	task.wait(0.03)
end
if conn then conn:Disconnect() end
if held and reelRef and reelRef.core and reelRef.core.rod then
	pcall(function() reelRef.core.rod:InputEnded() end)
end
log("done state", state.Value)
