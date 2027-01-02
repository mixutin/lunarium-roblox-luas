local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = workspace
local LocalPlayer = Players.LocalPlayer
local genv = (type(getgenv) == "function" and getgenv()) or _G

local SCRIPT_NAME = "lunarium.space"
local SCRIPT_KEY = "LunariumSpace"
local WINDUI_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/main.lua"
local CONFIG_NAME = "ascendia"
local GAME_NAME = "Ascendia Online"
local MAX_PICKER_ROWS = 24
local TIER_ORDER = { F = 1, C = 2, B = 3, A = 4, S = 5 }

local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print(string.format("[%s] %s", SCRIPT_NAME, table.concat(parts, " ")))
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





local GameLib = {
	quests = nil,
	mobs = nil,
	settings = nil,
	netray = nil,
	questReq = nil,
	chestReq = nil,
}

local function ensureGameLib()
	local modules = ReplicatedStorage:FindFirstChild("Modules")
	if not modules then
		return
	end
	if not (GameLib.quests and GameLib.mobs) then
		local data = modules:FindFirstChild("Data")
		if data then
			if not GameLib.quests then
				local q = safeRequire(data:FindFirstChild("Quests"))
				if type(q) == "table" then
					GameLib.quests = q
				end
			end
			if not GameLib.mobs then
				local m = safeRequire(data:FindFirstChild("Mobs"))
				if type(m) == "table" then
					GameLib.mobs = m
				end
			end
		end
	end
	if not GameLib.settings then
		local ctrl = modules:FindFirstChild("Controllers")
		local s = ctrl and safeRequire(ctrl:FindFirstChild("Settings"))
		if type(s) == "table" then
			GameLib.settings = s
		end
	end
	if not GameLib.netray then
		local pkgs = modules:FindFirstChild("Packages")
		local n = pkgs and safeRequire(pkgs:FindFirstChild("NetRay"))
		if type(n) == "table" then
			GameLib.netray = n
		end
	end
end

local function ensureRequests()
	if not GameLib.netray then
		return
	end
	if not GameLib.questReq then
		local ok, req = pcall(function()
			return GameLib.netray:RegisterRequestEvent("Quests", { timeout = 10 })
		end)
		if ok and req then
			GameLib.questReq = req
		end
	end
	if not GameLib.chestReq then
		local ok, req = pcall(function()
			return GameLib.netray:RegisterRequestEvent("QuestChest", { timeout = 10 })
		end)
		if ok and req then
			GameLib.chestReq = req
		end
	end
end





local function getCharacter()
	local char = LocalPlayer.Character
	if not char or not char:IsDescendantOf(Workspace) then
		return nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hum and hum.Health > 0 and hrp and hrp:IsA("BasePart") then
		return char, hum, hrp
	end
	return nil
end

local function getQuestsFolder()
	local data = LocalPlayer:FindFirstChild("Data")
	return data and data:FindFirstChild("Quests")
end

local function getPlayerLevel()
	local data = LocalPlayer:FindFirstChild("Data")
	local prog = data and data:FindFirstChild("Progression")
	local lvl = prog and prog:FindFirstChild("Level")
	return (lvl and tonumber(lvl.Value)) or 1
end

local function getActiveMap()
	local map = {}
	local folder = getQuestsFolder()
	local active = folder and folder:FindFirstChild("Active")
	if active then
		for _, v in ipairs(active:GetChildren()) do
			if v:IsA("ValueBase") and type(v.Value) == "number" then
				map[v.Name] = v.Value
			end
		end
	end
	return map
end

local function getTakenMap()
	local map = {}
	local folder = getQuestsFolder()
	local taken = folder and folder:FindFirstChild("Taken")
	if taken then
		for _, v in ipairs(taken:GetChildren()) do
			if v:IsA("ValueBase") then
				map[v.Name] = v.Value
			end
		end
	end
	return map
end

local function getCompletedTotal()
	local folder = getQuestsFolder()
	local completed = folder and folder:FindFirstChild("Completed")
	local total = 0
	if completed then
		for _, v in ipairs(completed:GetChildren()) do
			if v:IsA("ValueBase") and type(v.Value) == "number" then
				total += v.Value
			end
		end
	end
	return total
end

local function getMobDisplay(mobType)
	if not mobType then
		return "?"
	end
	local mobs = GameLib.mobs
	if mobs and type(mobs.GetByName) == "function" then
		local ok, info = pcall(mobs.GetByName, mobType)
		if ok and type(info) == "table" and type(info.displayName) == "string" and info.displayName ~= "" then
			return info.displayName
		end
	end
	return tostring(mobType)
end

local function isHostileMob(m)
	return m:IsA("Model")
		and m:GetAttribute("MobType") ~= nil
		and m:GetAttribute("AegisProtected") ~= true
		and m:GetAttribute("Owner") == nil
		and m:GetAttribute("OwnerUserId") == nil
end

local function findNearestMob(mobType, fromPos, skip)
	local alive = Workspace:FindFirstChild("Alive")
	local mobs = alive and alive:FindFirstChild("Mobs")
	if not mobs then
		return nil, nil
	end
	local best, bestDist = nil, math.huge
	for _, m in ipairs(mobs:GetChildren()) do
		if m ~= skip and isHostileMob(m) and m:GetAttribute("MobType") == mobType then
			local hum = m:FindFirstChildOfClass("Humanoid")
			local root = m:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and root and root:IsA("BasePart") then
				local d = (root.Position - fromPos).Magnitude
				if d < bestDist then
					best, bestDist = m, d
				end
			end
		end
	end
	return best, bestDist
end





local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local function groundPoint(pos, char)
	rayParams.FilterDescendantsInstances = { char }
	local ok, hit = pcall(function()
		return Workspace:Raycast(pos + Vector3.new(0, 10, 0), Vector3.new(0, -45, 0), rayParams)
	end)
	if ok and hit then
		return hit.Position
	end
	return pos
end



local function teleportBeside(targetPos, standoff)
	local char, _, hrp = getCharacter()
	if not char then
		return false
	end
	local from = hrp.Position
	local dx, dz = from.X - targetPos.X, from.Z - targetPos.Z
	local len = math.sqrt(dx * dx + dz * dz)
	if len < 0.05 then
		dx, dz, len = 1, 0, 1
	end
	local side = Vector3.new(targetPos.X + (dx / len) * standoff, targetPos.Y, targetPos.Z + (dz / len) * standoff)
	local ground = groundPoint(side, char)
	local target = Vector3.new(side.X, ground.Y + 3, side.Z)
	local ok = pcall(function()
		char:PivotTo(CFrame.lookAt(target, Vector3.new(targetPos.X, target.Y, targetPos.Z)))
	end)
	return ok
end





local DEFAULTS = {
	
	farmNotify = true,

	
	questAutoPick = true,
	questGameAuto = true,
	questOnlyPicked = false,
	autoMiniboss = true,
	questMobWait = 6,

	
	autoDodge = true,
	dodgeTeleport = true,

	
	autoOpenChests = true,

	
	autoQuests = false,
}

local cfg = {}
for key, value in pairs(DEFAULTS) do
	cfg[key] = value
end

local running = true
local Window = nil
local WindUI = nil
local api = {}
local elements = {}
local suppress = 0
local configLoading = false
local configObj = nil
local configInfo = nil
local overviewStatusPara, overviewStatsPara
local questStatusPara, pickerInfo, chestStatusPara, dodgeStatusPara
local questPickerSection = nil
local questSearchInput = nil

local scheduleSave, saveConfigNow, reloadConfigFromDisk, resetConfigDefaults, savePicks
local startAutoQuests, stopAutoQuests, startChests, stopChests
local setToggleProgrammatic, setSliderProgrammatic
local rebuildPicker, updatePickerInfo
local autoQuestTick, chestTick, syncGameAuto, autoDodgeTick

