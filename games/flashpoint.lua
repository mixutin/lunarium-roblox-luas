local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Workspace = workspace
local LocalPlayer = Players.LocalPlayer
local genv = (type(getgenv) == "function" and getgenv()) or _G

local SCRIPT_NAME = "lunarium.space"
local SCRIPT_KEY = "LunariumSpace"
local WINDUI_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/main.lua"
local CONFIG_NAME = "flashpoint"
local GAME_NAME = "Flashpoint"
local MAX_STEPS = 50
local REBIRTH_LEVEL = 100
local ABILITY_TIERS = 3
local ABILITY_ORDER = {
	{ name = "LightningThrow", currency = "Skillpoints", costs = { 6, 8, 12 } },
	{ name = "ArmTornado", currency = "Skillpoints", costs = { 6, 8, 12 } },
	{ name = "FlashBurst", currency = "RebirthTokens", costs = { 5, 5, 10 } },
}
local UPGRADE_ORDER = { "Health", "Damage", "Speed", "Boost Duration", "Boost Speed", "Flashtime Speed" }
local UPGRADE_FLAGS = {
	Health = "upHealth",
	Damage = "upDamage",
	Speed = "upSpeed",
	["Boost Duration"] = "upBoostDuration",
	["Boost Speed"] = "upBoostSpeed",
	["Flashtime Speed"] = "upFlashtime",
}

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
	events = nil,
	buyUpgrade = nil,
	claimQuests = nil,
	redeemDaily = nil,
	punchRemote = nil,
	rebirthRemote = nil,
	cooldowns = nil,
	skillTokens = nil,
	flashtime = nil,
}

local function ensureGameLib()
	local pd = LocalPlayer:FindFirstChild("PlayerData")
	if not pd then
		return
	end
	if not GameLib.events then
		GameLib.events = ReplicatedStorage:FindFirstChild("Events")
	end
	local events = GameLib.events
	if events then
		if not GameLib.buyUpgrade then
			GameLib.buyUpgrade = events:FindFirstChild("BuyUpgrade")
		end
		if not GameLib.claimQuests then
			GameLib.claimQuests = events:FindFirstChild("ClaimQuestRewards")
		end
		if not GameLib.redeemDaily then
			GameLib.redeemDaily = events:FindFirstChild("RedeemDailyReward")
		end
		if not GameLib.punchRemote then
			GameLib.punchRemote = events:FindFirstChild("Glimmer;Cedar")
		end
		if not GameLib.rebirthRemote then
			GameLib.rebirthRemote = events:FindFirstChild("QuillZe:phyr")
		end
	end
	if not GameLib.cooldowns then
		GameLib.cooldowns = ReplicatedStorage:FindFirstChild("CooldownsFolder")
	end
	if not GameLib.skillTokens then
		local shared = ReplicatedStorage:FindFirstChild("Shared")
		local util = shared and shared:FindFirstChild("Util")
		local st = util and safeRequire(util:FindFirstChild("SkillTokens"))
		if type(st) == "table" then
			GameLib.skillTokens = st
		end
	end
	if not GameLib.flashtime then
		local shared = ReplicatedStorage:FindFirstChild("Shared")
		local settings = shared and shared:FindFirstChild("Settings")
		local ft = settings and safeRequire(settings:FindFirstChild("FlashtimeUpgrade"))
		if type(ft) == "table" then
			GameLib.flashtime = ft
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

	
	farmKillNpcs = true,
	farmKillDelay = 0.3,
	farmClaimQuests = true,
	farmDailyReward = true,

	
	autoSpendPoints = true,
	autoSpendRebirth = true,
	autoAbilities = true,
	autoRebirth = true,
	upHealth = true,
	upDamage = true,
	upSpeed = true,
	upBoostDuration = true,
	upBoostSpeed = true,
	upFlashtime = true,

	
	autoFarm = false,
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
local farmStatusPara, farmInfoPara
local upgradeStatusPara, rebirthStatusPara, abilityStatusPara, rebirthActionPara
local setToggleProgrammatic, setSliderProgrammatic
local farmTick, upgradeTick
local scheduleSave, saveConfigNow, reloadConfigFromDisk, resetConfigDefaults

