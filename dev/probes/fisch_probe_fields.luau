local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[ffields]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local runService = game:GetService("RunService")
local tweenService = game:GetService("TweenService")
local lp = game.Players.LocalPlayer
local char = lp.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")

local okS, a, b = pcall(function()
	return tweenService:SmoothDamp(0, 1, 0, 0.85, math.huge, 1 / 60)
end)
log("SmoothDamp", tostring(okS), tostring(a), tostring(b))

local function listTools()
	local out = {}
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("Tool") then
			out[#out + 1] = "CHAR:" .. c.Name .. "(values=" .. tostring(c:FindFirstChild("values") ~= nil) .. ")"
		end
	end
	for _, c in ipairs(lp.Backpack:GetChildren()) do
		if c:IsA("Tool") then
			out[#out + 1] = "BAG:" .. c.Name .. "(values=" .. tostring(c:FindFirstChild("values") ~= nil) .. ")"
		end
	end
	log("tools " .. table.concat(out, " | "))
end
listTools()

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
log("using rod", tool.Name, "state", state.Value)

local rc = require(rs.client.legacyControllers.ReelController)
local reelRef = nil
local conns = {}
conns[#conns + 1] = rc.OnReelCreated:Connect(function(reel)
	log("OnReelCreated", reel.fish and reel.fish.Name, "rod", tostring(reel.rodName))
	reelRef = reel
end)

local start = os.clock()
local castRF = rs.packages.Net:FindFirstChild("RF/FishingRod/Cast")
local okC, resC = pcall(function()
	return castRF:InvokeServer(95, true)
end)
log("cast", tostring(okC), tostring(resC))

-- wait for ready
local waited = 0
while not (reelRef and reelRef.ready and reelRef.active) and waited < 30 do
	task.wait(0.05)
	waited += 0.05
end
local reel = reelRef
if not reel then
	log("no reel")
	return
end
log("ready after", string.format("%.2f", waited))
local rod = reel.core.rod
local fish = reel.core.fish
local statsOut = {}
if type(reel.stats) == "table" then
	for k, v in pairs(reel.stats) do
		if type(v) == "number" then
			statsOut[#statsOut + 1] = tostring(k) .. "=" .. tostring(math.floor(v * 100) / 100)
		end
	end
end
log("stats", table.concat(statsOut, ","))
log("reel.barSize", reel.barSize, "maxBar", reel.maxBarPosition, "minBar", reel.minBarPosition, "barPos", reel.barPosition, "fishPos", reel.fishPosition)
log("mods barMoveSpeed", tostring(reel:GetValueNow("barMoveSpeed")), "accel", tostring(reel:GetValueNow("accel")), "movementfactor", tostring(reel:GetValueNow("movementfactor")), "resilience", tostring(reel:GetValueNow("resilience")), "moveIntervalFactor", tostring(reel:GetValueNow("moveIntervalFactor")), "progressLossMultiplier", tostring(reel:GetValueNow("progressLossMultiplier")))
log("eff", reel.progressefficiency, "trueEff", reel.trueprogressefficiency, "progress", reel.progress, "onbar", tostring(reel.onbar), "frozenUntil", reel.frozenUntil, "tick", tick())
log("rod", "dir", rod.CurrentInputDirection, "vel", rod.CurrentVelocity, "acc", rod.CurrentAcceleration, "maxAcc", rod.MaxAcceleration, "elastic", rod.BarElasticity, "lockUntil", rod.InputLockedUntil, "simLegacy", tostring(rod.SimulateLegacyPhysics), "paused", tostring(rod.Paused), "disabled", tostring(rod.Disabled))
log("fish", "target", fish.CurrentTarget, "vel", fish.CurrentVelocity, "moveTime", fish.CurrentMoveTime, "maxSpeed", fish.CurrentMaxSpeed, "behavior", tostring(fish.MovementBehavior and fish.MovementBehavior.Name), "nextMove", fish.MovementBehavior and fish.MovementBehavior.NextMovement, "paused", tostring(fish.MovementPaused))
log("keys", "reel.paused", tostring(reel.isPaused), "logicPaused", tostring(reel.logicPaused), "movementfactor", tostring(reel.movementfactor), "minFishPos", reel.minFishPosition, "maxFishPos", reel.maxFishPosition, "cleanup", reel.cleanup_delay)

-- sample frames for ~1.5s while NOT pressing anything (dir -1) to validate physics sim
local t0 = os.clock()
local lastT = t0
local lastLog = 0
local function onFrame(dt)
	local t = os.clock() - t0
	if t - lastLog >= 0.05 then
		lastLog = t
		log(string.format("s t=%.2f dt=%.4f bar=%.4f bvel=%.4f bacc=%.4f fish=%.4f fvel=%.4f ftgt=%.4f fmode=%s dir=%d onbar=%s next=%.3f prog=%.1f", t, dt, reel.barPosition, rod.CurrentVelocity, rod.CurrentAcceleration, reel.fishPosition, fish.CurrentVelocity, fish.CurrentTarget, tostring(fish.MovementBehavior and fish.MovementBehavior.Name), rod.CurrentInputDirection, tostring(reel.onbar), fish.MovementBehavior and fish.MovementBehavior.NextMovement or -1, reel.progress))
	end
	if t > 2.0 then
		pcall(function()
			reel:EndMinigame(true)
		end)
	end
end
conns[#conns + 1] = runService.RenderStepped:Connect(onFrame)
task.wait(2.6)
if reel.active then
	pcall(function()
		reel:EndMinigame(true)
	end)
end
for _, c in ipairs(conns) do
	pcall(function()
		c:Disconnect()
	end)
end
log("done state", state.Value)
