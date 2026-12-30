local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local Workspace = workspace
local LocalPlayer = Players.LocalPlayer
local genv = (type(getgenv) == "function" and getgenv()) or _G

local SCRIPT_NAME = "lunarium.space"
local SCRIPT_KEY = "LunariumSpace"
local WINDUI_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/main.lua"
local CONFIG_NAME = "stealanegg"
local GAME_NAME = "Steal An Egg"





local function safeRequire(inst)
	if not inst then
		return nil
	end
	local ok, res = pcall(require, inst)
	if ok then
		return res
	end
	return nil
end

local function findChild(parent, name)
	if not parent then
		return nil
	end
	local child = parent:FindFirstChild(name)
	if child then
		return child
	end
	local ok, res = pcall(function()
		return parent:WaitForChild(name, 10)
	end)
	if ok then
		return res
	end
	return nil
end

local Shared = findChild(ReplicatedStorage, "Shared")
local ClientRoot = findChild(ReplicatedStorage, "Client")
local DataRoot = findChild(ReplicatedStorage, "Data")

local UtilFolder = Shared and findChild(Shared, "Util")
local ModulesFolder = Shared and findChild(Shared, "Modules")
local FlagsFolder = Shared and findChild(Shared, "Flags")

local Remotes = safeRequire(Shared and findChild(Shared, "Remotes"))
local SaveLib = safeRequire(Shared and findChild(Shared, "Save"))
local EggState = safeRequire(ClientRoot and findChild(ClientRoot, "EggState"))
local PlotState = safeRequire(ClientRoot and findChild(ClientRoot, "PlotState"))
local AssetRoster = safeRequire(ClientRoot and findChild(ClientRoot, "AssetRoster"))
local BaseUpgradeLib = safeRequire(ClientRoot and findChild(ClientRoot, "BaseUpgrade"))
local TreadmillUtil = safeRequire(UtilFolder and findChild(UtilFolder, "TreadmillUtil"))
local EggRecords = safeRequire(UtilFolder and findChild(UtilFolder, "EggRecords"))
local AssetItems = safeRequire(UtilFolder and findChild(UtilFolder, "AssetItems"))
local MutationsLib = safeRequire(ModulesFolder and findChild(ModulesFolder, "Mutations"))
local Assets = safeRequire(DataRoot and findChild(DataRoot, "Assets"))
local Trails = safeRequire(DataRoot and findChild(DataRoot, "Trails"))
local Treadmills = safeRequire(DataRoot and findChild(DataRoot, "Treadmills"))
local RarityLib = safeRequire(DataRoot and findChild(DataRoot, "Rarity"))
local GuardsLib = safeRequire(DataRoot and findChild(DataRoot, "Guards"))
local GameplayBalance = safeRequire(FlagsFolder and findChild(FlagsFolder, "GameplayBalance"))





local DEFAULTS = {
	
	menuKey = "RightShift",

	
	stealNotify = true,
	stealAutoHatch = true,
	glideTravel = true,
	speedBoostMult = 1.35,

	
	trainTargetSpeedPower = 0,

	
	autoEquipBest = true,
	autoSellCommon = true,
	autoSellUncommon = true,
	autoSellRare = false,
	autoSellEpic = false,
	sellWeakPets = true,
	sellWeakMaxRank = 2,

	
	autoUpgradeBase = true,
	autoUpgradeTreadmill = true,
	autoBuyTrails = true,
	autoRedeemCodex = true,

	
	afkStealSeconds = 120,
	afkTrainSeconds = 90,

	
	stealEnabled = false,
	trainEnabled = false,
	hatchEnabled = false,
	afkLoopEnabled = false,
	speedBoostEnabled = false,
}

local ACTIVE_FLAGS = {
	stealEnabled = true,
	trainEnabled = true,
	hatchEnabled = true,
	afkLoopEnabled = true,
	speedBoostEnabled = true,
}

local cfg = {}
for key, value in pairs(DEFAULTS) do
	cfg[key] = value
end

local running = true
local Window = nil
local WindUI = nil
local winduiScreens = {}
local api = {}
local elements = {}
local suppress = 0
local configLoading = false
local configObj = nil
local configInfo = nil
local controlsPara = nil
local heroPara = nil

local stealStatusPara, stealStatsPara
local trainStatusPara, trainStatsPara
local hatchStatusPara, hatchStatsPara
local progStatusPara, progStatsPara, upgradesInfoPara
local afkStatusPara, afkPhasePara
local overviewStatusPara, overviewStatsPara

local scheduleSave, saveConfigNow, reloadConfigFromDisk, resetConfigDefaults
local applyMenuKey
local startSteal, stopSteal, startTrain, stopTrain, startHatch, stopHatch, startAFK, stopAFK
local runProgressionNow, runPlaceHatchNow, runSellWeakNow
local doPlaceAndHatch, doStealOne, doTreadmillTrain, escapeAndClaim
local notify, setToggleProgrammatic, setSliderProgrammatic

local sessionStats = {
	startedAt = os.clock(),
	eggsStolen = 0,
	hatched = 0,
	bestEgg = nil,
	bestEggValue = 0,
	bestEggArea = nil,
}

local stealing = {
	running = false,
	status = "Idle",
	fails = 0,
	lastResult = "Idle",
	lastStolenAt = 0,
	stolen = 0,
}

local train = {
	running = false,
	status = "Idle",
	sessionStart = 0,
	spStart = 0,
	lastResult = "",
}

local hatchStats = {
	placed = 0,
	hatched = 0,
	lastHatchAt = 0,
	lastAction = "Idle",
}

local prog = {
	lastAction = "Idle - nothing bought yet",
	lastSweepAt = 0,
	lastBaseTry = 0,
	lastTreadmillTry = 0,
	lastTreadmillUpgradeAt = 0,
	lastTrailTry = 0,
	lastCodexAt = 0,
	lastSellWeakAt = 0,
	lastAutoSellWriteAt = 0,
	lastAutoSellSig = nil,
	autoSellInitialized = false,
	lastEquipAt = 0,
	nextEquipAt = 0,
}

local afk = {
	running = false,
	phase = "idle",
	status = "Idle",
	detail = "AFK loop is off",
	phaseStart = 0,
	cycles = 0,
	eggs = 0,
}

local treadmill = {
	beltId = nil,
	beltMult = 0,
	nextAwardAt = 0,
	lastRenderCheck = 0,
	renderHasMe = false,
	lastWearLimitAt = 0,
	wearLimit = nil,
}

local claimWatch = {
	claimed = false,
	info = nil,
	at = 0,
}

local equipState = {
	lastEquipAt = 0,
	nextEquipAt = 0,
}

local connections = {}

