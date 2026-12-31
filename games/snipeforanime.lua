local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local Workspace = workspace
local LocalPlayer = Players.LocalPlayer
local genv = (type(getgenv) == "function" and getgenv()) or _G

local SCRIPT_NAME = "lunarium.space"
local SCRIPT_KEY = "LunariumSnipeForAnime"
local WINDUI_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/main.lua"
local CONFIG_NAME = "snipeforanime"
local GAME_NAME = "Snipe For Anime"
local VERSION = "1.0.1"





local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[LunariumSnipeForAnime] " .. table.concat(parts, " "))
end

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

local function findChild(parent, name, waitTime)
	if not parent then
		return nil
	end
	local child = parent:FindFirstChild(name)
	if child then
		return child
	end
	if waitTime and waitTime > 0 then
		local ok, res = pcall(function()
			return parent:WaitForChild(name, waitTime)
		end)
		if ok then
			return res
		end
	end
	return nil
end

local function commas(n)
	n = tonumber(n) or 0
	local neg = n < 0
	n = math.abs(n)
	local s = tostring(math.floor(n + 0.5))
	local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse()
	out = out:gsub("^,", "")
	if neg then
		out = "-" .. out
	end
	return out
end

local function fmtMoney(n)
	return "$" .. commas(n)
end

local function fmtRate(n)
	return "$" .. commas(n) .. "/s"
end

local function fmtClock(seconds)
	seconds = math.max(0, math.floor(seconds or 0))
	local m = math.floor(seconds / 60)
	local s = seconds % 60
	return string.format("%02d:%02d", m, s)
end

local function decodeJson(s)
	if type(s) ~= "string" or s == "" then
		return {}
	end
	local ok, res = pcall(function()
		return HttpService:JSONDecode(s)
	end)
	if ok and type(res) == "table" then
		return res
	end
	return {}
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

local function toNumber(v, default)
	local n = tonumber(v)
	if n == nil then
		return default
	end
	return n
end

local PlayerScripts = LocalPlayer:FindFirstChild("PlayerScripts")
local ClientModules = findChild(PlayerScripts, "ClientModules", 3)
local State = safeRequire(findChild(ClientModules, "State", 3))
local SharedFolder = findChild(ReplicatedStorage, "Shared", 3)
local Config = safeRequire(findChild(SharedFolder, "Config", 3))
local Remotes = findChild(SharedFolder, "Remotes", 3)
local LuckyWheelRequest = findChild(ReplicatedStorage, "LuckyWheelRequest", 3)
local LuckyWheelCfg = safeRequire(findChild(SharedFolder, "LuckyWheel", 3))
local SnowballValley = findChild(Workspace, "SnowballValley", 3)
local SnipeAnimeFolder = findChild(Workspace, "SnipeAnime", 3)
local WanderersFolder = findChild(Workspace, "Wanderers", 3)

local RARITY_RANK = {}
if Config and type(Config.Rarities) == "table" then
	for i, r in ipairs(Config.Rarities) do
		if type(r) == "table" and r.id then
			RARITY_RANK[r.id] = i
		end
	end
end
if not next(RARITY_RANK) then
	for i, id in ipairs({ "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Ancient", "Divine", "Ethereal", "Cosmic", "Eternal", "Ascended", "Unknown" }) do
		RARITY_RANK[id] = i
	end
end