local runtime = {
	farmStatus = "Idle",
	upgradeMsg = "",
	counted = setmetatable({}, { __mode = "k" }),
	lastUpgradeAt = 0,
	lastRebirthSpendAt = 0,
	lastAbilityTryAt = 0,
	abilityPending = nil,
	abilityFailed = {},
	abilityUpgrades = 0,
	lastRebirthTryAt = 0,
	rebirthsDone = 0,
	rebirthPending = nil,
	rebirthCapped = {},
	lastRebirths = nil,
	lastKillAt = 0,
	lastNpcTeleportAt = 0,
	lastClaimAt = 0,
	lastDailyAt = 0,
	lastClaimName = nil,
	lastKillType = nil,
	lastUpgradeName = nil,
	lastRebirthName = nil,
	kills = 0,
	punches = 0,
	questsClaimed = 0,
	tokensSpent = 0,
	rebirthTokensSpent = 0,
	lastDailyStreak = nil,
	dailyRedeemed = 0,
	lastLibTry = 0,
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

local function getPlayerData()
	ensureGameLib()
	return LocalPlayer:FindFirstChild("PlayerData")
end

local function getUpgradeFolder(name)
	local pd = LocalPlayer:FindFirstChild("PlayerData")
	if not pd then
		return nil
	end
	return pd:FindFirstChild(name)
end

local function getRatio()
	if GameLib.skillTokens and type(GameLib.skillTokens.For) == "function" then
		local ok, res = pcall(function()
			return GameLib.skillTokens.For(LocalPlayer):Ratio()
		end)
		if ok and type(res) == "number" and res > 0 then
			return res
		end
	end
	local pd = LocalPlayer:FindFirstChild("PlayerData")
	local settings = pd and pd:FindFirstChild("Settings")
	local grouped = settings and settings:FindFirstChild("GroupedSkillPoints")
	if grouped and grouped.Value == true then
		return 3
	end
	return 1
end

local function getRebirthCap(name, folder)
	if name == "Flashtime Speed" and GameLib.flashtime and type(GameLib.flashtime.MaxTokens) == "function" then
		local ok, cap = pcall(GameLib.flashtime.MaxTokens)
		if ok and type(cap) == "number" and cap > 0 then
			return cap
		end
	end
	return MAX_STEPS
end

local function formatUpgradeValue(name, level)
	level = tonumber(level) or 0
	if name == "Health" then
		return string.format("%d HP", math.floor(100 + 900 * level / 50))
	elseif name == "Damage" then
		return string.format("%.2fx", 1 + 3 * level / 50)
	elseif name == "Speed" then
		return string.format("%d SPS", math.floor(200 + 800 * level / 50))
	elseif name == "Boost Duration" then
		return string.format("%d", math.floor(500 + 1500 * level / 50))
	elseif name == "Boost Speed" then
		return string.format("%d SPS", math.floor(200 + 800 * level / 50))
	elseif name == "Flashtime Speed" then
		if GameLib.flashtime and type(GameLib.flashtime.Speed) == "function" then
			local ok, sp = pcall(GameLib.flashtime.Speed, level)
			if ok and type(sp) == "number" then
				return string.format("%.3fs", sp)
			end
		end
		return tostring(level)
	end
	return tostring(level)
end





upgradeTick = function(now)
	local pd = LocalPlayer:FindFirstChild("PlayerData")
	if not (pd and pd:FindFirstChild("Currency") and pd:FindFirstChild("Upgrades")) then
		return
	end
	local currency = pd.Currency
	local ratio = getRatio()

	
	local rebirths = tonumber(currency:FindFirstChild("Rebirths") and currency.Rebirths.Value) or 0
	if runtime.lastRebirths == nil then
		runtime.lastRebirths = rebirths
	elseif rebirths ~= runtime.lastRebirths then
		runtime.lastRebirths = rebirths
		runtime.rebirthCapped = {}
		runtime.rebirthPending = nil
	end

	
	if runtime.abilityPending and now - runtime.abilityPending.at > 1.0 then
		local pending = runtime.abilityPending
		runtime.abilityPending = nil
		local ab = pd:FindFirstChild("Abilities")
		local val = ab and ab:FindFirstChild(pending.name)
		local after = val and tonumber(val.Value) or 0
		if after > pending.before then
			runtime.abilityUpgrades += 1
			runtime.abilityLast = pending.name
			notify("Abilities", tostring(pending.name) .. " upgraded to Tier " .. tostring(after), "zap", 4)
		else
			runtime.abilityFailed[pending.name] = now + 10
		end
	end
	if cfg.autoAbilities and GameLib.buyUpgrade and not runtime.abilityPending and now - (runtime.lastAbilityTryAt or 0) >= 0.6 then
		local ab = pd:FindFirstChild("Abilities")
		if ab then
			for _, def in ipairs(ABILITY_ORDER) do
				local val = ab:FindFirstChild(def.name)
				if val then
					local tier = tonumber(val.Value) or 0
					if tier < ABILITY_TIERS and not (runtime.abilityFailed[def.name] and now < runtime.abilityFailed[def.name]) then
						local cost = def.costs[tier + 1] or 999
						local canPay
						if def.currency == "RebirthTokens" then
							canPay = (tonumber(currency:FindFirstChild("RebirthTokens") and currency.RebirthTokens.Value) or 0) >= cost
						else
							
							local sp = tonumber(currency:FindFirstChild("Skillpoints") and currency.Skillpoints.Value) or 0
							canPay = sp >= cost
						end
						if canPay then
							runtime.lastAbilityTryAt = now
							runtime.abilityPending = { name = def.name, before = tier, at = now }
							pcall(function()
								GameLib.buyUpgrade:FireServer("Ability", def.name)
							end)
							break
						end
					end
				end
			end
		end
	end

	
	if cfg.autoRebirth and GameLib.rebirthRemote and now - (runtime.lastRebirthTryAt or 0) >= 2 then
		local level = tonumber(currency:FindFirstChild("Level") and currency.Level.Value) or 0
		if level >= REBIRTH_LEVEL then
			local onCooldown = false
			local cd = GameLib.cooldowns or ReplicatedStorage:FindFirstChild("CooldownsFolder")
			if cd then
				local uid = tostring(LocalPlayer.UserId)
				for _, entry in ipairs(cd:GetChildren()) do
					if entry:IsA("StringValue") and entry.Name == uid and entry.Value == "Rebirth" then
						onCooldown = true
						break
					end
				end
			end
			if not onCooldown then
				runtime.lastRebirthTryAt = now
				local before = rebirths
				pcall(function()
					GameLib.rebirthRemote:FireServer()
				end)
				task.delay(1.5, function()
					local pd2 = LocalPlayer:FindFirstChild("PlayerData")
					local cu = pd2 and pd2:FindFirstChild("Currency")
					local after = cu and tonumber(cu:FindFirstChild("Rebirths") and cu.Rebirths.Value) or before
					if after > before then
						runtime.rebirthsDone += 1
						notify("Rebirth", "Rebirthed! You are now rebirth " .. tostring(after) .. " - spending your rebirth tokens", "sparkles", 5)
					end
				end)
			end
		end
	end

	
	if cfg.autoSpendPoints and GameLib.buyUpgrade and now - (runtime.lastUpgradeAt or 0) >= 0.22 then
		local sp = tonumber(currency:FindFirstChild("Skillpoints") and currency.Skillpoints.Value) or 0
		local tokens = math.floor(sp / ratio)
		if tokens > 0 then
			local folder = pd.Upgrades
			local bestName, bestLevel
			for _, name in ipairs(UPGRADE_ORDER) do
				local flag = UPGRADE_FLAGS[name]
				local val = folder:FindFirstChild(name)
				if val and cfg[flag] ~= false then
					local level = tonumber(val.Value) or 0
					if level < MAX_STEPS and (not bestLevel or level < bestLevel) then
						bestName, bestLevel = name, level
					end
				end
			end
			if bestName then
				runtime.lastUpgradeAt = now
				local ok = pcall(function()
					GameLib.buyUpgrade:FireServer("Upgrade", bestName, 1)
				end)
				if ok then
					runtime.tokensSpent += 1
					runtime.lastUpgradeName = bestName
				end
			end
		end
	end

	
	
	if runtime.rebirthPending and now - runtime.rebirthPending.at > 0.9 then
		local pending = runtime.rebirthPending
		runtime.rebirthPending = nil
		local rf = getUpgradeFolder("RebirthUpgrades")
		local val = rf and rf:FindFirstChild(pending.name)
		local after = val and tonumber(val.Value) or 0
		if after > pending.before then
			runtime.rebirthTokensSpent += 1
			runtime.lastRebirthName = pending.name
		else
			runtime.rebirthCapped[pending.name] = true
		end
	end
	if cfg.autoSpendRebirth and GameLib.buyUpgrade and not runtime.rebirthPending and now - (runtime.lastRebirthSpendAt or 0) >= 0.28 then
		local rt = tonumber(currency:FindFirstChild("RebirthTokens") and currency.RebirthTokens.Value) or 0
		local folder = pd:FindFirstChild("RebirthUpgrades")
		if rt > 0 and folder then
			local bestName, bestLevel
			for _, name in ipairs(UPGRADE_ORDER) do
				local flag = UPGRADE_FLAGS[name]
				local val = folder:FindFirstChild(name)
				if val and cfg[flag] ~= false and not runtime.rebirthCapped[name] then
					local level = tonumber(val.Value) or 0
					local cap = getRebirthCap(name, folder)
					if level < cap and (not bestLevel or level < bestLevel) then
						bestName, bestLevel = name, level
					end
				end
			end
			if bestName then
				runtime.lastRebirthSpendAt = now
				runtime.rebirthPending = { name = bestName, before = bestLevel or 0, at = now }
				pcall(function()
					GameLib.buyUpgrade:FireServer("RebirthUpgrade", bestName, 1)
				end)
			end
		end
	end
end





local function getMissionNpcs()
	local list = {}
	local folder = Workspace:FindFirstChild("NPCs")
	if not folder then
		return list
	end
	for _, m in ipairs(folder:GetChildren()) do
		if m:IsA("Model") and m:GetAttribute("Dead") ~= true then
			local hum = m:FindFirstChildOfClass("Humanoid")
			local root = m:FindFirstChild("HumanoidRootPart")
			if hum and hum.Health > 0 and root and root:IsA("BasePart") then
				list[#list + 1] = {
					model = m,
					hum = hum,
					root = root,
					npcType = tostring(m:GetAttribute("NPCClass") or m:GetAttribute("NPCType") or m.Name),
					serverSided = m:GetAttribute("ServerSided") == true,
				}
			end
		end
	end
	return list
end

local function parseQuestSnapshot()
	local pd = LocalPlayer:FindFirstChild("PlayerData")
	local snap = pd and pd:FindFirstChild("QuestsSnapshot")
	if not (snap and type(snap.Value) == "string" and #snap.Value > 2) then
		return nil
	end
	local ok, data = pcall(function()
		return HttpService:JSONDecode(snap.Value)
	end)
	if ok and type(data) == "table" then
		return data
	end
	return nil
end

local function tryClaimQuests()
	if not GameLib.claimQuests then
		return nil
	end
	local data = parseQuestSnapshot()
	if not data then
		return nil
	end
	for _, cat in ipairs({ "Daily", "Weekly" }) do
		local list = data[cat]
		if type(list) == "table" then
			for i, q in ipairs(list) do
				if type(q) == "table" and q.Claimed ~= true and q.Permanent ~= true
					and type(q.Progress) == "number" and type(q.Goal) == "number"
					and q.Progress >= q.Goal then
					local ok = pcall(function()
						GameLib.claimQuests:FireServer(cat, i)
					end)
					if ok then
						return tostring(q.Title or (cat .. " #" .. i))
					end
				end
			end
		end
	end
	return nil
end

farmTick = function(now)
	if not cfg.autoFarm then
		if runtime.farmStatus ~= "Idle" then
			runtime.farmStatus = "Idle"
		end
		return
	end
	ensureGameLib()
	local char, hum, hrp = getCharacter()
	if not (char and hum and hrp) then
		runtime.farmStatus = "Waiting for your character..."
		return
	end
	if hum.Health <= 0 then
		runtime.farmStatus = "You are dead - waiting to respawn..."
		return
	end

	
	if cfg.farmKillNpcs then
		local npcs = getMissionNpcs()
		if #npcs > 0 then
			local best, bestDist
			for _, npc in ipairs(npcs) do
				local d = (npc.root.Position - hrp.Position).Magnitude
				if not bestDist or d < bestDist then
					best, bestDist = npc, d
				end
			end
			local delay = math.clamp(tonumber(cfg.farmKillDelay) or 0.3, 0.1, 1)
			if best then
				if bestDist > 6.5 then
					if now - (runtime.lastNpcTeleportAt or 0) >= 0.22 then
						runtime.lastNpcTeleportAt = now
						teleportBeside(best.root.Position, 3.5)
					end
					runtime.farmStatus = string.format("Going to %s (%d HP)", best.npcType, math.floor(best.hum.Health))
				elseif now - (runtime.lastKillAt or 0) >= delay then
					runtime.lastKillAt = now
					local npcType = best.npcType
					local target = best.model
					if best.serverSided and GameLib.punchRemote then
						
						
						local okPunch = pcall(function()
							GameLib.punchRemote:FireServer({ Action = "Punch", Target = target })
						end)
						if okPunch then
							runtime.punches += 1
							runtime.lastKillType = npcType
						end
						runtime.farmStatus = string.format("Punching %s (%d HP)", npcType, math.floor(best.hum.Health))
						task.delay(0.35, function()
							local h = target and target.Parent and target:FindFirstChildOfClass("Humanoid")
							if (not h or h.Health <= 0) and not runtime.counted[target] then
								runtime.counted[target] = true
								runtime.kills += 1
								runtime.lastKillType = npcType
							end
						end)
					else
						
						
						local okKill = pcall(function()
							best.hum:TakeDamage(1e9)
							if best.hum.Health > 0 then
								best.hum.Health = 0
							end
						end)
						if okKill and not runtime.counted[target] then
							runtime.counted[target] = true
							runtime.kills += 1
							runtime.lastKillType = npcType
						end
						runtime.farmStatus = "Defeated " .. npcType
					end
				else
					runtime.farmStatus = string.format("Attacking %s (%d HP)", best.npcType, math.floor(best.hum.Health))
				end
			end
		else
			runtime.farmStatus = "Waiting for NPCs (crimes pop up automatically)"
		end
	end

	
	if cfg.farmClaimQuests and now - (runtime.lastClaimAt or 0) >= 0.9 then
		local claimed = tryClaimQuests()
		if claimed then
			runtime.questsClaimed += 1
			runtime.lastClaimName = claimed
			runtime.lastClaimAt = now
			notify("Quests", "Claimed reward: " .. claimed, "scroll-text", 3)
		end
	end

	
	if cfg.farmDailyReward and GameLib.redeemDaily and now - (runtime.lastDailyAt or 0) >= 20 then
		runtime.lastDailyAt = now
		local pd = LocalPlayer:FindFirstChild("PlayerData")
		local dr = pd and pd:FindFirstChild("DailyReward")
		local streak = dr and dr:FindFirstChild("Streak")
		local streakBefore = streak and tonumber(streak.Value) or 0
		pcall(function()
			GameLib.redeemDaily:FireServer()
		end)
		task.delay(1.2, function()
			local pd2 = LocalPlayer:FindFirstChild("PlayerData")
			local dr2 = pd2 and pd2:FindFirstChild("DailyReward")
			local s2 = dr2 and dr2:FindFirstChild("Streak")
			local after = s2 and tonumber(s2.Value) or 0
			if after ~= streakBefore then
				runtime.dailyRedeemed += 1
				notify("Daily reward", "Daily reward redeemed (streak " .. tostring(after) .. ")", "gift", 4)
			end
		end)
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
local heroSection = overviewTab:Section({ Title = "lunarium.space", Opened = true })
heroSection:Paragraph({
	Title = "Flashpoint",
	Desc = "Full autofarm and progression loop: defeats mission NPCs (crimes, snipers, Thugs, ...) by teleporting to them and taking them down, auto claims completed daily and weekly quests, redeems the daily reward, spends your skill points balanced across your upgrades, unlocks and upgrades your abilities, rebirths automatically at level 100+, and spends rebirth tokens balanced on rebirth upgrades so every stat levels together and you keep getting more powerful.\nPress RightShift to open or close the menu.",
})
heroSection:Paragraph({
	Title = "Disclaimer",
	Desc = "Use at your own risk. Not responsible for bans. Educational purposes only.",
})
overviewStatusPara = heroSection:Paragraph({ Title = "Status", Desc = "Idle" })
overviewStatsPara = heroSection:Paragraph({ Title = "Stats", Desc = "Loading..." })
local quickSection = overviewTab:Section({ Title = "Quick actions", Opened = true })
quickSection:Button({
	Title = "Start Auto Farm",
	Desc = "Starts defeating mission NPCs, claiming quest rewards and redeeming the daily reward",
	Icon = "play",
	Callback = function()
		cfg.autoFarm = true
		setToggleProgrammatic("autoFarm", true)
		notify("Auto Farm", "Started", "play", 3)
	end,
})
quickSection:Button({
	Title = "Stop Auto Farm",
	Desc = "Stops the auto farm loop",
	Icon = "square",
	Callback = function()
		cfg.autoFarm = false
		setToggleProgrammatic("autoFarm", false)
		notify("Auto Farm", "Stopped", "square", 3)
	end,
})
quickSection:Button({
	Title = "Spend skill points now",
	Desc = "Runs one balanced skill point spending pass right away",
	Icon = "trending-up",
	Callback = function()
		ensureGameLib()
		upgradeTick(os.clock() + 10)
		notify("Upgrades", "Spending skill points...", "trending-up", 3)
	end,
})
quickSection:Button({
	Title = "Rebirth now (level 100+)",
	Desc = "Fires the rebirth request if you meet the level requirement",
	Icon = "sparkles",
	Callback = function()
		local ok, res = api.RebirthNow()
		if ok then
			notify("Rebirth", "Rebirth request sent", "sparkles", 4)
		else
			notify("Rebirth", tostring(res), "triangle-alert", 4)
		end
	end,
})


local farmTab = addTab({ Title = "Auto Farm", Icon = "zap" })
local crimeSection = farmTab:Section({
	Title = "Auto Crimes & Missions",
	Opened = true,
	Desc = "The game hands out crimes and missions automatically (Crime Scenes are always on). The script teleports to each mission NPC in workspace.NPCs and defeats them so the mission pays out, claims finished daily/weekly quests and redeems the daily reward.",
})
addToggle(crimeSection, "autoFarm", "Auto Farm", "Defeat mission NPCs, claim quest rewards and redeem the daily reward", function(value)
	if value then
		notify("Auto Farm", "Started - hunting mission NPCs", "play", 3)
	else
		notify("Auto Farm", "Stopped", "square", 3)
	end
end, true)
addToggle(crimeSection, "farmKillNpcs", "Auto defeat mission NPCs", "Teleport to each mission NPC (criminals, snipers, ...) and take them down so the mission completes")
addSlider(crimeSection, "farmKillDelay", "Delay between hits (seconds)", "Small pause between taking down NPCs / punches (the game's punch gap is 0.25s)", 0.1, 1, 0.05)
addToggle(crimeSection, "farmClaimQuests", "Auto claim daily & weekly quests", "Claims completed daily and weekly quest rewards automatically")
addToggle(crimeSection, "farmDailyReward", "Auto redeem daily reward", "Tries to redeem the daily login reward whenever it is available")
farmStatusPara = crimeSection:Paragraph({ Title = "Status", Desc = "Idle" })
farmInfoPara = crimeSection:Paragraph({ Title = "Mission tips", Desc = "Other mission types (Bomb Defusal, Food Delivery, Fire Sweep, ...) are unlocked with the Mission Selector gamepass and the Missions menu - crimes work for everyone." })


local upgradesTab = addTab({ Title = "Upgrades", Icon = "trending-up" })
local upgradeSection = upgradesTab:Section({
	Title = "Auto Spend Skill Points (balanced)",
	Opened = true,
	Desc = "Every level gives skill points. With this on, the script spends them one token at a time on whichever enabled upgrade is currently the LOWEST, so all your stats stay balanced and nothing is wasted on a maxed upgrade (max 50).",
})
addToggle(upgradeSection, "autoSpendPoints", "Auto spend skill points (balanced)", "Keeps spending skill points on the lowest enabled upgrade")
addToggle(upgradeSection, "upHealth", "Health", "Include Health in the balanced spending (100 -> 1000 HP)")
addToggle(upgradeSection, "upDamage", "Damage", "Include Damage in the balanced spending (1x -> 4x)")
addToggle(upgradeSection, "upSpeed", "Speed", "Include Speed in the balanced spending (200 -> 1000 SPS)")
addToggle(upgradeSection, "upBoostDuration", "Boost Duration", "Include Boost Duration in the balanced spending (500 -> 2000)")
addToggle(upgradeSection, "upBoostSpeed", "Boost Speed", "Include Boost Speed in the balanced spending (200 -> 1000 SPS)")
addToggle(upgradeSection, "upFlashtime", "Flashtime Speed", "Include Flashtime Speed in the balanced spending (0.666s -> 0.05s)")
upgradeStatusPara = upgradeSection:Paragraph({ Title = "Upgrades", Desc = "Loading..." })

local rebirthSection = upgradesTab:Section({
	Title = "Auto Spend Rebirth Tokens",
	Opened = true,
	Desc = "After a rebirth you get Rebirth Tokens. The script spends them balanced across the same enabled upgrades (uses the toggles above).",
})
addToggle(rebirthSection, "autoSpendRebirth", "Auto spend rebirth tokens (balanced)", "Spends Rebirth Tokens on the lowest enabled rebirth upgrade")
rebirthStatusPara = rebirthSection:Paragraph({ Title = "Rebirth upgrades", Desc = "Loading..." })

local abilitySection = upgradesTab:Section({
	Title = "Auto Upgrade Abilities",
	Opened = true,
	Desc = "Unlocks and upgrades your abilities with the same request the Upgrades menu uses (Events.BuyUpgrade(\"Ability\", name)). Lightning Throw and Tornado Hands cost Skill Points (6 / 8 / 12), Flash Burst costs Rebirth Tokens (5 / 5 / 10). Tiers: 1 -> 2 -> 3. Abilities reset on rebirth and are bought back automatically.",
})
addToggle(abilitySection, "autoAbilities", "Auto upgrade abilities", "Unlocks and upgrades Lightning Throw, Tornado Hands and Flash Burst whenever you can afford the next tier")
abilityStatusPara = abilitySection:Paragraph({ Title = "Abilities", Desc = "Loading..." })

local rebirthLoopSection = upgradesTab:Section({
	Title = "Auto Rebirth (full power loop)",
	Opened = true,
	Desc = "At level 100+ (the game's rebirth requirement) the script fires the game's own rebirth request (Events[\"QuillZe:phyr\"]) automatically. Leftover levels are kept, you get 3 Rebirth Tokens per rebirth (6 with the 2X Skillpoints pass), normal upgrades and abilities reset and are re-bought automatically, and the tokens are spent balanced on Rebirth Upgrades. Leave Auto Farm + Auto Spend Skill Points + Auto Upgrade Abilities + Auto Rebirth on for the complete loop: farm -> level up -> upgrades -> abilities -> rebirth -> rebirth upgrades -> repeat.",
})
addToggle(rebirthLoopSection, "autoRebirth", "Auto rebirth at level 100+", "Rebirths automatically as soon as you meet the level requirement")
rebirthActionPara = rebirthLoopSection:Paragraph({ Title = "Rebirth", Desc = "Loading..." })


local settingsTab = addTab({ Title = "Settings", Icon = "settings" })
local settingsSection = settingsTab:Section({ Title = "Settings", Opened = true, Desc = "Notifications, saved config and unload." })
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
	cfg.farmKillDelay = math.clamp(tonumber(cfg.farmKillDelay) or 0.3, 0.1, 1)
	local info = elements.farmKillDelay
	if info and readElementValue(info) ~= cfg.farmKillDelay then
		setSliderProgrammatic("farmKillDelay", cfg.farmKillDelay)
	end
end

local function applyRuntimeFromConfig()
	cfg.autoFarm = false
	setToggleProgrammatic("autoFarm", false)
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
			if now - (runtime.lastLibTry or 0) > 1 then
				runtime.lastLibTry = now
				ensureGameLib()
			end
			farmTick(now)
			upgradeTick(now)
		end)
		if not ok then
			log("loop error:", err)
		end
		task.wait(0.08)
	end
end)

