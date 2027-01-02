local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")
local Workspace = workspace
local LocalPlayer = Players.LocalPlayer
local genv = (type(getgenv) == "function" and getgenv()) or _G

local SCRIPT_NAME = "lunarium.space"
local SCRIPT_KEY = "LunariumSpace"
local WINDUI_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/main.lua"
local CONFIG_NAME = "dragazombie"
local GAME_NAME = "Drag a Zombie Home"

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

local okRemotes, Remotes = pcall(function()
	return ReplicatedStorage:WaitForChild("Remotes", 15)
end)
if not okRemotes then
	Remotes = nil
end

local Shared = ReplicatedStorage:FindFirstChild("Shared")
local Config = Shared and safeRequire(Shared:FindFirstChild("Config")) or nil
local Progress = Shared and safeRequire(Shared:FindFirstChild("Progress")) or nil
local Economy = Shared and safeRequire(Shared:FindFirstChild("Economy")) or nil

local function gcModule(name)
	local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
	local gc = scripts and scripts:FindFirstChild("GameClient")
	if not gc then
		return nil
	end
	return safeRequire(gc:FindFirstChild(name))
end

local WeaponKit = gcModule("WeaponKit")
local HeartLook = gcModule("HeartLook")

local WEAPON_MODULES = {
	knuckles = "Knuckles",
	axe = "Axe",
	dagger = "Dagger",
	greatsword = "Greatsword",
	katana = "Katana",
}
local WEAPON_KEYS = {
	knuckles = "KNUCKLES",
	axe = "AXE",
	dagger = "DAGGER",
	greatsword = "GREATSWORD",
	katana = "KATANA",
}

local KO_STATES = { ko = true, down = true, crawl = true }
local CRIT_OPEN = { parried = true, broken = true, clash = true }
local SAFE_KINDS = { Walker = true, Runner = true }
local ATTACK_STATES = { windup = true, prep = true, charge = true, leap = true, pound = true }
local SKIP_TARGET_STATES = {
	penned = true,
	ko = true,
	down = true,
	crawl = true,
	dragged = true,
	carried = true,
	juggled = true,
	rising = true,
	getup = true,
}