local function track(conn)
	connections[#connections + 1] = conn
	return conn
end





local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print(string.format("[%s] %s", SCRIPT_NAME, table.concat(parts, " ")))
end

local NUMBER_SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc", "Ud", "Dd", "Td" }

local function fmt(n)
	n = tonumber(n) or 0
	local absN = math.abs(n)
	if absN < 1000 then
		if n == math.floor(n) then
			return tostring(n)
		end
		return string.format("%.1f", n)
	end
	local idx = math.floor(math.log10(absN) / 3)
	idx = math.clamp(idx, 1, #NUMBER_SUFFIXES - 1)
	return string.format("%.2f%s", n / (1000 ^ idx), NUMBER_SUFFIXES[idx + 1])
end

local function formatDuration(seconds)
	seconds = math.max(0, math.floor(tonumber(seconds) or 0))
	if seconds >= 3600 then
		return string.format("%dh %02dm", math.floor(seconds / 3600), math.floor((seconds % 3600) / 60))
	end
	return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function countTable(t)
	local n = 0
	if type(t) == "table" then
		for _ in pairs(t) do
			n += 1
		end
	end
	return n
end

local function getSnapshot()
	if SaveLib then
		local ok, snap = pcall(function()
			return SaveLib.Await(LocalPlayer)
		end)
		if ok and type(snap) == "table" then
			return snap
		end
	end
	return {}
end

local function getCharacter()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health <= 0 then
		return nil
	end
	return char, hum, hrp
end

local function isKnockedDown(hum)
	if not hum then
		return true
	end
	if hum.PlatformStand == true or hum.Sit == true then
		return true
	end
	local ok, state = pcall(function()
		return hum:GetState()
	end)
	if ok then
		if state == Enum.HumanoidStateType.Ragdoll
			or state == Enum.HumanoidStateType.FallingDown
			or state == Enum.HumanoidStateType.PlatformStanding
			or state == Enum.HumanoidStateType.Dead
			or state == Enum.HumanoidStateType.GettingUp
		then
			return true
		end
	end
	return false
end

local function horizontalDist(a, b)
	return (Vector3.new(a.X, 0, a.Z) - Vector3.new(b.X, 0, b.Z)).Magnitude
end

local function fmtPos(v)
	return string.format("%.1f,%.1f,%.1f", v.X, v.Y, v.Z)
end

local function getSpeedPower()
	return tonumber(getSnapshot().SpeedPower) or 10
end

local function getBaseWalkSpeed()
	local sp = getSpeedPower()
	local walk = 16
	if TreadmillUtil and type(TreadmillUtil.SpeedPowerToWalkSpeed) == "function" then
		local ok, res = pcall(TreadmillUtil.SpeedPowerToWalkSpeed, sp)
		if ok and type(res) == "number" then
			walk = res
		end
	end
	local mult = 1
	if EggState and type(EggState.ReadCarryState) == "function" then
		local ok, carry = pcall(EggState.ReadCarryState)
		if ok and type(carry) == "table" and tonumber(carry.SpeedMultiplier) then
			mult = tonumber(carry.SpeedMultiplier)
		end
	end
	if not mult or mult <= 0 then
		mult = 1
	end
	return walk * mult, walk
end

local function getMyPlot()
	if not PlotState or type(PlotState.ResolvePlot) ~= "function" then
		return nil
	end
	local ok, plot = pcall(PlotState.ResolvePlot)
	if ok and type(plot) == "table" then
		return plot
	end
	return nil
end

local function isInPlot(pos)
	if not pos then
		return false
	end
	if PlotState and type(PlotState.ContainsLocalPoint) == "function" then
		local ok, res = pcall(PlotState.ContainsLocalPoint, pos)
		if ok then
			return res == true
		end
	end
	local plot = getMyPlot()
	if not plot or not plot.PetArea then
		return false
	end
	local pa = plot.PetArea
	local lp = pa.CFrame:PointToObjectSpace(pos)
	local half = pa.Size * 0.5
	return math.abs(lp.X) <= half.X + 4 and math.abs(lp.Z) <= half.Z + 4
end

local function getFieldEggRecords()
	if not EggState or type(EggState.ReadFieldEggs) ~= "function" then
		return {}
	end
	local ok, res = pcall(EggState.ReadFieldEggs)
	if ok and type(res) == "table" and type(res.Records) == "table" then
		return res.Records
	end
	return {}
end

local function getOwnedEggs()
	if not EggState or type(EggState.ReadOwnerEggs) ~= "function" then
		return {}
	end
	local ok, res = pcall(EggState.ReadOwnerEggs, LocalPlayer.UserId)
	if ok and type(res) == "table" then
		return res
	end
	return {}
end

local function getCarryState()
	if not EggState or type(EggState.ReadCarryState) ~= "function" then
		return nil
	end
	local ok, res = pcall(EggState.ReadCarryState)
	if ok and type(res) == "table" then
		return res
	end
	return nil
end

local function getSepLine()
	local world = Workspace:FindFirstChild("World")
	local areas = world and world:FindFirstChild("Areas")
	return areas and areas:FindFirstChild("SeparationLine") or nil
end

local function getGuardAreasFolder()
	local world = Workspace:FindFirstChild("World")
	local areas = world and world:FindFirstChild("Areas")
	return areas and areas:FindFirstChild("GuardAreas") or nil
end

local function findAreaModel(areaId, pos)
	local folder = getGuardAreasFolder()
	if not folder then
		return nil
	end
	if type(areaId) == "string" then
		local exact = folder:FindFirstChild(areaId)
		if exact and exact:IsA("Model") then
			return exact
		end
	end
	if pos then
		for _, m in ipairs(folder:GetChildren()) do
			if m:IsA("Model") then
				local bounds = m:FindFirstChild("Bounds")
				if bounds and bounds:IsA("BasePart") then
					local lp = bounds.CFrame:PointToObjectSpace(pos)
					local half = bounds.Size * 0.5
					if math.abs(lp.X) <= half.X and math.abs(lp.Z) <= half.Z then
						return m
					end
				end
			end
		end
	end
	return nil
end

local function getAreaRequirements(areaId, pos)
	local area = findAreaModel(areaId, pos)
	if not area then
		return nil, nil
	end
	local attr = area:GetAttribute("GuardEscapeSpeeds")
	if typeof(attr) == "Vector2" then
		return attr.X, attr.Y
	end
	return nil, nil
end

local function guardConfigFor(areaId, pos)
	if not (GuardsLib and type(GuardsLib.Directory) == "table") then
		return nil
	end
	local dir = GuardsLib.Directory
	local exact = type(areaId) == "string" and dir[areaId] or nil
	if type(exact) == "table" then
		return exact
	end
	local best = nil
	if type(areaId) == "string" then
		for id, cfgG in pairs(dir) do
			if type(cfgG) == "table" and type(id) == "string" and (id:sub(1, #areaId) == areaId or areaId:sub(1, #id) == id) then
				if not best or (tonumber(cfgG.WalkSpeed) or 0) > (tonumber(best.WalkSpeed) or 0) then
					best = cfgG
				end
			end
		end
	end
	return best
end

local function canEscapeArea(areaId, pos, baseWalk, sp)
	local reqSP, reqWalk = getAreaRequirements(areaId, pos)
	if not (reqSP and reqWalk) then
		return false
	end
	if sp < reqSP * 1.08 then
		return false
	end
	if baseWalk * 0.8 < reqWalk then
		return false
	end
	local g = guardConfigFor(areaId, pos)
	if not g then
		return false
	end
	local gw = tonumber(g.WalkSpeed) or 0
	local flat = tonumber(g.FlatRadius) or 20
	local hit = tonumber(g.HitDistance) or 4
	if gw <= 0 or flat <= 0 then
		return false
	end
	local vP = baseWalk * 0.9
	if vP <= gw then
		return false
	end
	local dStar = flat * (2 * (vP / gw) - 1)
	return dStar >= hit + 4.5
end





local function payoutFactor(scale)
	local s = math.max(tonumber(scale) or 1, 0.01)
	local steep = 1.85
	local knee = 5
	local taper = 1.2
	if GameplayBalance and GameplayBalance.Earnings then
		steep = tonumber(GameplayBalance.Earnings.STEEP_SCALE_POWER) or steep
		knee = tonumber(GameplayBalance.Earnings.TAPER_KNEE_SCALE) or knee
		taper = tonumber(GameplayBalance.Earnings.TAPERED_SCALE_POWER) or taper
	end
	if s <= knee then
		return s ^ steep
	end
	return (knee ^ steep) * ((s / knee) ^ taper)
end

local function eggScore(rec)
	local info = Assets and Assets.Directory and Assets.Directory[rec.AssetCategory]
	local earn = 1
	if info and tonumber(info.EarningRate) then
		earn = tonumber(info.EarningRate)
	end
	local mutMult = 1
	if MutationsLib and type(MutationsLib.EarningsFor) == "function" then
		local ok, res = pcall(MutationsLib.EarningsFor, rec.Mutations or {})
		if ok and type(res) == "number" then
			mutMult = res
		end
	end
	local rank = 1
	if info and info.Rarity and tonumber(info.Rarity.Rank) then
		rank = tonumber(info.Rarity.Rank)
	end
	local growth = 60
	if info and info.Egg and tonumber(info.Egg.GrowthTime) then
		growth = tonumber(info.Egg.GrowthTime)
	end
	local value = earn * payoutFactor(rec.AssetScale) * mutMult
	return value, rank, growth
end

local function candidateAreasSummary(sp)
	local baseWalk = 16
	if TreadmillUtil and type(TreadmillUtil.SpeedPowerToWalkSpeed) == "function" then
		local ok, res = pcall(TreadmillUtil.SpeedPowerToWalkSpeed, sp)
		if ok and type(res) == "number" then
			baseWalk = res
		end
	end
	local folder = getGuardAreasFolder()
	local lines = {}
	if folder then
		for _, area in ipairs(folder:GetChildren()) do
			if area:IsA("Model") then
				local bounds = area:FindFirstChild("Bounds")
				local pos = bounds and bounds:IsA("BasePart") and bounds.Position or nil
				local attr = area:GetAttribute("GuardEscapeSpeeds")
				if typeof(attr) == "Vector2" and pos and canEscapeArea(area.Name, pos, baseWalk, sp) then
					lines[#lines + 1] = area.Name
				end
			end
		end
	end
	table.sort(lines)
	return lines
end

local function chooseBestEgg()
	local sp = getSpeedPower()
	local _, baseWalk = getBaseWalkSpeed()
	local plot = getMyPlot()
	local center = plot and plot.CenterPoint and plot.CenterPoint.Position or Vector3.new(522, 70, -483)
	local records = getFieldEggRecords()
	local best, bestValue, bestRank, bestDist, bestArea
	for _, rec in ipairs(records) do
		if type(rec) == "table" and rec.State == "Slot" and rec.Uid ~= nil and rec.AssetCategory ~= nil then
			local recPos = rec.BoundsCFrame and rec.BoundsCFrame.Position or rec.BottomCFrame.Position
			if canEscapeArea(rec.AreaId, recPos, baseWalk, sp) then
				local eggPos = rec.BottomCFrame.Position
				local dist = horizontalDist(eggPos, center)
				local value, rank = eggScore(rec)
				if value > 0 then
					local better = false
					if not best then
						better = true
					elseif value > bestValue * 1.02 then
						better = true
					elseif value >= bestValue * 0.98 and dist < bestDist then
						better = true
					end
					if better then
						best, bestValue, bestRank, bestDist, bestArea = rec, value, rank, dist, rec.AreaId
					end
				end
			end
		end
	end
	return best, bestValue, bestRank, bestDist, bestArea
end





if Remotes then
	if Remotes.Treadmill and Remotes.Treadmill.AssignedBeltShifted then
		track(Remotes.Treadmill.AssignedBeltShifted.OnClientEvent:Connect(function(id, mult, nextAt)
			treadmill.beltId = id
			treadmill.beltMult = tonumber(mult) or 0
			treadmill.nextAwardAt = tonumber(nextAt) or 0
			if id ~= nil then
				log("[treadmill] entered", tostring(id), "x" .. tostring(mult))
				if train.running then
					train.status = "Training SpeedPower on treadmill"
				end
			else
				log("[treadmill] left")
			end
		end))
	end
end

if EggState and EggState.FieldClaimed then
	track(EggState.FieldClaimed:Connect(function(info)
		if type(info) ~= "table" then
			return
		end
		claimWatch.claimed = true
		claimWatch.info = info
		claimWatch.at = os.clock()
		local cat = tostring(info.AssetCategory or "Egg")
		local disp = tostring(info.DisplayName or (cat .. " Egg"))
		local rarity = info.Rarity
		if type(rarity) == "table" then
			rarity = rarity.DisplayName or rarity._id or "Common"
		end
		rarity = tostring(rarity or "Common")
		local infoAsset = Assets and Assets.Directory and Assets.Directory[cat]
		local earn = infoAsset and tonumber(infoAsset.EarningRate) or 0
		sessionStats.eggsStolen += 1
		stealing.stolen += 1
		stealing.lastStolenAt = os.clock()
		if earn > (sessionStats.bestEggValue or 0) then
			sessionStats.bestEggValue = earn
			sessionStats.bestEgg = disp
			sessionStats.bestEggArea = nil
		end
		log("[steal] claimed", disp, rarity, cat, "baseEarn=" .. tostring(earn))
		if running and cfg.stealNotify then
			notify("Egg stolen!  " .. rarity, string.format("%s  -  base $%s/s", disp, fmt(earn)), "egg", 3, false)
		end
	end))
end





local function currentBoostMult()
	if not cfg.speedBoostEnabled then
		return 1
	end
	local m = tonumber(cfg.speedBoostMult) or 1.25
	return math.clamp(m, 1, 1.4)
end

local function stopCharacterMovement()
	local char, hum, hrp = getCharacter()
	if char and hum and hrp then
		pcall(function()
			hum:MoveTo(hrp.Position)
		end)
	end
end





local function groundGlideTo(target, opts)
	opts = opts or {}
	local stopCheck = opts.stopCheck
	local tol = tonumber(opts.tol) or 3
	local timeout = tonumber(opts.timeout) or 25
	local char, hum, hrp = getCharacter()
	if not char then
		return false, "no character"
	end
	local allowedWalk = getBaseWalkSpeed()
	local mult = math.clamp(currentBoostMult(), 1, 1.4)
	local speed = math.max(10, allowedWalk * mult * 0.98)
	local hb = RunService.Heartbeat:Connect(function()
		if not running then
			return
		end
		if treadmill.beltId ~= nil then
			return
		end
		local c, h, r = getCharacter()
		if not c or not h or not r then
			return
		end
		local flat = Vector3.new(target.X - r.Position.X, 0, target.Z - r.Position.Z)
		if flat.Magnitude < 0.5 then
			r.AssemblyLinearVelocity = Vector3.new(0, r.AssemblyLinearVelocity.Y, 0)
			return
		end
		local dir = flat.Unit
		pcall(function()
			r.AssemblyLinearVelocity = Vector3.new(dir.X * speed, r.AssemblyLinearVelocity.Y, dir.Z * speed)
		end)
	end)
	local t0 = os.clock()
	local lastCheck = t0
	local lastPos = hrp.Position
	local reached = false
	local failReason = nil
	while os.clock() - t0 < timeout do
		if not running then
			failReason = "unloaded"
			break
		end
		if stopCheck and stopCheck() then
			failReason = "stopped"
			break
		end
		char, hum, hrp = getCharacter()
		if not char then
			failReason = "dead"
			break
		end
		if horizontalDist(hrp.Position, target) <= tol then
			reached = true
			break
		end
		local now = os.clock()
		if now - lastCheck >= 0.8 then
			if horizontalDist(hrp.Position, lastPos) < 1.4 then
				failReason = "stuck"
				break
			end
			lastPos = hrp.Position
			lastCheck = now
		end
		task.wait(0.07)
	end
	if hb then
		hb:Disconnect()
		hb = nil
	end
	char, hum, hrp = getCharacter()
	if char and hum and hrp then
		pcall(function()
			hrp.AssemblyLinearVelocity = Vector3.new(0, hrp.AssemblyLinearVelocity.Y, 0)
			hum:MoveTo(hrp.Position)
		end)
	end
	if reached then
		return true, "glide"
	end
	return false, failReason or "glide timeout"
end

local function navigateTo(target, opts)
	opts = opts or {}
	local stopCheck = opts.stopCheck
	local tol = tonumber(opts.tol) or 3
	local timeout = tonumber(opts.timeout) or 25
	local char, hum, hrp = getCharacter()
	if not char then
		return false, "no character"
	end
	if cfg.glideTravel and not opts.noGlide and treadmill.beltId == nil then
		if horizontalDist(hrp.Position, target) > 22 then
			local okG, gErr = groundGlideTo(target, { stopCheck = stopCheck, tol = math.max(tol, 3), timeout = timeout })
			if okG then
				return true, "glide"
			end
			if gErr == "stopped" or gErr == "dead" or gErr == "unloaded" then
				return false, gErr
			end
			char, hum, hrp = getCharacter()
			if not char then
				return false, "dead"
			end
		end
	end
	local boost = currentBoostMult()
	local hb = nil
	if boost > 1.001 then
		hb = RunService.Heartbeat:Connect(function()
			if not running or not cfg.speedBoostEnabled then
				return
			end
			if treadmill.beltId ~= nil then
				return
			end
			local c, h = getCharacter()
			if not h then
				return
			end
			local want = getBaseWalkSpeed() * boost
			if math.abs(h.WalkSpeed - want) > 0.05 then
				pcall(function()
					h.WalkSpeed = want
				end)
			end
		end)
	end
	local function cleanup()
		if hb then
			hb:Disconnect()
			hb = nil
		end
		if boost > 1.001 then
			local c, h = getCharacter()
			if c and h then
				pcall(function()
					h.WalkSpeed = getBaseWalkSpeed()
				end)
			end
		end
	end
	local function stopHere()
		local c, h, r = getCharacter()
		if c and h and r then
			pcall(function()
				h:MoveTo(r.Position)
			end)
		end
	end
	local t0 = os.clock()
	local lastCheck = t0
	local lastPos = hrp.Position
	local stuck = 0
	local side = 1
	local reached = false
	local failReason = nil
	while os.clock() - t0 < timeout do
		if not running then
			failReason = "unloaded"
			break
		end
		if stopCheck and stopCheck() then
			failReason = "stopped"
			break
		end
		char, hum, hrp = getCharacter()
		if not char then
			failReason = "dead"
			break
		end
		local d = horizontalDist(hrp.Position, target)
		if d <= tol and math.abs(hrp.Position.Y - target.Y) < 16 then
			reached = true
			break
		end
		local now = os.clock()
		if now - lastCheck >= 1.0 then
			local moved = horizontalDist(hrp.Position, lastPos)
			if moved < 1.3 then
				stuck += 1
				pcall(function()
					hum.Jump = true
				end)
				if stuck == 2 or stuck == 4 or stuck == 6 then
					local dir = Vector3.new(target.X - hrp.Position.X, 0, target.Z - hrp.Position.Z)
					if dir.Magnitude > 0.1 then
						dir = dir.Unit
					else
						dir = Vector3.new(0, 0, 1)
					end
					local perp = Vector3.new(-dir.Z, 0, dir.X) * (side * (4 + stuck))
					side = -side
					pcall(function()
						hum:MoveTo(hrp.Position + perp)
					end)
					task.wait(0.45)
				end
				if stuck >= 7 then
					failReason = "stuck"
					break
				end
			else
				stuck = 0
			end
			lastPos = hrp.Position
			lastCheck = now
		end
		pcall(function()
			hum:MoveTo(Vector3.new(target.X, hrp.Position.Y, target.Z))
		end)
		task.wait(0.16)
	end
	cleanup()
	stopHere()
	if reached then
		return true, "ok"
	end
	return false, failReason or "timeout"
end

local function goToPlotInterior(stopCheck, timeout)
	local plot = getMyPlot()
	if not plot then
		return false, "no plot"
	end
	local char, hum, hrp = getCharacter()
	if not char then
		return false, "no character"
	end
	if isInPlot(hrp.Position) then
		return true, "inside"
	end
	local pa = plot.PetArea
	local cp = plot.CenterPoint
	local cx = cp.Position.X
	local northZ = pa.Position.Z + pa.Size.Z * 0.5
	
	
	local y = hrp.Position.Y
	local gateFront = Vector3.new(cx + 0.3, y, northZ + 7.5)
	local gateIn = Vector3.new(cx + 0.3, y, northZ - 4.5)
	local westPoint = Vector3.new(cx - 18, y, northZ + 7.5)
	timeout = timeout or 35
	local pos = hrp.Position
	if horizontalDist(pos, gateFront) > 6 then
		if pos.X < 640 then
			local okNav = navigateTo(westPoint, { timeout = timeout, tol = 3.5, stopCheck = stopCheck })
			if not okNav and stopCheck and stopCheck() then
				return false, "stopped"
			end
			navigateTo(gateFront, { timeout = 12, tol = 3.0, stopCheck = stopCheck })
		else
			local okNav = navigateTo(gateFront, { timeout = timeout, tol = 3.0, stopCheck = stopCheck })
			if not okNav and stopCheck and stopCheck() then
				return false, "stopped"
			end
		end
	end
	navigateTo(gateIn, { timeout = 8, tol = 3.0, stopCheck = stopCheck, noGlide = true })
	char, hum, hrp = getCharacter()
	if hrp and isInPlot(hrp.Position) then
		return true, "inside"
	end
	local inside = Vector3.new(cx, (hrp and hrp.Position.Y) or 70, northZ - 12)
	navigateTo(inside, { timeout = 10, tol = 4, stopCheck = stopCheck, noGlide = true })
	char, hum, hrp = getCharacter()
	if hrp and isInPlot(hrp.Position) then
		return true, "inside"
	end
	return false, "could not enter plot"
end


local function leavePlotToOutside(stopCheck)
	local plot = getMyPlot()
	if not plot then
		return false
	end
	local char, hum, hrp = getCharacter()
	if not char then
		return false
	end
	if not isInPlot(hrp.Position) then
		return true
	end
	local pa = plot.PetArea
	local cp = plot.CenterPoint
	local cx = cp.Position.X
	local northZ = pa.Position.Z + pa.Size.Z * 0.5
	
	
	if hrp.Position.Z > northZ + 2 then
		return true
	end
	local y = hrp.Position.Y
	local gateIn = Vector3.new(cx + 0.3, y, northZ - 4.5)
	local gateFront = Vector3.new(cx + 0.3, y, northZ + 7.5)
	navigateTo(gateIn, { timeout = 10, tol = 3.0, stopCheck = stopCheck, noGlide = true })
	navigateTo(gateFront, { timeout = 8, tol = 3.0, stopCheck = stopCheck, noGlide = true })
	return true
end





local function serverRenderHasMe()
	local now = os.clock()
	if now - (treadmill.lastRenderCheck or 0) < 0.8 then
		return treadmill.renderHasMe == true
	end
	treadmill.lastRenderCheck = now
	local res = false
	if Remotes and Remotes.Treadmill and Remotes.Treadmill.AskRenderSnapshot then
		local ok, snap = pcall(function()
			return Remotes.Treadmill.AskRenderSnapshot:InvokeServer()
		end)
		if ok and type(snap) == "table" then
			for _, v in pairs(snap) do
				if v == LocalPlayer.UserId then
					res = true
					break
				end
			end
		end
	end
	treadmill.renderHasMe = res
	return res
end

local function isOnBelt()
	return treadmill.beltId ~= nil or serverRenderHasMe()
end

local function goToTreadmillPad(stopCheck)
	local plot = getMyPlot()
	if not plot then
		return false, "no plot"
	end
	local bottom = plot.PlotFolder:FindFirstChild("TreadmillBottom", true)
	if not bottom then
		return false, "no treadmill pad"
	end
	local char, hum, hrp = getCharacter()
	if not char then
		return false, "no character"
	end
	if isInPlot(hrp.Position) and horizontalDist(hrp.Position, bottom.Position) > 8 then
		leavePlotToOutside(stopCheck)
	elseif not isInPlot(hrp.Position) and horizontalDist(hrp.Position, bottom.Position) > 20 then
		goToPlotInterior(stopCheck)
	end
	for _ = 1, 4 do
		if stopCheck and stopCheck() then
			return false, "stopped"
		end
		char, hum, hrp = getCharacter()
		if not char then
			return false, "dead"
		end
		local target = Vector3.new(bottom.Position.X, hrp.Position.Y, bottom.Position.Z)
		if horizontalDist(hrp.Position, target) > 2 then
			navigateTo(target, { timeout = 22, tol = 1.6, stopCheck = stopCheck })
		end
		local t0 = os.clock()
		while os.clock() - t0 < 2.2 do
			if treadmill.beltId ~= nil then
				return true, "belt"
			end
			if stopCheck and stopCheck() then
				return false, "stopped"
			end
			if serverRenderHasMe() then
				treadmill.beltId = treadmill.beltId or "Treadmill"
				local snap = getSnapshot()
				local okG, cfgT = pcall(function()
					return Treadmills and Treadmills.GetByUpgradeLevel(tonumber(snap.TreadmillUpgradeLevel) or 1)
				end)
				if okG and cfgT then
					treadmill.beltMult = tonumber(cfgT.SpeedMultiplier) or treadmill.beltMult
				end
				return true, "belt"
			end
			task.wait(0.15)
		end
		char, hum, hrp = getCharacter()
		if char then
			pcall(function()
				hum:MoveTo(Vector3.new(bottom.Position.X, hrp.Position.Y, bottom.Position.Z + 4))
			end)
			task.wait(0.35)
			pcall(function()
				hum:MoveTo(Vector3.new(bottom.Position.X, hrp.Position.Y, bottom.Position.Z))
			end)
			task.wait(0.5)
		end
	end
	return false, "could not step onto treadmill"
end

local function leaveTreadmill()
	if isOnBelt() then
		pcall(function()
			Remotes.Treadmill.AskDoff:InvokeServer()
		end)
		local t0 = os.clock()
		while os.clock() - t0 < 2.0 and (treadmill.beltId ~= nil or serverRenderHasMe()) do
			task.wait(0.12)
		end
	end
	treadmill.beltId = nil
	treadmill.beltMult = 0
	local plot = getMyPlot()
	local bottom = plot and plot.PlotFolder:FindFirstChild("TreadmillBottom", true)
	local char, hum, hrp = getCharacter()
	if bottom and char and hrp and horizontalDist(hrp.Position, bottom.Position) < 4.5 then
		local away = Vector3.new(bottom.Position.X + 11, hrp.Position.Y, bottom.Position.Z + 1)
		navigateTo(away, { timeout = 4, tol = 2.5 })
	end
end





escapeAndClaim = function(rec, stopCheck)
	local sep = getSepLine()
	local sepX = sep and sep.Position.X or 552.2
	local char, hum, hrp = getCharacter()
	if not char then
		return false, "no character"
	end
	local safeX = sepX - 12
	local dist = math.max(0, hrp.Position.X - safeX)
	local _, baseWalk = getBaseWalkSpeed()
	local okC, carry = pcall(EggState.ReadCarryState)
	local carryMult = okC and type(carry) == "table" and tonumber(carry.SpeedMultiplier) or 1
	if not carryMult or carryMult <= 0 then
		carryMult = 1
	end
	local speed = math.max(10, baseWalk * carryMult * (currentBoostMult() or 1))
	local timeout = math.max(16, (dist / math.max(10, speed * 0.75)) * 1.8 + 12)
	local target = Vector3.new(safeX, hrp.Position.Y, hrp.Position.Z)
	stealing.status = "Escaping with " .. tostring(rec.AssetCategory or "egg")
	log("[steal] escaping", tostring(rec.AssetCategory), "to x=" .. string.format("%.1f", safeX), "dist=" .. string.format("%.0f", dist), "carryMult=" .. string.format("%.2f", carryMult), "timeout=" .. string.format("%.0f", timeout))
	local escStop = function()
		if claimWatch.claimed then
			return true
		end
		if stopCheck and stopCheck() then
			return true
		end
		return false
	end
	navigateTo(target, { timeout = timeout, tol = 2.5, stopCheck = escStop })
	local tWait = os.clock()
	while os.clock() - tWait < 1.4 do
		local owned = getOwnedEggs()
		if claimWatch.claimed or owned[rec.Uid] ~= nil then
			break
		end
		local cs = getCarryState()
		if cs and not cs.IsCarrying then
			task.wait(0.25)
			break
		end
		task.wait(0.12)
	end
	local owned = getOwnedEggs()
	local cur = nil
	if EggState and type(EggState.ReadFieldEgg) == "function" then
		local okR, r = pcall(EggState.ReadFieldEgg, rec.Uid)
		if okR then
			cur = r
		end
	end
	local cs = getCarryState()
	if claimWatch.claimed or owned[rec.Uid] ~= nil then
		return true, "claimed"
	end
	local state = cur and cur.State or "gone"
	local reason = string.format("not claimed (state=%s carrying=%s x=%.0f)", tostring(state), tostring(cs and cs.IsCarrying), hrp.Position.X)
	return false, reason
end





local function doEquipBest(silent)
	if not (Remotes and Remotes.Haul and Remotes.Haul.WearBest) then
		return false
	end
	local now = os.clock()
	if now < (prog.nextEquipAt or 0) then
		return false
	end
	prog.nextEquipAt = now + 6.0
	local ok, a, b = pcall(function()
		return Remotes.Haul.WearBest:InvokeServer()
	end)
	if ok and a == true then
		prog.lastEquipAt = now
		if not silent then
			log("[equip] WearBest ok")
		end
		return true
	end
	local reason = ""
	if not ok then
		reason = tostring(a)
	elseif type(b) == "string" then
		reason = b
	elseif type(a) == "string" then
		reason = a
	elseif type(a) == "table" then
		reason = tostring(a[2] or a[1] or "")
	end
	if not silent or reason ~= "" then
		log("[equip] WearBest failed:", reason)
	end
	if reason == "DEBOUNCE" or reason == "LOCKED" then
		prog.nextEquipAt = now + 3.0
	end
	return false
end

local function doBaseUpgrade(silent)
	if not (Remotes and Remotes.Homestead and Remotes.Homestead.AskBaseTierRaise) then
		return false
	end
	local now = os.clock()
	if now - (prog.lastBaseTry or 0) < 8 then
		return false
	end
	if not (BaseUpgradeLib and type(BaseUpgradeLib.ResolveNextTier) == "function") then
		return false
	end
	local snap = getSnapshot()
	local okN, nextLvl, nextCfg = pcall(BaseUpgradeLib.ResolveNextTier, snap)
	if not okN or type(nextCfg) ~= "table" then
		return false
	end
	local cost = tonumber(nextCfg.Cost) or 0
	local money = tonumber(snap.Money) or 0
	if cost <= 0 or money < cost then
		return false
	end
	prog.lastBaseTry = now
	local ok, err = pcall(function()
		Remotes.Homestead.AskBaseTierRaise:FireServer()
	end)
	if ok then
		log("[upgrade] base -> level", tostring(nextLvl), "cost", tostring(cost))
		if not silent then
			notify("Base upgrade", string.format("Buying base level %d for $%s", tonumber(nextLvl) or 0, fmt(cost)), "trending-up", 3, false)
		end
		return true
	end
	log("[upgrade] base request failed", tostring(err))
	return false
end

local function doTreadmillUpgrade(silent)
	if not (Remotes and Remotes.Treadmill and Remotes.Treadmill.AskTierRaise and Treadmills) then
		return false
	end
	local now = os.clock()
	if now - (prog.lastTreadmillTry or 0) < 8 then
		return false
	end
	local snap = getSnapshot()
	if (tonumber(snap.BaseUpgradeLevel) or 0) <= 0 then
		return false
	end
	local lvl = tonumber(snap.TreadmillUpgradeLevel) or 0
	local okG, nextCfg = pcall(function()
		return Treadmills.GetByUpgradeLevel(lvl + 1)
	end)
	if not okG or type(nextCfg) ~= "table" then
		return false
	end
	local price = tonumber(nextCfg.Price) or 0
	local money = tonumber(snap.Money) or 0
	if price <= 0 or money < price then
		return false
	end
	prog.lastTreadmillTry = now
	local okCall, a, b = pcall(function()
		return Remotes.Treadmill.AskTierRaise:InvokeServer(nextCfg._id)
	end)
	if okCall and a == true then
		prog.lastTreadmillUpgradeAt = now
		log("[upgrade] treadmill ->", tostring(nextCfg._id), "price", tostring(price))
		if not silent then
			notify("Treadmill upgrade", string.format("%s (x%s speed gain) purchased", tostring(nextCfg.DisplayName or nextCfg._id), tostring(nextCfg.SpeedMultiplier)), "zap", 3, false)
		end
		return true
	end
	log("[upgrade] treadmill failed:", tostring(okCall and b or a))
	return false
end

local function bestOwnedTrail(snap)
	local owned = snap.TrailInventory or {}
	local bestId, bestMult = nil, 0
	if Trails and type(Trails.Directory) == "table" then
		for id, flag in pairs(owned) do
			if flag == true and id ~= "AdminTrail" then
				local info = Trails.Directory[id]
				local mult = info and tonumber(info.SpeedMultiplier) or 0
				if mult > bestMult + 1e-9 then
					bestId, bestMult = id, mult
				end
			end
		end
	end
	return bestId, bestMult
end

local function bestTrailAffordable(snap)
	if not (Trails and type(Trails.Directory) == "table") then
		return nil
	end
	local owned = snap.TrailInventory or {}
	local money = tonumber(snap.Money) or 0
	local _, ownedBestMult = bestOwnedTrail(snap)
	local best, bestMult, bestPrice
	for id, info in pairs(Trails.Directory) do
		if type(info) == "table" and id ~= "AdminTrail" and not owned[id] then
			local price = tonumber(info.Price) or 0
			local mult = tonumber(info.SpeedMultiplier) or 0
			if price > 0 and mult > 0 and price <= money and mult > (ownedBestMult or 0) + 1e-9 then
				if not best or mult > bestMult + 1e-9 or (math.abs(mult - bestMult) <= 1e-9 and price < bestPrice) then
					best, bestMult, bestPrice = id, mult, price
				end
			end
		end
	end
	return best, bestMult, bestPrice
end

local function doBuyBestTrail(silent)
	if not (Remotes and Remotes.Trailwear and Remotes.Trailwear.AskPurchase and Remotes.Trailwear.AskChoose) then
		return false
	end
	local now = os.clock()
	if now - (prog.lastTrailTry or 0) < 5 then
		return false
	end
	local snap = getSnapshot()
	local owned = snap.TrailInventory or {}
	local ownedBestId, ownedBestMult = bestOwnedTrail(snap)
	local equipped = snap.EquippedTrail
	local equippedInfo = equipped and Trails.Directory[equipped]
	local equippedMult = equippedInfo and tonumber(equippedInfo.SpeedMultiplier) or 0
	prog.lastTrailTry = now
	if ownedBestId and ownedBestId ~= equipped and ownedBestMult > equippedMult + 1e-9 then
		local okEq, eq, eqErr = pcall(function()
			return Remotes.Trailwear.AskChoose:InvokeServer(ownedBestId)
		end)
		if okEq and eq == true then
			local info = Trails.Directory[ownedBestId]
			log("[trail] equipped owned", ownedBestId, "x" .. tostring(ownedBestMult))
			if not silent then
				notify("Trail equipped", string.format("%s (x%s speed gain)", tostring(info and info.DisplayName or ownedBestId), tostring(ownedBestMult)), "wind", 3, false)
			end
			return true
		end
		return false
	end
	local id, mult, price = bestTrailAffordable(snap)
	if not id then
		return false
	end
	local okBuy, bought, buyErr = pcall(function()
		return Remotes.Trailwear.AskPurchase:InvokeServer(id)
	end)
	if not okBuy or bought ~= true then
		log("[trail] purchase failed:", id, tostring(okBuy and buyErr or bought))
		return false
	end
	task.wait(0.35)
	local okEq, eq, eqErr = pcall(function()
		return Remotes.Trailwear.AskChoose:InvokeServer(id)
	end)
	local info = Trails.Directory[id]
	local disp = info and info.DisplayName or id
	log("[trail] bought", tostring(id), "x" .. tostring(mult), "price", tostring(price), "equip=" .. tostring(okEq and eq or eqErr))
	if not silent then
		notify("Trail purchased", string.format("%s (x%s speed gain) for $%s", tostring(disp), tostring(mult), fmt(price)), "wind", 3, false)
	end
	return true
end

local function doRedeemCodex()
	if not (Remotes and Remotes.Codex and Remotes.Codex.AskRedeemAll) then
		return false
	end
	local now = os.clock()
	if now - (prog.lastCodexAt or 0) < 60 then
		return false
	end
	prog.lastCodexAt = now
	local ok, res = pcall(function()
		return Remotes.Codex.AskRedeemAll:InvokeServer()
	end)
	if ok and res == true then
		log("[codex] redeem all ok")
		return true
	end
	return false
end

local function buildAutoSellMap()
	local map = {}
	if cfg.autoSellCommon then
		map.Common = true
	end
	if cfg.autoSellUncommon then
		map.Uncommon = true
	end
	if cfg.autoSellRare then
		map.Rare = true
	end
	if cfg.autoSellEpic then
		map.Epic = true
	end
	return map
end

local function autoSellSig(map)
	local keys = {}
	for k in pairs(map) do
		keys[#keys + 1] = k
	end
	table.sort(keys)
	return table.concat(keys, ",")
end

local function syncAutoSellConfig(force)
	if not (Remotes and Remotes.Haul and Remotes.Haul.WriteAutoSell) then
		return false
	end
	if not force and not prog.autoSellInitialized then
		return false
	end
	local now = os.clock()
	if not force and now - (prog.lastAutoSellWriteAt or 0) < 4 then
		return false
	end
	local map = buildAutoSellMap()
	local sig = autoSellSig(map)
	if not force and sig == prog.lastAutoSellSig then
		return false
	end
	prog.lastAutoSellWriteAt = now
	local ok, res = pcall(function()
		return Remotes.Haul.WriteAutoSell:InvokeServer(map)
	end)
	local success = false
	if ok then
		if res == true then
			success = true
		elseif type(res) == "table" and res[1] == true then
			success = true
		end
	end
	if success then
		prog.lastAutoSellSig = sig
	end
	return success
end

local function syncAutoSellFromGame()
	if not (Remotes and Remotes.Haul and Remotes.Haul.FetchAutoSell) then
		return
	end
	local ok, map = pcall(function()
		return Remotes.Haul.FetchAutoSell:InvokeServer()
	end)
	if ok and type(map) == "table" then
		cfg.autoSellCommon = map.Common == true
		cfg.autoSellUncommon = map.Uncommon == true
		cfg.autoSellRare = map.Rare == true
		cfg.autoSellEpic = map.Epic == true
		prog.lastAutoSellSig = autoSellSig(buildAutoSellMap())
		prog.autoSellInitialized = true
		for flag in pairs({ autoSellCommon = true, autoSellUncommon = true, autoSellRare = true, autoSellEpic = true }) do
			if elements[flag] then
				setToggleProgrammatic(flag, cfg[flag] == true)
			end
		end
	else
		prog.autoSellInitialized = true
	end
end

local function doSellWeakPets(force)
	if not (Remotes and Remotes.PetSatchel and Remotes.PetSatchel.SellSelection) then
		return 0
	end
	local now = os.clock()
	if not force and now - (prog.lastSellWeakAt or 0) < 20 then
		return 0
	end
	local snap = getSnapshot()
	local inv = snap.Inventory or {}
	local equipped = {}
	for _, uid in ipairs(snap.EquippedAssets or {}) do
		equipped[uid] = true
	end
	local maxRank = math.clamp(tonumber(cfg.sellWeakMaxRank) or 2, 1, 8)
	local batch = {}
	for uid, item in pairs(inv) do
		if type(item) == "table" and not equipped[uid] then
			local info = Assets and Assets.Directory and Assets.Directory[item.Category]
			local rank = info and info.Rarity and tonumber(info.Rarity.Rank) or 0
			local fav = item.IsFavorite == true or item.Favorite == true or item.Favourite == true
			if not fav and rank > 0 and rank <= maxRank then
				batch[#batch + 1] = uid
			end
		end
	end
	if #batch == 0 then
		prog.lastSellWeakAt = now
		return 0
	end
	prog.lastSellWeakAt = now
	for i = 1, #batch, 400 do
		local slice = {}
		for j = i, math.min(i + 399, #batch) do
			slice[#slice + 1] = batch[j]
		end
		pcall(function()
			Remotes.PetSatchel.SellSelection:FireServer({ Assets = slice, Eggs = {} })
		end)
	end
	log("[sell] sold", #batch, "weak unequipped pets")
	hatchStats.lastAction = string.format("Sold %d weak pet(s)", #batch)
	notify("Pets sold", string.format("Sold %d weak unequipped pet%s", #batch, #batch == 1 and "" or "s"), "coins", 3, false)
	task.wait(0.6)
	return #batch
end





local function tryPlantEgg(uid, stopCheck)
	local plot = getMyPlot()
	if not plot then
		return false, "no plot"
	end
	local petArea, center = plot.PetArea, plot.CenterPoint
	if not petArea or not center then
		return false, "no plot parts"
	end
	local char, hum, hrp = getCharacter()
	if not hrp then
		return false, "no character"
	end
	if not isInPlot(hrp.Position) then
		local okGo, goErr = goToPlotInterior(stopCheck)
		if not okGo then
			return false, goErr or "could not reach plot"
		end
	end
	local occupied = {}
	for _, rec in pairs(getOwnedEggs()) do
		local pl = rec.Placement
		if pl and pl.LocalCFrame then
			local okC, cf = pcall(function()
				return center.CFrame * pl.LocalCFrame
			end)
			if okC and cf then
				occupied[#occupied + 1] = cf.Position
			end
		end
	end
	local function hasNearby(x, z, radius)
		for _, p in ipairs(occupied) do
			local dx, dz = p.X - x, p.Z - z
			if dx * dx + dz * dz < radius * radius then
				return true
			end
		end
		return false
	end
	local pPos = petArea.Position
	local half = petArea.Size * 0.5
	local prefX, prefZ = pPos.X - 14, pPos.Z - 8
	local candidates = {}
	local step = 5.5
	local x = pPos.X - half.X + 5.5
	while x <= pPos.X + half.X - 5.5 do
		local z = pPos.Z - half.Z + 5.5
		while z <= pPos.Z + half.Z - 5.5 do
			local dx, dz = x - prefX, z - prefZ
			candidates[#candidates + 1] = { x = x, z = z, d = dx * dx + dz * dz }
			z += step
		end
		x += step
	end
	table.sort(candidates, function(a, b)
		return a.d < b.d
	end)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { petArea }
	params.IgnoreWater = true
	local rejected = 0
	for _, cand in ipairs(candidates) do
		if stopCheck and stopCheck() then
			return false, "stopped"
		end
		if not hasNearby(cand.x, cand.z, 3.6) then
			local origin = Vector3.new(cand.x, pPos.Y + 12, cand.z)
			local hit = Workspace:Raycast(origin, Vector3.new(0, -30, 0), params)
			if hit and hit.Instance == petArea then
				local localCF = center.CFrame:ToObjectSpace(CFrame.new(hit.Position))
				local okP, okRes, err = pcall(EggState.PlantEgg, uid, localCF, rejected)
				if okP and okRes == true then
					return true, "placed"
				end
				if okP and type(err) == "string" then
					if err:lower():find("already placed", 1, true) then
						return true, "placed"
					end
					if rejected == 0 then
						log("[hatch] place rejected:", err)
					end
				end
				rejected += 1
				task.wait(0.08)
				if rejected > 30 then
					return false, "too many rejected placements"
				end
			end
		end
	end
	return false, "no free spot"
end

doPlaceAndHatch = function(stopCheck, opts)
	opts = opts or {}
	if not (EggState and Remotes and Remotes.EggWorld) then
		return 0, 0
	end
	local placedCount, hatchedCount = 0, 0
	local owned = getOwnedEggs()
	local unplaced = {}
	local ready = {}
	local placedTotal = 0
	for uid, rec in pairs(owned) do
		if type(rec) == "table" then
			if rec.Placement == nil then
				if rec.Locked ~= true then
					unplaced[#unplaced + 1] = uid
				end
			else
				placedTotal += 1
				local okI, isReady = pcall(EggState.IsReadyToHatch, uid)
				if okI and isReady then
					ready[#ready + 1] = uid
				end
			end
		end
	end
	if #unplaced == 0 and #ready == 0 then
		return 0, 0
	end
	if #unplaced > 0 then
		local okGo = goToPlotInterior(stopCheck)
		if okGo then
			for _, uid in ipairs(unplaced) do
				if stopCheck and stopCheck() then
					break
				end
				if placedTotal >= 30 then
					break
				end
				local okPlant, plantRes = tryPlantEgg(uid, stopCheck)
				if okPlant then
					placedCount += 1
					placedTotal += 1
					hatchStats.placed += 1
					hatchStats.lastAction = "Placed an egg on your plot"
					local r = getOwnedEggs()[uid]
					log("[hatch] placed egg", tostring(r and r.AssetCategory))
					task.wait(0.22)
				else
					log("[hatch] plant failed:", tostring(plantRes))
				end
			end
		end
	end
	if #ready > 0 then
		local plot = getMyPlot()
		if plot and plot.CenterPoint then
			local center = plot.CenterPoint
			for _, uid in ipairs(ready) do
				if stopCheck and stopCheck() then
					break
				end
				local rec = getOwnedEggs()[uid]
				if rec and rec.Placement and rec.Placement.LocalCFrame then
					local okC, worldCF = pcall(function()
						return center.CFrame * rec.Placement.LocalCFrame
					end)
					local char, hum, hrp = getCharacter()
					if okC and worldCF and char then
						local dir = Vector3.new(center.Position.X - worldCF.Position.X, 0, center.Position.Z - worldCF.Position.Z)
						local off = dir.Magnitude > 0.5 and dir.Unit * 3.2 or Vector3.new(0, 0, 3.2)
						local stand = Vector3.new(worldCF.Position.X + off.X, hrp.Position.Y, worldCF.Position.Z + off.Z)
						if horizontalDist(hrp.Position, stand) > 4 then
							navigateTo(stand, { timeout = 12, tol = 2.6, stopCheck = stopCheck, noGlide = true })
						end
					end
					char, hum, hrp = getCharacter()
					if not char then
						break
					end
					local okH, h1, h2, h3 = pcall(function()
						return Remotes.EggWorld.AskHatch:InvokeServer(uid)
					end)
					if okH and h1 == true then
						task.wait(0.45)
						local finished = false
						local lastErr = nil
						for _ = 1, 6 do
							if stopCheck and stopCheck() then
								break
							end
							local okF, f1, f2, f3 = pcall(function()
								return Remotes.EggWorld.AskFinishHatch:InvokeServer(uid)
							end)
							if okF and f1 == true then
								finished = true
								local assetUid = type(f3) == "string" and f3 or (type(f2) == "string" and f2 or nil)
								hatchedCount += 1
								hatchStats.hatched += 1
								sessionStats.hatched += 1
								hatchStats.lastHatchAt = os.clock()
								hatchStats.lastAction = "Hatched " .. tostring(rec.AssetCategory)
								local cat = tostring(rec.AssetCategory or "?")
								local infoAsset = Assets and Assets.Directory and Assets.Directory[cat]
								local dispName = (infoAsset and infoAsset.DisplayName) or cat
								log("[hatch] hatched", cat, "->", tostring(assetUid))
								notify("Hatched " .. tostring(dispName), "New pet added to your inventory", "egg", 3, false)
								prog.nextEquipAt = 0
								break
							else
								lastErr = tostring(okF and f2 or f1)
								task.wait(0.45)
							end
						end
						if not finished then
							log("[hatch] finish failed:", tostring(lastErr), "for", tostring(uid))
						end
					else
						log("[hatch] AskHatch failed:", tostring(okH and h2 or h1))
					end
					task.wait(0.2)
				end
			end
		end
	end
	return placedCount, hatchedCount
end





doStealOne = function(opts)
	opts = opts or {}
	local stopCheck = opts.stopCheck
	local char, hum, hrp = getCharacter()
	if not char then
		return false, "no character"
	end
	local carry = getCarryState()
	if carry and carry.IsCarrying and carry.Uid then
		local okEsc, escErr = escapeAndClaim({ Uid = carry.Uid, AssetCategory = carry.AssetCategory }, stopCheck)
		if not okEsc then
			return false, escErr
		end
	end
	char, hum, hrp = getCharacter()
	if char and isInPlot(hrp.Position) then
		leavePlotToOutside(stopCheck)
		if stopCheck and stopCheck() then
			return false, "stopped"
		end
		char, hum, hrp = getCharacter()
		if not char then
			return false, "dead"
		end
	end
	local rec, score, rank, dist, areaId = chooseBestEgg()
	if not rec then
		stealing.status = "No eligible egg - train SpeedPower"
		return false, "no eligible egg for SpeedPower " .. fmt(getSpeedPower())
	end
	local plot = getMyPlot()
	local center = plot and plot.CenterPoint and plot.CenterPoint.Position or Vector3.new(522, 70, -483)
	local eggPos = rec.BottomCFrame.Position
	local dir = Vector3.new(center.X - eggPos.X, 0, center.Z - eggPos.Z)
	local approach
	if dir.Magnitude > 0.5 then
		approach = eggPos + dir.Unit * 3.2
	else
		approach = eggPos + Vector3.new(0, 0, 3.2)
	end
	approach = Vector3.new(approach.X, eggPos.Y, approach.Z)
	local travel = horizontalDist(hrp.Position, approach)
	local _, baseWalk = getBaseWalkSpeed()
	local timeout = math.max(12, (travel / math.max(baseWalk, 10)) * 2.5 + 12)
	stealing.status = string.format("Walking to %s egg (%s)", tostring(rec.AssetCategory), tostring(rec.AreaId))
	local okNav = navigateTo(approach, { timeout = timeout, tol = 3.0, stopCheck = stopCheck })
	if stopCheck and stopCheck() then
		return false, "stopped"
	end
	if not okNav then
		navigateTo(Vector3.new(eggPos.X, eggPos.Y, eggPos.Z), { timeout = 9, tol = 2.4, stopCheck = stopCheck })
		if stopCheck and stopCheck() then
			return false, "stopped"
		end
	end
	char, hum, hrp = getCharacter()
	if not char then
		return false, "dead"
	end
	if horizontalDist(hrp.Position, eggPos) > 9 then
		navigateTo(Vector3.new(eggPos.X, eggPos.Y, eggPos.Z + 2.5), { timeout = 8, tol = 2.6, stopCheck = stopCheck })
	end
	local cur = nil
	if EggState and type(EggState.ReadFieldEgg) == "function" then
		local okR, r = pcall(EggState.ReadFieldEgg, rec.Uid)
		if okR then
			cur = r
		end
	end
	if not cur or cur.State ~= "Slot" then
		return false, "egg no longer available (" .. tostring(cur and cur.State) .. ")"
	end
	if stopCheck and stopCheck() then
		return false, "stopped"
	end
	char, hum, hrp = getCharacter()
	if not char then
		return false, "dead"
	end
	local waitStart = os.clock()
	while hum and isKnockedDown(hum) and os.clock() - waitStart < 4.5 do
		if stopCheck and stopCheck() then
			return false, "stopped"
		end
		task.wait(0.15)
		char, hum, hrp = getCharacter()
	end
	if not char then
		return false, "dead"
	end
	if hum and isKnockedDown(hum) then
		return false, "knocked down"
	end
	claimWatch.claimed = false
	claimWatch.info = nil
	claimWatch.at = 0
	local slotKey = tostring(rec.AreaId) .. ":" .. tostring(rec.NestId)
	local function tryCarry()
		local okInvoke, okCarry, carryErr = pcall(function()
			return Remotes.EggWorld.AskFieldEggCarry:InvokeServer({ Uid = rec.Uid, FirstAreaSlotKey = slotKey })
		end)
		return okInvoke, okCarry, carryErr
	end
	local okInvoke, okCarry, carryErr = tryCarry()
	if not okInvoke or okCarry ~= true then
		local reason = tostring(okInvoke and carryErr or okCarry)
		local low = reason:lower()
		if low:find("closer", 1, true) or low:find("far", 1, true) then
			navigateTo(Vector3.new(eggPos.X, eggPos.Y, eggPos.Z), { timeout = 6, tol = 1.8, stopCheck = stopCheck, noGlide = true })
			if stopCheck and stopCheck() then
				return false, "stopped"
			end
			okInvoke, okCarry, carryErr = tryCarry()
		end
		if not okInvoke or okCarry ~= true then
			reason = tostring(okInvoke and carryErr or okCarry)
			stealing.status = "Carry rejected: " .. reason
			log("[steal] carry rejected:", reason)
			return false, reason
		end
	end
	task.wait(0.28)
	local cs = getCarryState()
	if not (cs and cs.IsCarrying) then
		task.wait(0.3)
		cs = getCarryState()
	end
	if not (cs and cs.IsCarrying) then
		return false, "carry did not start"
	end
	log("[steal] carrying", tostring(rec.AssetCategory), "from", tostring(rec.AreaId), "mult=" .. tostring(cs.SpeedMultiplier))
	local okEsc, escRes = escapeAndClaim(rec, stopCheck)
	if okEsc then
		stealing.lastResult = string.format("Stole %s (%s)", tostring(rec.AssetCategory), tostring(rec.AreaId))
		stealing.status = stealing.lastResult
		if score > (sessionStats.bestEggValue or 0) then
			sessionStats.bestEggValue = score
			sessionStats.bestEgg = tostring(rec.AssetCategory)
			sessionStats.bestEggArea = tostring(rec.AreaId)
		end
		if not opts.quiet then
			log("[steal] success", tostring(rec.AssetCategory), "from", tostring(rec.AreaId), "value=" .. string.format("%.2f", score))
		end
		return true, rec
	end
	stealing.lastResult = "Failed: " .. tostring(escRes)
	stealing.status = "Failed: " .. tostring(escRes)
	log("[steal] failed:", tostring(escRes))
	return false, escRes
end





doTreadmillTrain = function(opts)
	opts = opts or {}
	local stopCheck = opts.stopCheck
	local duration = tonumber(opts.duration) or 0
	local targetSP = tonumber(opts.targetSP) or 0
	local char, hum, hrp = getCharacter()
	if not char then
		return false, "no character"
	end
	local carry = getCarryState()
	if carry and carry.IsCarrying and carry.Uid then
		local okEsc, escErr = escapeAndClaim({ Uid = carry.Uid, AssetCategory = carry.AssetCategory }, stopCheck)
		if not okEsc then
			return false, "could not finish carrying: " .. tostring(escErr)
		end
	end
	train.running = true
	train.sessionStart = os.clock()
	train.spStart = getSpeedPower()
	train.status = "Walking to treadmill..."
	local okPad, padErr = goToTreadmillPad(stopCheck)
	if not okPad then
		train.running = false
		train.status = "Could not reach treadmill: " .. tostring(padErr)
		return false, padErr
	end
	train.status = "Training SpeedPower on treadmill"
	local t0 = os.clock()
	local result = "stopped"
	while running do
		if stopCheck and stopCheck() then
			break
		end
		if treadmill.beltId == nil and not serverRenderHasMe() then
			train.status = "Re-entering treadmill..."
			local okRe = goToTreadmillPad(stopCheck)
			if not okRe then
				result = "lost treadmill"
				break
			end
			train.status = "Training SpeedPower on treadmill"
		end
		local snap = getSnapshot()
		local sp = tonumber(snap.SpeedPower) or 0
		if targetSP > 0 and sp >= targetSP then
			result = "target"
			break
		end
		if duration > 0 and os.clock() - t0 >= duration then
			result = "time"
			break
		end
		task.wait(0.25)
	end
	train.status = "Leaving treadmill..."
	leaveTreadmill()
	train.running = false
	train.lastResult = result
	if result == "target" then
		train.status = "Target SpeedPower reached: " .. fmt(getSpeedPower())
		notify("Treadmill", "Target SpeedPower reached: " .. fmt(getSpeedPower()), "zap", 3, false)
	elseif result == "time" then
		train.status = "Training session finished"
	else
		train.status = "Idle - Auto Train is off"
	end
	return true, result
end





for _, key in ipairs({ SCRIPT_KEY }) do
	local old = genv[key]
	if type(old) == "table" and type(old.Unload) == "function" then
		pcall(old.Unload)
	end
end

local function closeOldScreen(screen)
	if not screen then
		return
	end
	local okD = pcall(function()
		screen:Destroy()
	end)
	if okD then
		return
	end
	
	
	pcall(function()
		screen.Parent = nil
	end)
	pcall(function()
		screen.Enabled = false
	end)
end

local function destroyOldWindUI()
	for _, screen in ipairs(winduiScreens) do
		closeOldScreen(screen)
	end
	table.clear(winduiScreens)
	local roots = {}
	local okH, hui = pcall(function()
		if type(gethui) == "function" then
			return gethui()
		elseif genv and type(genv.gethui) == "function" then
			return genv.gethui()
		end
		return nil
	end)
	if okH and hui then
		roots[#roots + 1] = hui
	end
	if #roots == 0 then
		local okC, cg = pcall(function()
			return game:GetService("CoreGui")
		end)
		if okC and cg then
			roots[#roots + 1] = cg
		end
	end
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	if pg then
		roots[#roots + 1] = pg
	end
	for _, root in ipairs(roots) do
		local okKids, kids = pcall(function()
			return root:GetChildren()
		end)
		if okKids and type(kids) == "table" then
			for _, child in ipairs(kids) do
				local okName, name = pcall(function()
					return child.Name
				end)
				if okName and type(name) == "string" and name:sub(1, 5) == "WindUI" then
					local okGui, isGui = pcall(function()
						return child:IsA("ScreenGui")
					end)
					if okGui and isGui then
						closeOldScreen(child)
					end
				end
			end
		end
	end
end


pcall(destroyOldWindUI)

local function startupFail(message, detail)
	warn(string.format("[%s] %s: %s", SCRIPT_NAME, message, tostring(detail)))
end

local okFetch, winduiSource = pcall(function()
	return game:HttpGet(WINDUI_URL)
end)
if not okFetch or type(winduiSource) ~= "string" then
	startupFail("Download failed", winduiSource)
	return
end

local winduiChunk, compileErr = loadstring(winduiSource)
if not winduiChunk then
	startupFail("Compile error", compileErr)
	return
end



pcall(function()
	if type(setfenv) ~= "function" or type(getfenv) ~= "function" then
		return
	end
	local sourceEnv = getfenv(1)
	local realGame = game
	local gameProxy = setmetatable({}, {
		__index = function(_, key)
			if key == "GetService" then
				return function(_, serviceName)
					if serviceName == "CoreGui" then
						return nil
					end
					return realGame:GetService(serviceName)
				end
			end
			local value = realGame[key]
			if type(value) == "function" then
				return function(_, ...)
					return value(realGame, ...)
				end
			end
			return value
		end,
	})
	local env = setmetatable({
		gethui = false,
		protectgui = false,
		protect_gui = false,
		syn = false,
		cloneref = false,
		clonereference = false,
		game = gameProxy,
	}, {
		__index = sourceEnv,
	})
	setfenv(winduiChunk, env)
end)

local okExec, winduiResult = pcall(winduiChunk)
if not okExec or type(winduiResult) ~= "table" then
	startupFail("Interface error", winduiResult)
	return
end
WindUI = winduiResult

for _, key in ipairs({ "ScreenGui", "NotificationGui", "DropdownGui", "TooltipGui" }) do
	local okS, inst = pcall(function()
		return WindUI[key]
	end)
	if okS and typeof(inst) == "Instance" then
		winduiScreens[#winduiScreens + 1] = inst
		pcall(function()
			inst.ResetOnSpawn = false
		end)
	end
end

pcall(function()
	WindUI:AddTheme({
		Name = "Lunarium Blue",
		Accent = Color3.fromHex("#2563eb"),
		Dialog = Color3.fromHex("#0c1e42"),
		Text = Color3.fromHex("#e6f0ff"),
		Placeholder = Color3.fromHex("#6ea8ff"),
		Background = Color3.fromHex("#060d1c"),
		Button = Color3.fromHex("#1d4ed8"),
		Icon = Color3.fromHex("#60a5fa"),
		Toggle = Color3.fromHex("#3b82f6"),
		Slider = Color3.fromHex("#38bdf8"),
		Checkbox = Color3.fromHex("#38bdf8"),
		PanelBackground = Color3.fromHex("#0f1d38"),
		PanelBackgroundTransparency = 0.85,
		ElementBackground = Color3.fromHex("#142544"),
		ElementBackgroundTransparency = 0,
	})
	WindUI:SetTheme("Lunarium Blue")
end)

local okWindow, windowResult = pcall(function()
	return WindUI:CreateWindow({
		Title = "lunarium.space",
		Author = GAME_NAME,
		Folder = "lunarium",
		Icon = "moon",
		Theme = "Lunarium Blue",
		Size = UDim2.fromOffset(760, 580),
		ToggleKey = Enum.KeyCode.RightShift,
		Resizable = true,
		NewElements = true,
		Topbar = { Height = 44, ButtonsType = "Mac" },
	})
end)
if not okWindow or not windowResult then
	startupFail("Menu error", windowResult)
	return
end
Window = windowResult

local TAB_BAR_HEIGHT = 42
local addTab

do
	local ui = Window.UIElements
	local side = ui.SideBar
	local container = ui.SideBarContainer
	local mainBar = ui.MainBar
	local mainFrame = ui.Main.Main
	local topbar = mainFrame:FindFirstChild("Topbar")
	local topH = 44
	if topbar and topbar:IsA("GuiObject") then
		topH = topbar.AbsoluteSize.Y > 0 and topbar.AbsoluteSize.Y or topH
	end

	container.Visible = false
	container.Size = UDim2.new(0, 0, 1, -topH)
	mainBar.Size = UDim2.new(1, 0, 1, -(topH + TAB_BAR_HEIGHT))
	mainBar.Position = UDim2.new(1, 0, 1, 0)

	side.Parent = mainFrame
	side.Name = "TopTabs"
	side.AnchorPoint = Vector2.new(0, 0)
	side.Position = UDim2.new(0, 0, 0, topH)
	side.Size = UDim2.new(1, -64, 0, TAB_BAR_HEIGHT)
	side.BackgroundTransparency = 1
	side.BorderSizePixel = 0
	side.ScrollingDirection = Enum.ScrollingDirection.X
	side.AutomaticCanvasSize = Enum.AutomaticSize.X
	side.CanvasSize = UDim2.new(0, 0, 0, 0)
	side.CanvasPosition = Vector2.new(0, 0)
	side.ScrollBarThickness = 3
	side.ScrollBarImageColor3 = Color3.fromHex("#2563eb")
	side.ScrollBarImageTransparency = 0.2
	side.ElasticBehavior = Enum.ElasticBehavior.Never
	side.ClipsDescendants = true
	side.ZIndex = 2

	local pad = side:FindFirstChildOfClass("UIPadding")
	if pad then
		pad.PaddingLeft = UDim.new(0, 8)
		pad.PaddingRight = UDim.new(0, 8)
		pad.PaddingTop = UDim.new(0, 0)
		pad.PaddingBottom = UDim.new(0, 0)
	end

	local frame = side:FindFirstChild("Frame")
	if frame then
		frame.AnchorPoint = Vector2.new(0, 0)
		frame.Position = UDim2.new(0, 0, 0, 0)
		frame.Size = UDim2.new(0, 0, 1, 0)
		frame.AutomaticSize = Enum.AutomaticSize.X
		frame.BackgroundTransparency = 1
		frame.ClipsDescendants = false
		local list = frame:FindFirstChildOfClass("UIListLayout")
		if list then
			list.FillDirection = Enum.FillDirection.Horizontal
			list.SortOrder = Enum.SortOrder.LayoutOrder
			list.HorizontalAlignment = Enum.HorizontalAlignment.Left
			list.VerticalAlignment = Enum.VerticalAlignment.Center
			list.Padding = UDim.new(0, 4)
		end
	end

	local function scrollTabs(delta)
		local maxScroll = math.max(0, side.AbsoluteCanvasSize.X - side.AbsoluteWindowSize.X)
		local nextX = math.clamp(side.CanvasPosition.X + delta, 0, maxScroll)
		side.CanvasPosition = Vector2.new(nextX, 0)
	end

	local arrows = Instance.new("Frame")
	arrows.Name = "TabScrollArrows"
	arrows.BackgroundTransparency = 1
	arrows.AnchorPoint = Vector2.new(1, 0)
	arrows.Position = UDim2.new(1, -8, 0, topH + 5)
	arrows.Size = UDim2.new(0, 52, 0, 32)
	arrows.ZIndex = 6
	arrows.Parent = mainFrame

	local arrowList = Instance.new("UIListLayout")
	arrowList.FillDirection = Enum.FillDirection.Horizontal
	arrowList.SortOrder = Enum.SortOrder.LayoutOrder
	arrowList.HorizontalAlignment = Enum.HorizontalAlignment.Right
	arrowList.VerticalAlignment = Enum.VerticalAlignment.Center
	arrowList.Padding = UDim.new(0, 4)
	arrowList.Parent = arrows

	local function makeArrow(text, order, delta)
		local btn = Instance.new("TextButton")
		btn.Name = order == 1 and "ScrollLeft" or "ScrollRight"
		btn.LayoutOrder = order
		btn.Size = UDim2.new(0, 24, 0, 32)
		btn.BackgroundColor3 = Color3.fromHex("#142544")
		btn.BackgroundTransparency = 0.1
		btn.BorderSizePixel = 0
		btn.Text = text
		btn.TextColor3 = Color3.fromHex("#93c5fd")
		btn.TextSize = 20
		btn.Font = Enum.Font.GothamBold
		btn.AutoButtonColor = true
		btn.ZIndex = 6
		btn.Parent = arrows
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = btn
		btn.Activated:Connect(function()
			scrollTabs(delta)
		end)
		return btn
	end
	makeArrow("<", 1, -190)
	makeArrow(">", 2, 190)

	addTab = function(spec)
		local tab = Window:Tab(spec)
		local btn = tab and tab.UIElements and tab.UIElements.Main
		if btn then
			local title = tostring(spec.Title or tab.Title or "")
			local width = math.clamp(58 + #title * 7.8, 86, 196)
			btn.Size = UDim2.new(0, width, 0, 0)
			btn.AutomaticSize = Enum.AutomaticSize.Y
			btn.LayoutOrder = tab.Index or 0
			btn.ZIndex = 4
			local tabFrame = btn:FindFirstChild("Frame")
			local label = tabFrame and tabFrame:FindFirstChildOfClass("TextLabel")
			if label then
				label.TextWrapped = false
				label.TextTruncate = Enum.TextTruncate.None
			end
		end
		return tab
	end
end

notify = function(title, content, icon, duration, robloxToast)
	if not running then
		return
	end
	pcall(function()
		WindUI:Notify({
			Title = title,
			Content = content,
			Icon = icon or "info",
			Duration = duration or 4,
		})
	end)
	if robloxToast then
		task.spawn(function()
			pcall(function()
				StarterGui:SetCore("SendNotification", {
					Title = title,
					Text = content,
					Duration = duration or 4,
				})
			end)
		end)
	end
end





local function addToggle(parent, flag, title, desc, callback, noFlag)
	local default = DEFAULTS[flag]
	local el = parent:Toggle({
		Title = title,
		Desc = desc,
		Value = default,
		Flag = (not noFlag) and flag or nil,
		Callback = function(value)
			cfg[flag] = value
			if suppress > 0 then
				return
			end
			if callback then
				callback(value)
			end
			if scheduleSave then
				scheduleSave()
			end
		end,
	})
	elements[flag] = { kind = "toggle", el = el, default = default }
	return el
end

local function addSlider(parent, flag, title, desc, min, max, step, callback)
	local default = DEFAULTS[flag]
	local el = parent:Slider({
		Title = title,
		Desc = desc,
		Value = { Min = min, Max = max, Default = default },
		Step = step,
		Flag = flag,
		Callback = function(value)
			cfg[flag] = value
			if suppress > 0 then
				return
			end
			if callback then
				callback(value)
			end
			if scheduleSave then
				scheduleSave()
			end
		end,
	})
	elements[flag] = { kind = "slider", el = el, default = default, min = min, max = max, step = step }
	return el
end

local function addKeybind(parent, flag, title, desc)
	local default = DEFAULTS[flag]
	local el = parent:Keybind({
		Title = title,
		Desc = desc,
		Value = default,
		Flag = flag,
		Callback = function() end,
	})
	elements[flag] = { kind = "keybind", el = el, default = default }
	return el
end

setToggleProgrammatic = function(flag, value)
	local info = elements[flag]
	cfg[flag] = value
	if info and info.kind == "toggle" then
		if info.el.Value ~= value then
			pcall(function()
				info.el:Set(value, false, false)
			end)
		end
	end
end

setSliderProgrammatic = function(flag, value)
	local info = elements[flag]
	cfg[flag] = value
	if info and info.kind == "slider" then
		suppress += 1
		pcall(function()
			info.el:Set(value)
		end)
		suppress -= 1
	end
end





suppress += 1


local overviewTab = addTab({ Title = "Overview", Icon = "house" })
local overviewHero = overviewTab:Section({ Title = "lunarium.space" })
heroPara = overviewHero:Paragraph({
	Title = "Steal An Egg hub",
	Desc = "Auto Steal the best egg you can survive, Treadmill SpeedPower training, Auto Place & Hatch, Auto Equip Best, Auto Upgrades, Trails and a full AFK loop.\nPress RightShift to open or close this menu. Unload lives in Settings.",
})
local overviewQuick = overviewTab:Section({ Title = "Quick Actions" })
overviewQuick:Button({
	Title = "Start Full AFK Loop",
	Desc = "Does everything: progression sweep, place & hatch, steal best eggs, treadmill training",
	Icon = "play",
	Callback = function()
		startAFK()
	end,
})
overviewQuick:Button({
	Title = "Stop Full AFK Loop",
	Desc = "Stops the AFK loop, exits the treadmill and stops your character",
	Icon = "square",
	Callback = function()
		stopAFK("Stopped from Overview")
	end,
})
overviewQuick:Button({
	Title = "Steal best egg once",
	Desc = "Runs one steal cycle: walk to the best eligible egg, carry it and escape to the safe zone",
	Icon = "egg",
	Callback = function()
		task.spawn(function()
			local ok, res = doStealOne({})
			if not ok then
				notify("Steal", tostring(res), "triangle-alert", 4, false)
			end
		end)
	end,
})
overviewQuick:Button({
	Title = "Place & hatch now",
	Desc = "Places unplaced eggs, hatches every grown egg and equips best pets",
	Icon = "package",
	Callback = function()
		if runPlaceHatchNow then
			runPlaceHatchNow()
		end
	end,
})
local overviewLive = overviewTab:Section({ Title = "Live Status" })
overviewStatusPara = overviewLive:Paragraph({ Title = "Status", Desc = "Idle - no automation running." })
overviewStatsPara = overviewLive:Paragraph({ Title = "Session", Desc = "Money $0  |  Income $0/s  |  SpeedPower 0  |  Walk 0" })


local stealTab = addTab({ Title = "Auto Steal", Icon = "egg" })
local stealControl = stealTab:Section({
	Title = "Auto Steal (best egg you can)",
	Desc = "Picks the highest-value egg from every area your SpeedPower can escape from, walks to it, carries it back across the safe line and repeats. Egg values come from rarity, size and mutations.",
	Icon = "egg",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(stealControl, "stealEnabled", "Enable Auto Steal (start / stop)", "Steals your best eligible egg over and over and runs it to the safe zone", function(value)
	if value then
		startSteal()
	else
		stopSteal("Switched off")
	end
end, true)
stealStatusPara = stealControl:Paragraph({ Title = "Status", Desc = "Idle - Auto Steal is off." })
stealStatsPara = stealControl:Paragraph({ Title = "Session", Desc = "Stolen 0  |  Best: none  |  Eligible areas: Forest" })
stealControl:Button({
	Title = "Steal one egg now",
	Desc = "Run a single steal attempt without toggling the loop",
	Icon = "map-pin",
	Callback = function()
		task.spawn(function()
			local ok, res = doStealOne({})
			if not ok then
				notify("Steal", tostring(res), "triangle-alert", 4, false)
			end
		end)
	end,
})

local stealOptions = stealTab:Section({ Title = "Steal Options", Icon = "sliders-horizontal" })
addToggle(stealOptions, "stealNotify", "Stolen egg notifications", "Shows a notification with the egg name, rarity and base value for every egg you bring home")
addToggle(stealOptions, "stealAutoHatch", "Place & hatch between steals", "After a successful steal, place owned eggs and hatch any grown ones before stealing again")

local boostSection = stealTab:Section({
	Title = "Ground Glide & Speed Boost (risky)",
	Desc = "Ground Glide slides your character along the floor at your allowed walk speed (staying grounded in normal Running state). Flying in the air gets you killed by the game, but ground-level sliding was tested safe at 1.40x over 175-stud runs. Speed Boost multiplies that speed: 1.40x stayed stable, 1.50x was rubber-banded back and 2x got the character killed, so the slider stops at 1.40x.",
	Icon = "gauge",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(boostSection, "glideTravel", "Ground Glide (ground-level slide)", "When travelling far, slides along the floor in a straight line instead of walking. Uses your allowed walk speed, multiplied by Speed Boost when enabled")
addToggle(boostSection, "speedBoostEnabled", "Enable Speed Boost (risky)", "Only active while travelling on foot during automation; off means normal game speed from SpeedPower", function(value)
	if not value then
		local char, hum = getCharacter()
		if char and hum then
			pcall(function()
				hum.WalkSpeed = getBaseWalkSpeed()
			end)
		end
	end
end, true)
addSlider(boostSection, "speedBoostMult", "Speed multiplier", "Walk speed multiplier while Speed Boost is enabled. Default 1.35; tested safe up to 1.40, while 1.50 was rolled back", 1.0, 1.4, 0.05)

local stealHelp = stealTab:Section({ Title = "How it works", Icon = "info", Opened = false })
stealHelp:Paragraph({
	Title = "Best egg you can",
	Desc = "Every biome has a guard. The hub checks both the game's published SpeedPower requirement and your actual carry walk speed against that guard's chase speed, so it never sends you somewhere a guard will catch you. Among safe areas it picks the egg with the highest expected pet income (base rate, size, mutations).",
})
stealHelp:Paragraph({
	Title = "Ground glide, carry, escape",
	Desc = "Your character ground-glides along the floor to the nest, requests the egg, then slides back across the separation line into the safe zone where the egg is claimed. Flying in the air gets you killed by the game, but ground-level sliding stays safe. If a guard catches you the egg drops and the hub retries or trains more SpeedPower.",
})
stealHelp:Paragraph({
	Title = "Treadmill is the real speed",
	Desc = "SpeedPower raises your allowed WalkSpeed permanently. Treadmill tiers and trail multipliers make SpeedPower climb much faster, which unlocks higher-value areas without risking an anti-cheat kill.",
})


local trainTab = addTab({ Title = "Treadmill", Icon = "zap" })
local trainControl = trainTab:Section({
	Title = "Auto Train (Treadmill)",
	Desc = "Walks onto your plot treadmill and stays on it, gaining SpeedPower every step. SpeedPower raises your WalkSpeed and unlocks higher guard-requirement areas.",
	Icon = "zap",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(trainControl, "trainEnabled", "Enable Auto Train (start / stop)", "Stays on your treadmill until switched off or the SpeedPower target is reached", function(value)
	if value then
		startTrain()
	else
		stopTrain("Switched off")
	end
end, true)
trainStatusPara = trainControl:Paragraph({ Title = "Status", Desc = "Idle - Auto Train is off." })
trainStatsPara = trainControl:Paragraph({ Title = "Progress", Desc = "SpeedPower 0  |  Walk 0  |  Treadmill x2  |  Session 00:00" })
trainControl:Button({
	Title = "Go to treadmill & train",
	Desc = "Starts Auto Train and walks to the treadmill pad",
	Icon = "map-pin",
	Callback = function()
		startTrain()
	end,
})
trainControl:Button({
	Title = "Exit treadmill",
	Desc = "Leaves the treadmill and steps off the pad",
	Icon = "square",
	Callback = function()
		stopTrain("Exited treadmill")
		leaveTreadmill()
	end,
})
addSlider(trainControl, "trainTargetSpeedPower", "Stop at SpeedPower (0 = endless)", "Automatically stops and leaves the treadmill once your SpeedPower reaches this value", 0, 250000, 5000)

local trainHelp = trainTab:Section({ Title = "How it works", Icon = "info", Opened = false })
trainHelp:Paragraph({
	Title = "Treadmill speed gain",
	Desc = "Each step gives SpeedPower multiplied by your treadmill tier and equipped trail. Treadmill tiers: Sci-Fi x5, Flame x12, Celebrity x30, Golden x80, The Freeze x100 and beyond. Trails: Grey x1.5, Green x2, Purple x3, Red x4 and beyond.",
})
trainHelp:Paragraph({
	Title = "Unlocking areas",
	Desc = "Guard escape requirements: Forest 11, Lake 900, Desert 10k, Jungle 40k, Snow 170k, Volcano 700k, Abyss 2.5M, Prehistoric 18M, Stormlands 150M, Cosmic 700M, Cherry Blossom 2.5B, Titan Temple 7B and higher.",
})


local hatchTab = addTab({ Title = "Hatch & Pets", Icon = "package" })
local hatchControl = hatchTab:Section({
	Title = "Auto Place & Hatch",
	Desc = "Places every unplaced egg on your plot's pet area, waits for them to grow and hatches them the moment they are ready, then equips your best pets.",
	Icon = "package",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(hatchControl, "hatchEnabled", "Enable Auto Place & Hatch (start / stop)", "Keeps placing owned eggs and hatching grown ones", function(value)
	if value then
		startHatch()
	else
		stopHatch("Switched off")
	end
end, true)
hatchStatusPara = hatchControl:Paragraph({ Title = "Eggs", Desc = "Owned 0  |  Placed 0  |  Ready 0  |  Hatched this session 0" })
hatchStatsPara = hatchControl:Paragraph({ Title = "Pets", Desc = "Pets 0  |  Equipped 0/7  |  Income $0/s" })
hatchControl:Button({
	Title = "Place & hatch now",
	Desc = "Runs one place & hatch cycle immediately",
	Icon = "package",
	Callback = function()
		if runPlaceHatchNow then
			runPlaceHatchNow()
		end
	end,
})
hatchControl:Button({
	Title = "Equip best now",
	Desc = "Asks the game to fill your pen with your highest-income pets",
	Icon = "trophy",
	Callback = function()
		prog.nextEquipAt = 0
		local ok = doEquipBest(false)
		notify("Equip Best", ok and "Best pets equipped." or "Equip Best is on cooldown or unavailable.", ok and "trophy" or "triangle-alert", 3, false)
	end,
})

local petOptions = hatchTab:Section({ Title = "Pet Options", Icon = "sliders-horizontal" })
addToggle(petOptions, "autoEquipBest", "Auto Equip Best pets", "Uses the game's Equip Best automatically after hatches and when your inventory changes")
addToggle(petOptions, "autoSellCommon", "Auto-sell new Common pets", "Enables the game's own auto-sell for Common pets")
addToggle(petOptions, "autoSellUncommon", "Auto-sell new Uncommon pets", "Enables the game's own auto-sell for Uncommon pets")
addToggle(petOptions, "autoSellRare", "Auto-sell new Rare pets", "Enables the game's own auto-sell for Rare pets")
addToggle(petOptions, "autoSellEpic", "Auto-sell new Epic pets", "Enables the game's own auto-sell for Epic pets")
addToggle(petOptions, "sellWeakPets", "Auto-sell weak unequipped pets", "Sells unequipped pets at or below the rarity rank below (never sells equipped or favourited pets)")
addSlider(petOptions, "sellWeakMaxRank", "Sell pets up to rarity rank", "1 Common, 2 Uncommon, 3 Rare, 4 Epic, 5 Legendary, 6 Mythical, 7 Divine, 8 Eternal", 1, 8, 1)
petOptions:Button({
	Title = "Sell weak unequipped pets now",
	Desc = "Sells unequipped pets up to the selected rarity rank",
	Icon = "coins",
	Callback = function()
		if runSellWeakNow then
			runSellWeakNow()
		end
	end,
})

local hatchHelp = hatchTab:Section({ Title = "How it works", Icon = "info", Opened = false })
hatchHelp:Paragraph({
	Title = "Place eggs",
	Desc = "Unowned eggs are placed on your plot's pet area at a free spot chosen by raycasting onto the pet area, the same way the in-game placement tool does. Placed eggs grow over time; night cycles add growth credit too.",
})
hatchHelp:Paragraph({
	Title = "Hatch",
	Desc = "When an egg is grown, the hub walks next to it, starts the hatch and completes it, granting the pet asset. Then Equip Best fills your pen slots and weak unequipped pets can be sold safely (equipped pets are unequipped first only by the game when you sell them in the UI).",
})


local progTab = addTab({ Title = "Upgrades", Icon = "trending-up" })
local progAuto = progTab:Section({
	Title = "Auto Progression",
	Desc = "Upgrades your base (pen slots), treadmill tier (SpeedPower gain), buys and equips the best affordable trail and redeems codex rewards.",
	Icon = "trending-up",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(progAuto, "autoUpgradeBase", "Auto-upgrade base", "Raises your base tier whenever you can afford the next level (more pet pen slots and higher tiers)")
addToggle(progAuto, "autoUpgradeTreadmill", "Auto-upgrade treadmill", "Buys the next treadmill tier (Sci-Fi x5, Flame x12, Celebrity x30, Golden x80 ...) for much faster SpeedPower gain")
addToggle(progAuto, "autoBuyTrails", "Auto-buy & equip best trail", "Buys the highest speed-multiplier trail you can afford and equips it. Trails multiply treadmill SpeedPower gain")
addToggle(progAuto, "autoRedeemCodex", "Auto-redeem codex rewards", "Redeems all available codex / index rewards for money and speed bonuses")
progStatusPara = progAuto:Paragraph({ Title = "Last action", Desc = "Idle - nothing bought yet." })
progAuto:Button({
	Title = "Run progression check now",
	Desc = "Upgrade base/treadmill, buy trail, redeem codex and equip best right now",
	Icon = "refresh-cw",
	Callback = function()
		if runProgressionNow then
			runProgressionNow()
		end
	end,
})
local progStats = progTab:Section({ Title = "Progress", Icon = "info" })
progStatsPara = progStatusPara
upgradesInfoPara = progStats:Paragraph({ Title = "Next upgrades", Desc = "Loading..." })
local progHelp = progTab:Section({ Title = "Upgrade guide", Icon = "info", Opened = false })
progHelp:Paragraph({
	Title = "Base tiers",
	Desc = "Level 1 costs $1,000, level 2 costs $1M (9 pen slots), level 3 costs $75M (10 slots), level 4 costs $500M (11 slots) and so on. Treadmill upgrades require base level 1 or higher.",
})
progHelp:Paragraph({
	Title = "Treadmill tiers",
	Desc = "Treadmill x2, Sci-Fi x5 ($15k), Flame x12 ($250k), Celebrity x30 ($5M), Golden x80 ($120M), The Freeze x100 ($3B), Lucky Block x200 ($75B), Hacker x500 ($2T) and beyond.",
})
progHelp:Paragraph({
	Title = "Trails",
	Desc = "Grey $100 x1.5, Green $5k x2, Purple $1.5M x3, Golden $30M x3.5, Red $750M x4, Galaxy $20B x5, Secret $500B x7, Eternal $12.5T x10 and higher. The equipped trail multiplies treadmill SpeedPower gain.",
})


local afkTab = addTab({ Title = "AFK Loop", Icon = "repeat" })
local afkControl = afkTab:Section({
	Title = "Full Auto Steal Loop",
	Desc = "One toggle that does everything: progression sweep, place & hatch, steal the best egg you can, hatch again and train SpeedPower on the treadmill, on repeat.",
	Icon = "repeat",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(afkControl, "afkLoopEnabled", "Enable Full AFK Loop (start / stop)", "Cycles: progression -> place & hatch -> steal best eggs -> place & hatch -> treadmill training -> repeat", function(value)
	if value then
		startAFK()
	else
		stopAFK("Switched off")
	end
end, true)
afkStatusPara = afkControl:Paragraph({ Title = "Status", Desc = "Idle - AFK loop is off." })
afkPhasePara = afkControl:Paragraph({ Title = "Current phase", Desc = "Phase: idle  |  Cycles 0  |  Eggs stolen 0" })
addSlider(afkControl, "afkStealSeconds", "Steal phase length", "Seconds spent stealing the best eligible eggs each cycle", 20, 600, 10)
addSlider(afkControl, "afkTrainSeconds", "Training phase length", "Seconds spent on the treadmill each cycle", 0, 600, 10)

local afkHelp = afkTab:Section({ Title = "What the loop does", Icon = "info", Opened = false })
afkHelp:Paragraph({
	Title = "Cycle",
	Desc = "1) Progression: claims codex rewards, upgrades base and treadmill, buys the best affordable trail, equips best pets and sells weak unequipped pets. 2) Place & hatch: places owned eggs and hatches grown ones. 3) Steal: repeatedly steals the highest-value egg your SpeedPower can escape with. 4) Place & hatch again. 5) Train: stands on your treadmill for the training phase, then repeats.",
})
afkHelp:Paragraph({
	Title = "AFK friendly",
	Desc = "Starts with every progression helper switched on. Your character walks everywhere normally (no big teleports), so it stays friendly with the server's movement validation.",
})


local settingsTab = addTab({ Title = "Settings", Icon = "settings" })
local settingsMenu = settingsTab:Section({ Title = "Menu" })
addKeybind(settingsMenu, "menuKey", "Menu toggle key", "Default: RightShift. Click, then press the new key. Applies immediately.")
controlsPara = settingsMenu:Paragraph({
	Title = "Controls",
	Desc = "RightShift opens and closes the window. Drag the title bar to move it. The close (x) button only closes the window; use Unload below to stop the script cleanly.",
})

local settingsConfig = settingsTab:Section({ Title = "Configuration" })
configInfo = settingsConfig:Paragraph({ Title = "Auto-save", Desc = "Config path loading..." })
settingsConfig:Button({
	Title = "Save config now",
	Desc = "Write all current settings to the config file",
	Icon = "save",
	Callback = function()
		if saveConfigNow and saveConfigNow() then
			notify("Config saved", "All current settings were written to disk.", "save", 3, false)
		else
			notify("Save failed", "Could not write the config file.", "triangle-alert", 5, false)
		end
	end,
})
settingsConfig:Button({
	Title = "Reload saved config",
	Desc = "Discard unsaved changes and load the config file",
	Icon = "refresh-cw",
	Callback = function()
		if reloadConfigFromDisk then
			reloadConfigFromDisk()
		end
	end,
})
settingsConfig:Button({
	Title = "Reset to defaults",
	Desc = "Restore every setting to its default value",
	Icon = "rotate-ccw",
	Callback = function()
		if resetConfigDefaults then
			resetConfigDefaults()
		end
	end,
})

local settingsAbout = settingsTab:Section({ Title = "About", Icon = "info" })
settingsAbout:Paragraph({
	Title = "Free & open source",
	Desc = "lunarium.space is free software under the 0BSD license. Copy, modify and reuse any of our scripts or features in your own work.",
})
settingsAbout:Paragraph({
	Title = "Tested on",
	Desc = "Project Frost (free) - https://projectfrost.live/\nVolt (paid) - https://volt.rs",
})
settingsAbout:Paragraph({
	Title = "Disclaimer",
	Desc = "Use at your own risk. Not responsible for bans. For educational purposes and learning only.",
})

local settingsSession = settingsTab:Section({ Title = "Session" })
settingsSession:Button({
	Title = "Unload lunarium.space",
	Desc = "Stop all automation, close the menu and clear the API",
	Icon = "power",
	Justify = "Center",
	Color = Color3.fromHex("#ef4444"),
	Callback = function()
		api.Unload()
	end,
})

suppress -= 1

pcall(function()
	Window:SelectTab(1)
end)





applyMenuKey = function()
	local name = cfg.menuKey
	local ok, keyCode = pcall(function()
		return Enum.KeyCode[name]
	end)
	if not ok or typeof(keyCode) ~= "EnumItem" then
		name = "RightShift"
		keyCode = Enum.KeyCode.RightShift
		cfg.menuKey = name
	end
	if Window then
		pcall(function()
			Window:SetToggleKey(keyCode)
		end)
	end
	if heroPara then
		heroPara:SetDesc("Auto Steal the best egg you can survive, Treadmill SpeedPower training, Auto Place & Hatch, Auto Equip Best, Auto Upgrades, Trails and a full AFK loop.\nPress " .. name .. " to open or close this menu. Unload lives in Settings.")
	end
	if controlsPara then
		controlsPara:SetDesc(name .. " opens and closes the window. Drag the title bar to move it. The close (x) button only closes the window; use Unload below to stop the script cleanly.")
	end
end

startSteal = function()
	if stealing.running then
		return
	end
	if afk.running then
		stopAFK("Switched to Auto Steal", true)
	end
	if cfg.trainEnabled then
		stopTrain("Switched to Auto Steal", true)
	end
	if cfg.hatchEnabled then
		stopHatch("Switched to Auto Steal", true)
	end
	cfg.stealEnabled = true
	setToggleProgrammatic("stealEnabled", true)
	stealing.running = true
	stealing.fails = 0
	stealing.status = "Starting Auto Steal..."
	log("[steal] loop started")
	notify("Auto Steal", "Started - stealing the best egg your SpeedPower can escape with.", "egg", 3, false)
end

stopSteal = function(reason, silent)
	cfg.stealEnabled = false
	stealing.running = false
	setToggleProgrammatic("stealEnabled", false)
	stealing.status = "Idle - Auto Steal is off"
	stopCharacterMovement()
	if not silent then
		notify("Auto Steal", tostring(reason or "Stopped"), "square", 3, false)
		log("[steal] loop stopped:", tostring(reason))
	end
end

startTrain = function()
	if train.running or (cfg.trainEnabled and train.running) then
		return
	end
	if afk.running then
		stopAFK("Switched to Auto Train", true)
	end
	if cfg.stealEnabled then
		stopSteal("Switched to Auto Train", true)
	end
	if cfg.hatchEnabled then
		stopHatch("Switched to Auto Train", true)
	end
	cfg.trainEnabled = true
	setToggleProgrammatic("trainEnabled", true)
	train.status = "Starting Auto Train..."
	train.running = false
	log("[train] loop started")
	notify("Auto Train", "Started - walking to your treadmill to train SpeedPower.", "zap", 3, false)
end

stopTrain = function(reason, silent)
	cfg.trainEnabled = false
	setToggleProgrammatic("trainEnabled", false)
	train.status = "Idle - Auto Train is off"
	if isOnBelt() then
		pcall(function()
			Remotes.Treadmill.AskDoff:InvokeServer()
		end)
	end
	if not silent then
		notify("Auto Train", tostring(reason or "Stopped"), "square", 3, false)
		log("[train] loop stopped:", tostring(reason))
	end
end

startHatch = function()
	if cfg.hatchEnabled then
		return
	end
	if afk.running then
		stopAFK("Switched to Place & Hatch", true)
	end
	if cfg.stealEnabled then
		stopSteal("Switched to Place & Hatch", true)
	end
	if cfg.trainEnabled then
		stopTrain("Switched to Place & Hatch", true)
	end
	cfg.hatchEnabled = true
	setToggleProgrammatic("hatchEnabled", true)
	hatchStats.lastAction = "Starting..."
	log("[hatch] loop started")
	notify("Place & Hatch", "Started - placing owned eggs and hatching grown ones.", "package", 3, false)
end

stopHatch = function(reason, silent)
	cfg.hatchEnabled = false
	setToggleProgrammatic("hatchEnabled", false)
	stopCharacterMovement()
	if not silent then
		notify("Place & Hatch", tostring(reason or "Stopped"), "square", 3, false)
		log("[hatch] loop stopped:", tostring(reason))
	end
end

local function afkStopCheck()
	return not running or not afk.running or not cfg.afkLoopEnabled
end

local function forceHelperFlags()
	local flags = {
		"autoEquipBest",
		"autoUpgradeBase",
		"autoUpgradeTreadmill",
		"autoBuyTrails",
		"autoRedeemCodex",
		"autoSellCommon",
		"autoSellUncommon",
		"sellWeakPets",
	}
	for _, flag in ipairs(flags) do
		if cfg[flag] ~= true then
			setToggleProgrammatic(flag, true)
		end
	end
	prog.autoSellInitialized = true
	syncAutoSellConfig(true)
	if scheduleSave then
		scheduleSave()
	end
end

local function runAFKCycle()
	afk.phase = "progression"
	afk.phaseStart = os.clock()
	afk.status = "Progression sweep"
	afk.detail = "Upgrades, trails, codex, equip best, sell weak pets"
	runProgressionNow(true)
	if afkStopCheck() then
		return
	end
	afk.phase = "hatch"
	afk.phaseStart = os.clock()
	afk.status = "Placing & hatching"
	afk.detail = "Placing owned eggs and hatching grown ones"
	doPlaceAndHatch(afkStopCheck, {})
	if afkStopCheck() then
		return
	end
	afk.phase = "steal"
	afk.phaseStart = os.clock()
	afk.status = "Stealing best eggs"
	afk.detail = "Walking to the best egg your SpeedPower can escape with"
	local stealBudget = math.max(10, tonumber(cfg.afkStealSeconds) or 120)
	local deadline = os.clock() + stealBudget
	local fails = 0
	while os.clock() < deadline and not afkStopCheck() do
		local ok, res = doStealOne({ stopCheck = afkStopCheck })
		if afkStopCheck() then
			break
		end
		if ok then
			fails = 0
			afk.eggs += 1
			afk.detail = "Stole " .. tostring(type(res) == "table" and res.AssetCategory or "an egg")
		else
			fails += 1
			afk.detail = "Steal failed: " .. tostring(res)
			if fails >= 2 then
				break
			end
			task.wait(1.0)
		end
	end
	if afkStopCheck() then
		return
	end
	afk.phase = "hatch"
	afk.phaseStart = os.clock()
	afk.status = "Placing & hatching"
	afk.detail = "Placing stolen eggs and hatching grown ones"
	doPlaceAndHatch(afkStopCheck, {})
	if afkStopCheck() then
		return
	end
	afk.phase = "train"
	afk.phaseStart = os.clock()
	afk.status = "Treadmill training"
	afk.detail = "Training SpeedPower on your treadmill"
	local trainSecs = math.max(0, tonumber(cfg.afkTrainSeconds) or 90)
	if trainSecs > 0 then
		doTreadmillTrain({ duration = trainSecs, stopCheck = afkStopCheck })
	end
	if afkStopCheck() then
		return
	end
	afk.cycles += 1
end

startAFK = function()
	if afk.running then
		return
	end
	if cfg.stealEnabled then
		stopSteal("Starting AFK loop", true)
	end
	if cfg.trainEnabled then
		stopTrain("Starting AFK loop", true)
	end
	if cfg.hatchEnabled then
		stopHatch("Starting AFK loop", true)
	end
	forceHelperFlags()
	cfg.afkLoopEnabled = true
	setToggleProgrammatic("afkLoopEnabled", true)
	afk.running = true
	afk.phase = "starting"
	afk.phaseStart = os.clock()
	afk.cycles = 0
	afk.eggs = 0
	afk.status = "Starting AFK loop"
	afk.detail = "Preparing progression sweep"
	log("[afk] loop started")
	notify("AFK loop", "Full AFK loop started - progression, stealing, hatching and treadmill training.", "repeat", 4, false)
	task.spawn(function()
		while running and afk.running and cfg.afkLoopEnabled do
			local ok, err = pcall(runAFKCycle)
			if not ok then
				log("[afk] error:", tostring(err))
				task.wait(1.0)
			end
			if afkStopCheck() then
				break
			end
		end
		if afk.running then
			afk.running = false
			afk.phase = "idle"
			afk.status = "Idle"
			afk.detail = "AFK loop stopped"
			cfg.afkLoopEnabled = false
			setToggleProgrammatic("afkLoopEnabled", false)
			stopCharacterMovement()
			if isOnBelt() then
				pcall(function()
					Remotes.Treadmill.AskDoff:InvokeServer()
				end)
			end
		end
	end)
end

stopAFK = function(reason, silent)
	if not afk.running and not cfg.afkLoopEnabled then
		return
	end
	cfg.afkLoopEnabled = false
	afk.running = false
	setToggleProgrammatic("afkLoopEnabled", false)
	afk.phase = "idle"
	afk.status = "Idle"
	afk.detail = tostring(reason or "AFK loop stopped")
	stopCharacterMovement()
	if isOnBelt() then
		pcall(function()
			Remotes.Treadmill.AskDoff:InvokeServer()
		end)
	end
	if not silent then
		notify("AFK loop stopped", tostring(reason or "Stopped"), "square", 3, false)
		log("[afk] loop stopped:", tostring(reason))
	end
end

runProgressionNow = function(silent, fromButton)
	prog.lastSweepAt = os.clock()
	syncAutoSellConfig(false)
	if cfg.autoRedeemCodex then
		doRedeemCodex()
	end
	if cfg.autoEquipBest then
		doEquipBest(true)
	end
	if cfg.autoUpgradeBase then
		doBaseUpgrade(silent)
	end
	if cfg.autoUpgradeTreadmill then
		doTreadmillUpgrade(silent)
	end
	if cfg.autoBuyTrails then
		doBuyBestTrail(silent)
	end
	if cfg.sellWeakPets then
		doSellWeakPets(false)
	end
	prog.lastAction = "Progression sweep ran at " .. formatDuration(os.clock() - sessionStats.startedAt)
	if fromButton and not silent then
		notify("Progression", "Progression check finished - upgrades, trail, codex, equip and sell checked.", "trending-up", 3, false)
	end
end

runPlaceHatchNow = function()
	task.spawn(function()
		local stop = function()
			return not running or (afk.running and afkStopCheck())
		end
		local placed, hatched = doPlaceAndHatch(stop, {})
		if cfg.autoEquipBest then
			doEquipBest(false)
		end
		notify("Place & Hatch", string.format("Placed %d egg(s), hatched %d egg(s).", placed, hatched), "package", 3, false)
	end)
end

runSellWeakNow = function()
	task.spawn(function()
		local sold = doSellWeakPets(true)
		if sold == 0 then
			notify("Sell pets", "No unequipped weak pets to sell.", "coins", 3, false)
		end
	end)
end






task.spawn(function()
	local lastBaseSeen, lastTreadSeen = nil, nil
	local lastPetSig = nil
	while running do
		local ok, err = pcall(function()
			if not running then
				return
			end
			local snap = getSnapshot()
			local bl = tonumber(snap.BaseUpgradeLevel) or 0
			if lastBaseSeen == nil then
				lastBaseSeen = bl
			elseif bl > lastBaseSeen then
				lastBaseSeen = bl
				log("[upgrade] base level is now", bl)
				notify("Base upgraded!", "Base level " .. bl .. " - more pet slots and higher tiers unlocked.", "trending-up", 4, false)
			end
			local tl = tonumber(snap.TreadmillUpgradeLevel) or 0
			if lastTreadSeen == nil then
				lastTreadSeen = tl
			elseif tl > lastTreadSeen then
				lastTreadSeen = tl
				log("[upgrade] treadmill level is now", tl)
			end
			if cfg.autoUpgradeBase then
				doBaseUpgrade(true)
			end
			if cfg.autoUpgradeTreadmill then
				doTreadmillUpgrade(true)
			end
			if cfg.autoBuyTrails then
				doBuyBestTrail(true)
			end
			if cfg.autoRedeemCodex then
				doRedeemCodex()
			end
			syncAutoSellConfig(false)
			if cfg.sellWeakPets then
				doSellWeakPets(false)
			end
			if cfg.autoEquipBest then
				local n = countTable(snap.Inventory or {})
				local sig = tostring(n) .. ":" .. table.concat(snap.EquippedAssets or {}, ",")
				if sig ~= lastPetSig or os.clock() - (prog.lastEquipAt or 0) > 30 then
					if doEquipBest(true) then
						lastPetSig = sig
					end
				end
			end
		end)
		if not ok then
			log("[manager] error:", tostring(err))
		end
		task.wait(0.5)
	end
end)


task.spawn(function()
	while running do
		local ok, err = pcall(function()
			if not running then
				return
			end
			if cfg.afkLoopEnabled and afk.running then
				return
			end
			if cfg.stealEnabled then
				local stop = function()
					return not running or not cfg.stealEnabled or not stealing.running or (cfg.afkLoopEnabled and afk.running)
				end
				local okS, res = doStealOne({ stopCheck = stop })
				if stop() then
					return
				end
				if okS then
					stealing.fails = 0
					if cfg.stealAutoHatch and cfg.autoEquipBest ~= false then
						doPlaceAndHatch(stop, {})
					end
				else
					stealing.fails = (stealing.fails or 0) + 1
					stealing.status = "Retrying: " .. tostring(res)
					if tostring(res):find("no eligible egg", 1, true) then
						stealing.status = "No eligible egg - train SpeedPower or wait for eggs to respawn"
					end
					task.wait(math.min(6, 1.2 + stealing.fails * 0.8))
				end
			elseif cfg.trainEnabled then
				local stop = function()
					return not running or not cfg.trainEnabled or (cfg.afkLoopEnabled and afk.running)
				end
				local target = tonumber(cfg.trainTargetSpeedPower) or 0
				local okT, reason = doTreadmillTrain({ duration = 0, targetSP = target, stopCheck = stop })
				if not okT and cfg.trainEnabled then
					train.status = "Could not train: " .. tostring(reason)
					task.wait(2.0)
				elseif okT and reason == "target" then
					stopTrain("Target SpeedPower reached", true)
				elseif okT and reason == "stopped" then
					
				elseif okT and cfg.trainEnabled then
					task.wait(0.8)
				end
			elseif cfg.hatchEnabled then
				local stop = function()
					return not running or not cfg.hatchEnabled or (cfg.afkLoopEnabled and afk.running)
				end
				local placed, hatched = doPlaceAndHatch(stop, {})
				if placed == 0 and hatched == 0 then
					task.wait(1.5)
				end
			else
				task.wait(0.25)
			end
		end)
		if not ok then
			log("[loop] error:", tostring(err))
			task.wait(1.0)
		end
		task.wait(0.08)
	end
end)


task.spawn(function()
	while running do
		local ok = pcall(function()
			local snap = getSnapshot()
			local now = os.clock()
			local money = tonumber(snap.Money) or 0
			local sp = tonumber(snap.SpeedPower) or 0
			local walk = 16
			if TreadmillUtil and type(TreadmillUtil.SpeedPowerToWalkSpeed) == "function" then
				local okW, res = pcall(TreadmillUtil.SpeedPowerToWalkSpeed, sp)
				if okW and type(res) == "number" then
					walk = res
				end
			end
			local carry = getCarryState()
			local carryMult = carry and tonumber(carry.SpeedMultiplier) or 1
			local owned = getOwnedEggs()
			local ownedN, placedN, readyN = 0, 0, 0
			for uid, rec in pairs(owned) do
				ownedN += 1
				if rec.Placement ~= nil then
					placedN += 1
					local okI, isReady = pcall(EggState.IsReadyToHatch, uid)
					if okI and isReady then
						readyN += 1
					end
				end
			end
			local invN = countTable(snap.Inventory or {})
			local equippedN = #(snap.EquippedAssets or {})
			local wearLimit = 0
			if Remotes and Remotes.PenRoster and Remotes.PenRoster.AskWearLimit and now - (treadmill.lastWearLimitAt or 0) > 4 then
				treadmill.lastWearLimitAt = now
				local okL, lim = pcall(function()
					return Remotes.PenRoster.AskWearLimit:InvokeServer()
				end)
				if okL and type(lim) == "number" then
					treadmill.wearLimit = lim
				end
			end
			wearLimit = treadmill.wearLimit or 7
			local penIncome = 0
			if AssetRoster and type(AssetRoster.ReadOwnerPen) == "function" then
				local okP, pen = pcall(AssetRoster.ReadOwnerPen, LocalPlayer.UserId)
				if okP and type(pen) == "table" then
					for _, rec in pairs(pen) do
						penIncome += tonumber(rec.MoneyPerSecond) or 0
					end
				end
			end
			local tmCfg = nil
			if Treadmills and type(Treadmills.GetByUpgradeLevel) == "function" then
				local okT, resCfg = pcall(Treadmills.GetByUpgradeLevel, tonumber(snap.TreadmillUpgradeLevel) or 1)
				if okT then
					tmCfg = resCfg
				end
			end
			local tmName = tmCfg and tostring(tmCfg.DisplayName or tmCfg._id) or "Treadmill"
			local tmMult = tmCfg and tonumber(tmCfg.SpeedMultiplier) or 2
			local eligibleAreas = candidateAreasSummary(sp)
			local eligibleText = #eligibleAreas > 0 and table.concat(eligibleAreas, ", ") or "none yet"

			local afkActive = afk.running and cfg.afkLoopEnabled
			local statusLine
			if afkActive then
				statusLine = string.format("AFK loop (%s): %s", tostring(afk.phase), tostring(afk.detail))
			elseif cfg.stealEnabled then
				statusLine = "Auto Steal: " .. tostring(stealing.status)
			elseif cfg.trainEnabled then
				statusLine = "Auto Train: " .. tostring(train.status)
			elseif cfg.hatchEnabled then
				statusLine = "Place & Hatch: " .. tostring(hatchStats.lastAction)
			else
				statusLine = "Idle - no automation running."
			end
			if overviewStatusPara then
				overviewStatusPara:SetDesc(statusLine)
			end
			if overviewStatsPara then
				overviewStatsPara:SetDesc(string.format("Money $%s  |  Income $%s/s  |  SpeedPower %s  |  Walk %.1f  |  Pets %d/%d  |  Eggs owned %d (placed %d, ready %d)  |  Stolen %d",
					fmt(money), fmt(penIncome), fmt(sp), walk, equippedN, wearLimit, ownedN, placedN, readyN, sessionStats.eggsStolen))
			end
			if stealStatusPara then
				stealStatusPara:SetDesc((cfg.stealEnabled or (afkActive and afk.phase == "steal")) and tostring(stealing.status) or "Idle - Auto Steal is off.")
			end
			if stealStatsPara then
				local bestTxt = sessionStats.bestEgg and (tostring(sessionStats.bestEgg) .. (sessionStats.bestEggArea and (" - " .. tostring(sessionStats.bestEggArea)) or "")) or "none"
				stealStatsPara:SetDesc(string.format("Stolen %d  |  Best: %s  |  Eligible areas: %s  |  SpeedPower %s", sessionStats.eggsStolen, bestTxt, eligibleText, fmt(sp)))
			end
			if trainStatusPara then
				local st = "Idle - Auto Train is off."
				if cfg.trainEnabled or (afkActive and afk.phase == "train") then
					st = tostring(train.status)
				end
				trainStatusPara:SetDesc(st)
			end
			if trainStatsPara then
				local delta = sp - (train.spStart or sp)
				local elapsed = train.sessionStart > 0 and (now - train.sessionStart) or 0
				trainStatsPara:SetDesc(string.format("SpeedPower %s  |  Walk %.1f  |  %s x%s  |  Gain %s  |  Session %s",
					fmt(sp), walk, tmName, tostring(tmMult), fmt(delta), formatDuration(elapsed)))
			end
			if hatchStatusPara then
				hatchStatusPara:SetDesc(string.format("Owned %d  |  Placed %d  |  Ready %d  |  Placed session %d  |  Hatched session %d", ownedN, placedN, readyN, hatchStats.placed, hatchStats.hatched))
			end
			if hatchStatsPara then
				hatchStatsPara:SetDesc(string.format("Pets %d  |  Equipped %d/%d  |  Income $%s/s  |  Last: %s", invN, equippedN, wearLimit, fmt(penIncome), tostring(hatchStats.lastAction)))
			end
			if progStatusPara then
				progStatusPara:SetDesc(tostring(prog.lastAction or "Idle"))
			end
			if upgradesInfoPara then
				local lines = {}
				local okN, nextLvl, nextCfg = false, nil, nil
				if BaseUpgradeLib and type(BaseUpgradeLib.ResolveNextTier) == "function" then
					okN, nextLvl, nextCfg = pcall(BaseUpgradeLib.ResolveNextTier, snap)
				end
				if okN and type(nextCfg) == "table" then
					lines[#lines + 1] = string.format("Base level %d: $%s (max pets %s)", tonumber(nextLvl) or 0, fmt(nextCfg.Cost), tostring(nextCfg.MaxAssets))
				else
					lines[#lines + 1] = "Base: MAX"
				end
				local okTm, tmNext = false, nil
				if Treadmills and type(Treadmills.GetByUpgradeLevel) == "function" then
					okTm, tmNext = pcall(Treadmills.GetByUpgradeLevel, (tonumber(snap.TreadmillUpgradeLevel) or 0) + 1)
				end
				if okTm and type(tmNext) == "table" then
					lines[#lines + 1] = string.format("Treadmill %s: $%s (x%s)", tostring(tmNext.DisplayName or tmNext._id), fmt(tmNext.Price), tostring(tmNext.SpeedMultiplier))
				else
					lines[#lines + 1] = "Treadmill: MAX"
				end
				local bestOwnedId, bestOwnedMult = bestOwnedTrail(snap)
				local bestId, bestMult, bestPrice = bestTrailAffordable(snap)
				local ownedInfo = bestOwnedId and Trails and Trails.Directory and Trails.Directory[bestOwnedId]
				local ownedTxt = bestOwnedId and string.format("%s x%s", tostring(ownedInfo and ownedInfo.DisplayName or bestOwnedId), tostring(bestOwnedMult)) or "none"
				if bestId then
					local info = Trails and Trails.Directory and Trails.Directory[bestId]
					lines[#lines + 1] = string.format("Trail owned best: %s  |  Next: %s x%s ($%s)", ownedTxt, tostring(info and info.DisplayName or bestId), tostring(bestMult), fmt(bestPrice))
				else
					lines[#lines + 1] = "Trail owned best: " .. ownedTxt .. "  |  no better trail affordable yet"
				end
				upgradesInfoPara:SetDesc(table.concat(lines, "\n"))
			end
			if afkStatusPara then
				afkStatusPara:SetDesc(string.format("%s  -  %s", tostring(afk.status), tostring(afk.detail)))
			end
			if afkPhasePara then
				local extra = ""
				if afkActive then
					if afk.phase == "train" then
						local trainSecs = tonumber(cfg.afkTrainSeconds) or 90
						extra = string.format("  |  %d s left in training", math.max(0, math.ceil(trainSecs - (now - afk.phaseStart))))
					elseif afk.phase == "steal" then
						local stealSecs = tonumber(cfg.afkStealSeconds) or 120
						extra = string.format("  |  %d s left stealing", math.max(0, math.ceil(stealSecs - (now - afk.phaseStart))))
					end
				end
				afkPhasePara:SetDesc(string.format("Phase: %s  |  Cycles %d  |  Eggs stolen %d%s", tostring(afk.phase), afk.cycles or 0, afk.eggs or 0, extra))
			end
		end)
		if not ok then
			
		end
		task.wait(0.35)
	end
end)





local function readElementValue(info)
	local ok, value = pcall(function()
		return info.el.Value
	end)
	if not ok then
		return nil
	end
	if info.kind == "slider" then
		if type(value) == "table" then
			return tonumber(value.Default)
		end
		return tonumber(value)
	end
	return value
end

local function syncConfigFromElements()
	suppress += 1
	for flag, info in pairs(elements) do
		local value = readElementValue(info)
		local default = DEFAULTS[flag]
		if value ~= nil then
			if info.kind == "slider" then
				local n = tonumber(value) or default
				cfg[flag] = math.clamp(n, info.min or -1e12, info.max or 1e12)
			elseif type(value) == type(default) then
				cfg[flag] = value
			end
		end
	end
	suppress -= 1
	cfg.afkStealSeconds = math.clamp(tonumber(cfg.afkStealSeconds) or DEFAULTS.afkStealSeconds, 20, 600)
	cfg.afkTrainSeconds = math.clamp(tonumber(cfg.afkTrainSeconds) or DEFAULTS.afkTrainSeconds, 0, 600)
	cfg.trainTargetSpeedPower = math.clamp(tonumber(cfg.trainTargetSpeedPower) or 0, 0, 250000)
	cfg.speedBoostMult = math.clamp(tonumber(cfg.speedBoostMult) or 1.35, 1.0, 1.4)
	cfg.sellWeakMaxRank = math.clamp(tonumber(cfg.sellWeakMaxRank) or 2, 1, 8)
	if type(cfg.menuKey) ~= "string" then
		cfg.menuKey = DEFAULTS.menuKey
	end
	for _, flag in ipairs({ "afkStealSeconds", "afkTrainSeconds", "trainTargetSpeedPower", "speedBoostMult", "sellWeakMaxRank" }) do
		if elements[flag] and readElementValue(elements[flag]) ~= cfg[flag] then
			setSliderProgrammatic(flag, cfg[flag])
		end
	end
	for _, flag in ipairs({ "stealEnabled", "trainEnabled", "hatchEnabled", "afkLoopEnabled", "speedBoostEnabled" }) do
		cfg[flag] = false
		if elements[flag] then
			setToggleProgrammatic(flag, false)
		end
	end
end

local function applyRuntimeFromConfig()
	applyMenuKey()
	if not stealing.running and cfg.stealEnabled then
		cfg.stealEnabled = false
		setToggleProgrammatic("stealEnabled", false)
	end
	if not train.running and cfg.trainEnabled then
		cfg.trainEnabled = false
		setToggleProgrammatic("trainEnabled", false)
	end
	if not afk.running and cfg.afkLoopEnabled then
		cfg.afkLoopEnabled = false
		setToggleProgrammatic("afkLoopEnabled", false)
	end
	if not cfg.speedBoostEnabled then
		
	end
end

local saveToken = 0

saveConfigNow = function()
	if not configObj then
		return false
	end
	local ok = pcall(function()
		configObj:Save()
	end)
	if not ok then
		log("Config save failed")
		return false
	end
	return true
end

scheduleSave = function()
	if not running or not configObj then
		return
	end
	saveToken += 1
	local token = saveToken
	task.delay(0.6, function()
		if not running or token ~= saveToken then
			return
		end
		saveConfigNow()
	end)
end

reloadConfigFromDisk = function()
	if not configObj then
		notify("Config unavailable", "Config manager is not available in this environment.", "triangle-alert", 4, false)
		return
	end
	if type(isfile) == "function" and not isfile(configObj.Path) then
		notify("No saved config", "Press Save config now first to create the file.", "triangle-alert", 4, false)
		return
	end
	if afk.running then
		stopAFK("Reloading config", true)
	end
	if cfg.stealEnabled then
		stopSteal("Reloading config", true)
	end
	if cfg.trainEnabled then
		stopTrain("Reloading config", true)
	end
	if cfg.hatchEnabled then
		stopHatch("Reloading config", true)
	end
	configLoading = true
	local ok, result, err = pcall(function()
		return configObj:Load()
	end)
	task.wait(0.25)
	configLoading = false
	if not ok or result == false then
		local msg = tostring(ok and (err or result) or result)
		notify("Load failed", msg, "triangle-alert", 5, false)
		return
	end
	syncConfigFromElements()
	applyRuntimeFromConfig()
	notify("Config loaded", "Saved settings were applied.", "folder-open", 3, false)
end

resetConfigDefaults = function()
	if afk.running then
		stopAFK("Defaults restored", true)
	end
	if cfg.stealEnabled then
		stopSteal("Defaults restored", true)
	end
	if cfg.trainEnabled then
		stopTrain("Defaults restored", true)
	end
	if cfg.hatchEnabled then
		stopHatch("Defaults restored", true)
	end
	suppress += 1
	for flag, info in pairs(elements) do
		local default = DEFAULTS[flag]
		cfg[flag] = default
		if info.kind == "slider" then
			setSliderProgrammatic(flag, default)
		elseif info.kind == "keybind" then
			pcall(function()
				info.el:Set(default)
			end)
		elseif info.kind == "toggle" then
			setToggleProgrammatic(flag, default)
		end
	end
	suppress -= 1
	applyRuntimeFromConfig()
	saveConfigNow()
	notify("Defaults restored", "Every setting is back to its default value.", "rotate-ccw", 3, false)
end

configLoading = true
if Window.ConfigManager then
	local okCfg, cfgResult = pcall(function()
		return Window.ConfigManager:CreateConfig(CONFIG_NAME, true)
	end)
	if okCfg and cfgResult then
		configObj = cfgResult
		if configInfo then
			configInfo:SetDesc("Auto-save: on  |  File: " .. tostring(configObj.Path))
		end
	else
		configLoading = false
		if configInfo then
			configInfo:SetDesc("Config manager unavailable: " .. tostring(cfgResult))
		end
	end
else
	configLoading = false
	if configInfo then
		configInfo:SetDesc("Config manager unavailable (executor lacks file access).")
	end
end

task.delay(0.9, function()
	if not running then
		configLoading = false
		return
	end
	if configObj then
		syncConfigFromElements()
	end
	configLoading = false
	applyRuntimeFromConfig()
	if configObj then
		log("Config ready:", tostring(configObj.Path))
	end
	
	task.delay(0.6, function()
		if running then
			prog.autoSellInitialized = true
			pcall(syncAutoSellConfig, true)
		end
	end)
end)





api.Unload = function()
	if not running then
		return
	end
	running = false
	if configObj then
		pcall(function()
			configObj:Save()
		end)
	end
	if afk.running then
		pcall(stopAFK, "Unloaded", true)
	end
	if cfg.stealEnabled then
		pcall(stopSteal, "Unloaded", true)
	end
	if cfg.trainEnabled then
		pcall(stopTrain, "Unloaded", true)
	end
	if cfg.hatchEnabled then
		pcall(stopHatch, "Unloaded", true)
	end
	pcall(stopCharacterMovement)
	pcall(leaveTreadmill)
	for _, conn in ipairs(connections) do
		pcall(function()
			conn:Disconnect()
		end)
	end
	table.clear(connections)
	local win = Window
	Window = nil
	if win then
		pcall(function()
			win:Destroy()
		end)
	end
	pcall(destroyOldWindUI)
	if genv[SCRIPT_KEY] == api then
		genv[SCRIPT_KEY] = nil
	end
	log("Unloaded.")
end

api.Refresh = function()
	runProgressionNow(false, false)
	return getSnapshot()
end
api.StartSteal = function()
	startSteal()
end
api.StopSteal = function(reason)
	stopSteal(reason)
end
api.ToggleSteal = function()
	if stealing.running then
		stopSteal("API toggle")
	else
		startSteal()
	end
end
api.StealOnce = function()
	return doStealOne({})
end
api.StartTrain = function()
	startTrain()
end
api.StopTrain = function(reason)
	stopTrain(reason)
end
api.ToggleTrain = function()
	if train.running then
		stopTrain("API toggle")
	else
		startTrain()
	end
end
api.StartHatch = function()
	startHatch()
end
api.StopHatch = function(reason)
	stopHatch(reason)
end
api.ToggleHatch = function()
	if cfg.hatchEnabled then
		stopHatch("API toggle")
	else
		startHatch()
	end
end
api.HatchNow = function()
	return doPlaceAndHatch(nil, {})
end
api.StartAFK = function()
	startAFK()
end
api.StopAFK = function(reason)
	stopAFK(reason)
end
api.ToggleAFK = function()
	if afk.running then
		stopAFK("API toggle")
	else
		startAFK()
	end
end
api.EquipBest = function()
	prog.nextEquipAt = 0
	return doEquipBest(false)
end
api.UpgradeBase = function()
	prog.lastBaseTry = 0
	return doBaseUpgrade(false)
end
api.UpgradeTreadmill = function()
	prog.lastTreadmillTry = 0
	return doTreadmillUpgrade(false)
end
api.BuyBestTrail = function()
	prog.lastTrailTry = 0
	return doBuyBestTrail(false)
end
api.RedeemCodex = function()
	prog.lastCodexAt = 0
	return doRedeemCodex()
end
api.SellWeakPets = function()
	return doSellWeakPets(true)
end
api.ChooseBestEgg = function()
	local rec, value, rank, dist, area = chooseBestEgg()
	return rec, value, rank, dist, area
end
api.EligibleAreas = function()
	return candidateAreasSummary(getSpeedPower())
end
api.SaveConfig = function()
	return saveConfigNow()
end
api.LoadConfig = reloadConfigFromDisk
api.ResetConfig = resetConfigDefaults
api.Config = cfg
api.Steal = stealing
api.Train = train
api.Hatch = hatchStats
api.AFK = afk
api.Progression = prog
api.Treadmill = treadmill
api.Session = sessionStats
api.Elements = elements
api.Window = Window
api.WindUI = WindUI
api.WindUIScreens = winduiScreens
api.HasGethui = (type(gethui) == "function")
api.Version = "1.0.0"
genv[SCRIPT_KEY] = api


applyMenuKey()
if elements.menuKey then
	elements.menuKey.lastValue = cfg.menuKey
end
log("Loaded. Press", tostring(cfg.menuKey), "to toggle the menu.")

task.spawn(function()
	while running do
		task.wait(0.5)
		if running then
			local info = elements.menuKey
			if info and info.kind == "keybind" then
				local value = info.el.Value
				if type(value) == "string" and value ~= info.lastValue then
					local okK, keyCode = pcall(function()
						return Enum.KeyCode[value]
					end)
					if okK and typeof(keyCode) == "EnumItem" then
						info.lastValue = value
						cfg.menuKey = value
						applyMenuKey()
						if scheduleSave then
							scheduleSave()
						end
					else
						pcall(function()
							info.el:Set(info.lastValue or "RightShift")
						end)
					end
				end
			end
		end
	end
end)