local runtime = {
	questStatus = "Idle",
	chestStatus = "Idle",
	questsCompleted = 0,
	kills = 0,
	chestsOpened = 0,
	picks = {},
	searchText = "",
	pickerDirty = true,
	pickerShown = 0,
	pickerMatched = 0,
	catalog = nil,
	offerCache = nil,
	offeredById = {},
	offerWindow = nil,
	offerCacheAt = 0,
	takeBusy = false,
	takeCooldownUntil = 0,
	lastBoardTeleport = 0,
	engagedMob = nil,
	engagedAt = 0,
	engagedProgress = 0,
	lastMobTeleport = 0,
	currentQuestId = nil,
	chestBusyId = nil,
	chestBusyAt = 0,
	lastChestTeleport = 0,
	chestRetryAt = 0,
	chestActive = false,
	chestSkip = {},
	chestFailId = nil,
	chestFailCount = 0,
	gameAutoApplied = false,
	gameAutoBackup = nil,
	completedBaseline = nil,
	progressLast = {},
	forceChestUntil = 0,
	lastLibTry = 0,
	minibossCache = {},
	minibossById = {},
	minibossHour = nil,
	engagedMobHp = 0,
	dodges = 0,
	lastDodgeAt = 0,
	dodgeStatus = "Idle",
	dodgeRings = 0,
	dodging = false,
	escapeActive = false,
	escapeGraceAt = nil,
}





local function notify(title, content, icon, duration)
	if not running or not cfg.farmNotify then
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
end





local function buildCatalog()
	local q = GameLib.quests
	if not (q and type(q.Definitions) == "table") then
		return {}
	end
	local list = {}
	for id, def in pairs(q.Definitions) do
		local obj = def.Objective
		if obj and obj.Kind == "Defeat" and def.Enabled ~= false and obj.Mob then
			local isMiniboss = def.Miniboss == true
			local mobName = getMobDisplay(obj.Mob)
			local floor = tonumber(def.Floor) or 1
			local tier = tostring(def.Tier or "F")
			local lvl = tonumber(def.LevelRequirement) or 1
			local count = tonumber(obj.Count) or 1
			list[#list + 1] = {
				id = id,
				name = tostring(def.Name or id),
				mob = obj.Mob,
				mobName = mobName,
				count = count,
				tier = tier,
				floor = floor,
				level = lvl,
				order = tonumber(def.Order) or 0,
				miniboss = isMiniboss,
				search = string.lower(table.concat({
					tostring(id),
					tostring(def.Name or ""),
					tostring(obj.Mob or ""),
					tostring(mobName),
					tier,
					isMiniboss and "miniboss boss hourly" or "normal quest",
					"floor " .. tostring(floor),
					"lvl " .. tostring(lvl),
				}, " ")),
			}
		end
	end
	table.sort(list, function(a, b)
		if a.floor ~= b.floor then
			return a.floor < b.floor
		end
		local ta, tb = TIER_ORDER[a.tier] or 9, TIER_ORDER[b.tier] or 9
		if ta ~= tb then
			return ta < tb
		end
		if a.level ~= b.level then
			return a.level < b.level
		end
		if a.order ~= b.order then
			return a.order < b.order
		end
		return a.id < b.id
	end)
	return list
end

local function ensureCatalog()
	if not runtime.catalog or #runtime.catalog == 0 then
		ensureGameLib()
		runtime.catalog = buildCatalog()
	end
	return runtime.catalog
end