local DEFAULTS = {
	
	farmNotify = true,
	autoHearts = true,

	
	espEnabled = false,
	espShowPenned = false,
	espOnlySafe = false,
	espShowLevel = true,
	espShowIncome = true,
	espShowDistance = true,
	espMaxDistance = 2500,

	
	fightFly = true,
	fightUseAbilities = true,
	fightAutoDrag = true,
	fightSafeKindsOnly = true,
	fightCheckNeighbors = true,
	fightMaxDanger = 1,
	fightNeighborRadius = 45,
	fightRetreatPct = 50,
	fightResumePct = 80,
	fightAbilityDelay = 1.2,

	
	penAutoSell = true,
	penReplaceWorse = true,
	penEquipBest = true,
	penSellLimit = 25,

	
	autoCollect = true,
	collectEverySeconds = 20,

	
	autoBuySlots = true,
	autoBuySkills = true,
	autoBuyWeapons = false,

	
	afkFightSeconds = 90,
	afkSellSeconds = 8,

	
	fightEnabled = false,
	penEnabled = false,
	afkLoopEnabled = false,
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
local espInfo
local fightStatusPara, fightStatsPara
local penStatusPara, penStatsPara
local afkStatusPara, afkPhasePara
local upgradeInfo

local scheduleSave, saveConfigNow, reloadConfigFromDisk, resetConfigDefaults
local startFight, stopFight, startPen, stopPen, startAfk, stopAfk
local fightTick, penTick, clearEsp
local setToggleProgrammatic, setSliderProgrammatic

local sessionStats = {
	startedAt = os.clock(),
	penned = 0,
	sold = 0,
	earned = 0,
	abilities = 0,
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

local function fmt(n)
	n = tonumber(n) or 0
	local abs = math.abs(n)
	if abs >= 1e12 then
		return string.format("%.2fT", n / 1e12)
	elseif abs >= 1e9 then
		return string.format("%.2fB", n / 1e9)
	elseif abs >= 1e6 then
		return string.format("%.2fM", n / 1e6)
	elseif abs >= 1e3 then
		return string.format("%.1fK", n / 1e3)
	end
	if n == math.floor(n) then
		return tostring(math.floor(n))
	end
	return string.format("%.1f", n)
end

local function serverNow()
	local ok, t = pcall(function()
		return Workspace:GetServerTimeNow()
	end)
	return ok and t or os.clock()
end

local function getChar()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hum and hrp and hum.Health > 0 then
		return char, hum, hrp
	end
	return nil
end

local function getHP()
	local hp = tonumber(LocalPlayer:GetAttribute("HP")) or 0
	local hpmax = tonumber(LocalPlayer:GetAttribute("HPMax")) or 100
	if hpmax <= 0 then
		hpmax = 100
	end
	return hp, hpmax
end

local function myLevel()
	local ls = LocalPlayer:FindFirstChild("leaderstats")
	local lv = ls and ls:FindFirstChild("Level")
	if lv then
		return tonumber(lv.Value) or 1
	end
	return tonumber(LocalPlayer:GetAttribute("Level")) or 1
end

local function pivotLook(pos, look)
	local char = getChar()
	if not char then
		return false
	end
	return pcall(function()
		char:PivotTo(CFrame.lookAt(pos, look))
	end)
end

local function zombieFolder()
	return Workspace:FindFirstChild("Zombies")
end

local function zRoot(model)
	return model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso") or model:FindFirstChild("Head")
end

local function zState(model)
	return tostring(model:GetAttribute("State") or "")
end

local function zOpenHow(model)
	return tostring(model:GetAttribute("OpenHow") or "")
end

local function zKind(model)
	return tostring(model:GetAttribute("Kind") or model.Name or "Zombie")
end

local function zLevel(model)
	return tonumber(model:GetAttribute("Level")) or 1
end

local function zIncome(model)
	return tonumber(model:GetAttribute("Income")) or 0
end

local function zDanger(model)
	local kind = zKind(model)
	local lvl = zLevel(model)
	local gp = model:GetAttribute("GuardPower")
	if Progress and type(Progress.danger) == "function" then
		local ok, step, frac = pcall(Progress.danger, LocalPlayer, kind, lvl, gp)
		if ok and type(step) == "number" then
			return step, tonumber(frac) or 0
		end
	end
	local diff = lvl - myLevel()
	if diff <= 1 then
		return 1, 0
	elseif diff <= 4 then
		return 2, 0.5
	end
	return 3, 1
end

local function dangerColor(step)
	if step <= 1 then
		return Color3.fromRGB(96, 242, 128)
	elseif step == 2 then
		return Color3.fromRGB(255, 214, 92)
	end
	return Color3.fromRGB(255, 92, 92)
end

local function faceZombie(model, dist)
	local char, _, hrp = getChar()
	local root = zRoot(model)
	if not (char and hrp and root) then
		return
	end
	local zp = root.Position
	local dx, dz = zp.X - hrp.Position.X, zp.Z - hrp.Position.Z
	local mag = math.sqrt(dx * dx + dz * dz)
	local ux, uz
	if mag > 0.1 then
		ux, uz = dx / mag, dz / mag
	else
		ux, uz = 0, 1
	end
	local d = dist or 4
	local stand = Vector3.new(zp.X - ux * d, zp.Y, zp.Z - uz * d)
	pivotLook(stand, Vector3.new(zp.X, stand.Y, zp.Z))
end





local penSpotOverride = nil
local penSpotCache = nil
local penSpotCacheAt = 0
local savedBasePos = nil

do
	local _, _, hrp = getChar()
	if hrp and LocalPlayer:GetAttribute("AtBase") == true then
		savedBasePos = hrp.Position
	end
end

local function computePenFromPenned()
	local folder = zombieFolder()
	if not folder then
		return nil
	end
	local sx, sy, sz, n = 0, 0, 0, 0
	for _, model in ipairs(folder:GetChildren()) do
		if model:IsA("Model") and zState(model) == "penned" and model:GetAttribute("PenOwner") == LocalPlayer.UserId then
			local root = zRoot(model)
			if root and root:IsA("BasePart") then
				sx += root.Position.X
				sy += root.Position.Y
				sz += root.Position.Z
				n += 1
			end
		end
	end
	if n > 0 then
		return Vector3.new(sx / n, sy / n, sz / n)
	end
	return nil
end

local function computePenFromBase()
	local plot = LocalPlayer:GetAttribute("Plot")
	local world = Workspace:FindFirstChild("World")
	local camp = world and world:FindFirstChild("Camp")
	local bases = camp and camp:FindFirstChild("Bases")
	local base = nil
	if bases and type(plot) == "number" then
		base = bases:FindFirstChild("Base" .. tostring(math.floor(plot)))
	end
	local gate = nil
	local gates = CollectionService:GetTagged("PenGate")
	if base then
		for _, g in ipairs(gates) do
			if g.Parent == base or g:IsDescendantOf(base) then
				gate = g
				break
			end
		end
	end
	if not gate then
		local refPos = nil
		if base then
			local ok, p = pcall(function()
				return base:GetPivot().Position
			end)
			if ok then
				refPos = p
			end
		end
		if not refPos then
			local _, _, hrp = getChar()
			refPos = hrp and hrp.Position or nil
		end
		if refPos then
			local bestD
			for _, g in ipairs(gates) do
				local ok, p = pcall(function()
					return g:GetPivot().Position
				end)
				if ok then
					local d = (p - refPos).Magnitude
					if not bestD or d < bestD then
						bestD = d
						gate = g
					end
				end
			end
		end
	end
	if gate then
		local ok, p = pcall(function()
			return gate:GetPivot().Position
		end)
		if ok then
			local outward = Vector3.new(0, 0, 1)
			if math.abs(p.X) > 220 then
				outward = Vector3.new(p.X > 0 and 1 or -1, 0, 0)
			end
			return p + outward * 27 + Vector3.new(0, 3, 0)
		end
	end
	return nil
end

local function penSpotPos(force)
	if penSpotOverride then
		return penSpotOverride
	end
	local now = os.clock()
	if not force and penSpotCache and now - penSpotCacheAt < 2 then
		return penSpotCache
	end
	local pos = computePenFromPenned()
	if not pos then
		pos = computePenFromBase()
	end
	if not pos then
		pos = savedBasePos
	end
	if pos then
		penSpotCache = pos
		penSpotCacheAt = now
	end
	return pos or savedBasePos or Vector3.new(0, 0, 0)
end





local weapon = {
	id = nil,
	mod = nil,
	wcfg = nil,
	skills = nil,
	skillReady = {},
	skillIndex = 0,
}

local function gcModuleForWeapon(id)
	local name = id and WEAPON_MODULES[id]
	if not name then
		return nil
	end
	return gcModule(name)
end

local function loadWeapon(id)
	weapon.id = id
	weapon.mod = nil
	weapon.wcfg = nil
	weapon.skills = nil
	weapon.skillReady = {}
	weapon.skillIndex = 0
	local mod = gcModuleForWeapon(id)
	if type(mod) ~= "table" or type(mod.moves) ~= "table" then
		return false
	end
	weapon.mod = mod
	local key = WEAPON_KEYS[id]
	if Config and key then
		weapon.wcfg = Config[key]
	end
	local skills = nil
	if Economy and type(Economy.weapon) == "function" then
		local ok, w = pcall(Economy.weapon, id)
		if ok and type(w) == "table" and type(w.skills) == "table" then
			skills = w.skills
		end
	end
	if not skills and weapon.wcfg and type(weapon.wcfg.skills) == "table" then
		skills = weapon.wcfg.skills
	end
	if skills then
		local owned = tonumber(LocalPlayer:GetAttribute("Skills_" .. id))
		local filtered = {}
		for i, s in ipairs(skills) do
			if type(s) == "table" and s.id and weapon.wcfg and weapon.wcfg[s.id] then
				if owned == nil or i <= owned then
					filtered[#filtered + 1] = s
				end
			end
		end
		weapon.skills = filtered
	end
	return true
end

local function modGuard(on)
	local mod = weapon.mod
	if mod and type(mod.guard) == "function" then
		pcall(mod.guard, on)
	end
end

local function modAction()
	local st = weapon.mod and weapon.mod.state
	if type(st) == "table" then
		return st.action
	end
	return nil
end

local function ownedTools()
	local out = {}
	local char = LocalPlayer.Character
	if char then
		for _, t in ipairs(char:GetChildren()) do
			if t:IsA("Tool") then
				out[#out + 1] = t
			end
		end
	end
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") then
				out[#out + 1] = t
			end
		end
	end
	return out
end

local function toolScore(tool)
	local id = tool:GetAttribute("WeaponId")
	if type(id) ~= "string" then
		return -1
	end
	local tiers = Config and Config.MIGHT and Config.MIGHT[id]
	if type(tiers) ~= "table" then
		return -1
	end
	local skill = tonumber(LocalPlayer:GetAttribute("Skills_" .. id)) or 0
	local idx = math.clamp(skill, 0, #tiers - 1) + 1
	return tonumber(tiers[idx]) or 0
end

local function equippedWeaponId()
	local char = LocalPlayer.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	local id = tool and tool:GetAttribute("WeaponId")
	if type(id) == "string" and id ~= "" then
		return id
	end
	local attr = LocalPlayer:GetAttribute("Weapon")
	if type(attr) == "string" and attr ~= "" then
		return attr
	end
	return "knuckles"
end

local function equipBestWeapon()
	local char, hum = getChar()
	if not (char and hum) then
		return false
	end
	local tools = ownedTools()
	local best, bestScore
	for _, t in ipairs(tools) do
		local s = toolScore(t)
		if s > 0 and (not bestScore or s > bestScore) then
			best, bestScore = t, s
		end
	end
	if not best or best.Parent == char then
		return false
	end
	local ok = pcall(function()
		hum:EquipTool(best)
	end)
	return ok
end





local esp = {
	highlights = {},
	labels = {},
	lastUpdate = 0,
	count = 0,
}

clearEsp = function()
	for model, hl in pairs(esp.highlights) do
		pcall(function()
			hl:Destroy()
		end)
		local bb = esp.labels[model]
		if bb then
			pcall(function()
				bb:Destroy()
			end)
		end
		esp.highlights[model] = nil
		esp.labels[model] = nil
	end
	esp.count = 0
end

local function espUpdate()
	if not cfg.espEnabled then
		if next(esp.highlights) ~= nil then
			clearEsp()
		end
		return
	end
	local folder = zombieFolder()
	if not folder then
		return
	end
	local _, _, hrp = getChar()
	local myPos = hrp and hrp.Position or Vector3.new(0, 0, 0)
	local maxDist = tonumber(cfg.espMaxDistance) or 2500
	local maxDanger = math.clamp(tonumber(cfg.fightMaxDanger) or 1, 1, 3)
	local seen = {}
	for _, model in ipairs(folder:GetChildren()) do
		if model:IsA("Model") then
			local root = zRoot(model)
			if root and root:IsA("BasePart") then
				local state = zState(model)
				local ok = true
				if not cfg.espShowPenned and state == "penned" then
					ok = false
				end
				local step = zDanger(model)
				if ok and cfg.espOnlySafe and step > maxDanger then
					ok = false
				end
				local d = (root.Position - myPos).Magnitude
				if ok and d > maxDist then
					ok = false
				end
				if ok then
					seen[model] = true
					local hl = esp.highlights[model]
					local bb = esp.labels[model]
					local color = dangerColor(step)
					if not hl or not hl.Parent then
						hl = Instance.new("Highlight")
						hl.Name = "LunariumZombieESP"
						hl.Adornee = model
						hl.FillTransparency = 0.72
						hl.OutlineTransparency = 0.05
						hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
						hl.Parent = Workspace
						esp.highlights[model] = hl
					end
					if not bb or not bb.Parent or bb.Adornee ~= root then
						if bb then
							pcall(function()
								bb:Destroy()
							end)
						end
						bb = Instance.new("BillboardGui")
						bb.Name = "LunariumZombieESP"
						bb.Adornee = root
						bb.Size = UDim2.fromOffset(240, 44)
						bb.StudsOffset = Vector3.new(0, 3.2, 0)
						bb.AlwaysOnTop = true
						bb.MaxDistance = 5000
						local label = Instance.new("TextLabel")
						label.Name = "Info"
						label.BackgroundTransparency = 1
						label.Size = UDim2.fromScale(1, 1)
						label.Font = Enum.Font.GothamBold
						label.TextSize = 13
						label.TextStrokeTransparency = 0.3
						label.TextColor3 = color
						label.Text = ""
						label.Parent = bb
						bb.Parent = Workspace
						esp.labels[model] = bb
					end
					local label = bb:FindFirstChild("Info")
					local parts = {}
					parts[#parts + 1] = zKind(model)
					if cfg.espShowLevel then
						parts[#parts + 1] = "Lv " .. fmt(zLevel(model))
					end
					if cfg.espShowIncome then
						parts[#parts + 1] = "$" .. fmt(zIncome(model)) .. "/s"
					end
					if cfg.espShowDistance then
						parts[#parts + 1] = math.floor(d) .. "m"
					end
					local tag = ""
					if KO_STATES[state] then
						tag = "  [KO]"
					elseif state == "penned" then
						tag = "  [penned]"
					elseif state == "open" and CRIT_OPEN[zOpenHow(model)] then
						tag = "  [OPEN]"
					end
					if label then
						label.Text = table.concat(parts, "  |  ") .. tag
						label.TextColor3 = color
					end
					hl.FillColor = color
					hl.OutlineColor = color
				end
			end
		end
	end
	for model, hl in pairs(esp.highlights) do
		if not seen[model] or not model.Parent then
			pcall(function()
				hl:Destroy()
			end)
			local bb = esp.labels[model]
			if bb then
				pcall(function()
					bb:Destroy()
				end)
			end
			esp.highlights[model] = nil
			esp.labels[model] = nil
		end
	end
	local count = 0
	for _ in pairs(esp.highlights) do
		count += 1
	end
	esp.count = count
end





local heartState = { active = false, clicks = 0, revives = 0 }

local function heartTick()
	if not cfg.autoHearts then
		return
	end
	local knocked = LocalPlayer:GetAttribute("Knocked") ~= nil
	local down = LocalPlayer:GetAttribute("Down") == true
	local hp = tonumber(LocalPlayer:GetAttribute("HP")) or 1
	if not knocked and not down and hp > 0 then
		heartState.active = false
		return
	end
	if not heartState.active then
		heartState.active = true
		heartState.clicks = 0
	end
	if not HeartLook then
		HeartLook = gcModule("HeartLook")
	end
	if HeartLook and type(HeartLook.targets) == "table" then
		for _, target in ipairs(HeartLook.targets) do
			if type(target) == "table" and target.on then
				pcall(HeartLook.touched, target)
				heartState.clicks += 1
			end
		end
	end
end





local function pennedMine()
	local folder = zombieFolder()
	local out = {}
	if not folder then
		return out
	end
	for _, model in ipairs(folder:GetChildren()) do
		if model:IsA("Model") and zState(model) == "penned" and model:GetAttribute("PenOwner") == LocalPlayer.UserId then
			out[#out + 1] = model
		end
	end
	return out
end

local function penRoomSize()
	local room = 1
	if Progress and type(Progress.penRoom) == "function" then
		local ok, r = pcall(Progress.penRoom, LocalPlayer)
		if ok and tonumber(r) then
			room = tonumber(r)
		end
	end
	return room
end

local function penSummary()
	local mine = pennedMine()
	local room = penRoomSize()
	local worst, worstIncome = nil, math.huge
	for _, m in ipairs(mine) do
		local inc = zIncome(m)
		if inc < worstIncome then
			worst, worstIncome = m, inc
		end
	end
	if not worst then
		worstIncome = 0
	end
	return mine, room, #mine >= room, worst, worstIncome
end

local coinSpotCache = nil
local coinSpotPlot = nil

local function coinSpotPos()
	local plot = LocalPlayer:GetAttribute("Plot")
	if coinSpotCache and coinSpotPlot == plot then
		return coinSpotCache
	end
	local base = nil
	local world = Workspace:FindFirstChild("World")
	local camp = world and world:FindFirstChild("Camp")
	local bases = camp and camp:FindFirstChild("Bases")
	if bases and type(plot) == "number" then
		base = bases:FindFirstChild("Base" .. tostring(math.floor(plot)))
	end
	local face = nil
	local tagged = CollectionService:GetTagged("CampCoins")
	for _, inst in ipairs(tagged) do
		if inst:IsA("BasePart") and base and (inst.Parent == base or inst:IsDescendantOf(base)) then
			face = inst
			break
		end
	end
	if not face then
		local _, _, hrp = getChar()
		local ref = hrp and hrp.Position or Vector3.new(0, 0, 0)
		local bestD
		for _, inst in ipairs(tagged) do
			if inst:IsA("BasePart") then
				local d = (inst.Position - ref).Magnitude
				if not bestD or d < bestD then
					bestD = d
					face = inst
				end
			end
		end
	end
	if face then
		coinSpotCache = face.Position
		coinSpotPlot = plot
	end
	return coinSpotCache
end

local collectState = { lastAt = 0, untilAt = 0 }

local function teleportToCoinPad()
	local spot = coinSpotPos()
	local char, _, hrp = getChar()
	if not (spot and char and hrp) then
		return false
	end
	local flat = Vector3.new(hrp.Position.X - spot.X, 0, hrp.Position.Z - spot.Z).Magnitude
	if flat > 2.5 or math.abs(hrp.Position.Y - (spot.Y + 3.2)) > 4 then
		pivotLook(Vector3.new(spot.X, spot.Y + 3.2, spot.Z), Vector3.new(spot.X, spot.Y + 3.2, spot.Z + 1))
	end
	return true
end

local function startCollect(now, stay)
	collectState.lastAt = now
	collectState.untilAt = now + (stay or 1.2)
	return teleportToCoinPad()
end

local function collectTick(now, idleOk)
	if not cfg.autoCollect then
		return false
	end
	if now < (collectState.untilAt or 0) then
		teleportToCoinPad()
		return true
	end
	if idleOk and now - (collectState.lastAt or 0) >= (tonumber(cfg.collectEverySeconds) or 20) then
		if startCollect(now, 1.2) then
			return true
		end
	end
	return false
end





local fight

local function pickTarget()
	local folder = zombieFolder()
	local _, _, hrp = getChar()
	if not (folder and hrp) then
		return nil
	end
	local myPos = hrp.Position
	local maxDanger = math.clamp(tonumber(cfg.fightMaxDanger) or 1, 1, 3)
	local all = {}
	for _, model in ipairs(folder:GetChildren()) do
		if model:IsA("Model") then
			local state = zState(model)
			if state ~= "penned" and not KO_STATES[state] and model:GetAttribute("DraggedBy") == nil then
				local root = zRoot(model)
				if root and root:IsA("BasePart") then
					local step = zDanger(model)
					all[#all + 1] = {
						model = model,
						pos = root.Position,
						state = state,
						step = step,
						income = zIncome(model),
						level = zLevel(model),
					}
				end
			end
		end
	end
	local checkNeighbors = cfg.fightCheckNeighbors and maxDanger < 3
	local radius = tonumber(cfg.fightNeighborRadius) or 45
	local radius2 = radius * radius
	local best, bestScore, bestStep
	local safeKindsOnly = cfg.fightSafeKindsOnly
	local mine, room, full, worst, worstIncome = penSummary()
	local replaceBetter = cfg.penReplaceWorse and full and worst ~= nil
	local floorIncome = replaceBetter and worstIncome or nil
	local nowClock = os.clock()
	for _, a in ipairs(all) do
		local kindOk = (not safeKindsOnly) or SAFE_KINDS[zKind(a.model)]
		local incomeOk = (not floorIncome) or a.income > floorIncome
		local skipUntil = fight.skipUntil and fight.skipUntil[a.model]
		local notSkipped = (not skipUntil) or nowClock >= skipUntil
		if kindOk and incomeOk and notSkipped and not SKIP_TARGET_STATES[a.state] and a.step <= maxDanger then
			local safe = true
			if checkNeighbors then
				for _, b in ipairs(all) do
					if b ~= a and b.step > maxDanger + 1 then
						local dx, dz = b.pos.X - a.pos.X, b.pos.Z - a.pos.Z
						if dx * dx + dz * dz <= radius2 then
							safe = false
							break
						end
					end
				end
			end
			if safe then
				local d = (a.pos - myPos).Magnitude
				
				local score = a.income * (a.step == 1 and 1 or 0.55) - d * 0.004
				if not bestScore or score > bestScore then
					best, bestScore, bestStep = a, score, a.step
				end
			end
		end
	end
	if best then
		return best.model
	end
	return nil
end





fight = {
	running = false,
	status = "Idle",
	detail = "Auto Fight is off",
	target = nil,
	phase = "idle",
	guarding = false,
	guardUntil = 0,
	lastAction = 0,
	lastSkillAt = 0,
	lastGrabAt = 0,
	grabTries = 0,
	deliverAt = 0,
	dropSent = false,
	handInSent = false,
	lastPickAt = 0,
	lastWeaponCheck = 0,
	retreating = false,
	replaceDone = false,
	targetAt = 0,
	skipUntil = {},
	lastStatusAt = 0,
}

local function stopGuarding()
	if fight.guarding then
		modGuard(false)
		fight.guarding = false
	end
end

local function clearTarget()
	stopGuarding()
	fight.target = nil
	fight.phase = "idle"
	fight.grabTries = 0
	fight.deliverAt = 0
	fight.dropSent = false
	fight.handInSent = false
	fight.replaceDone = false
	fight.replaceTeleported = false
	fight.replaceAt = 0
	fight.lastFaceAt = 0
	fight.grabWaitStart = nil
end

local function pickReadySkill(now)
	local skills = weapon.skills
	if type(skills) ~= "table" or #skills == 0 then
		return nil
	end
	local n = #skills
	local wcfg = weapon.wcfg
	for i = 0, n - 1 do
		local idx = ((weapon.skillIndex or 0) + i) % n + 1
		local s = skills[idx]
		if s and s.id then
			local sc = wcfg and wcfg[s.id]
			if sc ~= nil then
				local readyAt = weapon.skillReady[s.id] or 0
				if now >= readyAt then
					local cool = tonumber(sc.cooldown) or 8
					weapon.skillIndex = idx % n
					return s.id, s.name or s.id, cool
				end
			end
		end
	end
	return nil
end

local function tryAttack(z, zstate, now)
	local mod = weapon.mod
	if not (mod and type(mod.moves) == "table" and type(mod.moves.m1) == "function") then
		return
	end
	local since = now - (fight.lastAction or 0)
	local how = zOpenHow(z)
	local heavy = z:GetAttribute("Heavy") == true
	if zstate == "open" and CRIT_OPEN[how] and not heavy then
		if since >= 0.08 then
			fight.lastAction = now
			pcall(mod.moves.m1)
			fight.status = "Finishing " .. zKind(z)
			fight.detail = "Critical attack on open " .. zKind(z)
		end
		return
	end
	local act = modAction()
	local canCast = zstate == "stagger" or zstate == "recover" or zstate == "wander" or zstate == "alert"
	if cfg.fightUseAbilities and canCast and since >= 0.18 and (act == nil or act == "m1") then
		if now - (fight.lastSkillAt or 0) >= (tonumber(cfg.fightAbilityDelay) or 1.2) then
			local skillId, skillName, cool = pickReadySkill(now)
			if skillId and type(mod.moves[skillId]) == "function" then
				local _, _, hrp = getChar()
				local root = zRoot(z)
				local near = false
				if hrp and root then
					local d = (root.Position - hrp.Position).Magnitude
					near = d <= 9.5
				end
				if near then
					fight.lastSkillAt = now
					weapon.skillReady[skillId] = now + cool
					pcall(mod.moves[skillId])
					fight.lastAction = now
					sessionStats.abilities += 1
					fight.status = "Using " .. tostring(skillName)
					fight.detail = "Ability on " .. zKind(z)
					return
				end
			end
		end
	end
	if since >= 0.12 then
		fight.lastAction = now
		pcall(mod.moves.m1)
		local hp, hpmax = getHP()
		fight.status = "Fighting " .. zKind(z)
		fight.detail = string.format("Lv %s  |  $%s/s  |  HP %d%%", fmt(zLevel(z)), fmt(zIncome(z)), math.floor((hp / hpmax) * 100 + 0.5))
	end
end

local function retreatToSafe()
	local pos = penSpotPos(true)
	local char, _, hrp = getChar()
	if char and hrp and pos then
		local flat = Vector3.new(hrp.Position.X - pos.X, 0, hrp.Position.Z - pos.Z).Magnitude
		if flat > 6 then
			pivotLook(Vector3.new(pos.X, pos.Y + 3, pos.Z), Vector3.new(pos.X, pos.Y + 3, pos.Z + 1))
		end
	end
end

fightTick = function(now)
	if not cfg.fightEnabled then
		if fight.running or fight.target then
			stopGuarding()
			fight.running = false
			fight.target = nil
			fight.phase = "idle"
			fight.retreating = false
		end
		fight.status = "Idle"
		fight.detail = "Auto Fight is off"
		return
	end
	if not fight.running then
		fight.running = true
		fight.status = "Starting Auto Fight"
		fight.detail = "Scanning for safe zombies"
	end

	local char, _, hrp = getChar()
	local knocked = LocalPlayer:GetAttribute("Knocked") ~= nil
	local down = LocalPlayer:GetAttribute("Down") == true
	local hp, hpmax = getHP()
	if not char or knocked or down or hp <= 0 then
		stopGuarding()
		fight.status = "Down"
		fight.detail = cfg.autoHearts and "Heart auto-click is reviving you" or "Waiting to respawn"
		return
	end

	local hpPct = hp / hpmax
	local retreatPct = math.clamp(tonumber(cfg.fightRetreatPct) or 50, 10, 90) / 100
	local resumePct = math.clamp(tonumber(cfg.fightResumePct) or 80, 20, 100) / 100
	if resumePct <= retreatPct then
		resumePct = math.min(1, retreatPct + 0.1)
	end
	if fight.retreating then
		if hpPct >= resumePct then
			fight.retreating = false
			notify("Auto Fight", "HP recovered - resuming", "heart", 3)
		else
			stopGuarding()
			retreatToSafe()
			fight.status = "Retreating"
			fight.detail = string.format("Healing HP %d/%d  |  resume at %d%%", math.floor(hp), math.floor(hpmax), math.floor(resumePct * 100 + 0.5))
			return
		end
	elseif hpPct < retreatPct then
		fight.retreating = true
		stopGuarding()
		if fight.phase ~= "grab" and fight.phase ~= "deliver" then
			clearTarget()
		end
		retreatToSafe()
		notify("Auto Fight", string.format("Low HP (%d%%) - retreated to heal", math.floor(hpPct * 100 + 0.5)), "heart", 4)
		fight.status = "Retreating"
		fight.detail = string.format("Healing HP %d/%d  |  resume at %d%%", math.floor(hp), math.floor(hpmax), math.floor(resumePct * 100 + 0.5))
		return
	end

	if cfg.autoCollect and (collectState.untilAt or 0) > 0 then
		local idleOk = (fight.phase ~= "grab" and fight.phase ~= "deliver") and (not fight.target)
		if collectTick(now, idleOk) then
			stopGuarding()
			fight.status = "Collecting money"
			fight.detail = string.format("Base coin pad  |  +$%s/s", fmt(tonumber(LocalPlayer:GetAttribute("Income")) or 0))
			return
		end
	end

	if cfg.penEquipBest and now - (fight.lastWeaponCheck or 0) > 1.2 then
		fight.lastWeaponCheck = now
		equipBestWeapon()
	end
	local wid = equippedWeaponId()
	local ownedSkillsNow = tonumber(LocalPlayer:GetAttribute("Skills_" .. wid))
	if weapon.id ~= wid or not weapon.mod or weapon.ownedSkills ~= ownedSkillsNow then
		loadWeapon(wid)
		weapon.ownedSkills = ownedSkillsNow
	end
	if not weapon.mod then
		fight.status = "Weapon module not ready"
		fight.detail = "Equip a weapon (" .. tostring(wid) .. ") and try again"
		return
	end

	if fight.phase == "grab" or fight.phase == "deliver" then
		local z = fight.target
		if not z or not z.Parent then
			clearTarget()
			return
		end
		local zstate = zState(z)
		if zstate == "penned" then
			sessionStats.penned += 1
			notify("Pen", zKind(z) .. " handed in to your pen", "home", 3)
			clearTarget()
			if cfg.autoCollect then
				startCollect(now, 1.2)
			end
			return
		end
		local dragging = (LocalPlayer:GetAttribute("Dragging") == true) or ((tonumber(LocalPlayer:GetAttribute("DragCount")) or 0) > 0)
		if fight.phase == "grab" then
			if dragging then
				fight.phase = "deliver"
				fight.deliverAt = now
				fight.dropSent = false
				fight.handInSent = false
				return
			end
			if not KO_STATES[zstate] then
				if zstate == "wander" or zstate == "chase" or zstate == "alert" then
					fight.phase = "fight"
				else
					clearTarget()
				end
				return
			end
			local claimBy = z:GetAttribute("ClaimBy")
			local claimEnd = tonumber(z:GetAttribute("ClaimEnd")) or 0
			if type(claimBy) == "string" and claimBy ~= "" and claimEnd > serverNow() then
				if not string.find(claimBy, tostring(LocalPlayer.UserId), 1, true) then
					fight.status = "Skipping claimed zombie"
					fight.detail = "Another player claimed this one"
					clearTarget()
					return
				end
			end
			local grabBy = z:GetAttribute("GrabBy")
			local rootG = zRoot(z)
			local _, _, hrpG = getChar()
			local horiz = -1
			if rootG and hrpG then
				horiz = Vector3.new(rootG.Position.X - hrpG.Position.X, 0, rootG.Position.Z - hrpG.Position.Z).Magnitude
			end
			if grabBy == nil then
				
				if now - (fight.lastFaceAt or 0) >= 0.12 then
					fight.lastFaceAt = now
					if cfg.fightFly then
						faceZombie(z, 1.8)
					end
				end
				fight.status = "Waiting to grab " .. zKind(z)
				fight.detail = string.format("Zombie is %s - waiting for the grab window", zstate)
				if fight.grabWaitStart and now - fight.grabWaitStart > 5 then
					fight.status = "Could not grab zombie"
					fight.detail = "Grab window never opened"
					clearTarget()
				end
				return
			end
			if fight.grabWaitStart == nil then
				fight.grabWaitStart = now
			end
			if (horiz >= 0 and horiz > 2.6) and now - (fight.lastFaceAt or 0) >= 0.15 then
				fight.lastFaceAt = now
				if cfg.fightFly then
					faceZombie(z, 1.8)
				end
				return
			end
			if now - (fight.lastFaceAt or 0) >= 0.6 and now - (fight.lastGrabAt or 0) >= 0.25 then
				fight.lastFaceAt = now
				if cfg.fightFly then
					faceZombie(z, 1.8)
				end
				return
			end
			if now - (fight.lastFaceAt or 0) >= 0.18 and now - (fight.lastGrabAt or 0) >= 0.2 then
				fight.lastGrabAt = now
				fight.grabTries = (fight.grabTries or 0) + 1
				if Remotes and Remotes.LetGo then
					pcall(function()
						Remotes.LetGo:FireServer("grab")
					end)
				end
				fight.status = "Grabbing " .. zKind(z)
				fight.detail = string.format("Attempt %d  |  dragging: %s", fight.grabTries, dragging and "yes" or "no")
				if fight.grabTries > 10 then
					fight.status = "Could not grab zombie"
					fight.detail = "Trying another target"
					clearTarget()
				end
			end
			return
		end

		if not dragging then
			if not fight.handInSent and now - (fight.deliverAt or 0) > 1.2 and Remotes and Remotes.Pen then
				fight.handInSent = true
				pcall(function()
					Remotes.Pen:FireServer("handIn", z)
				end)
				fight.deliverAt = now
				return
			end
			if now - (fight.deliverAt or 0) > 2.4 then
				fight.status = "Pen hand-in failed"
				fight.detail = "Zombie was not penned"
				clearTarget()
			end
			return
		end

		if cfg.penReplaceWorse and not fight.replaceDone then
			local mine, room, full, worst, worstIncome = penSummary()
			if full and worst and worst ~= z then
				local incoming = zIncome(z)
				if incoming > worstIncome then
					local wroot = zRoot(worst)
					if not fight.replaceTeleported and wroot then
						fight.replaceTeleported = true
						fight.replaceAt = now
						local wp = wroot.Position
						pivotLook(Vector3.new(wp.X + 1.8, wp.Y, wp.Z + 1.8), wp)
						fight.status = "Replacing worse zombie"
						fight.detail = string.format("Selling %s $%s/s for %s $%s/s", zKind(worst), fmt(worstIncome), zKind(z), fmt(incoming))
						return
					end
					if now - (fight.replaceAt or 0) >= 0.25 then
						fight.replaceDone = true
						if Remotes and Remotes.Pen then
							pcall(function()
								Remotes.Pen:FireServer("handIn", worst)
							end)
						end
						sessionStats.sold += 1
						sessionStats.earned += worstIncome
						notify("Pen", string.format("Replacing $%s/s %s with $%s/s %s", fmt(worstIncome), zKind(worst), fmt(incoming), zKind(z)), "repeat", 4)
						fight.deliverAt = now
					end
					return
				else
					if Remotes and Remotes.LetGo then
						pcall(function()
							Remotes.LetGo:FireServer("drop")
						end)
					end
					fight.status = "Pen full - released zombie"
					fight.detail = string.format("%s $%s/s is not better than worst penned $%s/s", zKind(z), fmt(incoming), fmt(worstIncome))
					clearTarget()
					return
				end
			end
		end
		local penPos = penSpotPos(true)
		local cc, _, chrp = getChar()
		if cc and chrp and penPos then
			local flat = Vector3.new(chrp.Position.X - penPos.X, 0, chrp.Position.Z - penPos.Z).Magnitude
			if flat > 3 or math.abs(chrp.Position.Y - penPos.Y) > 9 then
				pivotLook(Vector3.new(penPos.X, penPos.Y + 3, penPos.Z), Vector3.new(penPos.X, penPos.Y + 3, penPos.Z + 1))
				fight.deliverAt = now
				fight.status = "Dragging " .. zKind(z) .. " home"
				fight.detail = string.format("Carrying to the pen (%.0f studs)", flat)
				return
			end
		end
		local waited = now - (fight.deliverAt or 0)
		if waited > 1.3 and not fight.dropSent then
			fight.dropSent = true
			if Remotes and Remotes.LetGo then
				pcall(function()
					Remotes.LetGo:FireServer("drop")
				end)
			end
		elseif waited > 2.1 and not fight.handInSent then
			fight.handInSent = true
			if Remotes and Remotes.Pen then
				pcall(function()
					Remotes.Pen:FireServer("handIn", z)
				end)
			end
		elseif waited > 3.6 then
			fight.status = "Pen hand-in failed"
			fight.detail = "Could not hand in the zombie"
			if (tonumber(LocalPlayer:GetAttribute("DragCount")) or 0) > 0 and Remotes and Remotes.LetGo then
				pcall(function()
					Remotes.LetGo:FireServer("drop")
				end)
			end
			clearTarget()
			return
		end
		fight.status = "Handing in " .. zKind(z)
		fight.detail = "Waiting for the pen to accept the zombie"
		return
	end

	local z = fight.target
	if z and (not z.Parent or (SKIP_TARGET_STATES[zState(z)] and not KO_STATES[zState(z)])) then
		clearTarget()
		z = nil
	end
	if not z then
		if now - (fight.lastPickAt or 0) < 0.3 then
			return
		end
		fight.lastPickAt = now
		z = pickTarget()
		if not z then
			fight.status = "Waiting for a target"
			local mine, room, full, worst, worstIncome = penSummary()
			if cfg.penReplaceWorse and full then
				fight.detail = string.format("Pen full (%d/%d) - waiting for a zombie over $%s/s", #mine, room, fmt(worstIncome))
			elseif cfg.fightSafeKindsOnly then
				fight.detail = "No safe Walker/Runner nearby - waiting"
			elseif cfg.fightMaxDanger <= 1 then
				fight.detail = "No safe zombie nearby (danger 1 only)"
			else
				fight.detail = "No beatable zombie nearby"
			end
			return
		end
		clearTarget()
		fight.target = z
		fight.phase = "fight"
		fight.lastAction = 0
		fight.lastSkillAt = 0
		fight.targetAt = now
	end

	local zstate = zState(z)
	if KO_STATES[zstate] then
		stopGuarding()
		if not cfg.fightAutoDrag then
			fight.status = "Zombie KO'd"
			fight.detail = zKind(z) .. " defeated (drag disabled)"
			clearTarget()
			return
		end
		if cfg.penReplaceWorse and not fight.replaceDone then
			local mine, room, full, worst, worstIncome = penSummary()
			if full and worst and worst ~= z then
				local incoming = zIncome(z)
				if incoming <= worstIncome then
					fight.status = "Pen full - skipping"
					fight.detail = string.format("Pen full (%d/%d)  |  %s $%s/s is not better than worst penned $%s/s", #mine, room, zKind(z), fmt(incoming), fmt(worstIncome))
					clearTarget()
					return
				end
			end
		end
		fight.phase = "grab"
		fight.grabTries = 0
		fight.lastGrabAt = 0
		fight.lastFaceAt = 0
		fight.grabWaitStart = nil
		return
	end

	local root = zRoot(z)
	if not (root and root:IsA("BasePart")) then
		clearTarget()
		return
	end
	if cfg.fightFly then
		faceZombie(z, 4.0)
	elseif hrp then
		local d = (root.Position - hrp.Position).Magnitude
		if d > 9.5 then
			fight.status = "Too far away"
			fight.detail = "Enable Fly to zombies or walk closer"
			return
		end
	end

	local lockAt = tonumber(z:GetAttribute("LockAt")) or 0
	local tnow = serverNow()
	local left = lockAt - tnow

	if fight.guarding and tnow > fight.guardUntil then
		stopGuarding()
	end
	if not fight.guarding then
		if ATTACK_STATES[zstate] then
			if left <= 0.22 and left > -0.05 then
				modGuard(true)
				fight.guarding = true
				fight.guardUntil = lockAt + 0.3
				fight.status = "Guarding"
				fight.detail = "Parrying " .. zKind(z) .. "'s attack"
			elseif left > 0.42 then
				tryAttack(z, zstate, now)
			else
				fight.status = "Timing guard"
				fight.detail = "Holding for " .. zKind(z) .. "'s attack window"
			end
		else
			tryAttack(z, zstate, now)
		end
	end
	if now - (fight.targetAt or now) > 15 and fight.phase == "fight" then
		if fight.target then
			fight.skipUntil[fight.target] = now + 45
		end
		stopGuarding()
		fight.status = "Fight is taking too long"
		fight.detail = "Moving on to another zombie"
		clearTarget()
	end
end

startFight = function()
	if fight.running then
		return
	end
	cfg.fightEnabled = true
	fight.running = true
	fight.retreating = false
	fight.target = nil
	fight.phase = "idle"
	fight.guarding = false
	fight.status = "Starting Auto Fight"
	fight.detail = "Looking for a safe zombie"
	notify("Auto Fight", "Started - safe targets, parry, abilities and drag home", "swords", 4)
end

stopFight = function(silent)
	local wasRunning = fight.running or cfg.fightEnabled
	fight.running = false
	cfg.fightEnabled = false
	stopGuarding()
	if (fight.phase == "grab" or fight.phase == "deliver") and (tonumber(LocalPlayer:GetAttribute("DragCount")) or 0) > 0 then
		if Remotes and Remotes.LetGo then
			pcall(function()
				Remotes.LetGo:FireServer("drop")
			end)
		end
	end
	fight.phase = "idle"
	fight.target = nil
	fight.retreating = false
	fight.status = "Idle"
	fight.detail = "Auto Fight is off"
	if wasRunning and not silent then
		notify("Auto Fight", "Stopped", "swords", 3)
	end
end





local penTask = {
	running = false,
	status = "Idle",
	detail = "Auto Pen is off",
	lastSellAt = 0,
}

local function sellList(mine)
	local limit = tonumber(cfg.penSellLimit) or 25
	local sell = {}
	for _, m in ipairs(mine) do
		if zIncome(m) <= limit then
			sell[#sell + 1] = m
		end
	end
	return sell
end

local function myMoney()
	return tonumber(LocalPlayer:GetAttribute("Money")) or 0
end

local upgradeState = {
	lastCheck = 0,
	slotReadyAt = 0,
	skillReadyAt = 0,
	weaponReadyAt = 0,
	note = "Checking upgrades...",
}

local function nextSlotInfo()
	local slotsLevel = tonumber(LocalPlayer:GetAttribute("SlotsLevel")) or 0
	local price = nil
	if Economy and type(Economy.penPrice) == "function" then
		local ok, p = pcall(Economy.penPrice, slotsLevel)
		if ok then
			price = tonumber(p)
		end
	end
	if not price then
		return nil
	end
	return price, slotsLevel + 1
end

local function applyPenSlot()
	local price = nextSlotInfo()
	if not price or myMoney() < price or not (Remotes and Remotes.Pen) then
		return false
	end
	local ok = pcall(function()
		Remotes.Pen:FireServer("buySlot")
	end)
	if ok then
		notify("Upgrades", string.format("Bought a pen slot for $%s", fmt(price)), "arrow-up", 4)
		return true
	end
	return false
end

local function weaponTierIndex(id)
	if Economy and type(Economy.WEAPONS) == "table" then
		for i, w in ipairs(Economy.WEAPONS) do
			if type(w) == "table" and w.id == id then
				return i
			end
		end
	end
	return nil
end

local function skillBuyInfo(id)
	if not (Economy and type(Economy.weapon) == "function") then
		return nil
	end
	local okW, w = pcall(Economy.weapon, id)
	if not (okW and type(w) == "table" and type(w.skills) == "table") then
		return nil
	end
	local current = 0
	if type(Economy.skillsOf) == "function" then
		local okS, n = pcall(Economy.skillsOf, LocalPlayer, id)
		if okS and tonumber(n) then
			current = tonumber(n)
		end
	end
	local maxN = #w.skills
	if current >= maxN then
		return nil
	end
	local tier = weaponTierIndex(id) or 1
	local price = nil
	if type(Economy.skillPrice) == "function" then
		local okP, p = pcall(Economy.skillPrice, tier, current, maxN)
		if okP then
			price = tonumber(p)
		end
	end
	if not price then
		return nil
	end
	local nextSkill = w.skills[current + 1]
	local nextName = nextSkill and (nextSkill.name or nextSkill.id) or ("Skill " .. tostring(current + 1))
	return price, current + 1, maxN, nextName
end

local function bestOwnedWeaponId()
	local char = LocalPlayer.Character
	local bestId, bestScore = nil, -1
	local function consider(tool)
		local id = tool:GetAttribute("WeaponId")
		if type(id) == "string" then
			local s = toolScore(tool)
			if s > bestScore then
				bestScore = s
				bestId = id
			end
		end
	end
	if char then
		for _, t in ipairs(char:GetChildren()) do
			if t:IsA("Tool") then
				consider(t)
			end
		end
	end
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") then
				consider(t)
			end
		end
	end
	return bestId or equippedWeaponId()
end

local function applyWeaponSkill()
	local id = bestOwnedWeaponId()
	local price, nextIdx, maxN, nextName = skillBuyInfo(id)
	if not price or myMoney() < price or not (Remotes and Remotes.Shop) then
		return false
	end
	local okCall, res = pcall(function()
		return Remotes.Shop:InvokeServer("skill", id)
	end)
	if okCall and type(res) == "table" and res.ok == true then
		notify("Upgrades", string.format("Bought %s (%d/%d) for $%s", tostring(nextName), nextIdx, maxN, fmt(price)), "swords", 4)
		return true
	end
	return false
end

local function nextWeaponInfo()
	if not (Economy and type(Economy.WEAPONS) == "table") then
		return nil
	end
	local owned = {}
	local attr = tostring(LocalPlayer:GetAttribute("Weapons") or "")
	for part in string.gmatch(attr, "[^,]+") do
		owned[part] = true
	end
	local count = 0
	for i, w in ipairs(Economy.WEAPONS) do
		if type(w) == "table" and w.id and owned[w.id] then
			count = i
		end
	end
	local nextW = Economy.WEAPONS[count + 1]
	if not (nextW and nextW.id) then
		return nil
	end
	if nextW.early and not owned[nextW.id] then
		return nil
	end
	local price = nil
	if type(Economy.weaponPrice) == "function" then
		local okP, p = pcall(Economy.weaponPrice, count)
		if okP then
			price = tonumber(p)
		end
	end
	if not price then
		return nil
	end
	return nextW.id, nextW.name or nextW.id, price
end

local function applyWeaponBuy()
	local id, name, price = nextWeaponInfo()
	if not id or myMoney() < price or not (Remotes and Remotes.Shop) then
		return false
	end
	local okCall, res = pcall(function()
		return Remotes.Shop:InvokeServer("weapon", id)
	end)
	if okCall and type(res) == "table" and res.ok == true then
		notify("Upgrades", string.format("Bought %s for $%s", tostring(name), fmt(price)), "swords", 4)
		return true
	end
	return false
end

local function upgradeTick(now)
	if now - (upgradeState.lastCheck or 0) < 1.5 then
		return
	end
	upgradeState.lastCheck = now
	if cfg.autoBuySlots and now >= (upgradeState.slotReadyAt or 0) then
		if applyPenSlot() then
			upgradeState.slotReadyAt = now + 3
			return
		end
	end
	if cfg.autoBuySkills and now >= (upgradeState.skillReadyAt or 0) then
		if applyWeaponSkill() then
			upgradeState.skillReadyAt = now + 3
			return
		end
	end
	if cfg.autoBuyWeapons and now >= (upgradeState.weaponReadyAt or 0) then
		if applyWeaponBuy() then
			upgradeState.weaponReadyAt = now + 3
			return
		end
	end
end

penTick = function(now)
	if not cfg.penEnabled then
		if penTask.running then
			penTask.running = false
			penTask.status = "Idle"
			penTask.detail = "Auto Pen is off"
		end
		return
	end
	penTask.running = true
	local mine, penRoom, full, worst, worstIncome = penSummary()
	if cfg.penAutoSell and #mine > 0 and Remotes and Remotes.Pen then
		local sell = sellList(mine)
		if #sell > 0 then
			local soldNow, earned = 0, 0
			for i = 1, math.min(#sell, 3) do
				local m = sell[i]
				if m.Parent and zState(m) == "penned" and m:GetAttribute("PenOwner") == LocalPlayer.UserId then
					local inc = zIncome(m)
					local ok = pcall(function()
						Remotes.Pen:FireServer("handIn", m)
					end)
					if ok then
						soldNow += 1
						earned += inc
						task.wait(0.3)
					end
				end
			end
			if soldNow > 0 then
				sessionStats.sold += soldNow
				sessionStats.earned += earned
				penTask.status = "Sold " .. soldNow .. " zombie" .. (soldNow > 1 and "s" or "")
				penTask.detail = string.format("Freed $%s/s  |  Pen %d/%d", fmt(earned), math.max(0, #mine - soldNow), penRoom)
				return
			end
		end
	end
	penTask.status = "Pen " .. tostring(#mine) .. "/" .. tostring(penRoom) .. (full and " (full)" or "")
	penTask.detail = string.format("Worst penned $%s/s  |  Sell limit $%s/s  |  Sold %d  |  Penned %d", fmt(worstIncome), fmt(tonumber(cfg.penSellLimit) or 0), sessionStats.sold, sessionStats.penned)
end

startPen = function()
	if penTask.running then
		return
	end
	penTask.running = true
	cfg.penEnabled = true
	penTask.status = "Starting Auto Pen"
	penTask.detail = "Selling bad zombies and freeing pen room"
	notify("Auto Pen", "Started - selling bad penned zombies", "home", 4)
end

stopPen = function(silent)
	local wasRunning = penTask.running or cfg.penEnabled
	penTask.running = false
	cfg.penEnabled = false
	penTask.status = "Idle"
	penTask.detail = "Auto Pen is off"
	if wasRunning and not silent then
		notify("Auto Pen", "Stopped", "home", 3)
	end
end





local afkTask = {
	running = false,
	phase = "idle",
	phaseStart = 0,
	cycles = 0,
	status = "Idle",
	detail = "AFK loop is off",
}

startAfk = function()
	if afkTask.running then
		return
	end
	afkTask.running = true
	cfg.afkLoopEnabled = true
	afkTask.phase = "fight"
	afkTask.phaseStart = os.clock()
	afkTask.cycles = 0
	afkTask.status = "AFK loop running"
	afkTask.detail = "Fight, drag home, sell, repeat"
	if not cfg.fightEnabled then
		startFight()
		setToggleProgrammatic("fightEnabled", true)
	end
	if not cfg.penEnabled then
		startPen()
		setToggleProgrammatic("penEnabled", true)
	end
	notify("AFK Loop", "Started - fight, drag home, sell and repeat", "repeat", 5)
end

stopAfk = function(silent)
	if not afkTask.running and not cfg.afkLoopEnabled then
		return
	end
	afkTask.running = false
	cfg.afkLoopEnabled = false
	afkTask.phase = "idle"
	afkTask.status = "Idle"
	afkTask.detail = "AFK loop is off"
	if cfg.fightEnabled then
		stopFight(true)
		setToggleProgrammatic("fightEnabled", false)
	end
	if cfg.penEnabled then
		stopPen(true)
		setToggleProgrammatic("penEnabled", false)
	end
	if not silent then
		notify("AFK Loop", "Stopped", "repeat", 3)
	end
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
local heroSection = overviewTab:Section({ Title = "lunarium.space" })
heroSection:Paragraph({
	Title = "Drag a Zombie Home",
	Desc = "Zombie ESP with safe-zombie highlighting, Auto Fight (fly to safe zombies, parry with guard, use weapon abilities, critical finishers, drag KO'd zombies home), Pen & Sell (auto sell bad zombies, auto equip best weapon), heart auto-click for the death minigame and a full AFK loop.\nPress RightShift to open or close the menu.",
})
heroSection:Paragraph({
	Title = "Disclaimer",
	Desc = "Use at your own risk. Not responsible for bans. Educational purposes only.",
})
overviewStatusPara = heroSection:Paragraph({ Title = "Status", Desc = "Idle" })
overviewStatsPara = heroSection:Paragraph({ Title = "Stats", Desc = "Loading..." })
local quickSection = overviewTab:Section({ Title = "Quick actions" })
quickSection:Button({
	Title = "Start Full AFK Loop",
	Desc = "Fight safe zombies, drag them home, sell bad ones and repeat.",
	Icon = "repeat",
	Callback = function()
		startAfk()
		setToggleProgrammatic("afkLoopEnabled", true)
	end,
})
quickSection:Button({
	Title = "Stop everything",
	Desc = "Stops Auto Fight, Auto Pen and the AFK loop.",
	Icon = "square",
	Callback = function()
		stopAfk(true)
		setToggleProgrammatic("afkLoopEnabled", false)
	end,
})


local espTab = addTab({ Title = "Zombie ESP", Icon = "eye" })
local espSection = espTab:Section({
	Title = "Zombie ESP",
	Desc = "Highlights zombies with kind, level, income and distance. Green = safe (danger 1), yellow = medium, red = deadly.",
})
addToggle(espSection, "espEnabled", "Zombie ESP", "Highlights and labels for zombies in Workspace.Zombies", function(value)
	if not value then
		clearEsp()
	end
end)
addToggle(espSection, "espOnlySafe", "Safe zombies only", "Only show zombies at or below your Auto Fight danger limit")
addToggle(espSection, "espShowPenned", "Show penned zombies", "Also highlight zombies already inside pens")
addToggle(espSection, "espShowLevel", "Show level", "Zombie level in the label")
addToggle(espSection, "espShowIncome", "Show income", "Income per second in the label")
addToggle(espSection, "espShowDistance", "Show distance", "Distance from you in the label")
addSlider(espSection, "espMaxDistance", "Max distance", "Hide zombies further than this", 300, 5000, 100)
espInfo = espSection:Paragraph({ Title = "Info", Desc = "Tracked zombies: 0" })


local fightTab = addTab({ Title = "Auto Fight", Icon = "swords" })
local fightSection = fightTab:Section({
	Title = "Auto Fight",
	Desc = "Only fights zombies you can safely beat. Guards and parries incoming attacks, uses abilities, finishes open zombies, drags KO'd zombies home and retreats to heal when HP is low.",
})
addToggle(fightSection, "fightEnabled", "Auto Fight zombies", "Fly to safe zombies, parry, use abilities and drag them home", function(value)
	if value then
		startFight()
	else
		stopFight()
	end
end, true)
addToggle(fightSection, "fightFly", "Fly to zombies", "Teleport in front of the target instead of walking")
addToggle(fightSection, "fightUseAbilities", "Use weapon abilities", "Cast your equipped weapon's skills during fights")
addToggle(fightSection, "fightAutoDrag", "Drag KO zombies home", "Grab defeated zombies and carry them to your pen")
addToggle(fightSection, "fightSafeKindsOnly", "Only Walker and Runner", "Skip heavy and special zombies (Tank, Bruiser, Spewer, Jumper, Splitter, Trapper, SuperSense) so fights stay safe")
addToggle(fightSection, "fightCheckNeighbors", "Avoid deadly neighbours", "Skip targets that have deadly zombies close by")
addSlider(fightSection, "fightMaxDanger", "Max danger", "1 = safe (green) zombies only, 2 = medium, 3 = anything", 1, 3, 1)
addSlider(fightSection, "fightNeighborRadius", "Neighbour check radius", "How far around a target to look for deadly zombies", 10, 80, 5)
addSlider(fightSection, "fightRetreatPct", "Retreat below HP %", "Stop fighting and retreat to heal below this HP percentage", 20, 80, 5)
addSlider(fightSection, "fightResumePct", "Resume at HP %", "Resume fighting once HP reaches this percentage", 40, 95, 5)
addSlider(fightSection, "fightAbilityDelay", "Ability delay", "Minimum seconds between ability casts", 0.6, 4, 0.2)
fightSection:Button({
	Title = "Find target and fly once",
	Desc = "Pick the best safe zombie and teleport to it",
	Icon = "crosshair",
	Callback = function()
		local z = pickTarget()
		if not z then
			notify("Auto Fight", "No safe zombie found", "triangle-alert", 3)
			return
		end
		faceZombie(z, 4.0)
		notify("Auto Fight", "Flying to " .. zKind(z), "crosshair", 3)
	end,
})
fightStatusPara = fightSection:Paragraph({ Title = "Status", Desc = "Idle" })
fightStatsPara = fightSection:Paragraph({ Title = "Progress", Desc = "HP: 0%" })


local penTab = addTab({ Title = "Pen & Sell", Icon = "home" })
local penSection = penTab:Section({
	Title = "Pen & Sell",
	Desc = "Sells low income penned zombies, frees pen slots when the pen is full and keeps your best weapon equipped.",
})
addToggle(penSection, "penEnabled", "Auto Pen & Sell", "Sell bad penned zombies and free room when the pen is full", function(value)
	if value then
		startPen()
	else
		stopPen()
	end
end, true)
addToggle(penSection, "penAutoSell", "Sell bad penned zombies", "Sell penned zombies with income at or below the sell limit")
addToggle(penSection, "penReplaceWorse", "Replace worse zombies", "When the pen is full, sell the lowest income penned zombie if the new one is better")
addToggle(penSection, "penEquipBest", "Auto equip best weapon", "Equip your strongest owned weapon before fighting")
addSlider(penSection, "penSellLimit", "Sell income limit", "Sell penned zombies with $/s at or below this", 0, 5000, 5)
penSection:Button({
	Title = "Sell bad zombies now",
	Desc = "One pass of selling low income penned zombies",
	Icon = "trash-2",
	Callback = function()
		local mine = pennedMine()
		local sell = sellList(mine)
		local soldNow, earned = 0, 0
		if Remotes and Remotes.Pen then
			for i = 1, math.min(#sell, 6) do
				local m = sell[i]
				local inc = zIncome(m)
				local ok = pcall(function()
					Remotes.Pen:FireServer("handIn", m)
				end)
				if ok then
					soldNow += 1
					earned += inc
					task.wait(0.3)
				end
			end
		end
		sessionStats.sold += soldNow
		sessionStats.earned += earned
		notify("Pen", string.format("Sold %d zombies ($%s/s freed)", soldNow, fmt(earned)), "trash-2", 4)
	end,
})
penSection:Button({
	Title = "Set pen spot to my position",
	Desc = "Save where your pen is for dragging zombies home",
	Icon = "map-pin",
	Callback = function()
		local _, _, hrp = getChar()
		if not hrp then
			return
		end
		penSpotOverride = hrp.Position + hrp.CFrame.LookVector * 8
		penSpotCache = penSpotOverride
		penSpotCacheAt = os.clock()
		notify("Pen", "Pen spot saved", "map-pin", 3)
	end,
})
penSection:Button({
	Title = "Clear saved pen spot",
	Desc = "Go back to automatic pen detection",
	Icon = "rotate-ccw",
	Callback = function()
		penSpotOverride = nil
		penSpotCache = nil
		notify("Pen", "Pen spot detection set to automatic", "rotate-ccw", 3)
	end,
})
penStatusPara = penSection:Paragraph({ Title = "Status", Desc = "Idle" })
penStatsPara = penSection:Paragraph({ Title = "Penned", Desc = "Penned: 0" })


local moneySection = penTab:Section({
	Title = "Money & Upgrades",
	Desc = "Collects your accumulated income from the base coin pad and spends money on permanent upgrades automatically.",
})
addToggle(moneySection, "autoCollect", "Auto collect money", "Teleport to your base coin pad to collect accumulated income")
addSlider(moneySection, "collectEverySeconds", "Collect every", "Seconds between money collection trips", 5, 120, 5)
addToggle(moneySection, "autoBuySlots", "Auto buy pen slots", "Buy the next pen slot when you can afford it (more penned zombies = more money per second)")
addToggle(moneySection, "autoBuySkills", "Auto buy weapon skills", "Buy the next skill tier for your best weapon when affordable")
addToggle(moneySection, "autoBuyWeapons", "Auto buy next weapon", "Buy the next money weapon (Dagger, Greatsword) when affordable")
upgradeInfo = moneySection:Paragraph({ Title = "Next upgrade", Desc = "Checking..." })


local afkTab = addTab({ Title = "AFK Loop", Icon = "repeat" })
local afkSection = afkTab:Section({
	Title = "AFK Loop",
	Desc = "Fights safe zombies, drags them home, sells the bad ones and repeats. Heart auto-click keeps you alive if you get knocked.",
})
addToggle(afkSection, "afkLoopEnabled", "Full AFK Loop", "Fight, drag home, sell and repeat", function(value)
	if value then
		startAfk()
	else
		stopAfk()
	end
end, true)
addSlider(afkSection, "afkFightSeconds", "Fight phase", "Seconds of fighting per cycle", 20, 300, 5)
addSlider(afkSection, "afkSellSeconds", "Sell phase", "Seconds of selling per cycle", 3, 30, 1)
afkStatusPara = afkSection:Paragraph({ Title = "Status", Desc = "Idle" })
afkPhasePara = afkSection:Paragraph({ Title = "Phase", Desc = "Phase: idle  |  Cycles: 0" })


local settingsTab = addTab({ Title = "Settings", Icon = "settings" })
local settingsSection = settingsTab:Section({ Title = "Settings", Desc = "Safety, notifications and saved config." })
addToggle(settingsSection, "autoHearts", "Heart auto-click", "Automatically click hearts in the knocked death minigame to revive")
addToggle(settingsSection, "farmNotify", "Notifications", "Show Lunarium notifications")
configInfo = settingsSection:Paragraph({ Title = "Config", Desc = "Auto-save: loading..." })
settingsSection:Button({
	Title = "Save config now",
	Desc = "Write the current settings to disk",
	Icon = "save",
	Callback = function()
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
	cfg.fightMaxDanger = math.clamp(math.floor((tonumber(cfg.fightMaxDanger) or 1) + 0.5), 1, 3)
	cfg.fightNeighborRadius = math.clamp(tonumber(cfg.fightNeighborRadius) or 45, 10, 80)
	cfg.fightRetreatPct = math.clamp(tonumber(cfg.fightRetreatPct) or 50, 20, 80)
	cfg.fightResumePct = math.clamp(tonumber(cfg.fightResumePct) or 80, 40, 95)
	if cfg.fightResumePct <= cfg.fightRetreatPct then
		cfg.fightResumePct = math.min(95, cfg.fightRetreatPct + 10)
	end
	cfg.fightAbilityDelay = math.clamp(tonumber(cfg.fightAbilityDelay) or 1.2, 0.6, 4)
	cfg.penSellLimit = math.clamp(tonumber(cfg.penSellLimit) or 25, 0, 5000)
	cfg.afkFightSeconds = math.clamp(tonumber(cfg.afkFightSeconds) or 90, 20, 300)
	cfg.afkSellSeconds = math.clamp(tonumber(cfg.afkSellSeconds) or 8, 3, 30)
	cfg.espMaxDistance = math.clamp(tonumber(cfg.espMaxDistance) or 2500, 300, 5000)
	cfg.collectEverySeconds = math.clamp(tonumber(cfg.collectEverySeconds) or 20, 5, 120)
	for _, flag in ipairs({ "fightMaxDanger", "fightNeighborRadius", "fightRetreatPct", "fightResumePct", "fightAbilityDelay", "penSellLimit", "afkFightSeconds", "afkSellSeconds", "espMaxDistance", "collectEverySeconds" }) do
		local info = elements[flag]
		if info and readElementValue(info) ~= cfg[flag] then
			setSliderProgrammatic(flag, cfg[flag])
		end
	end
end

local function applyRuntimeFromConfig()
	if not fight.running and cfg.fightEnabled then
		cfg.fightEnabled = false
		setToggleProgrammatic("fightEnabled", false)
	end
	if not penTask.running and cfg.penEnabled then
		cfg.penEnabled = false
		setToggleProgrammatic("penEnabled", false)
	end
	if not afkTask.running and cfg.afkLoopEnabled then
		cfg.afkLoopEnabled = false
		setToggleProgrammatic("afkLoopEnabled", false)
	end
	if not cfg.espEnabled then
		clearEsp()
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
	notify("Config loaded", "Saved settings were applied.", "folder-open", 3)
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
	end
	configLoading = false
	applyRuntimeFromConfig()
	if configObj then
		log("Config ready:", tostring(configObj.Path))
	end
end)





task.spawn(function()
	while running do
		local ok, err = pcall(function()
			local now = os.clock()
			heartTick()

			if afkTask.running then
				local elapsed = now - (afkTask.phaseStart or now)
				if afkTask.phase == "fight" then
					afkTask.status = "AFK: fighting"
					afkTask.detail = string.format("%s  |  next sell phase in %.0fs", tostring(fight.status), math.max(0, (tonumber(cfg.afkFightSeconds) or 90) - elapsed))
					if elapsed >= (tonumber(cfg.afkFightSeconds) or 90) then
						afkTask.phase = "sell"
						afkTask.phaseStart = now
					end
				elseif afkTask.phase == "sell" then
					afkTask.status = "AFK: selling"
					afkTask.detail = string.format("%s  |  next fight phase in %.0fs", tostring(penTask.status), math.max(0, (tonumber(cfg.afkSellSeconds) or 8) - elapsed))
					if elapsed >= (tonumber(cfg.afkSellSeconds) or 8) and fight.phase ~= "deliver" and fight.phase ~= "grab" then
						afkTask.phase = "fight"
						afkTask.phaseStart = now
						afkTask.cycles += 1
					end
				end
			end

			local fightingNow = cfg.fightEnabled and (not afkTask.running or afkTask.phase == "fight" or fight.phase == "grab" or fight.phase == "deliver")
			if fightingNow then
				fightTick(now)
			else
				if fight.guarding then
					stopGuarding()
				end
				if not cfg.fightEnabled then
					fight.running = false
					fight.status = "Idle"
					fight.detail = "Auto Fight is off"
				end
				if cfg.autoCollect and getChar() and LocalPlayer:GetAttribute("Knocked") == nil then
					local idleOk = fight.phase ~= "grab" and fight.phase ~= "deliver"
					collectTick(now, idleOk)
				end
			end
		end)
		if not ok then
			log("loop error:", err)
		end
		task.wait(0.03)
	end
end)

task.spawn(function()
	while running do
		local ok, err = pcall(function()
			local now = os.clock()
			if cfg.espEnabled and now - esp.lastUpdate >= 0.25 then
				esp.lastUpdate = now
				espUpdate()
			elseif not cfg.espEnabled and next(esp.highlights) ~= nil then
				clearEsp()
			end
		end)
		if not ok then
			log("esp error:", err)
		end
		task.wait(0.05)
	end
end)

task.spawn(function()
	while running do
		local ok, err = pcall(function()
			local now = os.clock()
			penTick(now)
			upgradeTick(now)
		end)
		if not ok then
			log("pen error:", err)
		end
		task.wait(0.55)
	end
end)

task.spawn(function()
	while running do
		local ok, err = xpcall(function()
			if LocalPlayer:GetAttribute("AtBase") == true and not savedBasePos then
				local _, _, hrp = getChar()
				if hrp then
					savedBasePos = hrp.Position
				end
			end
			local money = tonumber(LocalPlayer:GetAttribute("Money")) or 0
			local income = tonumber(LocalPlayer:GetAttribute("Income")) or 0
			local lvl = myLevel()
			local kills = 0
			local ls = LocalPlayer:FindFirstChild("leaderstats")
			local k = ls and ls:FindFirstChild("Kills")
			if k then
				kills = tonumber(k.Value) or 0
			end
			local penCount = tonumber(LocalPlayer:GetAttribute("PenCount")) or 0
			local zombies = 0
			local folder = zombieFolder()
			if folder then
				for _, m in ipairs(folder:GetChildren()) do
					if m:IsA("Model") then
						zombies += 1
					end
				end
			end
			local hp, hpmax = getHP()
			local function setDesc(para, text)
				if not para then
					return
				end
				if type(text) ~= "string" then
					text = tostring(text)
				end
				local okS, errS = pcall(function()
					para:SetDesc(text)
				end)
				if not okS then
					log("setDesc failed:", errS, "|", string.sub(text, 1, 160))
				end
			end
			if overviewStatusPara then
				if afkTask.running then
					setDesc(overviewStatusPara, string.format("AFK Loop: %s - %s", tostring(afkTask.status), tostring(afkTask.detail)))
				elseif fight.running and cfg.fightEnabled then
					setDesc(overviewStatusPara, string.format("Auto Fight: %s - %s", tostring(fight.status), tostring(fight.detail)))
				elseif penTask.running and cfg.penEnabled then
					setDesc(overviewStatusPara, string.format("Auto Pen: %s - %s", tostring(penTask.status), tostring(penTask.detail)))
				elseif cfg.autoCollect and os.clock() < (collectState.untilAt or 0) then
					setDesc(overviewStatusPara, "Collecting money at the base coin pad...")
				else
					setDesc(overviewStatusPara, "Idle - start Auto Fight, Auto Pen or the Full AFK Loop.")
				end
			end
			if overviewStatsPara then
				setDesc(overviewStatsPara, string.format("Money $%s  |  Income $%s/s  |  Level %s  |  Kills %s  |  Penned %d  |  Zombies %d  |  Session: %d penned, %d sold, %d abilities", fmt(money), fmt(income), fmt(lvl), fmt(kills), penCount, zombies, sessionStats.penned, sessionStats.sold, sessionStats.abilities))
			end
			if espInfo then
				setDesc(espInfo, string.format("Tracked zombies: %d  |  Zombies in world: %d", esp.count, zombies))
			end
			if fightStatusPara then
				setDesc(fightStatusPara, string.format("%s - %s", tostring(fight.status), tostring(fight.detail)))
			end
			if fightStatsPara then
				setDesc(fightStatsPara, string.format("HP %d/%d (%d%%)  |  Target: %s  |  Max danger: %d  |  Abilities cast: %d", math.floor(hp), math.floor(hpmax), math.floor((hp / hpmax) * 100 + 0.5), fight.target and zKind(fight.target) or "none", math.clamp(tonumber(cfg.fightMaxDanger) or 1, 1, 3), sessionStats.abilities))
			end
			if penStatusPara then
				setDesc(penStatusPara, string.format("%s - %s", tostring(penTask.status), tostring(penTask.detail)))
			end
			if penStatsPara then
				local mine, room, full, worst, worstIncome = penSummary()
				setDesc(penStatsPara, string.format("Penned %d/%d%s  |  Worst penned $%s/s  |  Sold %d  |  Freed $%s/s  |  Sell limit $%s/s", #mine, room, full and " (FULL)" or "", fmt(worstIncome), sessionStats.sold, fmt(sessionStats.earned), fmt(tonumber(cfg.penSellLimit) or 0)))
			end
			if afkStatusPara then
				setDesc(afkStatusPara, string.format("%s - %s", tostring(afkTask.status), tostring(afkTask.detail)))
			end
			if afkPhasePara then
				setDesc(afkPhasePara, string.format("Phase: %s  |  Cycles: %d", tostring(afkTask.phase), afkTask.cycles or 0))
			end
			if upgradeInfo then
				local parts = {}
				parts[#parts + 1] = "Money $" .. fmt(money)
				local slotPrice = nextSlotInfo()
				if slotPrice then
					parts[#parts + 1] = "Next slot $" .. fmt(slotPrice)
				else
					parts[#parts + 1] = "Pen slots maxed"
				end
				local wid = bestOwnedWeaponId()
				local skillPrice, skillIdx, skillMax, skillName = skillBuyInfo(wid)
				if skillPrice then
					parts[#parts + 1] = string.format("Next %s skill %s: $%s", tostring(skillName), tostring(skillIdx), fmt(skillPrice))
				else
					parts[#parts + 1] = tostring(wid) .. " skills maxed"
				end
				local wId, wName, wPrice = nextWeaponInfo()
				if wId then
					parts[#parts + 1] = string.format("Next weapon %s: $%s", tostring(wName), fmt(wPrice))
				end
				setDesc(upgradeInfo, table.concat(parts, "  |  "))
			end
		end)
		if not ok then
			log("ui error:", err)
		end
		task.wait(0.3) 
	end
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
	pcall(function()
		stopAfk(true)
	end)
	pcall(function()
		stopFight(true)
	end)
	pcall(function()
		stopPen(true)
	end)
	pcall(clearEsp)
	pcall(function()
		if RunService and type(RunService.UnbindFromRenderStep) == "function" then
			RunService:UnbindFromRenderStep("LunariumDzbCam")
		end
	end)
	local win = Window
	Window = nil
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

api.StartFight = function()
	startFight()
	setToggleProgrammatic("fightEnabled", true)
end
api.StopFight = function()
	stopFight()
	setToggleProgrammatic("fightEnabled", false)
end
api.StartPen = function()
	startPen()
	setToggleProgrammatic("penEnabled", true)
end
api.StopPen = function()
	stopPen()
	setToggleProgrammatic("penEnabled", false)
end
api.StartAFK = function()
	startAfk()
	setToggleProgrammatic("afkLoopEnabled", true)
end
api.StopAFK = function()
	stopAfk()
	setToggleProgrammatic("afkLoopEnabled", false)
end
api.Zombies = function()
	local folder = zombieFolder()
	local out = {}
	if not folder then
		return out
	end
	for _, model in ipairs(folder:GetChildren()) do
		if model:IsA("Model") then
			local step = zDanger(model)
			local root = zRoot(model)
			out[#out + 1] = {
				model = model,
				kind = zKind(model),
				level = zLevel(model),
				income = zIncome(model),
				state = zState(model),
				danger = step,
				position = root and root.Position or nil,
			}
		end
	end
	return out
end
api.Config = cfg
api.Fight = fight
api.Pen = penTask
api.AFK = afkTask
api.State = { fight = fight, pen = penTask, afk = afkTask, weapon = weapon, heart = heartState, session = sessionStats }
api.Refresh = function()
	espUpdate()
end
api.Button = true
api.Version = "1.0.0"
genv[SCRIPT_KEY] = api

log("Loaded. Press RightShift to toggle the menu; Unload is in Settings.")