local RARITY_LIST = {}
if Config and type(Config.Rarities) == "table" then
	for _, r in ipairs(Config.Rarities) do
		if type(r) == "table" and r.id and r.id ~= "Unknown" then
			RARITY_LIST[#RARITY_LIST + 1] = r.id
		end
	end
end
if #RARITY_LIST == 0 then
	RARITY_LIST = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Ancient", "Divine", "Ethereal", "Cosmic", "Eternal", "Ascended" }
end





local DEFAULTS = {
	
	menuKey = "RightShift",

	
	autoSnipeEnabled = false,
	snipePriority = "Best Zone",
	snipeMinRarity = "Common",
	snipeMinZone = 1,
	snipeMaxZone = 22,
	snipeInterval = 140,
	snipeMargin = 8,
	autoHoldCaught = true,
	snipeNotify = true,
	useLucky = false,
	luckyMinZone = 12,

	
	autoTrainEnabled = false,
	trainTeleport = true,
	trainIntroPhases = true,
	trainReadyInterval = 500,
	autoTapBoost = true,

	
	autoUpgradeDummy = false,
	autoBuyStands = false,
	autoBuyGuns = false,
	autoBuyGunMode = "Best affordable",
	autoEquipBest = false,
	equipBestInterval = 12,
	autoSellEnabled = false,
	sellThreshold = 60,
	sellInterval = 10,
	autoPlaceEnabled = false,

	
	autoWheelEnabled = false,
	wheelUseOrnaments = false,
	wheelInterval = 6,
	autoDailyEnabled = false,
	autoGroupEnabled = false,
	autoGiftsEnabled = false,
	autoTutorialEnabled = false,

	
	afkLoopEnabled = false,
	afkSnipeSeconds = 45,
	afkTrainSeconds = 45,
}



local ACTIVE_FLAGS = {
	autoSnipeEnabled = true,
	autoTrainEnabled = true,
	autoUpgradeDummy = true,
	autoBuyStands = true,
	autoBuyGuns = true,
	autoEquipBest = true,
	autoSellEnabled = true,
	autoPlaceEnabled = true,
	autoWheelEnabled = true,
	autoDailyEnabled = true,
	autoGroupEnabled = true,
	autoGiftsEnabled = true,
	autoTutorialEnabled = true,
	afkLoopEnabled = true,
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
local overviewStatusPara, overviewStatsPara, overviewPresetPara
local snipeStatusPara, snipeStatsPara
local trainStatusPara, trainStatsPara
local progStatusPara, progInfoPara
local extrasStatusPara, extrasInfoPara
local afkStatusPara, afkPhasePara, afkStatsPara
local activePreset = "Custom"

local notify, setToggleProgrammatic, setSliderProgrammatic, setDropdownProgrammatic
local scheduleSave, saveConfigNow, reloadConfigFromDisk, resetConfigDefaults
local applyMenuKey, applyPreset
local startAFK, stopAFK, snipeOnce, trainTick, progressionTick, extrasTick, tutorialTick
local sellAllNow, spinWheelNow, equipBestNow

local runtime = {
	snipe = {
		busy = false,
		nextAt = 0,
		wasActive = false,
		lastTarget = nil,
		lastResult = nil,
		lastAt = 0,
		failSkip = {},
		failStreak = 0,
	},
	train = {
		wasActive = false,
		stage = 0,
		stageAt = 0,
		nextReadyAt = 0,
		introUntil = 0,
		justStartedAt = 0,
		lastResult = nil,
		lastTapOffer = nil,
		lastBoostAt = 0,
	},
	prog = {
		lastDummyAt = 0,
		lastStandAt = 0,
		lastGunAt = 0,
		lastSellAt = 0,
		lastPlaceAt = 0,
		lastEquipBestAt = 0,
		pendingGun = nil,
		lastAction = "Idle",
	},
	extras = {
		lastWheelAt = 0,
		wheelNextAt = 0,
		wheelBusy = false,
		wheelError = nil,
		lastSpin = nil,
		lastDailyAt = 0,
		lastGroupAt = 0,
		lastGiftAt = 0,
		giftNextAt = 0,
		wheelStatus = nil,
	},
	tutorial = {
		lastAt = 0,
		lastAction = "Idle",
		celebrated = false,
		trainingStartedAt = 0,
		trainingStopAt = 0,
	},
	afk = {
		running = false,
		phase = "idle",
		phaseStart = 0,
		cycles = 0,
		catchBaseline = 0,
		trainBaseline = 0,
		status = "Idle",
		detail = "AFK loop is off",
		lastProgAt = 0,
		sessionStart = 0,
	},
	lastMoney = nil,
	lastRange = nil,
	moneyPerSec = 0,
	moneySampleAt = 0,
	moneySampleValue = 0,
	rangeRate = 0,
	rangeSampleAt = 0,
	rangeSampleValue = 0,
	warned = {},
}

local session = {
	startedAt = os.clock(),
	caught = 0,
	failed = 0,
	newChars = 0,
	bestChar = nil,
	bestIncome = 0,
	spins = 0,
	upgrades = 0,
	sells = 0,
	afkCycles = 0,
	held = 0,
	tapBoosts = 0,
	equips = 0,
}

local connections = {}
local function track(conn)
	if conn then
		connections[#connections + 1] = conn
	end
	return conn
end





local function getData()
	if State and type(State.data) == "table" then
		return State.data
	end
	return nil
end

local function getAttr(name)
	local ok, v = pcall(function()
		return LocalPlayer:GetAttribute(name)
	end)
	if ok then
		return v
	end
	return nil
end

local function getServerNow()
	local ok, v = pcall(function()
		return Workspace:GetServerTimeNow()
	end)
	if ok and type(v) == "number" then
		return v
	end
	return os.time()
end

local function sendAct(action, ...)
	if not (Remotes and Remotes.Act) then
		return false
	end
	local args = table.pack(...)
	local ok = pcall(function()
		Remotes.Act:FireServer(action, table.unpack(args, 1, args.n))
	end)
	return ok
end

local function isAliveLocal()
	local c = LocalPlayer.Character
	if not c then
		return false
	end
	local root = c:FindFirstChild("HumanoidRootPart")
	local hum = c:FindFirstChildOfClass("Humanoid")
	return root ~= nil and hum ~= nil and hum.Health > 0
end

local function getRoot()
	local c = LocalPlayer.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function getPlot()
	if not SnowballValley then
		return nil
	end
	local plots = SnowballValley:FindFirstChild("Plots")
	if not plots then
		return nil
	end
	return plots:FindFirstChild(getAttr("Plot") or "")
end

local function getSA()
	local plot = getPlot()
	return plot and plot:FindFirstChild("SA")
end

local function getWallZ(data)
	if not (Config and type(Config.reachZ) == "function") then
		return -89
	end
	local ok, res = pcall(function()
		local rr = Config.reachRange(data)
		return Config.reachZ(rr)
	end)
	if ok and type(res) == "number" then
		return res
	end
	return -89
end

local function collectWanderers()
	local folder = Workspace:FindFirstChild("Wanderers") or WanderersFolder
	local list = {}
	if not folder then
		return list
	end
	local ok, kids = pcall(function()
		return folder:GetChildren()
	end)
	if not ok or type(kids) ~= "table" then
		return list
	end
	for _, m in ipairs(kids) do
		if m:IsA("Model") then
			local zone = m:GetAttribute("Zone")
			if zone ~= nil then
				local okP, pos = pcall(function()
					return m:GetPivot().Position
				end)
				if okP and pos and pos.Y < 1000 then
					local rarity = tostring(m:GetAttribute("Rarity") or "Common")
					list[#list + 1] = {
						model = m,
						name = m.Name,
						zone = tonumber(zone) or 0,
						row = m:GetAttribute("Row"),
						k = m:GetAttribute("K"),
						gun = m:GetAttribute("Gun"),
						rarity = rarity,
						rank = RARITY_RANK[rarity] or 1,
						z = pos.Z,
					}
				end
			end
		end
	end
	return list
end

local function isBetterWanderer(a, b, priority)
	if priority == "Highest Rarity" then
		if a.rank ~= b.rank then
			return a.rank > b.rank
		end
		if a.zone ~= b.zone then
			return a.zone > b.zone
		end
		if a.z ~= b.z then
			return a.z > b.z
		end
		if a.isNew ~= b.isNew then
			return a.isNew
		end
	elseif priority == "New (Index)" then
		if a.isNew ~= b.isNew then
			return a.isNew
		end
		if a.zone ~= b.zone then
			return a.zone > b.zone
		end
		if a.rank ~= b.rank then
			return a.rank > b.rank
		end
		if a.z ~= b.z then
			return a.z > b.z
		end
	elseif priority == "Closest" then
		if a.z ~= b.z then
			return a.z > b.z
		end
		if a.zone ~= b.zone then
			return a.zone > b.zone
		end
		if a.rank ~= b.rank then
			return a.rank > b.rank
		end
	else
		if a.zone ~= b.zone then
			return a.zone > b.zone
		end
		if a.rank ~= b.rank then
			return a.rank > b.rank
		end
		if a.z ~= b.z then
			return a.z > b.z
		end
		if a.isNew ~= b.isNew then
			return a.isNew
		end
	end
	return false
end

local function wandererKey(w)
	return tostring(w.k) .. "|" .. tostring(w.row) .. "|" .. tostring(w.name)
end

local function findBestTarget(data, wallZ)
	local now = os.clock()
	local minRank = RARITY_RANK[cfg.snipeMinRarity] or 1
	local minZone = math.clamp(tonumber(cfg.snipeMinZone) or 1, 1, 22)
	local maxZone = math.clamp(tonumber(cfg.snipeMaxZone) or 22, 1, 22)
	if maxZone < minZone then
		maxZone = minZone
	end
	local margin = math.clamp(tonumber(cfg.snipeMargin) or 0, 0, 40)
	
	
	local streak = tonumber(runtime.snipe.failStreak) or 0
	local adaptive = math.min(26, streak * 3)
	local needZ = wallZ + margin + adaptive
	local priority = cfg.snipePriority
	local indexOwned = (data and type(data.Index) == "table") and data.Index or {}
	local best = nil
	for _, w in ipairs(collectWanderers()) do
		if w.zone >= minZone and w.zone <= maxZone and w.rank >= minRank and w.z >= needZ and w.row ~= nil and w.k ~= nil and w.gun ~= nil then
			local skipKey = wandererKey(w)
			local skipUntil = runtime.snipe.failSkip[skipKey]
			if not (skipUntil and now < skipUntil) then
				w.isNew = indexOwned[w.name] == nil
				if not best or isBetterWanderer(w, best, priority) then
					best = w
				end
			end
		end
	end
	return best
end

local function moveToScopeSpot()
	local root = getRoot()
	local char = LocalPlayer.Character
	local spot = SnipeAnimeFolder and SnipeAnimeFolder:FindFirstChild("ScopeSpot")
	if not (root and char and spot and spot:IsA("BasePart")) then
		return false
	end
	local target = spot.Position + Vector3.new(0, 4.5, 0)
	pcall(function()
		char:PivotTo(CFrame.new(target))
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end)
	task.wait(0.18)
	return true
end

local function ensureScope()
	if getAttr("Scoping") ~= nil then
		return true
	end
	
	
	moveToScopeSpot()
	sendAct("enterScope", false)
	local start = os.clock()
	while os.clock() - start < 1.0 do
		if getAttr("Scoping") ~= nil then
			return true
		end
		task.wait(0.04)
	end
	moveToScopeSpot()
	sendAct("enterScope", false)
	start = os.clock()
	while os.clock() - start < 0.8 do
		if getAttr("Scoping") ~= nil then
			return true
		end
		task.wait(0.04)
	end
	return getAttr("Scoping") ~= nil
end

local function releaseScope()
	if getAttr("Scoping") ~= nil then
		sendAct("exitScope")
		task.wait(0.08)
	end
end







snipeOnce = function()
	if not running then
		return false, nil, "stopped"
	end
	if not isAliveLocal() then
		return false, nil, "dead"
	end
	if getAttr("Training") == true then
		return false, nil, "training"
	end
	if not (State and Remotes and Remotes.Shoot) then
		return false, nil, "no modules"
	end
	if runtime.snipe.busy then
		return false, nil, "busy"
	end
	runtime.snipe.busy = true
	local okAll, ok, res, reason = pcall(function()
		local data = getData()
		if not data then
			return false, nil, "no data"
		end
		if not ensureScope() then
			return false, nil, "scope"
		end
		task.wait(0.04)
		data = getData() or data
		local wallZ = getWallZ(data)
		local t = findBestTarget(data, wallZ)
		if not t then
			return false, nil, "no target"
		end
		runtime.snipe.lastTarget = t
		local luckyArg = nil
		if cfg.useLucky and t.zone >= (tonumber(cfg.luckyMinZone) or 12) and (tonumber(data.LuckySnipes) or 0) > 0 then
			luckyArg = "snipe"
		end
		local payload = { row = t.row, k = t.k, gun = t.gun }
		local shootOk, result = pcall(function()
			return Remotes.Shoot:InvokeServer(t.zone, luckyArg, payload)
		end)
		if not shootOk then
			return false, nil, "invoke error"
		end
		if type(result) == "table" then
			return true, result, "caught"
		end
		return false, nil, "rejected"
	end)
	runtime.snipe.busy = false
	if not okAll then
		return false, nil, "error: " .. tostring(ok)
	end
	if ok and type(res) == "table" then
		local r = res
		session.caught += 1
		if r.isNew then
			session.newChars += 1
		end
		local income = tonumber(r.income) or 0
		if income > session.bestIncome then
			session.bestIncome = income
			session.bestChar = tostring(r.char or "?")
		end
		runtime.snipe.lastAt = os.clock()
		runtime.snipe.failStreak = 0
		local tinfo = runtime.snipe.lastTarget
		if tinfo then
			runtime.snipe.failSkip[wandererKey(tinfo)] = os.clock() + 1.4
		end
		local sizeTxt = (r.size and r.size ~= "Normal") and (" " .. tostring(r.size)) or ""
		local mutTxt = (r.mutation and r.mutation ~= "None") and (" " .. tostring(r.mutation)) or ""
		runtime.snipe.lastResult = string.format("%s%s%s%s | Z%s | %s%s", tostring(r.char or "?"), sizeTxt, mutTxt, r.isNew and " NEW" or "", tostring(r.zone or "?"), fmtRate(income), r.slot and (" | slot " .. tostring(r.slot)) or "")
		local tgtRarity = tinfo and tinfo.rarity or "?"
		if cfg.snipeNotify then
			local title = "Caught " .. tostring(r.char or "?") .. (r.isNew and " (NEW)" or "")
			local detail = string.format("Rarity: %s | Zone %s | %s%s%s | %s", tostring(tgtRarity), tostring(r.zone or "?"), sizeTxt ~= "" and (sizeTxt:sub(2) .. " ") or "", mutTxt ~= "" and (mutTxt:sub(2) .. " ") or "", "", fmtRate(income))
			notify(title, detail, "target", 5, false)
		end
		if cfg.autoHoldCaught then
			if r.slot then
				local slot = r.slot
				task.delay(0.25, function()
					if running then
						sendAct("hold", slot)
					end
				end)
			elseif type(r.uid) == "string" then
				local uid = r.uid
				task.delay(0.3, function()
					if running then
						sendAct("holdUid", uid)
					end
				end)
			end
		end
		return true, r, "caught"
	end
	session.failed += 1
	local t = runtime.snipe.lastTarget
	if reason == "rejected" and t and t.k ~= nil then
		runtime.snipe.failSkip[wandererKey(t)] = os.clock() + 1.0
		runtime.snipe.failStreak = (tonumber(runtime.snipe.failStreak) or 0) + 1
		runtime.snipe.lastResult = "Rejected " .. tostring(t.name) .. " (out of reach)"
	elseif reason == "no target" then
		runtime.snipe.failStreak = math.max(0, (tonumber(runtime.snipe.failStreak) or 0) - 1)
		runtime.snipe.lastResult = "Waiting (no target in reach)"
	elseif reason ~= "caught" then
		runtime.snipe.lastResult = "Waiting (" .. tostring(reason) .. ")"
	end
	return false, nil, reason
end






local function penGroundPoint(plot)
	plot = plot or getPlot()
	if not plot then
		return nil
	end
	local center = plot:GetAttribute("Center")
	if typeof(center) ~= "Vector3" then
		return nil
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local excl = {}
	if LocalPlayer.Character then
		excl[#excl + 1] = LocalPlayer.Character
	end
	local wand = Workspace:FindFirstChild("Wanderers")
	if wand then
		excl[#excl + 1] = wand
	end
	if SnipeAnimeFolder then
		excl[#excl + 1] = SnipeAnimeFolder
	end
	params.FilterDescendantsInstances = excl
	params.IgnoreWater = true
	local ok, res = pcall(function()
		return Workspace:Raycast(center + Vector3.new(0, 14, 0), Vector3.new(0, -60, 0), params)
	end)
	if ok and res then
		return res.Position
	end
	return center + Vector3.new(0, 3, 0)
end

local function ensureNearPad()
	local sa = getSA()
	local pad = sa and sa:FindFirstChild("Pad")
	local root = getRoot()
	if not (pad and root) then
		return false, "no pad"
	end
	local padPos = pad.Position
	local d = root.Position - padPos
	local flat = Vector3.new(d.X, 0, d.Z).Magnitude
	if flat <= 4.5 and math.abs(d.Y) < 9 then
		return true, "on pad"
	end
	if not cfg.trainTeleport then
		return false, "walk to pad"
	end
	local c = LocalPlayer.Character
	if not c then
		return false, "no character"
	end
	local ok = pcall(function()
		c:PivotTo(CFrame.new(padPos + Vector3.new(0, 4.5, 0)))
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end)
	if not ok then
		return false, "teleport failed"
	end
	task.wait(0.15)
	return true, "teleported"
end

trainTick = function(forceActive)
	local active = (forceActive == true or cfg.autoTrainEnabled) and running and isAliveLocal()
	if not active then
		if runtime.train.wasActive then
			if getAttr("Training") == true then
				sendAct("train", false)
			end
			runtime.train.wasActive = false
			runtime.train.introUntil = 0
			runtime.train.stage = 0
			runtime.train.lastResult = "Idle"
		end
		return
	end
	if getAttr("PvpFight") == true then
		return
	end
	local now = os.clock()
	if getAttr("Training") ~= true then
		if runtime.train.nextStartAt and now < runtime.train.nextStartAt then
			return
		end
		if getAttr("Scoping") ~= nil then
			sendAct("exitScope")
			task.wait(0.08)
		end
		local near, whyNear = ensureNearPad()
		if not near then
			runtime.train.lastResult = "Waiting: " .. tostring(whyNear)
			runtime.train.nextStartAt = now + 0.8
			return
		end
		sendAct("train", true)
		runtime.train.wasActive = true
		runtime.train.justStartedAt = now
		runtime.train.stage = 0
		runtime.train.stageAt = now + 0.35
		runtime.train.introUntil = now + 6
		runtime.train.nextReadyAt = 0
		runtime.train.nextStartAt = now + 0.8
		runtime.train.lastResult = "Starting training..."
		task.wait(0.2)
		return
	end
	runtime.train.nextStartAt = 0
	if getAttr("TrainReady") == true then
		runtime.train.lastResult = "Training ready"
		runtime.train.introUntil = 0
		return
	end
	local anim = getAttr("TrainAnim") ~= false
	local phases = { "ready", "grab", "toss", "flip", "down" }
	if anim and cfg.trainIntroPhases and now < (runtime.train.introUntil or 0) then
		if now >= (runtime.train.stageAt or 0) then
			runtime.train.stage = ((runtime.train.stage or 0) % #phases) + 1
			local phase = phases[runtime.train.stage]
			sendAct("trainPhase", phase)
			runtime.train.stageAt = now + 0.45
			runtime.train.lastResult = "Intro phase: " .. phase
		end
		return
	end
	local interval = math.clamp(tonumber(cfg.trainReadyInterval) or 500, 200, 2000) / 1000
	if now >= (runtime.train.nextReadyAt or 0) then
		sendAct("trainPhase", "ready")
		runtime.train.nextReadyAt = now + interval
		runtime.train.lastResult = "Waiting for TrainReady..."
	end
end




local function tapBoostTick()
	if not (running and cfg.autoTapBoost) then
		return
	end
	if getAttr("Training") ~= true and getAttr("Tut") ~= "TRAIN" then
		return
	end
	local bubble = getAttr("TapBubble")
	if bubble == nil then
		return
	end
	local total = tonumber(bubble)
	if not total or total <= 0 then
		return
	end
	if getServerNow() >= total then
		return
	end
	if runtime.train.lastTapOffer == bubble then
		return
	end
	runtime.train.lastTapOffer = bubble
	runtime.train.lastBoostAt = os.clock()
	sendAct("tapBoost")
	session.tapBoosts += 1
end






tutorialTick = function()
	if not (running and cfg.autoTutorialEnabled) then
		return
	end
	local tut = getAttr("Tut")
	if tut == nil or tut == "COMPLETED" then
		runtime.tutorial.trainingStopAt = 0
		return
	end
	if not isAliveLocal() then
		return
	end
	if tut ~= "TRAIN" then
		runtime.tutorial.trainingStopAt = 0
	end
	local now = os.clock()
	if now - (runtime.tutorial.lastAt or 0) < 0.6 then
		
		if tut == "TRAIN" and (runtime.tutorial.trainingStopAt or 0) > 0 and now >= runtime.tutorial.trainingStopAt then
			sendAct("train", false)
			runtime.train.wasActive = false
			runtime.tutorial.trainingStopAt = 0
		end
		return
	end
	runtime.tutorial.lastAt = now
	local ti = decodeJson(getAttr("TutInfo"))
	local data = getData()
	if not data then
		return
	end
	local money = tonumber(data.Money) or tonumber(getAttr("Money")) or 0
	if tut == "ENTER_SHOOT_ZONE" or tut == "OBTAIN_CHARACTER" or tut == "USE_UPGRADE" then
		runtime.tutorial.lastAction = "Shooting a wanderer"
		if not cfg.autoSnipeEnabled and not runtime.snipe.busy then
			task.spawn(function()
				pcall(snipeOnce)
			end)
		end
	elseif tut == "EQUIP_CHARACTER" then
		local slot = tonumber(ti.slot) or 2
		local held = getAttr("Held")
		if held == nil then
			if slot > 0 then
				sendAct("hold", slot)
				runtime.tutorial.lastAction = "Holding hotbar slot " .. tostring(slot)
				session.held += 1
			else
				for uid, _ in pairs(data.Inv or {}) do
					if type(uid) == "number" then
						sendAct("holdUid", uid)
						runtime.tutorial.lastAction = "Holding uid " .. tostring(uid)
						break
					end
				end
			end
		end
	elseif tut == "PLACE_CHARACTER" then
		local plot = getPlot()
		local root = getRoot()
		if plot and root then
			local center = plot:GetAttribute("Center")
			local penW = tonumber(plot:GetAttribute("PenWidth")) or 34
			local depth = tonumber(plot:GetAttribute("Depth")) or 54
			if typeof(center) == "Vector3" then
				local ground = penGroundPoint(plot)
				if ground then
					local d = root.Position - center
					if math.abs(d.X) > penW / 2 or math.abs(d.Z) > depth / 2 then
						pcall(function()
							LocalPlayer.Character:PivotTo(CFrame.new(ground + Vector3.new(0, 4, 0)))
							root.AssemblyLinearVelocity = Vector3.zero
						end)
						task.wait(0.15)
					end
					sendAct("placeHeld", ground)
					runtime.tutorial.lastAction = "Placing held character in pen"
				end
			end
		end
	elseif tut == "BUY_DUMMY" then
		local price = tonumber(ti.price) or 5
		if money >= price then
			sendAct("signTap", "dummy")
			runtime.tutorial.lastAction = "Buying training dummy"
		else
			runtime.tutorial.lastAction = "Waiting for cash for the dummy"
		end
	elseif tut == "EARN_CASH" then
		runtime.tutorial.lastAction = "Earning cash"
	elseif tut == "TRAIN" then
		runtime.tutorial.lastAction = "Training (tutorial)"
		if getAttr("TrainReady") == true then
			if (runtime.tutorial.trainingStopAt or 0) == 0 then
				runtime.tutorial.trainingStopAt = now + 1.8
			elseif now >= runtime.tutorial.trainingStopAt then
				sendAct("train", false)
				runtime.train.wasActive = false
				runtime.tutorial.trainingStopAt = 0
			end
		else
			runtime.tutorial.trainingStopAt = 0
		end
	elseif tut == "BUY_UPGRADE" or tut == "EQUIP_GUN" then
		local gid = ti.gun
		if gid then
			local owned = data.Guns and data.Guns[gid]
			local price = tonumber(ti.price) or 0
			if owned or money >= price then
				sendAct("buyGun", gid)
				runtime.tutorial.lastAction = "Buying / equipping " .. tostring(ti.gunName or gid)
			else
				runtime.tutorial.lastAction = "Waiting for cash for " .. tostring(ti.gunName or gid)
			end
		end
	end
end





progressionTick = function()
	if not (running and isAliveLocal()) then
		return
	end
	local data = getData()
	if not data then
		return
	end
	local now = os.clock()
	local tut = getAttr("Tut")
	local tutorialActive = tut ~= nil and tut ~= "COMPLETED"
	local training = getAttr("Training") == true
	local money = tonumber(data.Money) or 0
	local sa = getSA()

	if cfg.autoUpgradeDummy and not tutorialActive and not training and now - runtime.prog.lastDummyAt >= 1.6 then
		local sign = sa and sa:FindFirstChild("DummySign")
		local price = sign and tonumber(sign:GetAttribute("Price"))
		if price and money >= price then
			runtime.prog.lastDummyAt = now
			sendAct("signTap", "dummy")
			session.upgrades += 1
			runtime.prog.lastAction = "Upgrading dummy (" .. fmtMoney(price) .. ")"
		end
	end

	if cfg.autoBuyStands and not tutorialActive and not training and now - runtime.prog.lastStandAt >= 1.6 then
		local stands = tonumber(data.Stands) or 0
		local maxStands = (Config and tonumber(Config.MAX_STANDS)) or 16
		local slotSign = sa and sa:FindFirstChild("SlotSign")
		local price = slotSign and tonumber(slotSign:GetAttribute("Price"))
		if stands < maxStands and price and money >= price then
			runtime.prog.lastStandAt = now
			sendAct("signTap", "stand")
			session.upgrades += 1
			runtime.prog.lastAction = "Buying stand (" .. fmtMoney(price) .. ")"
		end
	end

	if cfg.autoBuyGuns and not tutorialActive and not training and Config and type(Config.Guns) == "table" then
		if runtime.prog.pendingGun then
			local id = runtime.prog.pendingGun
			local owned = data.Guns and data.Guns[id]
			if owned then
				if data.Gun ~= id and now - runtime.prog.lastGunAt >= 1.0 then
					runtime.prog.lastGunAt = now
					sendAct("buyGun", id)
					runtime.prog.lastAction = "Equipping " .. tostring(id)
				elseif data.Gun == id then
					runtime.prog.pendingGun = nil
				end
			elseif now - runtime.prog.lastGunAt >= 2.5 then
				runtime.prog.pendingGun = nil
			end
		elseif now - runtime.prog.lastGunAt >= 1.6 then
			local owned = data.Guns or {}
			local pick = nil
			if cfg.autoBuyGunMode == "Next in order" then
				for _, g in ipairs(Config.Guns) do
					if type(g) == "table" and g.id and not owned[g.id] then
						local price = tonumber(g.price) or 0
						if price <= money then
							pick = g
							break
						end
					end
				end
			else
				local bestPrice = -1
				for _, g in ipairs(Config.Guns) do
					if type(g) == "table" and g.id and not owned[g.id] then
						local price = tonumber(g.price) or 0
						if price <= money and price > bestPrice then
							bestPrice = price
							pick = g
						end
					end
				end
			end
			if pick then
				runtime.prog.lastGunAt = now
				runtime.prog.pendingGun = pick.id
				sendAct("buyGun", pick.id)
				runtime.prog.lastAction = "Buying " .. tostring(pick.name or pick.id)
			end
		end
	end

	if cfg.autoSellEnabled then
		local invN = countTable(data.Inv)
		local threshold = math.clamp(tonumber(cfg.sellThreshold) or 60, 1, 500)
		local interval = math.clamp(tonumber(cfg.sellInterval) or 10, 2, 300)
		if invN >= threshold and now - runtime.prog.lastSellAt >= interval then
			runtime.prog.lastSellAt = now
			sendAct("sellAll")
			session.sells += 1
			runtime.prog.lastAction = "Selling all unlocked characters (" .. invN .. ")"
		end
	end

	if cfg.autoEquipBest and not training and now - runtime.prog.lastEquipBestAt >= math.clamp(tonumber(cfg.equipBestInterval) or 12, 5, 120) then
		runtime.prog.lastEquipBestAt = now
		sendAct("equipBest")
		session.equips += 1
		runtime.prog.lastAction = "Equip Best"
	end

	if cfg.autoPlaceEnabled and not training and getAttr("Scoping") == nil and now - runtime.prog.lastPlaceAt >= 1.0 then
		local placed = data.Placed or {}
		local stands = tonumber(data.Stands) or 0
		local hotbar = data.Hotbar or {}
		if countTable(placed) < stands then
			local placedUids = {}
			for _, uid in pairs(placed) do
				placedUids[uid] = true
			end
			local slotPick = nil
			for slotKey, uid in pairs(hotbar) do
				if type(uid) == "number" and not placedUids[uid] then
					slotPick = slotKey
					break
				end
			end
			if slotPick then
				local held = getAttr("Held")
				if tostring(held) ~= tostring(slotPick) then
					sendAct("hold", tonumber(slotPick) or slotPick)
					runtime.prog.lastPlaceAt = now
					runtime.prog.lastAction = "Holding slot " .. tostring(slotPick)
					task.wait(0.25)
				end
				local plotNow = getPlot()
				local root = getRoot()
				local center = plotNow and plotNow:GetAttribute("Center")
				local ground = penGroundPoint(plotNow)
				if plotNow and root and typeof(center) == "Vector3" and ground then
					local penW = tonumber(plotNow:GetAttribute("PenWidth")) or 34
					local depth = tonumber(plotNow:GetAttribute("Depth")) or 54
					local d = root.Position - center
					if math.abs(d.X) > penW / 2 or math.abs(d.Z) > depth / 2 then
						pcall(function()
							LocalPlayer.Character:PivotTo(CFrame.new(ground + Vector3.new(0, 4, 0)))
							root.AssemblyLinearVelocity = Vector3.zero
						end)
						task.wait(0.15)
					end
					sendAct("placeHeld", ground)
					runtime.prog.lastPlaceAt = now
					runtime.prog.lastAction = "Placing character on a stand"
					task.wait(0.3)
				end
			end
		end
	end
end





local function wheelStandPosition()
	local wheel = SnipeAnimeFolder and SnipeAnimeFolder:FindFirstChild("LuckyWheel")
	if not wheel then
		return nil
	end
	local face = wheel:FindFirstChild("Face", true)
	local pos = nil
	if face and face:IsA("BasePart") then
		pos = face.Position
	else
		local okP, p = pcall(function()
			return wheel:GetPivot().Position
		end)
		if okP then
			pos = p
		end
	end
	if not pos then
		return nil
	end
	local plot = getPlot()
	local center = plot and plot:GetAttribute("Center") or Vector3.new(20, 0, 30)
	if typeof(center) ~= "Vector3" then
		center = Vector3.new(20, 0, 30)
	end
	local dir = Vector3.new(center.X - pos.X, 0, center.Z - pos.Z)
	if dir.Magnitude > 0.1 then
		dir = dir.Unit
	else
		dir = Vector3.new(1, 0, 0)
	end
	local target = pos + dir * 4.5
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local excl = {}
	if LocalPlayer.Character then
		excl[#excl + 1] = LocalPlayer.Character
	end
	if SnipeAnimeFolder then
		excl[#excl + 1] = SnipeAnimeFolder
	end
	local wand = Workspace:FindFirstChild("Wanderers")
	if wand then
		excl[#excl + 1] = wand
	end
	params.FilterDescendantsInstances = excl
	params.IgnoreWater = true
	local okR, hit = pcall(function()
		return Workspace:Raycast(target + Vector3.new(0, 12, 0), Vector3.new(0, -40, 0), params)
	end)
	local ground = (okR and hit and hit.Position) or Vector3.new(target.X, 3, target.Z)
	return ground + Vector3.new(0, 3.2, 0)
end

local function moveToWheel()
	local root = getRoot()
	local savedCF = root and root.CFrame or nil
	local stand = wheelStandPosition()
	if stand and root and LocalPlayer.Character then
		pcall(function()
			LocalPlayer.Character:PivotTo(CFrame.new(stand))
			root.AssemblyLinearVelocity = Vector3.zero
			root.AssemblyAngularVelocity = Vector3.zero
		end)
		task.wait(0.4)
	end
	return savedCF
end

local function restoreFromWheel(savedCF)
	if savedCF and isAliveLocal() then
		local c = LocalPlayer.Character
		if c then
			pcall(function()
				c:PivotTo(savedCF)
				local r = c:FindFirstChild("HumanoidRootPart")
				if r then
					r.AssemblyLinearVelocity = Vector3.zero
				end
			end)
		end
	end
end

local function trySpinWheel(allowOrnaments)
	if not LuckyWheelRequest then
		return false, "no wheel remote"
	end
	if getAttr("Training") == true or getAttr("PvpFight") == true then
		return false, "busy (training or PvP)"
	end
	local status = nil
	local okS = pcall(function()
		status = LuckyWheelRequest:InvokeServer("status")
	end)
	if not okS or type(status) ~= "table" then
		return false, "status failed"
	end
	runtime.extras.wheelStatus = status
	local serverNow = getServerNow()
	local cost = (LuckyWheelCfg and tonumber(LuckyWheelCfg.SpinCost)) or 2
	local credits = tonumber(status.credits) or 0
	local ornaments = tonumber(status.ornaments) or 0
	local ready = tonumber(status.ready) or 0
	local eligible = credits > 0 or ready <= serverNow or (allowOrnaments and ornaments >= cost)
	if not eligible then
		return false, "no spin available"
	end
	local savedCF = moveToWheel()
	local spinRes = nil
	local okSpin = pcall(function()
		spinRes = LuckyWheelRequest:InvokeServer("spin")
	end)
	local ok, err = false, nil
	if okSpin and type(spinRes) == "table" then
		if spinRes.error then
			err = tostring(spinRes.error)
		else
			ok = true
			session.spins += 1
			local label = "spin"
			if spinRes.label then
				label = tostring(spinRes.label)
			elseif type(spinRes.prize) == "table" and spinRes.prize.label then
				label = tostring(spinRes.prize.label)
			elseif type(spinRes.prize) == "string" then
				label = spinRes.prize
			elseif spinRes.index then
				label = "prize " .. tostring(spinRes.index)
			end
			runtime.extras.lastSpin = label
			runtime.extras.wheelError = nil
		end
	else
		err = "spin failed"
	end
	task.wait(0.1)
	restoreFromWheel(savedCF)
	return ok, err
end

spinWheelNow = function()
	if not isAliveLocal() then
		return false, "dead"
	end
	return trySpinWheel(true)
end

sellAllNow = function()
	if not isAliveLocal() then
		return false
	end
	sendAct("sellAll")
	session.sells += 1
	return true
end

equipBestNow = function()
	if not isAliveLocal() then
		return false
	end
	sendAct("equipBest")
	return true
end

extrasTick = function()
	if not (running and isAliveLocal()) then
		return
	end
	local now = os.clock()
	local data = getData()
	if not data then
		return
	end

	if cfg.autoGiftsEnabled and now >= (runtime.extras.giftNextAt or 0) then
		local serverNow = getServerNow()
		local opened = false
		for idx, g in pairs(data.Gifts or {}) do
			if type(g) == "table" and (tonumber(g.used) or 0) == 0 and (tonumber(g.ready) or 0) <= serverNow then
				sendAct("OpenGift", tonumber(idx) or idx)
				runtime.extras.lastGiftAt = now
				runtime.extras.giftNextAt = now + 1.2
				runtime.extras.lastGift = "Opened gift " .. tostring(idx)
				opened = true
				break
			end
		end
		if not opened then
			runtime.extras.giftNextAt = now + 4
		end
	end

	if cfg.autoDailyEnabled and now - runtime.extras.lastDailyAt >= 25 then
		runtime.extras.lastDailyAt = now
		sendAct("ClaimDaily")
	end

	if cfg.autoGroupEnabled and now - runtime.extras.lastGroupAt >= 30 then
		runtime.extras.lastGroupAt = now
		sendAct("ClaimGroupReward")
	end

	if cfg.autoWheelEnabled and not runtime.extras.wheelBusy and now >= (runtime.extras.wheelNextAt or 0) and getAttr("Training") ~= true and getAttr("PvpFight") ~= true and getAttr("Scoping") == nil and not (runtime.afk.running and runtime.afk.phase == "train") then
		runtime.extras.wheelBusy = true
		task.spawn(function()
			local okAll, ok, err = pcall(trySpinWheel, cfg.wheelUseOrnaments == true)
			if not okAll then
				runtime.extras.wheelError = tostring(ok)
			elseif not ok then
				runtime.extras.wheelError = err
			end
			local interval = math.clamp(tonumber(cfg.wheelInterval) or 6, 3, 120)
			runtime.extras.wheelNextAt = os.clock() + interval
			runtime.extras.wheelBusy = false
		end)
	end
end








local AFK_FORCE_FLAGS = {
	"autoUpgradeDummy",
	"autoBuyStands",
	"autoBuyGuns",
	"autoEquipBest",
	"autoSellEnabled",
	"autoPlaceEnabled",
	"autoWheelEnabled",
	"autoDailyEnabled",
	"autoGroupEnabled",
	"autoGiftsEnabled",
	"autoTutorialEnabled",
	"autoTapBoost",
	"autoHoldCaught",
}

local function afkFinishTraining()
	if getAttr("Training") == true then
		sendAct("train", false)
	end
	runtime.train.wasActive = false
	runtime.train.introUntil = 0
	runtime.train.stage = 0
	if cfg.autoTrainEnabled then
		cfg.autoTrainEnabled = false
		setToggleProgrammatic("autoTrainEnabled", false)
	end
end

startAFK = function()
	if runtime.afk.running or not running then
		return
	end
	if cfg.afkLoopEnabled ~= true then
		cfg.afkLoopEnabled = true
		setToggleProgrammatic("afkLoopEnabled", true)
	end
	for _, flag in ipairs(AFK_FORCE_FLAGS) do
		if elements[flag] then
			setToggleProgrammatic(flag, true)
		else
			cfg[flag] = true
		end
	end
	runtime.afk.running = true
	runtime.afk.phase = "progression"
	runtime.afk.phaseStart = os.clock()
	runtime.afk.cycles = 0
	runtime.afk.catchBaseline = session.caught
	runtime.afk.trainBaseline = tonumber(getAttr("Range")) or 0
	runtime.afk.status = "Starting AFK loop"
	runtime.afk.detail = "Progression sweep, then training, then sniping"
	runtime.afk.lastProgAt = 0
	runtime.afk.sessionStart = os.clock()
	session.afkCycles = 0
	runtime.prog.lastAction = "AFK progression sweep"
	log("afk started")
	notify("AFK Loop", "Full AFK loop started: progression, training and sniping phases.", "repeat", 4, false)
end

stopAFK = function(reason, silent)
	local was = runtime.afk.running
	runtime.afk.running = false
	cfg.afkLoopEnabled = false
	setToggleProgrammatic("afkLoopEnabled", false)
	if cfg.autoSnipeEnabled then
		cfg.autoSnipeEnabled = false
		setToggleProgrammatic("autoSnipeEnabled", false)
	end
	afkFinishTraining()
	if getAttr("Scoping") ~= nil then
		sendAct("exitScope")
	end
	runtime.afk.phase = "idle"
	runtime.afk.status = "Stopped"
	runtime.afk.detail = reason or "AFK loop stopped"
	if was then
		log("afk stopped", reason or "")
		if not silent then
			notify("AFK Loop", "Stopped.", "circle-pause", 3, false)
		end
	end
end


local function afkTick(now)
	if not runtime.afk.running then
		return
	end
	if not running or not cfg.afkLoopEnabled then
		stopAFK("Loop disabled", true)
		return
	end
	local phase = runtime.afk.phase
	if phase == "progression" then
		runtime.afk.status = "Progression sweep"
		runtime.afk.detail = "Upgrading, buying, equipping best, selling, placing, wheel and claims"
		runtime.prog.lastAction = "AFK progression sweep"
		if cfg.autoSnipeEnabled then
			cfg.autoSnipeEnabled = false
			setToggleProgrammatic("autoSnipeEnabled", false)
		end
		afkFinishTraining()
		if getAttr("Scoping") ~= nil then
			sendAct("exitScope")
		end
		pcall(progressionTick)
		pcall(extrasTick)
		if (now - (runtime.afk.phaseStart or now)) >= 1.3 then
			runtime.afk.phase = "train"
			runtime.afk.phaseStart = os.clock()
			runtime.afk.trainBaseline = tonumber(getAttr("Range")) or 0
			runtime.train.nextStartAt = 0
			runtime.train.lastTapOffer = nil
			cfg.autoTrainEnabled = true
			setToggleProgrammatic("autoTrainEnabled", true)
			log("afk cycle", runtime.afk.cycles + 1, "-> training phase")
		end
	elseif phase == "train" then
		if not cfg.autoTrainEnabled then
			cfg.autoTrainEnabled = true
			setToggleProgrammatic("autoTrainEnabled", true)
		end
		if getAttr("Training") == true then
			local trainSeconds = math.clamp(tonumber(cfg.afkTrainSeconds) or 45, 10, 600)
			if (now - (runtime.afk.phaseStart or now)) >= trainSeconds then
				afkFinishTraining()
				if getAttr("Scoping") ~= nil then
					sendAct("exitScope")
				end
				runtime.afk.phase = "snipe"
				runtime.afk.phaseStart = os.clock()
				runtime.afk.catchBaseline = session.caught
				runtime.snipe.nextAt = 0
				cfg.autoSnipeEnabled = true
				setToggleProgrammatic("autoSnipeEnabled", true)
				log("afk training done -> sniping phase")
			end
		end
		if now - (runtime.afk.lastProgAt or 0) > 4 then
			runtime.afk.lastProgAt = now
			pcall(progressionTick)
		end
	elseif phase == "snipe" then
		if not cfg.autoSnipeEnabled then
			cfg.autoSnipeEnabled = true
			setToggleProgrammatic("autoSnipeEnabled", true)
		end
		local snipeSeconds = math.clamp(tonumber(cfg.afkSnipeSeconds) or 45, 10, 600)
		if (now - (runtime.afk.phaseStart or now)) >= snipeSeconds then
			cfg.autoSnipeEnabled = false
			setToggleProgrammatic("autoSnipeEnabled", false)
			if getAttr("Scoping") ~= nil then
				sendAct("exitScope")
			end
			runtime.afk.cycles += 1
			session.afkCycles += 1
			runtime.afk.phase = "progression"
			runtime.afk.phaseStart = os.clock()
			log("afk snipe phase done -> cycle", runtime.afk.cycles, "complete")
		end
	else
		runtime.afk.phase = "progression"
		runtime.afk.phaseStart = now
	end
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






local winduiJuiceGuarded = {}
local function cleanWindUIJuice(d)
	if not d then
		return
	end
	if d:IsA("GuiButton") then
		pcall(function()
			if d:GetAttribute("NoJuice") ~= true then
				d:SetAttribute("NoJuice", true)
			end
			if d:GetAttribute("NoTilt") ~= true then
				d:SetAttribute("NoTilt", true)
			end
			if d.Rotation ~= 0 then
				d.Rotation = 0
			end
			local glint = d:FindFirstChild("JuiceGlint")
			if glint then
				glint:Destroy()
			end
		end)
	end
	if d:IsA("UIScale") and d.Name == "JuiceScale" then
		pcall(function()
			d:Destroy()
		end)
	end
end

local function protectWindUIFromJuice()
	for _, screen in ipairs(winduiScreens) do
		if screen then
			pcall(function()
				screen:SetAttribute("NoJuice", true)
				screen:SetAttribute("NoTilt", true)
			end)
			local okD, descendants = pcall(function()
				return screen:GetDescendants()
			end)
			if okD and type(descendants) == "table" then
				for _, d in ipairs(descendants) do
					cleanWindUIJuice(d)
				end
			end
			if not winduiJuiceGuarded[screen] then
				winduiJuiceGuarded[screen] = true
				local okC, conn = pcall(function()
					return screen.DescendantAdded:Connect(function(d)
						cleanWindUIJuice(d)
					end)
				end)
				if okC then
					track(conn)
				end
			end
		end
	end
end
pcall(protectWindUIFromJuice)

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
pcall(protectWindUIFromJuice)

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
			if scheduleSave and not ACTIVE_FLAGS[flag] then
				scheduleSave()
			end
		end,
	})
	elements[flag] = { kind = "toggle", el = el, default = default, active = noFlag == true }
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

local function addDropdown(parent, flag, title, desc, values, callback)
	local default = DEFAULTS[flag]
	local el = parent:Dropdown({
		Title = title,
		Desc = desc,
		Values = values,
		Value = default,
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
	elements[flag] = { kind = "dropdown", el = el, default = default }
	return el
end

local function addKeybind(parent, flag, title, desc)
	local default = DEFAULTS[flag]
	local el = parent:Keybind({
		Title = title,
		Desc = desc,
		Value = default,
		Flag = flag,
		Callback = function()
			
		end,
	})
	elements[flag] = { kind = "keybind", el = el, default = default }
	return el
end

setToggleProgrammatic = function(flag, value)
	local info = elements[flag]
	local previous = cfg[flag]
	cfg[flag] = value
	if info and info.kind == "toggle" then
		if previous ~= value or info.el.Value ~= value then
			pcall(function()
				info.el:Set(value, false, false)
			end)
		end
	end
end

setSliderProgrammatic = function(flag, value)
	local info = elements[flag]
	if info and info.kind == "slider" then
		value = math.clamp(tonumber(value) or DEFAULTS[flag], info.min, info.max)
	end
	cfg[flag] = value
	if info and info.kind == "slider" then
		suppress += 1
		pcall(function()
			info.el:Set(value)
		end)
		suppress -= 1
	end
end

setDropdownProgrammatic = function(flag, value)
	cfg[flag] = value
	local info = elements[flag]
	if info and info.kind == "dropdown" then
		suppress += 1
		pcall(function()
			info.el:Select(value)
		end)
		suppress -= 1
	end
end


suppress += 1


local overviewTab = addTab({ Title = "Overview", Icon = "house" })
local overviewHero = overviewTab:Section({ Title = "lunarium.space" })
heroPara = overviewHero:Paragraph({
	Title = "Snipe For Anime hub",
	Desc = "Auto Snipe, Auto Train, Progression, Lucky Wheel and AFK farming for Snipe For Anime.\nPress RightShift to open or close the menu. Unload lives in Settings.",
})
local overviewPresets = overviewTab:Section({ Title = "Presets", Icon = "zap", Opened = true })
overviewPresetPara = overviewPresets:Paragraph({ Title = "Current preset", Desc = "Preset: Custom" })
overviewPresets:Button({
	Title = "Full AFK",
	Desc = "Everything on: AFK loop alternating Snipe and Train plus upgrades, selling, placing, wheel and claims.",
	Icon = "repeat",
	Callback = function()
		applyPreset("Full AFK")
	end,
})
overviewPresets:Button({
	Title = "Snipe & Sell",
	Desc = "Auto Snipe with auto hold, auto place and auto sell.",
	Icon = "target",
	Callback = function()
		applyPreset("Snipe & Sell")
	end,
})
overviewPresets:Button({
	Title = "Train & Upgrade",
	Desc = "Auto Train plus dummy, stand and gun upgrades and auto sell.",
	Icon = "trending-up",
	Callback = function()
		applyPreset("Train & Upgrade")
	end,
})
overviewPresets:Button({
	Title = "Extras",
	Desc = "Lucky Wheel, daily and group rewards, gift boxes and Auto Tutorial.",
	Icon = "package",
	Callback = function()
		applyPreset("Extras")
	end,
})
overviewPresets:Button({
	Title = "Turn everything off",
	Desc = "Disable every active automation toggle.",
	Icon = "power",
	Callback = function()
		applyPreset("Clear")
	end,
})
local overviewLive = overviewTab:Section({ Title = "Live status", Icon = "gauge", Opened = true })
overviewStatusPara = overviewLive:Paragraph({ Title = "Status", Desc = "Loading state..." })
overviewStatsPara = overviewLive:Paragraph({ Title = "Session", Desc = "Caught 0  |  New 0  |  Spins 0  |  Sells 0" })
local overviewQuick = overviewTab:Section({ Title = "Quick Actions", Icon = "power" })
overviewQuick:Button({
	Title = "Snipe Once",
	Desc = "Enter scope and take one shot at the best reachable wanderer.",
	Icon = "target",
	Callback = function()
		task.spawn(function()
			local ok, res = snipeOnce()
			if ok and type(res) == "table" then
				notify("Caught", tostring(res.char or "?") .. (res.isNew and " (NEW)" or ""), "target", 4, false)
			end
		end)
	end,
})
overviewQuick:Button({
	Title = "Sell All Now",
	Desc = "Sells every unlocked character in your inventory.",
	Icon = "coins",
	Callback = function()
		if sellAllNow() then
			notify("Sell", "Sell all request sent.", "coins", 3, false)
		end
	end,
})
overviewQuick:Button({
	Title = "Spin Wheel Now",
	Desc = "Walks to the Lucky Wheel and spins once if a spin is available.",
	Icon = "circle-play",
	Callback = function()
		task.spawn(function()
			local ok, err = spinWheelNow()
			if ok then
				notify("Lucky Wheel", "Spin complete: " .. tostring(runtime.extras.lastSpin or "prize"), "circle-play", 4, false)
			else
				notify("Lucky Wheel", tostring(err or "No spin available"), "triangle-alert", 4, false)
			end
		end)
	end,
})
overviewQuick:Button({
	Title = "Equip Best Now",
	Desc = "Sends the game's Equip Best action for your pen.",
	Icon = "trending-up",
	Callback = function()
		equipBestNow()
	end,
})
overviewQuick:Button({
	Title = "Start Full AFK Loop",
	Desc = "Progression sweep, then training, then sniping - repeats automatically.",
	Icon = "repeat",
	Callback = function()
		applyPreset("Full AFK")
	end,
})
overviewQuick:Button({
	Title = "Stop Full AFK Loop",
	Desc = "Stop the current AFK loop and turn its toggle off.",
	Icon = "circle-pause",
	Callback = function()
		stopAFK("Stopped from Overview")
	end,
})


local snipeTab = addTab({ Title = "Auto Snipe", Icon = "target" })
local snipeMain = snipeTab:Section({ Title = "Auto Snipe", Icon = "target" })
addToggle(snipeMain, "autoSnipeEnabled", "Auto Snipe", "Enters scope and shoots the best reachable wanderer through the game's Shoot remote. Active toggle.", nil, true)
addToggle(snipeMain, "autoHoldCaught", "Auto hold new catches", "Sends hold / holdUid after a catch like the normal scope flow does.")
addToggle(snipeMain, "snipeNotify", "Catch notifications", "Shows a popup with the character, rarity, size, mutation, zone and income for every catch.")
addDropdown(snipeMain, "snipePriority", "Target priority", "How the next wanderer is chosen.", { "Best Zone", "Highest Rarity", "New (Index)", "Closest" })
addDropdown(snipeMain, "snipeMinRarity", "Minimum rarity", "Skip wanderers below this rarity.", RARITY_LIST)
local snipeTune = snipeTab:Section({ Title = "Zone & timing", Icon = "sliders-horizontal" })
addSlider(snipeTune, "snipeMinZone", "Minimum zone", "Never shoot targets in earlier zones.", 1, 22, 1)
addSlider(snipeTune, "snipeMaxZone", "Maximum zone", "Never shoot targets past this zone.", 1, 22, 1)
addSlider(snipeTune, "snipeMargin", "Reach margin (studs)", "Only shoot targets this far inside your reach so they cannot slip out.", 0, 30, 1)
addSlider(snipeTune, "snipeInterval", "Shot interval (ms)", "Delay between shots.", 60, 1500, 5)
local luckySection = snipeTab:Section({ Title = "Lucky Snipes", Icon = "moon-star" })
addToggle(luckySection, "useLucky", "Use lucky snipes", "Passes the lucky snipe flag when you have Lucky Snipes and the target zone is high enough.")
addSlider(luckySection, "luckyMinZone", "Lucky minimum zone", "Only spend Lucky Snipes on targets in this zone or higher.", 1, 22, 1)
local snipeStats = snipeTab:Section({ Title = "Status", Icon = "gauge" })
snipeStatusPara = snipeStats:Paragraph({ Title = "Last shot", Desc = "Idle" })
snipeStatsPara = snipeStats:Paragraph({ Title = "Session", Desc = "Caught 0  |  Rejected 0  |  Best: -" })


local trainTab = addTab({ Title = "Auto Train", Icon = "zap" })
local trainMain = trainTab:Section({ Title = "Auto Train", Icon = "zap" })
addToggle(trainMain, "autoTrainEnabled", "Auto Train", "Goes to your training pad and trains the dummy for Range and cash. Active toggle.", nil, true)
addToggle(trainMain, "trainTeleport", "Teleport to pad", "Move onto your training pad automatically before starting.")
addToggle(trainMain, "trainIntroPhases", "Run intro phases", "Sends ready / grab / toss / flip / down so the dummy intro finishes and TrainReady is granted.")
addToggle(trainMain, "autoTapBoost", "Auto tap boost (x2 hand)", "Clicks the purple x2 hand boost bubble automatically whenever it appears during training.")
addSlider(trainMain, "trainReadyInterval", "Ready retry interval (ms)", "How often TrainReady is requested while waiting.", 200, 2000, 25)
local trainInfo = trainTab:Section({ Title = "How training works", Icon = "info", Opened = false })
trainInfo:Paragraph({
	Title = "Training rewards",
	Desc = "While Training and TrainReady are active on your plot pad, the dummy pays Range and cash on every hit. Higher dummy tiers pay far more per hit - upgrade the dummy in Progression for faster Range growth and income.",
})
local trainStats = trainTab:Section({ Title = "Status", Icon = "gauge" })
trainStatusPara = trainStats:Paragraph({ Title = "Training", Desc = "Idle" })
trainStatsPara = trainStats:Paragraph({ Title = "Progress", Desc = "Range 0  |  Income $0/s" })


local progTab = addTab({ Title = "Progression", Icon = "trending-up" })
local progShop = progTab:Section({ Title = "Upgrades & Guns", Icon = "trending-up" })
addToggle(progShop, "autoUpgradeDummy", "Auto upgrade dummy", "Buys the next dummy tier when you can afford it. Active toggle.", nil, true)
addToggle(progShop, "autoBuyStands", "Auto buy stands", "Buys more pen stands when you can afford them. Active toggle.", nil, true)
addToggle(progShop, "autoBuyGuns", "Auto buy guns", "Buys and equips affordable guns from the gun shop. Active toggle.", nil, true)
addDropdown(progShop, "autoBuyGunMode", "Gun buying", "Which affordable gun to buy next.", { "Best affordable", "Next in order" })
addToggle(progShop, "autoEquipBest", "Auto equip best", "Sends the game's Equip Best action for your pen on a timer. Active toggle.", nil, true)
addSlider(progShop, "equipBestInterval", "Equip best interval (seconds)", "How often Equip Best is sent.", 5, 120, 1)
progShop:Button({
	Title = "Equip Best Now",
	Desc = "Sends the game's Equip Best action for your pen.",
	Icon = "trending-up",
	Callback = function()
		equipBestNow()
	end,
})
local progInv = progTab:Section({ Title = "Inventory", Icon = "package" })
addToggle(progInv, "autoPlaceEnabled", "Auto place", "Holds unplaced characters from your hotbar and places them on free pen stands. Active toggle.", nil, true)
addToggle(progInv, "autoSellEnabled", "Auto sell", "Sends sellAll when your inventory reaches the threshold. Active toggle.", nil, true)
addSlider(progInv, "sellThreshold", "Sell threshold", "Sell when the inventory holds at least this many characters.", 10, 300, 5)
addSlider(progInv, "sellInterval", "Sell interval (seconds)", "Minimum time between sell requests.", 2, 120, 1)
progInv:Button({
	Title = "Sell All Now",
	Desc = "Sells every unlocked character in your inventory immediately.",
	Icon = "coins",
	Callback = function()
		if sellAllNow() then
			notify("Sell", "Sell all request sent.", "coins", 3, false)
		end
	end,
})
local progStats = progTab:Section({ Title = "Status", Icon = "gauge" })
progStatusPara = progStats:Paragraph({ Title = "Last action", Desc = "Idle" })
progInfoPara = progStats:Paragraph({ Title = "Account", Desc = "Loading..." })


local extrasTab = addTab({ Title = "Extras", Icon = "package" })
local wheelSection = extrasTab:Section({ Title = "Lucky Wheel", Icon = "circle-play" })
addToggle(wheelSection, "autoWheelEnabled", "Auto spin Lucky Wheel", "Walks to the wheel and spins whenever a free / credit spin is ready. Active toggle.", nil, true)
addToggle(wheelSection, "wheelUseOrnaments", "Use ornaments", "Also spin when you have enough ornaments (gems) for a spin.")
addSlider(wheelSection, "wheelInterval", "Spin check interval (seconds)", "How often the wheel is checked.", 3, 120, 1)
wheelSection:Button({
	Title = "Spin Wheel Now",
	Desc = "Walks to the wheel and spins once if possible.",
	Icon = "circle-play",
	Callback = function()
		task.spawn(function()
			local ok, err = spinWheelNow()
			if ok then
				notify("Lucky Wheel", "Spin complete: " .. tostring(runtime.extras.lastSpin or "prize"), "circle-play", 4, false)
			else
				notify("Lucky Wheel", tostring(err or "No spin available"), "triangle-alert", 4, false)
			end
		end)
	end,
})
local claimsSection = extrasTab:Section({ Title = "Rewards & Gifts", Icon = "package" })
addToggle(claimsSection, "autoDailyEnabled", "Auto claim daily", "Sends the daily reward claim periodically. Active toggle.", nil, true)
addToggle(claimsSection, "autoGroupEnabled", "Auto claim group reward", "Sends the group reward claim periodically. Active toggle.", nil, true)
addToggle(claimsSection, "autoGiftsEnabled", "Auto open gifts", "Opens ready gift boxes automatically. Active toggle.", nil, true)
claimsSection:Button({
	Title = "Claim Daily Now",
	Desc = "Sends the daily reward claim immediately.",
	Icon = "coins",
	Callback = function()
		sendAct("ClaimDaily")
		notify("Daily", "Daily claim request sent.", "coins", 3, false)
	end,
})
claimsSection:Button({
	Title = "Claim Group Reward Now",
	Desc = "Sends the group reward claim immediately.",
	Icon = "coins",
	Callback = function()
		sendAct("ClaimGroupReward")
		notify("Group", "Group reward claim request sent.", "coins", 3, false)
	end,
})
local tutorialSection = extrasTab:Section({ Title = "Auto Tutorial", Icon = "info" })
addToggle(tutorialSection, "autoTutorialEnabled", "Auto Tutorial", "Automatically performs the next tutorial step (shoot, hold, place, buy dummy, train, buy gun). Active toggle.", nil, true)
tutorialSection:Paragraph({
	Title = "Tutorial steps",
	Desc = "Shoot a character -> hold it -> place it in your pen -> buy a training dummy -> train -> buy a gun -> shoot again. Auto Tutorial handles every step; Auto Snipe and Auto Train also help while they are on.",
})
local extrasStats = extrasTab:Section({ Title = "Status", Icon = "gauge" })
extrasStatusPara = extrasStats:Paragraph({ Title = "Last action", Desc = "Idle" })
extrasInfoPara = extrasStats:Paragraph({ Title = "Details", Desc = "Wheel: not checked yet" })


local afkTab = addTab({ Title = "AFK Loop", Icon = "repeat" })
local afkControl = afkTab:Section({
	Title = "Full Auto AFK Loop",
	Desc = "One toggle that does everything: progression sweep (upgrades, guns, stands, equip best, sell, place, wheel, claims, gifts) -> training phase with x2 tap boost -> sniping phase -> repeat.",
	Icon = "repeat",
	Opened = true,
})
addToggle(afkControl, "afkLoopEnabled", "Enable Full AFK Loop (start / stop)", "Cycles: progression sweep -> training -> sniping -> repeat. Active toggle, never auto-starts from config.", function(value)
	if suppress > 0 then
		return
	end
	if value then
		startAFK()
	else
		stopAFK("Switched off")
	end
end, true)
afkStatusPara = afkControl:Paragraph({ Title = "Status", Desc = "Idle - AFK loop is off." })
afkPhasePara = afkControl:Paragraph({ Title = "Current phase", Desc = "Phase: idle  |  Cycles 0" })
afkStatsPara = afkControl:Paragraph({ Title = "Session", Desc = "Caught 0  |  Tap boosts 0  |  Equip best 0  |  Spins 0" })
addSlider(afkControl, "afkTrainSeconds", "Training phase length (seconds)", "Seconds spent training on the dummy each cycle (auto tap boost x2 is clicked while training).", 10, 300, 5)
addSlider(afkControl, "afkSnipeSeconds", "Sniping phase length (seconds)", "Seconds spent sniping wanderers each cycle (catch popups are shown).", 10, 300, 5)
local afkHelp = afkTab:Section({ Title = "What the loop does", Icon = "info", Opened = false })
afkHelp:Paragraph({
	Title = "Cycle",
	Desc = "1) Progression sweep: upgrades the dummy, buys stands and affordable guns, equips best, sells when the inventory is full, places hotbar characters in the pen, spins the Lucky Wheel, opens gifts and claims daily / group rewards.\n2) Training phase: teleports to your training pad, runs the intro phases, keeps TrainReady active and clicks the purple x2 hand tap boost whenever it pops up. Gives Range and cash every hit.\n3) Sniping phase: enters scope and shoots the best reachable wanderers for catches, income and new Index entries. Catch popups show exactly what you got.\n4) Repeat until you stop the loop.",
})
afkHelp:Paragraph({
	Title = "AFK friendly",
	Desc = "The loop turns every helper toggle on automatically when started. Training time and sniping time are configurable above; progression and extras keep running in the background during every phase.",
})


local settingsTab = addTab({ Title = "Settings", Icon = "settings" })
local settingsMenu = settingsTab:Section({ Title = "Menu" })
addKeybind(settingsMenu, "menuKey", "Menu toggle key", "Default: RightShift. Click, then press the new key. Applies immediately.")
controlsPara = settingsMenu:Paragraph({
	Title = "Controls",
	Desc = "RightShift opens and closes the window. Drag the title bar to move it. The close (x) button only closes the window; use Unload below to stop the script and clear every hook.",
})

local settingsConfig = settingsTab:Section({ Title = "Configuration" })
configInfo = settingsConfig:Paragraph({ Title = "Auto-save", Desc = "Config path loading..." })
settingsConfig:Paragraph({
	Title = "Active toggles",
	Desc = "Active automation toggles (Auto Snipe, Auto Train, upgrades, stands, guns, auto sell, auto place, wheel, daily, group, gifts, Auto Tutorial, AFK Loop) are never auto-started from a saved config and are never saved as active.",
})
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
	Desc = "Stop everything, close the menu and clear the API",
	Icon = "power",
	Justify = "Center",
	Color = Color3.fromHex("#ef4444"),
	Callback = function()
		api.Unload()
	end,
})

suppress -= 1
pcall(protectWindUIFromJuice)

pcall(function()
	Window:SelectTab(1)
end)
pcall(protectWindUIFromJuice)





local function setParaDesc(el, text)
	if not el then
		return
	end
	pcall(function()
		el:SetDesc(text)
	end)
end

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
	setParaDesc(heroPara, "Auto Snipe, Auto Train, Progression, Lucky Wheel and AFK farming for Snipe For Anime.\nPress " .. name .. " to open or close the menu. Unload lives in Settings.")
	setParaDesc(controlsPara, name .. " opens and closes the window. Drag the title bar to move it. The close (x) button only closes the window; use Unload in Settings to stop the script and clear every hook.")
end

local function setPresetFlag(flag, value)
	local info = elements[flag]
	if not info then
		cfg[flag] = value
		return
	end
	if info.kind == "toggle" then
		setToggleProgrammatic(flag, value == true)
	elseif info.kind == "slider" then
		setSliderProgrammatic(flag, value)
	elseif info.kind == "dropdown" then
		setDropdownProgrammatic(flag, value)
	elseif info.kind == "keybind" then
		cfg[flag] = value
		pcall(function()
			info.el:Set(value)
		end)
	end
end

applyPreset = function(name)
	if runtime.afk.running or cfg.afkLoopEnabled then
		stopAFK("Preset change", true)
	end
	for flag, _ in pairs(ACTIVE_FLAGS) do
		setPresetFlag(flag, false)
	end
	if getAttr("Training") == true then
		sendAct("train", false)
		runtime.train.wasActive = false
	end
	if getAttr("Scoping") ~= nil then
		sendAct("exitScope")
	end
	if name == "Clear" then
		activePreset = "Custom"
		setParaDesc(overviewPresetPara, "Preset: Custom")
		notify("Preset", "All active automation is off.", "power", 3, false)
		return
	end
	if name == "Full AFK" then
		setPresetFlag("autoTutorialEnabled", true)
		setPresetFlag("autoHoldCaught", true)
		setPresetFlag("snipeNotify", true)
		setPresetFlag("snipePriority", "Best Zone")
		setPresetFlag("snipeMinRarity", "Common")
		setPresetFlag("snipeMinZone", 1)
		setPresetFlag("snipeMaxZone", 22)
		setPresetFlag("snipeMargin", 8)
		setPresetFlag("snipeInterval", 140)
		setPresetFlag("useLucky", false)
		setPresetFlag("luckyMinZone", 12)
		setPresetFlag("trainTeleport", true)
		setPresetFlag("trainIntroPhases", true)
		setPresetFlag("trainReadyInterval", 500)
		setPresetFlag("autoTapBoost", true)
		setPresetFlag("autoUpgradeDummy", true)
		setPresetFlag("autoBuyStands", true)
		setPresetFlag("autoBuyGuns", true)
		setPresetFlag("autoBuyGunMode", "Best affordable")
		setPresetFlag("autoEquipBest", true)
		setPresetFlag("equipBestInterval", 12)
		setPresetFlag("autoSellEnabled", true)
		setPresetFlag("sellThreshold", 40)
		setPresetFlag("sellInterval", 8)
		setPresetFlag("autoPlaceEnabled", true)
		setPresetFlag("autoWheelEnabled", true)
		setPresetFlag("wheelUseOrnaments", false)
		setPresetFlag("wheelInterval", 6)
		setPresetFlag("autoDailyEnabled", true)
		setPresetFlag("autoGroupEnabled", true)
		setPresetFlag("autoGiftsEnabled", true)
		setPresetFlag("afkSnipeSeconds", 40)
		setPresetFlag("afkTrainSeconds", 50)
		setPresetFlag("afkLoopEnabled", true)
		startAFK()
	elseif name == "Snipe & Sell" then
		setPresetFlag("autoTutorialEnabled", true)
		setPresetFlag("autoSnipeEnabled", true)
		setPresetFlag("autoHoldCaught", true)
		setPresetFlag("snipeNotify", true)
		setPresetFlag("snipePriority", "Best Zone")
		setPresetFlag("snipeMinRarity", "Common")
		setPresetFlag("snipeMinZone", 1)
		setPresetFlag("snipeMaxZone", 22)
		setPresetFlag("snipeMargin", 8)
		setPresetFlag("snipeInterval", 140)
		setPresetFlag("autoPlaceEnabled", true)
		setPresetFlag("autoEquipBest", true)
		setPresetFlag("equipBestInterval", 10)
		setPresetFlag("autoSellEnabled", true)
		setPresetFlag("sellThreshold", 25)
		setPresetFlag("sellInterval", 6)
	elseif name == "Train & Upgrade" then
		setPresetFlag("autoTrainEnabled", true)
		setPresetFlag("trainTeleport", true)
		setPresetFlag("trainIntroPhases", true)
		setPresetFlag("trainReadyInterval", 500)
		setPresetFlag("autoTapBoost", true)
		setPresetFlag("autoUpgradeDummy", true)
		setPresetFlag("autoBuyStands", true)
		setPresetFlag("autoBuyGuns", true)
		setPresetFlag("autoBuyGunMode", "Best affordable")
		setPresetFlag("autoEquipBest", true)
		setPresetFlag("equipBestInterval", 12)
		setPresetFlag("autoSellEnabled", true)
		setPresetFlag("sellThreshold", 60)
		setPresetFlag("sellInterval", 10)
	elseif name == "Extras" then
		setPresetFlag("autoTutorialEnabled", true)
		setPresetFlag("autoWheelEnabled", true)
		setPresetFlag("wheelUseOrnaments", true)
		setPresetFlag("wheelInterval", 6)
		setPresetFlag("autoDailyEnabled", true)
		setPresetFlag("autoGroupEnabled", true)
		setPresetFlag("autoGiftsEnabled", true)
	end
	activePreset = name
	setParaDesc(overviewPresetPara, "Preset: " .. name)
	notify("Preset applied", name .. " preset is active.", "zap", 4, false)
end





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
			elseif info.kind == "toggle" or info.kind == "dropdown" or info.kind == "keybind" then
				if type(value) == type(default) then
					cfg[flag] = value
				end
			end
		end
	end
	suppress -= 1

	
	local function validOption(v, list)
		for _, item in ipairs(list) do
			if item == v then
				return true
			end
		end
		return false
	end
	if not validOption(cfg.snipePriority, { "Best Zone", "Highest Rarity", "New (Index)", "Closest" }) then
		cfg.snipePriority = DEFAULTS.snipePriority
	end
	if RARITY_RANK[cfg.snipeMinRarity] == nil then
		cfg.snipeMinRarity = DEFAULTS.snipeMinRarity
	end
	if not validOption(cfg.autoBuyGunMode, { "Best affordable", "Next in order" }) then
		cfg.autoBuyGunMode = DEFAULTS.autoBuyGunMode
	end
	cfg.snipeMinZone = math.clamp(tonumber(cfg.snipeMinZone) or DEFAULTS.snipeMinZone, 1, 22)
	cfg.snipeMaxZone = math.clamp(tonumber(cfg.snipeMaxZone) or DEFAULTS.snipeMaxZone, 1, 22)
	if cfg.snipeMaxZone < cfg.snipeMinZone then
		cfg.snipeMaxZone = cfg.snipeMinZone
	end
	cfg.snipeInterval = math.clamp(tonumber(cfg.snipeInterval) or DEFAULTS.snipeInterval, 60, 1500)
	cfg.snipeMargin = math.clamp(tonumber(cfg.snipeMargin) or DEFAULTS.snipeMargin, 0, 30)
	cfg.luckyMinZone = math.clamp(tonumber(cfg.luckyMinZone) or DEFAULTS.luckyMinZone, 1, 22)
	cfg.trainReadyInterval = math.clamp(tonumber(cfg.trainReadyInterval) or DEFAULTS.trainReadyInterval, 200, 2000)
	cfg.sellThreshold = math.clamp(tonumber(cfg.sellThreshold) or DEFAULTS.sellThreshold, 10, 300)
	cfg.sellInterval = math.clamp(tonumber(cfg.sellInterval) or DEFAULTS.sellInterval, 2, 120)
	cfg.wheelInterval = math.clamp(tonumber(cfg.wheelInterval) or DEFAULTS.wheelInterval, 3, 120)
	cfg.afkSnipeSeconds = math.clamp(tonumber(cfg.afkSnipeSeconds) or DEFAULTS.afkSnipeSeconds, 10, 300)
	cfg.afkTrainSeconds = math.clamp(tonumber(cfg.afkTrainSeconds) or DEFAULTS.afkTrainSeconds, 10, 300)
	cfg.equipBestInterval = math.clamp(tonumber(cfg.equipBestInterval) or DEFAULTS.equipBestInterval, 5, 120)
	if type(cfg.menuKey) ~= "string" then
		cfg.menuKey = DEFAULTS.menuKey
	end

	
	for flag, _ in pairs(ACTIVE_FLAGS) do
		cfg[flag] = false
		if elements[flag] then
			setToggleProgrammatic(flag, false)
		end
	end

	
	for flag, info in pairs(elements) do
		if info.kind == "slider" then
			local v = cfg[flag]
			if type(v) == "number" and readElementValue(info) ~= v then
				setSliderProgrammatic(flag, v)
			end
		elseif info.kind == "toggle" then
			if info.el.Value ~= cfg[flag] then
				setToggleProgrammatic(flag, cfg[flag])
			end
		elseif info.kind == "dropdown" then
			if info.el.Value ~= cfg[flag] then
				setDropdownProgrammatic(flag, cfg[flag])
			end
		elseif info.kind == "keybind" then
			if info.el.Value ~= cfg[flag] then
				pcall(function()
					info.el:Set(cfg[flag])
				end)
			end
		end
	end
end

local function applyRuntimeFromConfig()
	applyMenuKey()
	if elements.menuKey then
		elements.menuKey.lastValue = cfg.menuKey
	end
	for flag, _ in pairs(ACTIVE_FLAGS) do
		if cfg[flag] then
			cfg[flag] = false
			setToggleProgrammatic(flag, false)
		end
	end
	runtime.snipe.failSkip = {}
	runtime.snipe.nextAt = 0
	if getAttr("Training") == true then
		sendAct("train", false)
	end
	runtime.train.wasActive = false
	if getAttr("Scoping") ~= nil then
		sendAct("exitScope")
	end
	activePreset = "Custom"
	setParaDesc(overviewPresetPara, "Preset: Custom")
end

local saveToken = 0

saveConfigNow = function()
	if not configObj then
		return false
	end
	local staged = {}
	for flag, _ in pairs(ACTIVE_FLAGS) do
		local info = elements[flag]
		if info and info.kind == "toggle" and info.el.Value ~= false then
			staged[#staged + 1] = flag
			pcall(function()
				info.el:Set(false, false, false)
			end)
		end
	end
	local ok, err = pcall(function()
		configObj:Save()
	end)
	for _, flag in ipairs(staged) do
		local info = elements[flag]
		if info and info.kind == "toggle" then
			pcall(function()
				info.el:Set(cfg[flag] == true, false, false)
			end)
		end
	end
	if not ok then
		log("Config save failed:", err)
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
	stopAFK()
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
	notify("Config loaded", "Saved settings were applied. Active toggles stay off until you turn them on.", "folder-open", 4, false)
end

resetConfigDefaults = function()
	stopAFK()
	suppress += 1
	for flag, info in pairs(elements) do
		local default = DEFAULTS[flag]
		if ACTIVE_FLAGS[flag] then
			default = false
		end
		cfg[flag] = default
		if info.kind == "slider" then
			setSliderProgrammatic(flag, default)
		elseif info.kind == "dropdown" then
			setDropdownProgrammatic(flag, default)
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
end)





local function updateStatusUI()
	if not running then
		return
	end
	local data = getData() or {}
	local money = tonumber(getAttr("Money")) or tonumber(data.Money) or 0
	local range = tonumber(getAttr("Range")) or tonumber(data.Range) or 0
	local income = tonumber(getAttr("Income")) or 0
	local tut = getAttr("Tut")
	local training = getAttr("Training") == true
	local trainReady = getAttr("TrainReady") == true
	local scoping = getAttr("Scoping") ~= nil
	local gun = tostring(data.Gun or "?")
	local invN = countTable(data.Inv)
	local placedN = countTable(data.Placed)
	local hotbarN = countTable(data.Hotbar)
	local stands = tonumber(data.Stands) or 0
	local gunsN = countTable(data.Guns)
	local sa = getSA()
	local dummyTier = sa and tostring(sa:GetAttribute("DummyTier") or "?") or "?"
	local dummyPrice = sa and sa:FindFirstChild("DummySign") and tonumber(sa.DummySign:GetAttribute("Price")) or nil
	local slotPrice = sa and sa:FindFirstChild("SlotSign") and tonumber(sa.SlotSign:GetAttribute("Price")) or nil

	local statusText = string.format(
		"%s | Range %s | %s | Gun %s\nMoney %s | Inv %d | Placed %d/%d | Hotbar %d | Tutorial: %s",
		scoping and "Scoped" or (training and (trainReady and "Training (ready)" or "Training (warming up)") or "Idle"),
		commas(range),
		fmtRate(income),
		gun,
		fmtMoney(money),
		invN,
		placedN,
		stands,
		hotbarN,
		tostring(tut or "-")
	)
	setParaDesc(overviewStatusPara, statusText)

	local bestTxt = session.bestChar and (tostring(session.bestChar) .. " " .. fmtRate(session.bestIncome)) or "-"
	local statsText = string.format(
		"Caught %d (new %d) | Rejected %d | Best %s\nSpins %d | Upgrades %d | Sells %d | AFK cycles %d | Loaded %s",
		session.caught,
		session.newChars,
		session.failed,
		bestTxt,
		session.spins,
		session.upgrades,
		session.sells,
		session.afkCycles,
		fmtClock(os.clock() - session.startedAt)
	)
	setParaDesc(overviewStatsPara, statsText)

	local targetTxt = runtime.snipe.lastTarget and string.format("%s (%s, Z%s)", tostring(runtime.snipe.lastTarget.name), tostring(runtime.snipe.lastTarget.rarity), tostring(runtime.snipe.lastTarget.zone)) or "-"
	setParaDesc(snipeStatusPara, tostring(runtime.snipe.lastResult or "Idle") .. "\nLast target: " .. targetTxt)
	setParaDesc(snipeStatsPara, string.format("Caught %d | Rejected %d | New %d | Best %s | Interval %dms | Priority %s", session.caught, session.failed, session.newChars, bestTxt, math.floor(tonumber(cfg.snipeInterval) or 140), tostring(cfg.snipePriority)))

	setParaDesc(trainStatusPara, tostring(runtime.train.lastResult or "Idle") .. string.format("\nTraining=%s TrainReady=%s TrainPhase=%s TapBoosts=%d", tostring(training), tostring(trainReady), tostring(getAttr("TrainPhase") or "-"), session.tapBoosts))
	setParaDesc(trainStatsPara, string.format("Range %s | %s | Dummy %s | AFK phase: %s", commas(range), fmtRate(income), dummyTier, runtime.afk.running and tostring(runtime.afk.phase) or "off"))

	setParaDesc(progStatusPara, tostring(runtime.prog.lastAction or "Idle") .. string.format("  |  Equip best sends: %d", session.equips))
	setParaDesc(progInfoPara, string.format("Gun %s (%d owned) | Dummy %s%s | Stands %d/%d%s | Inv %d | Placed %d", gun, gunsN, dummyTier, dummyPrice and (" next " .. fmtMoney(dummyPrice)) or "", stands, (Config and tonumber(Config.MAX_STANDS)) or 16, slotPrice and (" next " .. fmtMoney(slotPrice)) or "", invN, placedN))

	local wheelInfo = "Wheel: not checked yet"
	local ws = runtime.extras.wheelStatus
	if type(ws) == "table" then
		wheelInfo = string.format("Wheel: credits %s, ornaments %s, last spin %s%s", tostring(ws.credits or 0), tostring(ws.ornaments or 0), tostring(runtime.extras.lastSpin or "-"), runtime.extras.wheelError and (" (" .. tostring(runtime.extras.wheelError) .. ")") or "")
	end
	local tutInfo = "Tutorial helper: " .. tostring(runtime.tutorial.lastAction or "Idle")
	setParaDesc(extrasStatusPara, string.format("Last spin: %s | Gifts: %s\nDaily: %s | Group: %s | %s", tostring(runtime.extras.lastSpin or "-"), tostring(runtime.extras.lastGift or "-"), cfg.autoDailyEnabled and "on" or "off", cfg.autoGroupEnabled and "on" or "off", tutInfo))
	setParaDesc(extrasInfoPara, wheelInfo)

	if runtime.afk.running then
		local phase = tostring(runtime.afk.phase)
		local dur = 1.3
		if phase == "snipe" then
			dur = tonumber(cfg.afkSnipeSeconds) or 45
		elseif phase == "train" then
			dur = tonumber(cfg.afkTrainSeconds) or 45
		end
		local elapsed = os.clock() - (runtime.afk.phaseStart or os.clock())
		local left = math.max(0, dur - elapsed)
		setParaDesc(afkStatusPara, tostring(runtime.afk.status or "Running") .. "\n" .. tostring(runtime.afk.detail or ""))
		setParaDesc(afkPhasePara, string.format("Phase: %s | %s left | Cycles: %d", phase, phase == "progression" and "sweep" or fmtClock(left), runtime.afk.cycles))
		local rangeDelta = math.max(0, (tonumber(getAttr("Range")) or 0) - (runtime.afk.trainBaseline or 0))
		local phaseCatches = math.max(0, session.caught - (runtime.afk.catchBaseline or 0))
		setParaDesc(afkStatsPara, string.format("Caught %d (this snipe %d) | Tap boosts %d | Equip best %d | Spins %d | Upgrades %d | Sells %d | Range +%s this cycle", session.caught, phaseCatches, session.tapBoosts, session.equips, session.spins, session.upgrades, session.sells, commas(rangeDelta)))
	else
		setParaDesc(afkStatusPara, "Idle - AFK loop is off.")
		setParaDesc(afkPhasePara, string.format("Phase: idle  |  Cycles %d", runtime.afk.cycles))
		setParaDesc(afkStatsPara, string.format("Caught %d | Tap boosts %d | Equip best %d | Spins %d | Upgrades %d | Sells %d", session.caught, session.tapBoosts, session.equips, session.spins, session.upgrades, session.sells))
	end
end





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
	cfg.afkLoopEnabled = false
	cfg.autoTrainEnabled = false
	cfg.autoSnipeEnabled = false
	if getAttr("Training") == true then
		pcall(function()
			sendAct("train", false)
		end)
	end
	if getAttr("Scoping") ~= nil then
		pcall(function()
			sendAct("exitScope")
		end)
	end
	runtime.train.wasActive = false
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
	updateStatusUI()
	return getData()
end
api.ApplyPreset = function(name)
	applyPreset(name)
end
api.StartAFK = function()
	if setToggleProgrammatic then
		setToggleProgrammatic("afkLoopEnabled", true)
	end
	startAFK()
end
api.StopAFK = function()
	stopAFK()
end
api.SnipeOnce = function()
	return snipeOnce()
end
api.SellAllNow = function()
	return sellAllNow()
end
api.SpinWheelNow = function()
	return spinWheelNow()
end
api.EquipBestNow = function()
	return equipBestNow()
end
api.SendAction = function(...)
	return sendAct(...)
end
api.Wanderers = function()
	return collectWanderers()
end
api.SaveConfig = function()
	return saveConfigNow()
end
api.LoadConfig = function()
	reloadConfigFromDisk()
end
api.ResetConfig = function()
	resetConfigDefaults()
end
api.Config = cfg
api.Elements = elements
api.Session = session
api.Runtime = runtime
api.Window = Window
api.WindUI = WindUI
api.WindUIScreens = winduiScreens
api.Version = VERSION
genv[SCRIPT_KEY] = api





task.spawn(function()
	local lastProg, lastExtras = 0, 0
	while running do
		task.wait(0.08)
		if running then
			local now = os.clock()
			if cfg.autoSnipeEnabled then
				runtime.snipe.wasActive = true
				if not runtime.snipe.busy and now >= (runtime.snipe.nextAt or 0) and getAttr("Training") ~= true then
					local ok, err = pcall(function()
						local okShot, _, reason = snipeOnce()
						local interval = math.clamp(tonumber(cfg.snipeInterval) or 140, 60, 2000) / 1000
						runtime.snipe.nextAt = os.clock() + interval
						if not okShot and reason == "scope" then
							runtime.snipe.nextAt = os.clock() + 0.45
						end
					end)
					if not ok and not runtime.warned.snipe then
						runtime.warned.snipe = true
						log("snipe loop error:", err)
					end
				end
			elseif runtime.snipe.wasActive then
				runtime.snipe.wasActive = false
				if getAttr("Scoping") ~= nil and getAttr("Training") ~= true then
					pcall(function()
						sendAct("exitScope")
					end)
				end
				runtime.snipe.lastResult = "Idle"
			end
			if cfg.autoTutorialEnabled then
				local okTu, errTu = pcall(tutorialTick)
				if not okTu and not runtime.warned.tut then
					runtime.warned.tut = true
					log("tutorial error:", errTu)
				end
			end
			if now - lastProg >= 0.7 then
				lastProg = now
				local okP, errP = pcall(progressionTick)
				if not okP and not runtime.warned.prog then
					runtime.warned.prog = true
					log("progression error:", errP)
				end
			end
			if now - lastExtras >= 0.9 then
				lastExtras = now
				local okE, errE = pcall(extrasTick)
				if not okE and not runtime.warned.extras then
					runtime.warned.extras = true
					log("extras error:", errE)
				end
			end
		end
	end
end)

task.spawn(function()
	while running do
		task.wait(0.1)
		if running then
			local tutTraining = cfg.autoTutorialEnabled and getAttr("Tut") == "TRAIN"
			local okT, errT = pcall(trainTick, tutTraining)
			if not okT and not runtime.warned.train then
				runtime.warned.train = true
				log("train loop error:", errT)
			end
			local okB, errB = pcall(tapBoostTick)
			if not okB and not runtime.warned.boost then
				runtime.warned.boost = true
				log("tap boost error:", errB)
			end
		end
	end
end)


task.spawn(function()
	while running do
		task.wait(0.2)
		if running and runtime.afk.running then
			local okA, errA = pcall(afkTick, os.clock())
			if not okA and not runtime.warned.afk then
				runtime.warned.afk = true
				log("afk tick error:", errA)
			end
		end
	end
end)

task.spawn(function()
	while running do
		task.wait(0.5)
		if running then
			pcall(updateStatusUI)
		end
	end
end)

applyMenuKey()
if elements.menuKey then
	elements.menuKey.lastValue = cfg.menuKey
end
log("Loaded v" .. VERSION .. ". Press " .. tostring(cfg.menuKey) .. " to toggle the menu.")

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
