local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fdiag]", table.concat(parts, " "))
end

local function where()
	local ok, s = pcall(function()
		local a, b, c = debug.info(2, "sln")
		return string.format("%s:%s:%s", tostring(a), tostring(b), tostring(c))
	end)
	return ok and s or "?"
end

local rs = game:GetService("ReplicatedStorage")
local runService = game:GetService("RunService")
local lp = game.Players.LocalPlayer
local char = lp.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
local tool = char:FindFirstChildOfClass("Tool")
if not tool or not tool:FindFirstChild("values") then
	for _, c in ipairs(lp.Backpack:GetChildren()) do
		if c:IsA("Tool") and c:FindFirstChild("values") and c.Name == "Maelstrom" then
			hum:EquipTool(c)
			task.wait(1.0)
			break
		end
	end
	tool = char:FindFirstChildOfClass("Tool")
end
if not tool or not tool:FindFirstChild("values") then
	log("no rod")
	return
end
local values = tool:FindFirstChild("values")
local state = values:FindFirstChild("state")
log("tool", tool.Name, "state", state.Value)

local ReelController = require(rs.client.legacyControllers.ReelController)
local reelRef = nil
local held = false
local readyAt = nil
local frameLog = 0

local function setHeld(rodCore, want, why)
	if want and not held then
		held = true
		log("PRESS", why, where())
		pcall(function() rodCore:InputBegan() end)
	elseif not want and held then
		held = false
		log("RELEASE", why, where())
		pcall(function() rodCore:InputEnded() end)
	end
end

ReelController.OnReelCreated:Connect(function(reel)
	log("OnReelCreated", reel.fish and reel.fish.Name, "rod", tostring(reel.rodName))
	local origAdd = reel.AddProgress
	reel.AddProgress = function(self, amount, ...)
		log("AddProgress", tostring(amount), where(), "progressBefore", string.format("%.2f", self.progress))
		return origAdd(self, amount, ...)
	end
	local origEnd = reel.EndMinigame
	reel.EndMinigame = function(self, win, ...)
		log("EndMinigame", tostring(win), where(), "progress", string.format("%.2f", self.progress))
		return origEnd(self, win, ...)
	end
	if reel.core and reel.core.rod then
		local rc = reel.core.rod
		local ob, oe = rc.InputBegan, rc.InputEnded
		rc.InputBegan = function(self, ...)
			log("rod:InputBegan", where())
			return ob(self, ...)
		end
		rc.InputEnded = function(self, ...)
			log("rod:InputEnded", where())
			return oe(self, ...)
		end
	end
	reel.OnMinigameEnd:Connect(function(won, perfect)
		log("OnMinigameEnd", tostring(won), tostring(perfect))
	end)
	reelRef = reel
end)

local discovered = false
local chargeBarRef, fillRef
local finishAt = nil

local function autoPlay()
	local reel = ReelController.ActiveReel
	if not reel or not reel.active or not reel.ready then
		return
	end
	if reelRef ~= reel then
		return
	end
	local rodCore = reel.core.rod
	if not discovered then
		discovered = true
		chargeBarRef = reel.reel_bar.playerbar:FindFirstChild("ChargeBar")
		if chargeBarRef then
			local bar = chargeBarRef:FindFirstChild("Bar")
			fillRef = bar and bar:FindFirstChild("Fill")
		end
		readyAt = os.clock()
		log("READY chargebar", tostring(chargeBarRef ~= nil), "fill", tostring(fillRef ~= nil), "dir", tostring(rodCore.CurrentInputDirection))
	end

	if chargeBarRef and fillRef then
		local fillScale = fillRef.Size.X.Scale
		if not held then
			if not finishAt then
				finishAt = os.clock() + 0.15
			elseif os.clock() >= finishAt then
				setHeld(rodCore, true, "fill=" .. string.format("%.2f", fillScale))
				finishAt = nil
			end
		else
			if fillScale >= 0.84 then
				setHeld(rodCore, false, "fill=" .. string.format("%.2f", fillScale))
				finishAt = os.clock() + 0.25 + math.random() * 0.25
			end
		end
		if os.clock() - readyAt < 1.5 and os.clock() - frameLog > 0.05 then
			frameLog = os.clock()
			log(string.format("t=%.2f progress=%.2f fill=%.3f held=%s dir=%s", os.clock() - readyAt, reel.progress, fillScale, tostring(held), tostring(rodCore.CurrentInputDirection)))
		end
	end
end

runService.RenderStepped:Connect(function()
	pcall(autoPlay)
end)

local castRF = rs.packages.Net:FindFirstChild("RF/FishingRod/Cast")
log("cast", tostring(pcall(function() return castRF:InvokeServer(95, true) end)))

local lastState = state.Value
local start = os.clock()
local endedAt = nil
while os.clock() - start < 45 do
	if state.Value ~= lastState then
		lastState = state.Value
		log(string.format("t=%.2f state=%s", os.clock() - start, tostring(lastState)))
		if lastState == 9 then endedAt = os.clock() end
	end
	if endedAt and os.clock() - endedAt > 2 then break end
	task.wait(0.03)
end
if held and reelRef and reelRef.core and reelRef.core.rod then
	pcall(function() reelRef.core.rod:InputEnded() end)
end
log("done state", state.Value)