local function filterCatalog(query)
	local list = ensureCatalog()
	local q = tostring(query or ""):lower():match("^%s*(.-)%s*$")
	if q == "" then
		return list
	end
	local out = {}
	for _, e in ipairs(list) do
		if string.find(e.search, q, 1, true) then
			out[#out + 1] = e
		end
	end
	return out
end

local function getSelectedCount()
	local n = 0
	for _ in pairs(runtime.picks) do
		n += 1
	end
	return n
end





local function refreshOffers(now, serverNow)
	local q = GameLib.quests
	if not (q and type(q.Offers) == "function" and type(q.Window) == "function") then
		return
	end
	local win = q.Window(serverNow)
	local hour = nil
	if type(q.MinibossHour) == "function" then
		local okHour, h = pcall(q.MinibossHour, serverNow)
		if okHour and type(h) == "number" then
			hour = h
		end
	end
	if runtime.offerCache and runtime.offerWindow == win and runtime.minibossHour == hour and now - runtime.offerCacheAt < 1.0 then
		return
	end
	local offers = {}
	local byId = {}
	local miniOffers = {}
	local miniById = {}
	local models = {}
	local okModels, res = pcall(q.BoardModels)
	if okModels and type(res) == "table" then
		models = res
	end
	for boardId, model in pairs(models) do
		local b = q.Boards and q.Boards[boardId]
		if b and (tonumber(b.Floor) or 1) == q.Floor then
			local okBox, bb = pcall(function()
				return model:GetBoundingBox()
			end)
			local okOffers, list = pcall(q.Offers, win, boardId)
			if okBox and okOffers and type(list) == "table" then
				for _, id in ipairs(list) do
					local def = q.Definitions[id]
					if def then
						local entry = {
							id = id,
							def = def,
							boardId = boardId,
							boardName = tostring(b.Name or boardId),
							boardPos = bb.Position,
						}
						offers[#offers + 1] = entry
						if not byId[id] then
							byId[id] = entry
						end
					end
				end
			end
			if hour and type(q.MinibossOffers) == "function" and type(b.Minibosses) == "table" and #b.Minibosses > 0 then
				local okMini, miniList = pcall(q.MinibossOffers, hour, boardId)
				if okBox and okMini and type(miniList) == "table" then
					for _, id in ipairs(miniList) do
						local def = q.Definitions[id]
						if def and def.Enabled ~= false then
							local entry = {
								id = id,
								def = def,
								boardId = boardId,
								boardName = tostring(b.Name or boardId),
								boardPos = bb.Position,
								miniboss = true,
								hour = hour,
							}
							miniOffers[#miniOffers + 1] = entry
							if not miniById[id] then
								miniById[id] = entry
							end
						end
					end
				end
			end
		end
	end
	runtime.offerCache = offers
	runtime.offeredById = byId
	runtime.minibossCache = miniOffers
	runtime.minibossById = miniById
	runtime.minibossHour = hour
	runtime.offerWindow = win
	runtime.offerCacheAt = now
end





local function requestTake(id)
	if runtime.takeBusy then
		return
	end
	local req = GameLib.questReq
	if not req then
		return
	end
	runtime.takeBusy = true
	local okCall, promise = pcall(function()
		return req:Request({ Action = "Take", Id = id })
	end)
	if not (okCall and promise) then
		runtime.takeBusy = false
		runtime.takeCooldownUntil = os.clock() + 2
		return
	end
	promise:andThen(function(resp)
		runtime.takeBusy = false
		if resp and resp.ok then
			runtime.takeCooldownUntil = os.clock() + 0.35
			local def = GameLib.quests and GameLib.quests.Definitions[id]
			notify("Auto Quests", "Took quest: " .. tostring(def and def.Name or id), "scroll-text", 3)
		else
			runtime.takeCooldownUntil = os.clock() + 2.5
			local msg = tostring(resp and resp.message or "Couldn't take that quest")
			runtime.questStatus = "Board said: " .. msg
		end
	end):catch(function()
		runtime.takeBusy = false
		runtime.takeCooldownUntil = os.clock() + 3
	end)
end





local function refreshStats()
	local folder = getQuestsFolder()
	local active = folder and folder:FindFirstChild("Active")
	if active then
		local seen = {}
		for _, v in ipairs(active:GetChildren()) do
			if v:IsA("ValueBase") and type(v.Value) == "number" then
				local last = runtime.progressLast[v.Name]
				if last and v.Value > last then
					runtime.kills += v.Value - last
				end
				runtime.progressLast[v.Name] = v.Value
				seen[v.Name] = true
			end
		end
		for id in pairs(runtime.progressLast) do
			if not seen[id] then
				runtime.progressLast[id] = nil
			end
		end
	end
	local total = getCompletedTotal()
	if runtime.completedBaseline then
		local delta = total - runtime.completedBaseline
		if delta > runtime.questsCompleted then
			runtime.questsCompleted = delta
		end
	end
end

syncGameAuto = function()
	local ctrl = GameLib.settings
	if not ctrl then
		return
	end
	local want = cfg.autoQuests and cfg.questGameAuto
	if want and not runtime.gameAutoApplied then
		local backup = {}
		for _, key in ipairs({ "AutoM1", "AutoSkills" }) do
			local ok, value = pcall(function()
				return ctrl.Get(key)
			end)
			backup[key] = ok and value == true
		end
		runtime.gameAutoBackup = backup
		pcall(function()
			ctrl.Set("AutoM1", true)
		end)
		pcall(function()
			ctrl.Set("AutoSkills", true)
		end)
		runtime.gameAutoApplied = true
	elseif not want and runtime.gameAutoApplied then
		local backup = runtime.gameAutoBackup or {}
		pcall(function()
			ctrl.Set("AutoM1", backup.AutoM1 == true)
		end)
		pcall(function()
			ctrl.Set("AutoSkills", backup.AutoSkills == true)
		end)
		runtime.gameAutoApplied = false
		runtime.gameAutoBackup = nil
	end
end

startAutoQuests = function(silent)
	if cfg.autoQuests then
		return
	end
	cfg.autoQuests = true
	ensureGameLib()
	ensureRequests()
	runtime.engagedMob = nil
	runtime.takeCooldownUntil = 0
	runtime.completedBaseline = getCompletedTotal()
	runtime.questsCompleted = 0
	runtime.kills = 0
	runtime.progressLast = {}
	runtime.questStatus = "Starting..."
	if not silent then
		notify("Auto Quests", "Started - taking picked quests and hunting their mobs", "scroll-text", 4)
	end
end

stopAutoQuests = function(silent)
	local was = cfg.autoQuests
	cfg.autoQuests = false
	syncGameAuto()
	runtime.engagedMob = nil
	runtime.questStatus = "Idle"
	runtime.escapeActive = false
	runtime.escapeGraceAt = nil
	if was and not silent then
		notify("Auto Quests", "Stopped", "scroll-text", 3)
	end
end

startChests = function(silent)
	cfg.autoOpenChests = true
	if not silent then
		notify("Chests", "Auto open chests enabled", "package", 3)
	end
end

stopChests = function(silent)
	cfg.autoOpenChests = false
	runtime.chestStatus = "Idle"
	if not silent then
		notify("Chests", "Auto open chests disabled", "package", 3)
	end
end



local function registerChestFailure(id, message)
	runtime.chestBusyId = nil
	runtime.chestStatus = message
	if runtime.chestFailId == id then
		runtime.chestFailCount += 1
	else
		runtime.chestFailId = id
		runtime.chestFailCount = 1
	end
	if runtime.chestFailCount >= 4 then
		runtime.chestSkip[id] = os.clock() + 60
		runtime.chestFailCount = 0
		runtime.chestFailId = nil
		runtime.chestRetryAt = os.clock() + 0.5
	else
		runtime.chestRetryAt = os.clock() + 1.5
	end
end

chestTick = function(now)
	runtime.chestActive = false
	if runtime.escapeActive then
		return false
	end
	if not (running and (cfg.autoOpenChests or now < (runtime.forceChestUntil or 0))) then
		if cfg.autoOpenChests == false and runtime.chestStatus ~= "Idle" and now >= (runtime.forceChestUntil or 0) then
			runtime.chestStatus = "Idle"
		end
		return false
	end
	ensureGameLib()
	ensureRequests()
	local cc = GameLib.chestReq
	if not cc then
		return false
	end
	local char, _, hrp = getCharacter()
	if not char then
		return false
	end
	local folder = Workspace:FindFirstChild("QuestChests")
	if not folder then
		return false
	end
	local q = GameLib.quests
	local chestSeconds = (q and tonumber(q.ChestSeconds)) or 60
	local serverNow = Workspace:GetServerTimeNow()
	local best, bestDist = nil, math.huge
	for _, c in ipairs(folder:GetChildren()) do
		if c:IsA("Model") and c:GetAttribute("ChestId") and c:GetAttribute("OwnerUserId") == LocalPlayer.UserId and c:GetAttribute("OpenedAt") == nil and c:GetAttribute("Gone") ~= true then
			local id = c:GetAttribute("ChestId")
			local skippedUntil = runtime.chestSkip[id]
			if not (skippedUntil and now < skippedUntil) then
				local spawnedAt = tonumber(c:GetAttribute("SpawnedAt")) or serverNow
				if serverNow - spawnedAt < chestSeconds + 3 then
					local p = c:GetPivot().Position
					local d = (p - hrp.Position).Magnitude
					if d < bestDist then
						best, bestDist = c, d
					end
				end
			end
		end
	end
	if not best then
		runtime.chestBusyId = nil
		runtime.chestStatus = "No unopened chests"
		return false
	end
	runtime.chestActive = true
	local id = best:GetAttribute("ChestId")
	if runtime.chestBusyId == id and now - (runtime.chestBusyAt or 0) < 1.2 then
		return true
	end
	if now < (runtime.chestRetryAt or 0) then
		return true
	end
	local pos = best:GetPivot().Position
	if bestDist > 6 then
		if now - (runtime.lastChestTeleport or 0) > 0.4 then
			runtime.lastChestTeleport = now
			teleportBeside(pos, 3.2)
		end
		runtime.chestStatus = "Going to your chest..."
		return true
	end
	runtime.chestBusyId = id
	runtime.chestBusyAt = now
	runtime.chestStatus = "Opening chest..."
	local okCall, promise = pcall(function()
		return cc:Request({ Id = id })
	end)
	if not (okCall and promise) then
		runtime.chestRetryAt = now + 1.5
		return true
	end
	promise:andThen(function(resp)
		if resp and resp.ok then
			runtime.chestsOpened += 1
			runtime.chestBusyId = nil
			runtime.chestFailCount = 0
			runtime.chestFailId = nil
			runtime.chestStatus = "Opened a chest"
			notify("Chests", "Opened a chest", "package", 3)
		else
			registerChestFailure(id, tostring(resp and resp.message or "Couldn't open that chest"))
		end
	end):catch(function()
		registerChestFailure(id, "Couldn't reach the server")
	end)
	return true
end

autoQuestTick = function(now)
	if not cfg.autoQuests then
		if runtime.questStatus ~= "Idle" then
			runtime.questStatus = "Idle"
		end
		return
	end
	local q = GameLib.quests
	local _, _, hrp = getCharacter()
	if not (q and hrp) then
		runtime.engagedMob = nil
		runtime.questStatus = "Waiting for your character..."
		return
	end
	if runtime.escapeActive then
		
		
		runtime.engagedMob = nil
		runtime.questStatus = "Dodging the attack - going back to attack when it lands"
		return
	end
	local serverNow = Workspace:GetServerTimeNow()
	refreshOffers(now, serverNow)

	local activeMap = getActiveMap()
	local activeCount = 0
	for _ in pairs(activeMap) do
		activeCount += 1
	end

	
	local maxActive = tonumber(q.MaxActive) or 3
	if activeCount < maxActive and not runtime.takeBusy and now >= (runtime.takeCooldownUntil or 0) then
		local playerLevel = getPlayerLevel()
		local taken = getTakenMap()
		local selected = getSelectedCount()
		local hasPicks = selected > 0
		local best, bestScore
		local function consider(offer)
			local def = offer.def
			local obj = def and def.Objective
			if not (obj and obj.Kind == "Defeat" and def.Enabled ~= false and obj.Mob) then
				return
			end
			if activeMap[offer.id] ~= nil then
				return
			end
			if hasPicks and not runtime.picks[offer.id] then
				return
			end
			if offer.miniboss then
				if not cfg.autoMiniboss then
					return
				end
				if taken[offer.id] == -(offer.hour or 0) then
					return
				end
			else
				if def.Miniboss then
					return
				end
				if taken[offer.id] == runtime.offerWindow then
					return
				end
			end
			local lvl = tonumber(def.LevelRequirement) or 1
			if not hasPicks then
				if not cfg.questAutoPick then
					return
				end
				if not offer.miniboss and lvl > playerLevel then
					return
				end
			end
			local tierRank = TIER_ORDER[tostring(def.Tier or "F")] or 9
			local score = lvl * 1000 + tierRank * 100 + (tonumber(obj.Count) or 1)
			if offer.miniboss then
				score += 400
			end
			if not bestScore or score < bestScore then
				best, bestScore = offer, score
			end
		end
		for _, offer in ipairs(runtime.offerCache or {}) do
			consider(offer)
		end
		if cfg.autoMiniboss then
			for _, offer in ipairs(runtime.minibossCache or {}) do
				consider(offer)
			end
		end
		if best then
			local reach = (tonumber(q.BoardReach) or 30) - 6
			local dx = hrp.Position.X - best.boardPos.X
			local dz = hrp.Position.Z - best.boardPos.Z
			local dist = math.sqrt(dx * dx + dz * dz)
			if dist > reach then
				if now - (runtime.lastBoardTeleport or 0) > 0.6 then
					runtime.lastBoardTeleport = now
					teleportBeside(best.boardPos, 6)
					runtime.questStatus = "Going to the " .. best.boardName .. " board..."
				end
			else
				runtime.questStatus = "Taking quest: " .. tostring(best.def.Name or best.id)
				requestTake(best.id)
			end
			return
		end
	end

	
	local onlyPicked = cfg.questOnlyPicked == true and getSelectedCount() > 0
	local targets = {}
	for id, progress in pairs(activeMap) do
		local def = q.Definitions[id]
		local obj = def and def.Objective
		if obj and obj.Kind == "Defeat" and obj.Mob and (not onlyPicked or runtime.picks[id]) then
			local count = tonumber(obj.Count) or 1
			if progress < count then
				local mob, dist = findNearestMob(obj.Mob, hrp.Position)
				targets[#targets + 1] = {
					id = id,
					def = def,
					mob = mob,
					dist = dist or math.huge,
					progress = progress,
					count = count,
				}
			end
		end
	end
	if #targets == 0 then
		runtime.engagedMob = nil
		if activeCount == 0 then
			local left = 0
			if q.SecondsLeft then
				local okLeft, sec = pcall(q.SecondsLeft, serverNow)
				if okLeft and type(sec) == "number" then
					left = math.max(0, math.floor(sec))
				end
			end
			if not cfg.questAutoPick and getSelectedCount() == 0 then
				runtime.questStatus = "Nothing selected - pick quests in the Quest picker below"
			else
				runtime.questStatus = string.format("Waiting for offers to refresh (%d:%02d) - none of the chosen quests can be taken right now", left // 60, left % 60)
			end
		elseif activeCount > 0 and onlyPicked then
			runtime.questStatus = "Only farm picked quests is on - active unpicked quests are ignored"
		else
			runtime.questStatus = "Waiting for the active quests..."
		end
		return
	end
	table.sort(targets, function(a, b)
		if a.mob and b.mob then
			return a.dist < b.dist
		end
		if a.mob then
			return true
		end
		if b.mob then
			return false
		end
		return a.id < b.id
	end)
	local target = targets[1]
	local mob = target.mob
	runtime.currentQuestId = target.id
	if not mob then
		runtime.engagedMob = nil
		runtime.questStatus = string.format("No %s nearby - waiting for respawn (%s %d/%d)", tostring(target.def.Objective.Mob), tostring(target.def.Name), target.progress, target.count)
		return
	end
	local root = mob:FindFirstChild("HumanoidRootPart")
	if not (root and root:IsA("BasePart")) then
		runtime.engagedMob = nil
		return
	end
	local dx = root.Position.X - hrp.Position.X
	local dy = root.Position.Y - hrp.Position.Y
	local dz = root.Position.Z - hrp.Position.Z
	local dist = math.sqrt(dx * dx + dy * dy + dz * dz)
	local mobHum = mob:FindFirstChildOfClass("Humanoid")
	local mobHp = (mobHum and tonumber(mobHum.Health)) or 0
	local isNewTarget = runtime.engagedMob ~= mob
	if isNewTarget then
		runtime.engagedMob = mob
		runtime.engagedAt = now
		runtime.engagedProgress = target.progress
		runtime.engagedMobHp = mobHp
	elseif mobHp < (runtime.engagedMobHp or mobHp) - 0.5 then
		
		runtime.engagedAt = now
		runtime.engagedMobHp = mobHp
	end
	local stuck = now - (runtime.engagedAt or 0) > (tonumber(cfg.questMobWait) or 6) and target.progress <= (runtime.engagedProgress or 0)
	if isNewTarget or dist > 9 or stuck then
		if now - (runtime.lastMobTeleport or 0) > 0.35 then
			runtime.lastMobTeleport = now
			if stuck then
				runtime.engagedAt = now
				runtime.engagedProgress = target.progress
				runtime.engagedMobHp = mobHp
			end
			teleportBeside(root.Position, stuck and 3.5 or 4.5)
		end
	end
	runtime.questStatus = string.format("Farming %s - Defeat %s (%d/%d)", tostring(target.def.Name), tostring(target.def.Objective.Mob), target.progress, target.count)
end





local function findDodgeButton()
	local pg = LocalPlayer:FindFirstChild("PlayerGui")
	local tc = pg and pg:FindFirstChild("TouchControls")
	local root = tc and tc:FindFirstChild("Root")
	return root and root:FindFirstChild("Dodge")
end



local function triggerDodge()
	local btn = findDodgeButton()
	if not (btn and type(getconnections) == "function") then
		return false
	end
	local okBegin, beginConns = pcall(getconnections, btn.InputBegan)
	if not (okBegin and beginConns and #beginConns > 0) then
		return false
	end
	local okEnd, endConns = pcall(getconnections, btn.InputEnded)
	local fake = { UserInputType = Enum.UserInputType.MouseButton1, UserInputState = Enum.UserInputState.Begin }
	local fired = false
	for _, conn in ipairs(beginConns) do
		local fn = conn.Function or conn.func
		if type(fn) == "function" then
			local ok = pcall(fn, fake)
			if ok then
				fired = true
			end
		end
	end
	if fired and okEnd and endConns then
		task.delay(0.05, function()
			for _, conn in ipairs(endConns) do
				local fn = conn.Function or conn.func
				if type(fn) == "function" then
					pcall(fn, fake)
				end
			end
		end)
	end
	return fired
end

local function isInsideAttackRing(part, pos)
	local localPos = part.CFrame:PointToObjectSpace(pos)
	return math.abs(localPos.X) <= part.Size.X * 0.5 + 1.5
		and math.abs(localPos.Z) <= part.Size.Z * 0.5 + 1.5
		and math.abs(localPos.Y) <= 14
end

local function groundHeightAt(pos, char)
	rayParams.FilterDescendantsInstances = { char }
	local ok, hit = pcall(function()
		return Workspace:Raycast(pos + Vector3.new(0, 10, 0), Vector3.new(0, -45, 0), rayParams)
	end)
	if ok and hit then
		return hit.Position.Y
	end
	return nil
end

local function anyRingCovers(folder, point)
	for _, part in ipairs(folder:GetChildren()) do
		if part:IsA("BasePart") and part.Name == "AttackRing" and isInsideAttackRing(part, point) then
			return true
		end
	end
	return false
end



local function findSafePoint(char, hrp, ringPart, folder)
	local pos = hrp.Position
	local center = ringPart.Position
	local from = Vector3.new(center.X, pos.Y, center.Z)
	local dir = pos - from
	dir = Vector3.new(dir.X, 0, dir.Z)
	if dir.Magnitude < 0.1 then
		dir = Vector3.new(1, 0, 0)
	end
	dir = dir.Unit
	local baseAngle = math.atan2(dir.Z, dir.X)
	local radius = math.max(ringPart.Size.X, ringPart.Size.Z) * 0.5
	local baseDist = math.max(radius + 12, 20)
	for extra = 0, 2 do
		local dist = baseDist + extra * 12
		for i = 0, 7 do
			local ang = baseAngle + i * (math.pi / 4)
			local candidate = from + Vector3.new(math.cos(ang) * dist, 0, math.sin(ang) * dist)
			local gy = groundHeightAt(candidate, char)
			if gy then
				local point = Vector3.new(candidate.X, gy + 3, candidate.Z)
				if not anyRingCovers(folder, point) then
					return point
				end
			end
		end
	end
	return nil
end

autoDodgeTick = function(now)
	if not (running and cfg.autoDodge) then
		if runtime.dodgeStatus ~= "Idle" then
			runtime.dodgeStatus = "Idle"
			runtime.dodging = false
			runtime.escapeActive = false
			runtime.escapeGraceAt = nil
		end
		return
	end
	local char, hum, hrp = getCharacter()
	if not (char and hum and hrp) then
		runtime.dodgeStatus = "Waiting for your character..."
		return
	end
	if hum.Health <= 0 then
		runtime.dodging = false
		runtime.dodgeStatus = "You are dead"
		return
	end
	local folder = Workspace:FindFirstChild("AttackRings")
	if not folder then
		runtime.escapeActive = false
		runtime.escapeGraceAt = nil
		runtime.dodgeStatus = "Watching for attacks"
		return
	end
	local pos = hrp.Position
	local coverPart = nil
	local ringCount = 0
	for _, part in ipairs(folder:GetChildren()) do
		if part:IsA("BasePart") and part.Name == "AttackRing" then
			ringCount += 1
			if not coverPart and isInsideAttackRing(part, pos) then
				coverPart = part
			end
		end
	end
	runtime.dodgeRings = ringCount
	if coverPart then
		runtime.dodging = true
		if cfg.dodgeTeleport ~= false then
			if now - (runtime.lastDodgeAt or 0) < 0.3 then
				return
			end
			runtime.lastDodgeAt = now
			local dest = findSafePoint(char, hrp, coverPart, folder)
			if dest then
				local ok = pcall(function()
					char:PivotTo(CFrame.new(dest))
				end)
				if ok then
					runtime.dodges += 1
					runtime.escapeActive = true
					runtime.escapeGraceAt = nil
					runtime.dodgeStatus = "Attack ring under you - teleported out of it!"
					return
				end
			end
			
			runtime.escapeActive = true
			runtime.escapeGraceAt = nil
			local away = pos - Vector3.new(coverPart.Position.X, pos.Y, coverPart.Position.Z)
			if away.Magnitude > 0.1 then
				pcall(function()
					char:PivotTo(CFrame.lookAt(pos, pos + away.Unit))
				end)
			end
			if triggerDodge() then
				runtime.dodges += 1
				runtime.dodgeStatus = "Attack ring under you - dodged with the game dodge!"
			end
			return
		end
		
		runtime.dodgeStatus = "Attack ring under you - dodging!"
		if now - (runtime.lastDodgeAt or 0) < 0.45 then
			return
		end
		runtime.lastDodgeAt = now
		local away = pos - Vector3.new(coverPart.Position.X, pos.Y, coverPart.Position.Z)
		if away.Magnitude > 0.1 then
			pcall(function()
				char:PivotTo(CFrame.lookAt(pos, pos + away.Unit))
			end)
		end
		if triggerDodge() then
			runtime.dodges += 1
		end
		return
	end
	
	runtime.dodging = false
	if runtime.escapeActive then
		if ringCount > 0 then
			runtime.escapeGraceAt = nil
			runtime.dodgeStatus = string.format("Staying out of the attack (%d attack ring%s still up)...", ringCount, ringCount == 1 and "" or "s")
		else
			runtime.escapeGraceAt = runtime.escapeGraceAt or now
			runtime.dodgeStatus = "Attack over - going back in to attack"
			if now - runtime.escapeGraceAt >= 0.25 then
				runtime.escapeActive = false
				runtime.escapeGraceAt = nil
			end
		end
		return
	end
	if ringCount > 0 then
		runtime.dodgeStatus = string.format("Watching attacks (%d attack ring%s on the field, none on you)", ringCount, ringCount == 1 and "" or "s")
	else
		runtime.dodgeStatus = "Watching for attacks (no attack rings right now)"
	end
end





local pickerRows = {}

local function destroyPickerRows()
	for _, el in ipairs(pickerRows) do
		pcall(function()
			if type(el.Destroy) == "function" then
				el:Destroy()
			end
		end)
	end
	pickerRows = {}
end

updatePickerInfo = function()
	if not pickerInfo then
		return
	end
	local selected = getSelectedCount()
	local names = {}
	for id in pairs(runtime.picks) do
		if #names < 4 then
			local def = GameLib.quests and GameLib.quests.Definitions[id]
			names[#names + 1] = tostring(def and def.Name or id)
		end
	end
	table.sort(names)
	local sel
	if selected > 0 then
		sel = "Selected: " .. table.concat(names, ", ") .. (selected > 4 and (" +" .. (selected - 4) .. " more") or "")
	else
		sel = "Selected: none (auto-pick easy quests is " .. (cfg.questAutoPick and "on" or "off") .. ")"
	end
	local catalogSize = #ensureCatalog()
	pickerInfo:SetDesc(string.format("Showing %d of %d matching - %d quests in the game (repeatable + minibosses)  |  %s", math.min(runtime.pickerShown, runtime.pickerMatched), runtime.pickerMatched, catalogSize, sel))
end

local function setPick(id, value)
	if value then
		runtime.picks[id] = true
	else
		runtime.picks[id] = nil
	end
	if savePicks then
		savePicks()
	end
end

local function selectShownPicks()
	local matches = filterCatalog(runtime.searchText)
	local n = math.min(#matches, MAX_PICKER_ROWS)
	for i = 1, n do
		runtime.picks[matches[i].id] = true
	end
	if savePicks then
		savePicks()
	end
	runtime.pickerDirty = true
end

local function clearPicks()
	runtime.picks = {}
	if savePicks then
		savePicks()
	end
	runtime.pickerDirty = true
end

local function buildCurrentFloorSet()
	local set = {}
	for id in pairs(runtime.offeredById or {}) do
		set[id] = true
	end
	for id in pairs(runtime.minibossById or {}) do
		set[id] = true
	end
	return set
end

rebuildPicker = function()
	if not (questPickerSection and running) then
		return
	end
	destroyPickerRows()
	local matches = filterCatalog(runtime.searchText)
	runtime.pickerMatched = #matches
	local show = math.min(#matches, MAX_PICKER_ROWS)
	runtime.pickerShown = show
	local offered = buildCurrentFloorSet()
	for i = 1, show do
		local e = matches[i]
		local desc = string.format("Defeat %d %s  |  Lv %d  |  Floor %d  |  %s tier", e.count, e.mobName, e.level, e.floor, e.tier)
		if e.miniboss then
			desc = desc .. "  |  MINIBOSS (hourly)"
		end
		if offered[e.id] then
			desc = desc .. "  |  ON A BOARD NOW"
		end
		local id = e.id
		local title = string.format("[%s] %s", e.tier, e.name)
		if e.miniboss then
			title = "[BOSS] " .. e.name
		end
		local okToggle, el = pcall(function()
			return questPickerSection:Toggle({
				Title = title,
				Desc = desc,
				Value = runtime.picks[id] == true,
				Callback = function(value)
					setPick(id, value == true)
					updatePickerInfo()
				end,
			})
		end)
		if okToggle and el then
			pickerRows[#pickerRows + 1] = el
		end
	end
	updatePickerInfo()
end





for _, key in ipairs({ SCRIPT_KEY }) do
	local old = genv[key]
	if type(old) == "table" and type(old.Unload) == "function" then
		pcall(old.Unload)
	end
end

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

local okExec, winduiResult = pcall(winduiChunk)
if not okExec or type(winduiResult) ~= "table" then
	startupFail("Interface error", winduiResult)
	return
end
WindUI = winduiResult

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





local function addToggle(parent, flag, title, desc, callback, noFlag)
	local default = DEFAULTS[flag]
	local el = parent:Toggle({
		Title = title,
		Desc = desc,
		Value = default,
		Flag = (not noFlag) and flag or nil,
		Callback = function(value)
			cfg[flag] = value
			if suppress > 0 or configLoading then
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
			if suppress > 0 or configLoading then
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
local heroSection = overviewTab:Section({ Title = "lunarium.space", Opened = true })
heroSection:Paragraph({
	Title = "Ascendia Online",
	Desc = "Auto Quests: takes the quests you pick from the quest boards on your floor, hunts the mobs for each quest, and opens the chests you get. Pick quests in the searchable Quest picker on the Quests tab - every repeatable quest in the game is listed there.\nPress RightShift to open or close the menu.",
})
heroSection:Paragraph({
	Title = "Disclaimer",
	Desc = "Use at your own risk. Not responsible for bans. Educational purposes only.",
})
overviewStatusPara = heroSection:Paragraph({ Title = "Status", Desc = "Idle" })
overviewStatsPara = heroSection:Paragraph({ Title = "Stats", Desc = "Loading..." })
local quickSection = overviewTab:Section({ Title = "Quick actions", Opened = true })
quickSection:Button({
	Title = "Start Auto Quests",
	Desc = "Starts taking the quests you picked and hunting their mobs",
	Icon = "scroll-text",
	Callback = function()
		startAutoQuests()
		setToggleProgrammatic("autoQuests", true)
	end,
})
quickSection:Button({
	Title = "Stop Auto Quests",
	Desc = "Stops the quest farm",
	Icon = "square",
	Callback = function()
		stopAutoQuests()
		setToggleProgrammatic("autoQuests", false)
	end,
})
quickSection:Button({
	Title = "Open my chests now",
	Desc = "Teleport to your unopened chests and open them right now",
	Icon = "package",
	Callback = function()
		runtime.forceChestUntil = os.clock() + 20
		ensureRequests()
		notify("Chests", "Opening your unopened chests now", "package", 3)
	end,
})


local questsTab = addTab({ Title = "Quests", Icon = "scroll-text" })
local questSection = questsTab:Section({
	Title = "Auto Quests",
	Opened = true,
	Desc = "Takes the quests you picked at the quest boards on your floor, hunts the mobs for each quest and opens the reward chests.",
})
addToggle(questSection, "autoQuests", "Auto Quests", "Take picked quests from boards, hunt their mobs and open chests", function(value)
	if value then
		startAutoQuests()
	else
		stopAutoQuests()
	end
end, true)
addToggle(questSection, "questAutoPick", "Auto-pick easy quests when none picked", "If no quests are selected in the picker, take any Defeat quest you can accept (your level, minibosses too when Auto minibosses is on)")
addToggle(questSection, "questGameAuto", "Use game Auto M1 + Auto skills", "Turns on the game's official Auto M1 and Auto skills settings while Auto Quests runs (your old values are restored when it stops)")
addToggle(questSection, "questOnlyPicked", "Only farm picked quests", "Ignore active quests that are not selected in the picker (you can still take them yourself)")
addToggle(questSection, "autoMiniboss", "Auto minibosses", "Also take and farm the hourly miniboss quests (Lazy, Kodo, Butcher, Moonfang, Tyrant, Vorgath...) when they are offered on a board on your floor")
addSlider(questSection, "questMobWait", "Mob stuck timeout (seconds)", "Re-position next to the mob if it isn't taking damage or hasn't died after this many seconds", 2, 20, 1)
questStatusPara = questSection:Paragraph({ Title = "Status", Desc = "Idle" })

local chestSection = questsTab:Section({
	Title = "Chests",
	Opened = true,
	Desc = "Opens your own unopened chests - quest reward chests and drops - by walking up to them and pressing open for you.",
})
addToggle(chestSection, "autoOpenChests", "Auto open my chests", "Teleport to your unopened chests and open them automatically", function(value)
	if value then
		startChests(true)
	else
		stopChests(true)
	end
end)
chestStatusPara = chestSection:Paragraph({ Title = "Status", Desc = "Idle" })

local dodgeSection = questsTab:Section({
	Title = "Auto dodge",
	Opened = true,
	Desc = "The game shows red attack rings where mob and miniboss attacks are about to land. With Auto dodge on, whenever a ring is under you the script teleports you just outside it, waits for the attack to land and then takes you back to the mob to keep attacking (or uses the game's dodge if teleporting is off).",
})
addToggle(dodgeSection, "autoDodge", "Auto dodge attacks", "Get out of the way of telegraphed attacks (red attack rings) automatically")
addToggle(dodgeSection, "dodgeTeleport", "Teleport out of attacks", "Teleports you just outside the attack ring, waits for the attack to land, then Auto Quests takes you back to the mob. Off: only uses the game's dodge button")
dodgeStatusPara = dodgeSection:Paragraph({ Title = "Status", Desc = "Idle" })


questPickerSection = questsTab:Section({
	Title = "Quest picker",
	Opened = true,
	Desc = "Every repeatable Defeat quest and miniboss quest in the game. Search by quest name, mob, tier, floor or \"miniboss\", then toggle the quests you want Auto Quests to take.",
})
questSearchInput = questPickerSection:Input({
	Title = "Search quests",
	Desc = "Type part of a quest name, mob name, tier (F, C, B, A, S), floor number or miniboss",
	Placeholder = "e.g. Slime, Boar, Lazy, miniboss, floor 2",
	Value = "",
	Callback = function(text)
		runtime.searchText = tostring(text or "")
		runtime.pickerDirty = true
	end,
})
pickerInfo = questPickerSection:Paragraph({ Title = "Quest list", Desc = "Loading..." })
questPickerSection:Button({
	Title = "Select shown",
	Desc = "Select every quest currently shown in the list above (up to 24)",
	Icon = "check",
	Callback = function()
		selectShownPicks()
	end,
})
questPickerSection:Button({
	Title = "Clear selection",
	Desc = "Unselect every quest",
	Icon = "x",
	Callback = function()
		clearPicks()
	end,
})


local function objectPosition(inst)
	if not inst then
		return nil
	end
	if inst:IsA("BasePart") then
		return inst.Position
	end
	local root = inst:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root.Position
	end
	if inst:IsA("Model") then
		local ok, pos = pcall(function()
			return inst:GetPivot().Position
		end)
		if ok then
			return pos
		end
	end
	return nil
end

local function findPath(path)
	local cur = Workspace
	for _, name in ipairs(path) do
		if not cur then
			return nil
		end
		cur = cur:FindFirstChild(name)
	end
	return cur
end

local function getNpcTargets()
	return {
		{
			id = "LazyDave",
			title = "Lazy Dave",
			desc = "Lazy Dave near Town Square (his spot)",
			icon = "user",
			resolve = function()
				return Workspace:FindFirstChild("LazyDave") or Workspace:FindFirstChild("LazyDaveSpot")
			end,
		},
		{
			id = "Merchant",
			title = "Merchant - Town Square",
			desc = "The town merchant shop",
			icon = "hand-coins",
			resolve = function()
				return findPath({ "TownSquare", "merchant", "Merchant" })
			end,
		},
		{
			id = "Blacksmith",
			title = "Blacksmith - Town Square",
			desc = "The blacksmith forge",
			icon = "hammer",
			resolve = function()
				return findPath({ "TownSquare", "blacksmith", "Blacksmith" })
			end,
		},
		{
			id = "SeaMerchant",
			title = "Sea Merchant - The Beach",
			desc = "The sea merchant at the beach",
			icon = "coins",
			resolve = function()
				return findPath({ "SeaMerchant", "Merchant" })
			end,
		},
	}
end

local function teleportToResolver(label, resolver)
	local _, _, hrp = getCharacter()
	if not hrp then
		notify("Teleport", "Waiting for your character...", "triangle-alert", 3)
		return false
	end
	local target = resolver()
	local pos = nil
	if typeof(target) == "Instance" then
		pos = objectPosition(target)
	elseif typeof(target) == "Vector3" then
		pos = target
	end
	if not pos then
		notify("Teleport", "Could not find " .. tostring(label) .. " right now", "triangle-alert", 4)
		return false
	end
	local ok = teleportBeside(pos, 4.5)
	if ok then
		notify("Teleport", "Teleported to " .. tostring(label), "map-pin", 3)
	end
	return ok
end

local teleportTab = addTab({ Title = "Teleport", Icon = "map-pin" })
local npcSection = teleportTab:Section({ Title = "NPCs", Opened = true, Desc = "One-click teleport next to an NPC like Lazy Dave." })
for _, npc in ipairs(getNpcTargets()) do
	npcSection:Button({
		Title = npc.title,
		Desc = npc.desc,
		Icon = npc.icon,
		Callback = function()
			teleportToResolver(npc.title, npc.resolve)
		end,
	})
end

local boardSection = teleportTab:Section({ Title = "Quest boards", Opened = true, Desc = "Teleport to a quest board on your floor." })
ensureGameLib()
local boardModels = {}
if GameLib.quests and type(GameLib.quests.BoardModels) == "function" then
	local ok, res = pcall(GameLib.quests.BoardModels)
	if ok and type(res) == "table" then
		boardModels = res
	end
end
for _, boardId in ipairs({ "Town", "Beach", "Plateau" }) do
	local model = boardModels[boardId]
	local b = GameLib.quests and GameLib.quests.Boards and GameLib.quests.Boards[boardId]
	if model and b then
		local name = tostring(b.Name or boardId)
		boardSection:Button({
			Title = "Quest board - " .. name,
			Desc = "Teleport to the quest board at " .. name,
			Icon = "scroll-text",
			Callback = function()
				teleportToResolver("quest board - " .. name, function()
					local q = GameLib.quests
					if q and type(q.BoardModels) == "function" then
						local ok, res = pcall(q.BoardModels)
						if ok and type(res) == "table" and res[boardId] then
							return res[boardId]
						end
					end
					return model
				end)
			end,
		})
	end
end

local beaconSection = teleportTab:Section({ Title = "Beacons", Opened = true, Desc = "Teleport to the fast travel beacons." })
for _, def in ipairs({
	{ id = "Town", title = "Beacon - Town" },
	{ id = "Beach", title = "Beacon - The Beach" },
	{ id = "Plateau", title = "Beacon - The High Plateau" },
}) do
	beaconSection:Button({
		Title = def.title,
		Desc = "Teleport next to the " .. def.id .. " beacon crystal",
		Icon = "zap",
		Callback = function()
			teleportToResolver(def.title, function()
				local beacons = Workspace:FindFirstChild("Beacons")
				return beacons and beacons:FindFirstChild(def.id)
			end)
		end,
	})
end


local settingsTab = addTab({ Title = "Settings", Icon = "settings" })
local settingsSection = settingsTab:Section({ Title = "Settings", Opened = true, Desc = "Notifications, saved config and unload." })
addToggle(settingsSection, "farmNotify", "Notifications", "Show Lunarium notifications")
configInfo = settingsSection:Paragraph({ Title = "Config", Desc = "Auto-save: loading..." })
settingsSection:Button({
	Title = "Save config now",
	Desc = "Write the current settings and picked quests to disk",
	Icon = "save",
	Callback = function()
		if savePicks then
			savePicks()
		end
		if saveConfigNow and saveConfigNow() then
			notify("Config", "Settings saved", "save", 3)
		else
			notify("Config", "Could not write the config file", "triangle-alert", 4)
		end
	end,
})
settingsSection:Button({
	Title = "Reload saved config",
	Desc = "Discard unsaved changes and load the config file",
	Icon = "folder-open",
	Callback = function()
		if reloadConfigFromDisk then
			reloadConfigFromDisk()
		end
	end,
})
settingsSection:Button({
	Title = "Reset to defaults",
	Desc = "Reset every setting to its default value",
	Icon = "rotate-ccw",
	Callback = function()
		if resetConfigDefaults then
			resetConfigDefaults()
		end
	end,
})
settingsSection:Button({
	Title = "Unload script",
	Desc = "Stop everything and remove the menu",
	Icon = "log-out",
	Callback = function()
		if api.Unload then
			api.Unload()
		end
	end,
})
settingsSection:Paragraph({
	Title = "Disclaimer",
	Desc = "Use at your own risk. Not responsible for bans. Educational purposes only.",
})

suppress -= 1
Window:SelectTab(1)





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
	cfg.questMobWait = math.clamp(tonumber(cfg.questMobWait) or 6, 2, 20)
	for _, flag in ipairs({ "questMobWait" }) do
		local info = elements[flag]
		if info and readElementValue(info) ~= cfg[flag] then
			setSliderProgrammatic(flag, cfg[flag])
		end
	end
end

local function applyRuntimeFromConfig()
	if cfg.autoQuests then
		cfg.autoQuests = false
	end
	setToggleProgrammatic("autoQuests", false)
	if runtime.gameAutoApplied then
		syncGameAuto()
	end
	ensureCatalog()
	runtime.pickerDirty = true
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

local function loadPicks()
	runtime.picks = {}
	if not configObj then
		return
	end
	local ok, raw = pcall(function()
		return configObj:Get("questPicks")
	end)
	if ok and type(raw) == "string" then
		for id in string.gmatch(raw, "[^,]+") do
			runtime.picks[id] = true
		end
	end
end

savePicks = function()
	if not configObj then
		return
	end
	local ids = {}
	for id in pairs(runtime.picks) do
		ids[#ids + 1] = id
	end
	table.sort(ids)
	pcall(function()
		configObj:Set("questPicks", table.concat(ids, ","))
	end)
	if scheduleSave then
		scheduleSave()
	end
end

reloadConfigFromDisk = function()
	if not configObj then
		notify("Config unavailable", "Config manager is not available in this environment.", "triangle-alert", 4)
		return
	end
	if type(isfile) == "function" and not isfile(configObj.Path) then
		notify("No saved config", "Press Save config now first to create the file.", "triangle-alert", 4)
		return
	end
	configLoading = true
	local ok, result, err = pcall(function()
		return configObj:Load()
	end)
	task.wait(0.25)
	configLoading = false
	if not ok or result == false then
		local msg = tostring(ok and (err or result) or result)
		notify("Load failed", msg, "triangle-alert", 5)
		return
	end
	syncConfigFromElements()
	applyRuntimeFromConfig()
	loadPicks()
	runtime.pickerDirty = true
	notify("Config loaded", "Saved settings and picked quests were applied.", "folder-open", 3)
end

resetConfigDefaults = function()
	suppress += 1
	for flag, info in pairs(elements) do
		local default = DEFAULTS[flag]
		cfg[flag] = default
		if info.kind == "slider" then
			setSliderProgrammatic(flag, default)
		elseif info.kind == "toggle" then
			setToggleProgrammatic(flag, default)
		end
	end
	suppress -= 1
	applyRuntimeFromConfig()
	saveConfigNow()
	notify("Config", "Every setting is back to its default value.", "rotate-ccw", 3)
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
		configInfo:SetDesc("Config manager unavailable in this environment.")
	end
end

task.delay(0.9, function()
	if not running then
		configLoading = false
		return
	end
	if configObj then
		syncConfigFromElements()
		loadPicks()
	end
	configLoading = false
	applyRuntimeFromConfig()
	runtime.pickerDirty = true
	if configObj then
		log("Config ready:", tostring(configObj.Path))
	end
end)





task.spawn(function()
	while running do
		local ok, err = pcall(function()
			local now = os.clock()
			ensureGameLib()
			if now - (runtime.lastLibTry or 0) > 1 then
				runtime.lastLibTry = now
				ensureRequests()
				if not runtime.catalog or #runtime.catalog == 0 then
					runtime.catalog = buildCatalog()
					runtime.pickerDirty = true
				end
			end
			syncGameAuto()
			refreshStats()
			if GameLib.quests then
				refreshOffers(now, Workspace:GetServerTimeNow())
			end
			local chestHandling = chestTick(now)
			if not chestHandling then
				autoQuestTick(now)
			end
		end)
		if not ok then
			log("loop error:", err)
		end
		task.wait(0.1)
	end
end)


task.spawn(function()
	while running do
		local ok, err = pcall(function()
			autoDodgeTick(os.clock())
		end)
		if not ok then
			log("dodge error:", err)
		end
		task.wait(0.04)
	end
end)

task.spawn(function()
	while running do
		local ok, err = pcall(function()
			if runtime.pickerDirty then
				runtime.pickerDirty = false
				rebuildPicker()
			end
			local statusText
			if cfg.autoQuests then
				statusText = "Auto Quests: " .. tostring(runtime.questStatus)
			elseif cfg.autoOpenChests then
				statusText = "Auto open chests on (Auto Quests off)"
			else
				statusText = "Idle - start Auto Quests on the Quests tab"
			end
			if overviewStatusPara then
				overviewStatusPara:SetDesc(statusText)
			end
			if overviewStatsPara then
				overviewStatsPara:SetDesc(string.format("Quests completed this session: %d  |  Kills counted: %d  |  Chests opened: %d  |  Dodges: %d  |  Picked quests: %d  |  Level: %d", runtime.questsCompleted, runtime.kills, runtime.chestsOpened, runtime.dodges, getSelectedCount(), getPlayerLevel()))
			end
			if questStatusPara then
				local active = getActiveMap()
				local activeCount = 0
				for _ in pairs(active) do
					activeCount += 1
				end
				local q = GameLib.quests
				local maxActive = (q and tonumber(q.MaxActive)) or 3
				questStatusPara:SetDesc(string.format("%s  |  Active quests: %d/%d", tostring(runtime.questStatus), activeCount, maxActive))
			end
			if chestStatusPara then
				chestStatusPara:SetDesc(string.format("%s  |  Chests opened this session: %d", tostring(runtime.chestStatus), runtime.chestsOpened))
			end
			if dodgeStatusPara then
				dodgeStatusPara:SetDesc(string.format("%s  |  Dodges this session: %d", tostring(runtime.dodgeStatus), runtime.dodges))
			end
		end)
		if not ok then
			log("ui error:", err)
		end
		task.wait(0.25)
	end
end)





api.Unload = function()
	if not running then
		return
	end
	running = false
	pcall(stopAutoQuests, true)
	pcall(syncGameAuto)
	if configObj then
		pcall(savePicks)
		pcall(function()
			configObj:Save()
		end)
	end
	destroyPickerRows()
	local win = Window
	Window = nil
	api.Window = nil
	if win then
		pcall(function()
			win:Destroy()
		end)
	end
	if genv[SCRIPT_KEY] == api then
		genv[SCRIPT_KEY] = nil
	end
	log("Unloaded.")
end

api.StartAutoQuests = function()
	startAutoQuests()
	setToggleProgrammatic("autoQuests", true)
end
api.StopAutoQuests = function()
	stopAutoQuests()
	setToggleProgrammatic("autoQuests", false)
end
api.StartChests = function()
	startChests()
	setToggleProgrammatic("autoOpenChests", true)
end
api.StopChests = function()
	stopChests()
	setToggleProgrammatic("autoOpenChests", false)
end
api.OpenChestsNow = function()
	runtime.forceChestUntil = os.clock() + 20
	ensureRequests()
end
api.StartAutoDodge = function()
	cfg.autoDodge = true
	setToggleProgrammatic("autoDodge", true)
end
api.StopAutoDodge = function()
	cfg.autoDodge = false
	setToggleProgrammatic("autoDodge", false)
end
api.GetOffers = function()
	local normal, mini = {}, {}
	for _, o in ipairs(runtime.offerCache or {}) do
		normal[#normal + 1] = o.id
	end
	for _, o in ipairs(runtime.minibossCache or {}) do
		mini[#mini + 1] = o.id
	end
	return normal, mini
end
api.SelectQuest = function(id, value)
	if value == false then
		runtime.picks[id] = nil
	else
		runtime.picks[id] = true
	end
	if savePicks then
		savePicks()
	end
	runtime.pickerDirty = true
end
api.SetSearch = function(text)
	runtime.searchText = tostring(text or "")
	runtime.pickerDirty = true
end
api.GetQuestCatalog = function()
	return ensureCatalog()
end
api.GetFilteredQuests = function()
	return filterCatalog(runtime.searchText)
end
api.GetPickedQuests = function()
	local ids = {}
	for id in pairs(runtime.picks) do
		ids[#ids + 1] = id
	end
	table.sort(ids)
	return ids
end
api.TeleportToNpc = function(id)
	for _, npc in ipairs(getNpcTargets()) do
		if npc.id == id then
			return teleportToResolver(npc.title, npc.resolve)
		end
	end
	return false
end
api.TeleportToBoard = function(boardId)
	local q = GameLib.quests
	if not q then
		return false
	end
	local ok, res = pcall(q.BoardModels)
	local models = ok and res or {}
	local model = models[boardId]
	if not model then
		return false
	end
	return teleportToResolver("quest board - " .. tostring(boardId), function()
		return model
	end)
end
api.TeleportToBeacon = function(beaconId)
	return teleportToResolver("beacon - " .. tostring(beaconId), function()
		local beacons = Workspace:FindFirstChild("Beacons")
		return beacons and beacons:FindFirstChild(beaconId)
	end)
end
api.SaveConfig = function()
	if savePicks then
		savePicks()
	end
	return saveConfigNow and saveConfigNow()
end
api.LoadConfig = function()
	if reloadConfigFromDisk then
		reloadConfigFromDisk()
	end
end
api.ResetConfig = function()
	if resetConfigDefaults then
		resetConfigDefaults()
	end
end
api.Refresh = function()
	ensureGameLib()
	runtime.catalog = buildCatalog()
	runtime.pickerDirty = true
end
api.Config = cfg
api.Window = Window
api.Elements = elements
api.State = {
	runtime = runtime,
	lib = GameLib,
}
api.Version = "1.1.0"
genv[SCRIPT_KEY] = api

log("Loaded. Press RightShift to toggle the menu; Unload is in Settings.")