task.spawn(function()
	while running do
		local ok, err = pcall(function()
			local pd = LocalPlayer:FindFirstChild("PlayerData")
			local currency = pd and pd:FindFirstChild("Currency")
			local cash = currency and currency:FindFirstChild("Cash") and tonumber(currency.Cash.Value) or 0
			local level = currency and currency:FindFirstChild("Level") and tonumber(currency.Level.Value) or 0
			local sp = currency and currency:FindFirstChild("Skillpoints") and tonumber(currency.Skillpoints.Value) or 0
			local rebirthTokens = currency and currency:FindFirstChild("RebirthTokens") and tonumber(currency.RebirthTokens.Value) or 0
			local rebirths = currency and currency:FindFirstChild("Rebirths") and tonumber(currency.Rebirths.Value) or 0
			local ratio = getRatio()
			local tokens = math.floor(sp / ratio)

			if overviewStatusPara then
				local statusText
				if cfg.autoFarm then
					statusText = "Auto Farm: " .. tostring(runtime.farmStatus)
				else
					statusText = "Idle - press Start Auto Farm"
				end
				local parts = { statusText }
				if cfg.autoSpendPoints and tokens > 0 then
					parts[#parts + 1] = string.format("spending %d skill point%s...", tokens, tokens == 1 and "" or "s")
				end
				overviewStatusPara:SetDesc(table.concat(parts, "  |  "))
			end
			if overviewStatsPara then
				overviewStatsPara:SetDesc(string.format("Cash: $%d  |  Level: %d  |  Skill points: %d (%d token%s)  |  Rebirths: %d  |  Tokens spent: %d  |  Abilities upgraded: %d  |  NPCs defeated: %d  |  Punches: %d  |  Quests claimed: %d  |  Daily rewards: %d", cash, level, sp, tokens, tokens == 1 and "" or "s", rebirths, runtime.tokensSpent + runtime.rebirthTokensSpent, runtime.abilityUpgrades, runtime.kills, runtime.punches, runtime.questsClaimed, runtime.dailyRedeemed))
			end
			if farmStatusPara then
				farmStatusPara:SetDesc(string.format("%s  |  NPCs defeated this session: %d  |  Quests claimed: %d  |  Daily rewards: %d", tostring(runtime.farmStatus), runtime.kills, runtime.questsClaimed, runtime.dailyRedeemed))
			end
			if upgradeStatusPara and pd and pd:FindFirstChild("Upgrades") then
				local folder = pd.Upgrades
				local bits = {}
				for _, name in ipairs(UPGRADE_ORDER) do
					local val = folder:FindFirstChild(name)
					if val then
						local level = tonumber(val.Value) or 0
						bits[#bits + 1] = string.format("%s %d/50 (%s)", name, level, formatUpgradeValue(name, level))
					end
				end
				local msg = string.format("Skill points: %d (%d token%s, %d per token)  |  Spent this session: %d", sp, tokens, tokens == 1 and "" or "s", ratio, runtime.tokensSpent)
				if runtime.lastUpgradeName then
					msg = msg .. "  |  Last: " .. tostring(runtime.lastUpgradeName)
				end
				upgradeStatusPara:SetDesc(msg .. "\n" .. table.concat(bits, "  |  "))
			end
			if rebirthStatusPara and pd and pd:FindFirstChild("RebirthUpgrades") then
				local folder = pd.RebirthUpgrades
				local bits = {}
				for _, name in ipairs(UPGRADE_ORDER) do
					local val = folder:FindFirstChild(name)
					if val then
						bits[#bits + 1] = string.format("%s %d", name, tonumber(val.Value) or 0)
					end
				end
				local msg = string.format("Rebirth tokens: %d  |  Spent this session: %d", rebirthTokens, runtime.rebirthTokensSpent)
				if runtime.lastRebirthName then
					msg = msg .. "  |  Last: " .. tostring(runtime.lastRebirthName)
				end
				rebirthStatusPara:SetDesc(msg .. "\n" .. table.concat(bits, "  |  "))
			end
			if abilityStatusPara and pd and pd:FindFirstChild("Abilities") then
				local ab = pd.Abilities
				local bits = {}
				for _, def in ipairs(ABILITY_ORDER) do
					local val = ab:FindFirstChild(def.name)
					if val then
						bits[#bits + 1] = string.format("%s Tier %d/3", def.name, tonumber(val.Value) or 0)
					end
				end
				local msg = string.format("Upgraded this session: %d", runtime.abilityUpgrades)
				if runtime.abilityLast then
					msg = msg .. "  |  Last: " .. tostring(runtime.abilityLast)
				end
				abilityStatusPara:SetDesc(msg .. "\n" .. table.concat(bits, "  |  "))
			end
			if rebirthActionPara then
				local need = math.max(0, REBIRTH_LEVEL - level)
				local parts = { string.format("Level %d  |  Rebirths: %d  |  Rebirth tokens: %d", level, rebirths, rebirthTokens) }
				if need > 0 then
					parts[#parts + 1] = string.format("%d more level%s to rebirth", need, need == 1 and "" or "s")
				else
					parts[#parts + 1] = cfg.autoRebirth and "rebirth ready - firing..." or "rebirth ready (Auto rebirth is off)"
				end
				parts[#parts + 1] = string.format("Rebirths done this session: %d", runtime.rebirthsDone)
				rebirthActionPara:SetDesc(table.concat(parts, "  |  "))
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
	cfg.autoFarm = false
	if configObj then
		pcall(function()
			configObj:Save()
		end)
	end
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

api.StartFarm = function()
	cfg.autoFarm = true
	setToggleProgrammatic("autoFarm", true)
	notify("Auto Farm", "Started", "play", 3)
end
api.StopFarm = function()
	cfg.autoFarm = false
	setToggleProgrammatic("autoFarm", false)
	notify("Auto Farm", "Stopped", "square", 3)
end
api.SpendNow = function()
	upgradeTick(os.clock() + 10)
end
api.ClaimQuestsNow = function()
	local claimed = tryClaimQuests()
	if claimed then
		runtime.questsClaimed += 1
		runtime.lastClaimName = claimed
		runtime.lastClaimAt = os.clock()
	end
	return claimed
end
api.GetMissionNpcs = function()
	return getMissionNpcs()
end
api.GetUpgradeLevels = function()
	local pd = LocalPlayer:FindFirstChild("PlayerData")
	local out = {}
	local folder = pd and pd:FindFirstChild("Upgrades")
	if folder then
		for _, name in ipairs(UPGRADE_ORDER) do
			local val = folder:FindFirstChild(name)
			if val then
				out[name] = tonumber(val.Value) or 0
			end
		end
	end
	return out
end
api.GetAbilityTiers = function()
	local pd = LocalPlayer:FindFirstChild("PlayerData")
	local out = {}
	local folder = pd and pd:FindFirstChild("Abilities")
	if folder then
		for _, def in ipairs(ABILITY_ORDER) do
			local val = folder:FindFirstChild(def.name)
			if val then
				out[def.name] = tonumber(val.Value) or 0
			end
		end
	end
	return out
end
api.RebirthNow = function()
	ensureGameLib()
	if not GameLib.rebirthRemote then
		return false, "Rebirth event not found"
	end
	local pd = LocalPlayer:FindFirstChild("PlayerData")
	local level = pd and pd.Currency and tonumber(pd.Currency.Level.Value) or 0
	if level < REBIRTH_LEVEL then
		return false, string.format("Rebirth needs level %d (you are level %d)", REBIRTH_LEVEL, level)
	end
	local ok = pcall(function()
		GameLib.rebirthRemote:FireServer()
	end)
	if ok then
		runtime.lastRebirthTryAt = os.clock()
	end
	return ok, ok and "sent" or "failed"
end
api.SaveConfig = function()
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
