local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Workspace = workspace
local LocalPlayer = Players.LocalPlayer
local genv = (type(getgenv) == "function" and getgenv()) or _G





local SCRIPT_NAME = "lunarium.space"
local SCRIPT_KEY = "LunariumGakuran"
local OLD_SCRIPT_KEYS = { "LunariumGakuran" }
local WINDUI_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/main.lua"
local CONFIG_NAME = "gakuran"
local VERSION = "1.0.0"

local COLOR_PRESETS = {
	{ name = "Gold", color = Color3.fromRGB(255, 200, 50) },
	{ name = "Lunarium", color = Color3.fromRGB(79, 156, 255) },
	{ name = "Crimson", color = Color3.fromRGB(255, 70, 80) },
	{ name = "Cyan", color = Color3.fromRGB(0, 230, 255) },
	{ name = "Magenta", color = Color3.fromRGB(255, 90, 220) },
	{ name = "Lime", color = Color3.fromRGB(110, 255, 110) },
	{ name = "White", color = Color3.fromRGB(255, 255, 255) },
}
local COLOR_BY_NAME = {}
local COLOR_NAMES = {}
for _, preset in ipairs(COLOR_PRESETS) do
	COLOR_BY_NAME[preset.name] = preset.color
	COLOR_NAMES[#COLOR_NAMES + 1] = preset.name
end


local ACTIVE_FLAGS = {
	"autoParryEnabled",
	"parryRageEnabled",
	"hitboxGuardEnabled",
	"autoEvadeEnabled",
	"antiStunEnabled",
	"autoEquipEnabled",
	"autoPunishEnabled",
	"autoAttackEnabled",
	"targetRageEnabled",
	"autoRetreatEnabled",
	"autoReviveEnabled",
	"autoM2Enabled",
	"walkSpeedEnabled",
	"jumpPowerEnabled",
	"infiniteJumpEnabled",
	"flyEnabled",
}

local DEFAULTS = {
	
	espEnabled = true,
	espBox = true,
	espFill = false,
	espName = true,
	espDistance = true,
	espHealth = true,
	espStyle = true,
	espStateTags = true,
	espHeadDot = true,
	espTracer = false,
	espHighlight = false,
	espOnlyVisible = false,
	espUseVisibleColor = true,
	espHitboxes = false,
	espMaxDist = 500,
	espTextSize = 15,
	espColorVisible = "Lime",
	espColorOccluded = "Crimson",

	
	autoParryEnabled = false,
	parryRange = 10,
	parryLeadMs = 40,
	parryFacingCheck = true,
	parryRageEnabled = false,
	hitboxGuardEnabled = false,
	autoEquipEnabled = false,
	autoEvadeEnabled = false,
	evadeRange = 14,
	antiStunEnabled = false,
	autoPunishEnabled = false,
	ignoreFriends = true,

	
	autoAttackEnabled = false,
	autoAttackRange = 7,
	targetRageEnabled = false,
	targetPlayer = "(none)",
	orbitRadius = 3.5,
	orbitSpeed = 12,
	lockOnEnabled = true,
	autoRetreatEnabled = false,
	retreatHpPercent = 35,
	retreatReturnHpPercent = 80,
	retreatMaxWait = 15,
	autoReviveEnabled = false,
	autoM2Enabled = false,

	
	walkSpeedEnabled = false,
	walkSpeed = 24,
	jumpPowerEnabled = false,
	jumpPower = 60,
	infiniteJumpEnabled = false,
	flyEnabled = false,
	flySpeed = 55,
	teleportTarget = "(none)",

	
	menuKey = "RightShift",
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

local overviewStatus, overviewTargets, overviewPreset, overviewStats
local espTrackedPara, parryStatusPara, combatStatusPara, moveStatusPara
local heroPara, controlsPara

local scheduleSave, saveConfigNow
local applyMenuKey
local reloadConfigFromDisk, resetConfigDefaults
local refreshStatusUI
local applyPreset, panicAll, applyParryPreset

local activePreset = nil
local runtime = {}
local stats = {
	sessionStart = os.clock(),
	parries = 0,
	blocks = 0,
	hitsDealt = 0,
	hitsTaken = 0,
	parryTriggers = 0,
	hitboxGuards = 0,
	windupsSeen = 0,
	windupsMatched = 0,
	blockAcks = 0,
	blockRejects = 0,
	evades = 0,
	stunsCleared = 0,
	attackTries = 0,
	teleports = 0,
	retreats = 0,
	revives = 0,
}





local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print(string.format("[%s] %s", SCRIPT_NAME, table.concat(parts, " ")))
end

local bootStart = os.clock()
local function bootMark(label)
	if genv.__lunariumGakuranDebug == true then
		log(string.format("boot %s +%.0fms", label, (os.clock() - bootStart) * 1000))
	end
end

local function formatDistance(d)
	if d == math.huge then
		return "-"
	end
	if d >= 1000 then
		return string.format("%.2fkm", d / 1000)
	end
	return string.format("%dm", math.floor(d + 0.5))
end

local function formatDuration(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
end





for _, key in ipairs(OLD_SCRIPT_KEYS) do
	local old = genv[key]
	if type(old) == "table" and type(old.Unload) == "function" then
		pcall(old.Unload)
	end
end

local function startupFail(message, detail)
	warn(string.format("[%s] %s: %s", SCRIPT_NAME, message, tostring(detail)))
end



local WINDUI_CACHE_FILE = "lunarium_windui_cache.luau"
local WINDUI_CACHE_MAX_AGE = 12 * 3600
local function readCacheFile(path, minSize)
	if type(readfile) == "function" and type(isfile) == "function" then
		local ok, data = pcall(readfile, path)
		if ok and type(data) == "string" then
			local header, body = data:match("^(%d+)\n(.*)$")
			if header and body and #body > (minSize or 1000) then
				return body, tonumber(header) or 0
			end
		end
	end
	return nil, 0
end

local function writeCacheFile(path, source)
	if type(writefile) == "function" then
		pcall(writefile, path, tostring(os.time()) .. "\n" .. source)
	end
end

local winduiSource = nil
do
	local cachedSource, cachedAt = readCacheFile(WINDUI_CACHE_FILE, 10000)
	if cachedSource and (os.time() - cachedAt) < WINDUI_CACHE_MAX_AGE then
		winduiSource = cachedSource
	else
		local okFetch, fetched = pcall(function()
			return game:HttpGet(WINDUI_URL)
		end)
		if okFetch and type(fetched) == "string" and #fetched > 1000 then
			winduiSource = fetched
			writeCacheFile(WINDUI_CACHE_FILE, fetched)
		elseif cachedSource then
			winduiSource = cachedSource
		else
			startupFail("Download failed", fetched)
			return
		end
	end
end

bootMark("windui-source")
local compile = loadstring or load
local winduiChunk, compileErr = compile(winduiSource)
if not winduiChunk then
	startupFail("Compile error", compileErr)
	return
end
bootMark("windui-compiled")




local ICONS_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/icons.lua"
local ICONS_CACHE_FILE = "lunarium_icons_cache.luau"
local iconsSource = nil
do
	local cachedIcons, iconsAt = readCacheFile(ICONS_CACHE_FILE, 1000)
	if cachedIcons and (os.time() - iconsAt) < WINDUI_CACHE_MAX_AGE then
		iconsSource = cachedIcons
	else
		local okFetch, fetched = pcall(function()
			return game:HttpGet(ICONS_URL)
		end)
		if okFetch and type(fetched) == "string" and #fetched > 1000 then
			iconsSource = fetched
			writeCacheFile(ICONS_CACHE_FILE, fetched)
		elseif cachedIcons then
			iconsSource = cachedIcons
		end
	end
end

local okExec, winduiResult = false, nil
do
	local hookedIndex = nil
	if iconsSource ~= nil and type(hookmetamethod) == "function" then
		local rawHttpGet = game.HttpGet
		if type(rawHttpGet) == "function" then
			local function cachedHttpGet(selfArg, urlArg, ...)
				local selfValue, url = selfArg, urlArg
				if selfValue ~= game then
					url = selfValue
					selfValue = game
				end
				if url == ICONS_URL then
					return iconsSource
				end
				return rawHttpGet(selfValue, url, ...)
			end
			local okHook = pcall(function()
				hookedIndex = hookmetamethod(game, "__index", function(self, key)
					if self == game and key == "HttpGet" then
						return cachedHttpGet
					end
					return hookedIndex(self, key)
				end)
			end)
			if not okHook or hookedIndex == nil then
				hookedIndex = nil
			end
		end
	end
	okExec, winduiResult = pcall(winduiChunk)
	if hookedIndex then
		local old = hookedIndex
		hookedIndex = nil
		pcall(function()
			hookmetamethod(game, "__index", old)
		end)
	end
end
if not okExec or type(winduiResult) ~= "table" then
	startupFail("Interface error", winduiResult)
	return
end
WindUI = winduiResult
bootMark("windui-exec")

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
		Author = "Gakuran",
		Folder = "lunarium",
		Icon = "moon",
		Theme = "Lunarium Blue",
		Size = UDim2.fromOffset(620, 560),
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
bootMark("window")

local function notify(title, content, icon, duration, robloxToast)
	if not running then
		return
	end
	pcall(function()
		WindUI:Notify({
			Title = title,
			Content = content,
			Icon = icon or "info",
			Duration = duration or 5,
		})
	end)
	if robloxToast then
		task.spawn(function()
			pcall(function()
				StarterGui:SetCore("SendNotification", {
					Title = title,
					Text = content,
					Duration = duration or 5,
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
			scheduleSave()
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
			local previous = cfg[flag]
			cfg[flag] = value
			if suppress > 0 then
				return
			end
			if callback then
				callback(value, previous)
			end
			scheduleSave()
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
			scheduleSave()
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

local function setToggleProgrammatic(flag, value)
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

local function setSliderProgrammatic(flag, value)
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

local function setDropdownProgrammatic(flag, value)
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

local function markCustom()
	if suppress > 0 or configLoading then
		return
	end
	if activePreset ~= nil and activePreset ~= "Custom" then
		activePreset = "Custom"
	end
end


suppress += 1





local initialTeleportNames = { "(none)" }
do
	local others = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then
			others[#others + 1] = p.Name
		end
	end
	table.sort(others)
	for _, n in ipairs(others) do
		initialTeleportNames[#initialTeleportNames + 1] = n
	end
end


local overviewTab = Window:Tab({ Title = "Overview", Icon = "house" })
local overviewHero = overviewTab:Section({ Title = "lunarium.space" })
heroPara = overviewHero:Paragraph({
	Title = "Gakuran hub",
	Desc = "ESP, Auto Parry, Auto Evade and combat tools for Gakuran.\nPress RightShift to open or close this menu. Unload lives in Settings.",
})
local overviewPresets = overviewTab:Section({ Title = "Presets", Icon = "zap", Opened = true })
overviewPresets:Paragraph({
	Title = "One click setups",
	Desc = "Legit (safe): ESP only.\nSemi-legit: full ESP + Auto Parry, hitbox guard and Auto Evade - nothing attacks for you.\nRage: ESP + Rage parry (parries everything), Auto Attack, Auto M2, Auto Equip, retreat when low, auto revive, walk speed, jump power and infinite jump.\nCombat tab has Target player: pick someone and turn on Rage on target to orbit-spin around them and kill them.",
})
overviewPresets:Button({
	Title = "Legit (safe)",
	Desc = "ESP only, nothing touches combat",
	Icon = "circle-play",
	Callback = function()
		applyPreset("Legit (safe)")
	end,
})
overviewPresets:Button({
	Title = "Semi-legit",
	Desc = "Full ESP + Auto Parry, hitbox guard and Auto Evade",
	Icon = "circle-play",
	Callback = function()
		applyPreset("Semi-legit")
	end,
})
overviewPresets:Button({
	Title = "Rage",
	Desc = "Rage parry, Auto Attack, Auto M2, retreat, revive, movement and orbit kill on the nearest player",
	Icon = "zap",
	Callback = function()
		applyPreset("Rage")
	end,
})
overviewPresets:Button({
	Title = "Panic - switch everything off",
	Desc = "Turns ESP and every combat and movement tool off",
	Icon = "circle-pause",
	Callback = function()
		panicAll()
	end,
})
overviewPreset = overviewPresets:Paragraph({ Title = "Current preset", Desc = "Preset: none" })

local overviewLive = overviewTab:Section({ Title = "Live Status" })
overviewStatus = overviewLive:Paragraph({ Title = "Active", Desc = "Nothing active - pick a preset or turn features on." })
overviewTargets = overviewLive:Paragraph({ Title = "Targets", Desc = "Targets: 0  |  Nearest: -" })
overviewStats = overviewLive:Paragraph({ Title = "Session", Desc = "Parries: 0  |  Blocks: 0  |  Hits: 0  |  Hits taken: 0" })


local espTab = Window:Tab({ Title = "ESP", Icon = "eye" })
local espMain = espTab:Section({
	Title = "ESP",
	Desc = "Overlay drawn over every player around you.",
	Icon = "eye",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(espMain, "espEnabled", "ESP enabled", "Master switch for every ESP element")
addToggle(espMain, "espBox", "Box", "2D box around each player")
addToggle(espMain, "espFill", "Box fill", "Translucent fill inside the box")
addToggle(espMain, "espName", "Name", "Player name above the box")
addToggle(espMain, "espDistance", "Distance", "Live distance below the box")
addToggle(espMain, "espHealth", "Health bar", "Vertical health bar beside the box")
addToggle(espMain, "espStyle", "Combat style", "Shows the fighting style under the name")
addToggle(espMain, "espStateTags", "State tags", "Shows BLOCK, PARRY, STUN, RAGDOLL, DOWN, GBREAK and IFRAME")
addToggle(espMain, "espHeadDot", "Head marker", "Dot on the player's head")
addToggle(espMain, "espTracer", "Snapline", "Line from the bottom of your screen to the player")
addToggle(espMain, "espHighlight", "3D highlight (chams)", "Colored highlight over the player model")
addToggle(espMain, "espOnlyVisible", "Only visible targets", "Hide players that are behind cover")
addToggle(espMain, "espUseVisibleColor", "Different color when visible", "Use the visible color for players in line of sight")
addToggle(espMain, "espHitboxes", "Show enemy hitboxes", "Draws every enemy attack hitbox (M1, M2) in red")
espTrackedPara = espMain:Paragraph({ Title = "Tracked", Desc = "Tracking 0 targets" })

local espAppearance = espTab:Section({ Title = "ESP - Appearance", Icon = "palette" })
addDropdown(espAppearance, "espColorVisible", "Visible color", "Color for players you can see", COLOR_NAMES)
addDropdown(espAppearance, "espColorOccluded", "Occluded color", "Color for players behind cover", COLOR_NAMES)
addSlider(espAppearance, "espTextSize", "Text size", "Name and distance text size", 10, 26, 1)
addSlider(espAppearance, "espMaxDist", "Max ESP distance", "Hide players farther than this", 50, 2000, 10)


local parryTab = Window:Tab({ Title = "Parry", Icon = "shield" })
local parryMain = parryTab:Section({
	Title = "Auto Parry",
	Desc = "Times a fresh block to land inside the perfect block window when someone swings at you.",
	Icon = "shield",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(parryMain, "autoParryEnabled", "Auto Parry", "Blocks right before an incoming M1 lands, turning it into a perfect parry")
addSlider(parryMain, "parryRange", "Parry range (studs)", "Only react to attackers closer than this", 4, 30, 1)
addSlider(parryMain, "parryLeadMs", "Parry lead (ms)", "How early the block starts before the hit lands", 0, 140, 5)
addToggle(parryMain, "parryFacingCheck", "Facing check", "Only react when the attacker is actually facing you")
addToggle(parryMain, "hitboxGuardEnabled", "Hitbox guard", "Blocks the moment an enemy hitbox reaches you - covers M2 and any missed windup")
addToggle(parryMain, "parryRageEnabled", "Rage parry (parry everything)", "Parries every swing in range, skips the facing check and holds attacks back so you are always free to parry. Pair with Auto Parry + Hitbox guard.")
addToggle(parryMain, "autoEquipEnabled", "Auto Equip", "Equips your combat stance before blocking or attacking")
addToggle(parryMain, "ignoreFriends", "Ignore friends", "Never parry, attack or auto-evade against your Roblox friends")
parryStatusPara = parryMain:Paragraph({ Title = "Status", Desc = "Auto Parry: off" })

local parryExtra = parryTab:Section({ Title = "Defense extras", Icon = "wind", Opened = true })
addToggle(parryExtra, "autoEvadeEnabled", "Auto Evade", "Dodges incoming swings with an evasive dash when Auto Parry is off")
addSlider(parryExtra, "evadeRange", "Evade range (studs)", "Only dodge attackers closer than this", 4, 30, 1)
addToggle(parryExtra, "antiStunEnabled", "Anti-stun", "Clears stun, ragdoll and parried lockouts on your client so you keep moving and fighting")
addToggle(parryExtra, "autoPunishEnabled", "Auto Punish", "Immediately swings back at the attacker after you land a parry")
parryExtra:Button({
	Title = "Max parry setup",
	Desc = "One click: Auto Parry, Rage parry, Hitbox guard, Auto Equip, Anti-stun, Auto Evade, 25ms lead, 12 stud range",
	Icon = "shield",
	Callback = function()
		applyParryPreset()
	end,
})


local combatTab = Window:Tab({ Title = "Combat", Icon = "swords" })
local combatMain = combatTab:Section({
	Title = "Auto Attack",
	Desc = "Swings for you at the nearest player inside your range.",
	Icon = "swords",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(combatMain, "autoAttackEnabled", "Auto Attack (Kill Aura)", "Faces the nearest player in range and swings at the fastest rate the server allows")
addSlider(combatMain, "autoAttackRange", "Attack range (studs)", "Only attack players closer than this", 3, 20, 1)
addToggle(combatMain, "autoM2Enabled", "Auto M2", "Also fires your heavy attack (M2) on the target whenever it is off cooldown")
combatStatusPara = combatMain:Paragraph({ Title = "Status", Desc = "Auto Attack: off" })
combatMain:Paragraph({
	Title = "How it works",
	Desc = "Hits in Gakuran are confirmed by the victim's own client against the server's hitbox, so Auto Attack only lands when your swing hitbox actually reaches the target. Keep the target in front of you - the script turns you toward them while attacking.",
})

local combatTarget = combatTab:Section({
	Title = "Target player",
	Desc = "Pick one player and rage on them: orbit, spin and swing until they drop.",
	Icon = "target",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addDropdown(combatTarget, "targetPlayer", "Target player", "The player Rage on target focuses. Leave on (none) to auto-pick the nearest player.", initialTeleportNames)
addToggle(combatTarget, "targetRageEnabled", "Rage on target (orbit kill)", "Orbits the selected player (or the nearest one when none is picked), spins to face them every frame and auto-attacks with M1 and M2 until they are dead")
addSlider(combatTarget, "orbitRadius", "Orbit radius (studs)", "How close the orbit circles the target", 2, 8, 0.5)
addSlider(combatTarget, "orbitSpeed", "Spin speed", "How fast the orbit spins around the target", 0, 24, 1)
addToggle(combatTarget, "lockOnEnabled", "Lock on (auto face target)", "Always turns your character toward the selected target, or the nearest player, so nobody can hit your back")
combatTarget:Paragraph({
	Title = "Tip",
	Desc = "Turn Auto Equip on and your stance is drawn automatically. M2 is used while Auto M2 is on. The orbit follows the target anywhere on the map and pauses while they stand in a safe zone. With Auto Parry on, attacks pause briefly so incoming swings can be parried.",
})

local combatRetreat = combatTab:Section({
	Title = "Retreat & return",
	Desc = "When health gets low, teleport away, heal up and come back to the same target.",
	Icon = "heart",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(combatRetreat, "autoRetreatEnabled", "Retreat when low", "Teleports you to safety when health drops below the threshold, waits to heal, then returns to the same target and keeps attacking")
addSlider(combatRetreat, "retreatHpPercent", "Retreat below health %", "Health percentage that triggers the escape", 10, 80, 5)
addSlider(combatRetreat, "retreatReturnHpPercent", "Return above health %", "Health percentage you wait for before going back", 30, 100, 5)
addSlider(combatRetreat, "retreatMaxWait", "Max wait (seconds)", "Go back anyway after this many seconds away", 3, 40, 1)
addToggle(combatRetreat, "autoReviveEnabled", "Auto revive", "When you get downed, tries to revive instantly and otherwise gives up right away so you respawn fast")


local movementTab = Window:Tab({ Title = "Movement", Icon = "move" })
local movementMain = movementTab:Section({
	Title = "Movement",
	Desc = "Client side movement changes.",
	Icon = "move",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(movementMain, "walkSpeedEnabled", "Walk speed", "Overrides your walk speed while on")
addSlider(movementMain, "walkSpeed", "Walk speed value", "Studs per second", 8, 200, 1)
addToggle(movementMain, "jumpPowerEnabled", "Jump power", "Overrides your jump power while on")
addSlider(movementMain, "jumpPower", "Jump power value", "How high you jump", 10, 400, 5)
addToggle(movementMain, "infiniteJumpEnabled", "Infinite jump", "Jump again and again in mid-air")
addToggle(movementMain, "flyEnabled", "Fly", "WASD to move, Space to rise, Left Control to sink. Flies where your camera looks.")
addSlider(movementMain, "flySpeed", "Fly speed", "Studs per second while flying", 10, 300, 5)
moveStatusPara = movementMain:Paragraph({ Title = "Status", Desc = "Movement mods: off" })

local movementTeleport = movementTab:Section({
	Title = "Teleport",
	Desc = "Jump straight to another player.",
	Icon = "map-pin",
	Opened = true,
})
addDropdown(movementTeleport, "teleportTarget", "Player", "Pick who to teleport to. The list refreshes as players join or leave.", initialTeleportNames)
movementTeleport:Button({
	Title = "Teleport to player",
	Desc = "Move right behind the selected player",
	Icon = "map-pin",
	Callback = function()
		local target = cfg.teleportTarget
		if type(target) ~= "string" or target == "" or target == "(none)" then
			notify("Pick a player", "Select a player from the list first.", "triangle-alert", 3, false)
			return
		end
		local ok, err = api.TeleportTo(target)
		if ok then
			stats.teleports += 1
			notify("Teleported", "Moved to " .. target, "map-pin", 2, false)
		else
			notify("Teleport failed", tostring(err or "player not available"), "triangle-alert", 3, false)
		end
	end,
})


local settingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })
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
		if saveConfigNow() then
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
		reloadConfigFromDisk()
	end,
})
settingsConfig:Button({
	Title = "Reset to defaults",
	Desc = "Restore every setting to its default value",
	Icon = "rotate-ccw",
	Callback = function()
		resetConfigDefaults()
	end,
})

local settingsSession = settingsTab:Section({ Title = "Session" })
settingsSession:Button({
	Title = "Unload lunarium.space",
	Desc = "Switch every tool off, remove all ESP drawings, close the menu and clear the API",
	Icon = "power",
	Justify = "Center",
	Color = Color3.fromHex("#ef4444"),
	Callback = function()
		api.Unload()
	end,
})


suppress -= 1
bootMark("ui-built")





do
	local LP = LocalPlayer
	local RS = ReplicatedStorage
	local UIS = UserInputService
	local renderWarned = false
	local frameId = 0
	local retreat = { active = false }

	
	
	

	local bridge = {
		ready = false,
		server = nil,
		broadcast = nil,
		clientRemote = nil,
		hitboxes = nil,
	}

	local function initBridge()
		local remotes = RS:FindFirstChild("Remotes")
		local serverRemote = remotes and remotes:FindFirstChild("Server")
		local shared = RS:FindFirstChild("Shared")
		local net = shared and shared:FindFirstChild("Network")
		if serverRemote then
			bridge.server = serverRemote
		end
		if net then
			bridge.broadcast = bridge.broadcast or net:FindFirstChild("CombatBroadcastURE")
			bridge.clientRemote = bridge.clientRemote or net:FindFirstChild("CombatClientRemoteEvent")
		end
		bridge.hitboxes = bridge.hitboxes or workspace:FindFirstChild("Hitboxes")
		bridge.ready = bridge.server ~= nil and bridge.broadcast ~= nil
		return bridge.ready
	end
	initBridge()

	local debugOn = function()
		return genv.__lunariumGakuranDebug == true
	end

	
	
	

	local friendCache = {}
	local friendPending = {}
	local function isFriendPlayer(player)
		if not player then
			return false
		end
		local uid = player.UserId
		local cached = friendCache[uid]
		if cached ~= nil then
			return cached
		end
		if not friendPending[uid] then
			friendPending[uid] = true
			task.spawn(function()
				local ok, result = pcall(function()
					return LP:IsFriendsWith(uid)
				end)
				friendCache[uid] = ok and result == true or false
				friendPending[uid] = nil
			end)
		end
		return false
	end

	
	
	

	local function getChar()
		local ch = LP.Character
		if not ch or not ch.Parent then
			return nil, nil, nil
		end
		local hum = ch:FindFirstChildOfClass("Humanoid")
		local hrp = ch:FindFirstChild("HumanoidRootPart")
		if not hum or not hrp or hum.Health <= 0 then
			return nil, nil, nil
		end
		return ch, hum, hrp
	end

	local function readStyle(ch)
		local pd = ch:FindFirstChild("PlayerData")
		if pd then
			local s = pd:GetAttribute("CombatStyle")
			if type(s) == "string" and s ~= "" then
				return s
			end
		end
		return nil
	end

	local function readStateTags(ch)
		local parts = {}
		if ch:GetAttribute("Blocking") == true then
			parts[#parts + 1] = "BLOCK"
		end
		if ch:GetAttribute("PerfectBlocking") == true then
			parts[#parts + 1] = "PARRY"
		end
		if ch:GetAttribute("Stunned") == true then
			parts[#parts + 1] = "STUN"
		end
		if ch:GetAttribute("Ragdoll") == true then
			parts[#parts + 1] = "RAGDOLL"
		end
		if ch:GetAttribute("Downed") == true then
			parts[#parts + 1] = "DOWN"
		end
		if ch:GetAttribute("GuardBroken") == true then
			parts[#parts + 1] = "GBREAK"
		end
		if ch:GetAttribute("IFRAMES") == true then
			parts[#parts + 1] = "IFRAME"
		end
		if ch:GetAttribute("Parried") == true then
			parts[#parts + 1] = "PARRIED"
		end
		return #parts > 0 and table.concat(parts, " ") or ""
	end

	
	
	
	local targetCache = { list = {}, at = -1 }
	local function getPlayerTargets()
		local now = os.clock()
		if now - targetCache.at <= 0.45 then
			return targetCache.list
		end
		local out = {}
		local seen = {}
		local lpChar = LP.Character
		local function addChar(ch, player)
			if not ch or ch == lpChar or seen[ch] or not ch:IsDescendantOf(workspace) then
				return
			end
			local hum = ch:FindFirstChildOfClass("Humanoid")
			local hrp = ch:FindFirstChild("HumanoidRootPart")
			if hum and hrp and hum.Health > 0 then
				seen[ch] = true
				out[#out + 1] = {
					char = ch,
					player = player,
					name = player and player.Name or ch.Name,
					hum = hum,
					root = hrp,
					body = hrp,
					head = ch:FindFirstChild("Head") or hrp,
					style = readStyle(ch),
					state = readStateTags(ch),
				}
			end
		end
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP and p.Character then
				addChar(p.Character, p)
			end
		end
		local wp = workspace:FindFirstChild("Players")
		if wp then
			for _, ch in ipairs(wp:GetChildren()) do
				if ch:IsA("Model") then
					addChar(ch, Players:GetPlayerFromCharacter(ch))
				end
			end
		end
		targetCache.list = out
		targetCache.at = now
		return out
	end

	
	
	

	local moduleCache = {}
	local function getCombatModule(name)
		local now = os.clock()
		local cached = moduleCache[name]
		if cached and now - cached.at < 3 then
			return cached.mod
		end
		local csc = RS:FindFirstChild("CombatSystemClient")
		local combat = csc and csc:FindFirstChild("Combat")
		if not combat then
			return nil
		end
		local ch = LP.Character
		local pd = ch and ch:FindFirstChild("PlayerData")
		local combatType = pd and pd:GetAttribute("CombatType") or "Base"
		local base = combat:FindFirstChild(combatType) or combat:FindFirstChild("Base")
		local scriptObj = base and base:FindFirstChild(name)
		if not scriptObj then
			return nil
		end
		local ok, mod = pcall(require, scriptObj)
		if ok and type(mod) == "table" then
			moduleCache[name] = { mod = mod, at = now }
			return mod
		end
		return nil
	end

	
	local LIMITS = {
		["M1.ServerCheck"] = { min = 0.10, perSec = 5 },
		["M2.ServerCheck"] = { min = 0.16, perSec = 2 },
		["Block.Activated"] = { min = 0.065, perSec = 20 },
		["Block.Deactivated"] = { min = 0.055, perSec = 8 },
		["Equip.Equip"] = { min = 0.26, perSec = 4 },
		["Evasive.Evasive"] = { min = 0.12, perSec = 5 },
	}
	local limitState = {}
	local function allowSend(key)
		local lim = LIMITS[key]
		if not lim then
			return true
		end
		local now = os.clock()
		local st = limitState[key]
		if not st then
			st = { last = -1, times = {} }
			limitState[key] = st
		end
		if now - st.last < lim.min then
			return false
		end
		local keep = {}
		for i = 1, #st.times do
			if now - st.times[i] < 1 then
				keep[#keep + 1] = st.times[i]
			end
		end
		if #keep >= lim.perSec then
			st.times = keep
			return false
		end
		keep[#keep + 1] = now
		st.times = keep
		st.last = now
		return true
	end

	local function fireRaw(action, func, ...)
		if not bridge.server then
			return false
		end
		local key = action .. "." .. func
		if not allowSend(key) then
			return false
		end
		local args = table.pack(...)
		local ok = pcall(function()
			bridge.server:FireServer({ Type = "Combat", Action = action, Func = func }, table.unpack(args, 1, args.n))
		end)
		return ok
	end

	local swingCount = 500 + math.floor(tonumber(LP.Character and LP.Character:GetAttribute("CombatActionToken")) or 0)
	local function nextSwingCount()
		swingCount += 1
		return swingCount
	end

	local function wantCombatEquip()
		if not cfg.autoEquipEnabled then
			return false
		end
		return cfg.autoAttackEnabled == true
			or cfg.autoParryEnabled == true
			or cfg.autoEvadeEnabled == true
			or cfg.autoPunishEnabled == true
			or cfg.autoM2Enabled == true
			or cfg.targetRageEnabled == true
	end

	local lastEquipTry = 0
	local function ensureEquipped()
		local ch = getChar()
		if not ch then
			return false
		end
		if ch:GetAttribute("Equip") == true then
			return true
		end
		if ch:GetAttribute("Greenzone") == true or ch:GetAttribute("RpCombatLocked") == true or ch:GetAttribute("Downed") == true then
			return false
		end
		local now = os.clock()
		if now - lastEquipTry >= 0.35 then
			lastEquipTry = now
			fireRaw("Equip", "Equip")
		end
		return false
	end

	
	
	

	local hasDrawing = Drawing ~= nil and type(Drawing.new) == "function"
	local FONT_UI = 0
	if hasDrawing and Drawing.Fonts then
		FONT_UI = Drawing.Fonts.UI or Drawing.Fonts.System or 0
	end

	local function makeDrawing(kind, props)
		if not hasDrawing then
			return nil
		end
		local ok, obj = pcall(Drawing.new, kind)
		if not ok or not obj then
			return nil
		end
		if props then
			for k, v in pairs(props) do
				pcall(function()
					obj[k] = v
				end)
			end
		end
		return obj
	end

	local function removeDrawing(obj)
		if not obj then
			return
		end
		local ok = pcall(function()
			obj:Remove()
		end)
		if not ok then
			pcall(function()
				obj:Destroy()
			end)
		end
	end

	local function newText(size)
		return makeDrawing("Text", {
			Text = "",
			Size = size or 14,
			Font = FONT_UI,
			ZIndex = 8,
			Center = true,
			Centered = true,
			Outline = true,
			Outlined = true,
			OutlineColor = Color3.new(0, 0, 0),
			OutlineOpacity = 1,
			Transparency = 1,
			Color = Color3.new(1, 1, 1),
			Visible = false,
		})
	end

	local espEntries = {}
	local ESP_KEYS = { "fill", "box", "tracer", "healthBg", "healthBar", "headDot", "name", "dist", "style", "state" }

	local function createEntry()
		local e = {}
		e.fill = makeDrawing("Square", { Filled = true, Thickness = 0, Transparency = 0.25, Visible = false, ZIndex = 4 })
		e.box = makeDrawing("Square", { Filled = false, Thickness = 2, Transparency = 1, Visible = false, ZIndex = 5 })
		e.tracer = makeDrawing("Line", { Thickness = 1.5, Transparency = 1, Visible = false, ZIndex = 3 })
		e.healthBg = makeDrawing("Square", { Filled = true, Thickness = 0, Color = Color3.new(0, 0, 0), Transparency = 0.45, Visible = false, ZIndex = 5 })
		e.healthBar = makeDrawing("Square", { Filled = true, Thickness = 0, Transparency = 1, Visible = false, ZIndex = 6 })
		e.headDot = makeDrawing("Circle", { Filled = true, Thickness = 1, Transparency = 1, NumSides = 16, Visible = false, ZIndex = 6 })
		e.name = newText(15)
		e.dist = newText(12)
		e.style = newText(12)
		e.state = newText(12)
		e.cache = {}
		return e
	end

	local function hideEntry(e)
		if not e then
			return
		end
		for _, key in ipairs(ESP_KEYS) do
			local obj = e[key]
			if obj then
				pcall(function()
					obj.Visible = false
				end)
			end
		end
		if e.highlight and e.highlight.Enabled then
			pcall(function()
				e.highlight.Enabled = false
			end)
		end
		e.cache = {}
	end

	
	
	local function drawSet(e, key, obj, prop, value)
		if not obj then
			return
		end
		local cache = e.cache
		if cache[key] ~= value then
			cache[key] = value
			obj[prop] = value
		end
	end

	local function destroyEntry(char)
		local e = espEntries[char]
		if not e then
			return
		end
		espEntries[char] = nil
		for _, key in ipairs(ESP_KEYS) do
			removeDrawing(e[key])
		end
		if e.highlight then
			pcall(function()
				e.highlight:Destroy()
			end)
			e.highlight = nil
		end
	end

	local function ensureHighlight(e, char, color)
		local hl = e.highlight
		if hl and hl.Parent ~= char then
			pcall(function()
				hl:Destroy()
			end)
			hl = nil
			e.highlight = nil
		end
		if not hl then
			local ok, created = pcall(function()
				local h = Instance.new("Highlight")
				h.Name = "LunariumHighlight"
				h.Adornee = char
				h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				h.FillTransparency = 0.6
				h.OutlineTransparency = 0
				h.Parent = char
				return h
			end)
			if ok then
				hl = created
				e.highlight = hl
			end
		end
		if hl then
			hl.FillColor = color
			hl.OutlineColor = color
			hl.Enabled = true
		end
	end

	local function addHitboxCorners(part, pts, cam)
		if not (part and part:IsA("BasePart")) then
			return
		end
		local cf = part.CFrame
		local size = part.Size
		for _, sx in ipairs({ -0.5, 0.5 }) do
			for _, sy in ipairs({ -0.5, 0.5 }) do
				for _, sz in ipairs({ -0.5, 0.5 }) do
					local world = cf * Vector3.new(sx * size.X, sy * size.Y, sz * size.Z)
					local sp, onScreen = cam:WorldToViewportPoint(world)
					if onScreen and sp.Z > 0 then
						pts[#pts + 1] = sp
					end
				end
			end
		end
	end

	local visParams = RaycastParams.new()
	visParams.FilterType = Enum.RaycastFilterType.Exclude
	local function isPointVisible(origin, point, targetChar)
		local ignore = { targetChar }
		local lc = LP.Character
		if lc then
			ignore[#ignore + 1] = lc
		end
		if bridge.hitboxes then
			ignore[#ignore + 1] = bridge.hitboxes
		end
		local camFolder = workspace:FindFirstChild("Camera")
		if camFolder then
			ignore[#ignore + 1] = camFolder
		end
		visParams.FilterDescendantsInstances = ignore
		local result = workspace:Raycast(origin, point - origin, visParams)
		return result == nil
	end

	local function renderESP()
		if not hasDrawing then
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local vpX, vpY = vp.X, vp.Y
		local camCF = cam.CFrame
		local camPos = camCF.Position
		local camLook = camCF.LookVector
		local activeSet = {}

		if cfg.espEnabled then
			local list = getPlayerTargets()
			local maxDist = tonumber(cfg.espMaxDist) or 500
			local textSize = math.clamp(tonumber(cfg.espTextSize) or 15, 8, 32)
			local visColor = COLOR_BY_NAME[cfg.espColorVisible] or Color3.fromRGB(110, 255, 110)
			local occColor = COLOR_BY_NAME[cfg.espColorOccluded] or Color3.fromRGB(255, 70, 80)
			local needVis = cfg.espUseVisibleColor == true or cfg.espOnlyVisible == true
			local now = os.clock()
			local tracerOrigin = Vector2.new(vpX * 0.5, vpY)
			local distSize = math.max(11, textSize - 3)
			local visBudget = 4

			
			
			local candidates = {}
			for _, info in ipairs(list) do
				local rootPos = info.root.Position
				local toRoot = rootPos - camPos
				local dist = toRoot.Magnitude
				if dist <= maxDist and toRoot:Dot(camLook) > -2 then
					local csp, con = cam:WorldToViewportPoint(rootPos)
					if con or (csp.X > -vpX * 0.5 and csp.X < vpX * 1.5 and csp.Y > -vpY * 0.5 and csp.Y < vpY * 1.5) then
						candidates[#candidates + 1] = { info = info, dist = dist }
					end
				end
			end
			if #candidates > 1 then
				table.sort(candidates, function(a, b)
					return a.dist < b.dist
				end)
			end
			local maxTargets = 12

			for ci = 1, math.min(#candidates, maxTargets) do
				local info = candidates[ci].info
				local char = info.char
				local dist = candidates[ci].dist
				local draw = true
				if draw then
					local pts = {}
					addHitboxCorners(info.body, pts, cam)
					if info.head ~= info.body then
						local hc = info.head
						if hc:IsA("BasePart") then
							local sp, onScreen = cam:WorldToViewportPoint(hc.CFrame * Vector3.new(0, hc.Size.Y * 0.5, 0))
							if onScreen and sp.Z > 0 then
								pts[#pts + 1] = sp
							end
						end
					end
					if #pts > 0 then
						local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
						for _, sp in ipairs(pts) do
							if sp.X < minX then minX = sp.X end
							if sp.X > maxX then maxX = sp.X end
							if sp.Y < minY then minY = sp.Y end
							if sp.Y > maxY then maxY = sp.Y end
						end
						local w, h = maxX - minX, maxY - minY
						if w >= 2 and h >= 4 then
							local padX = math.max(2, w * 0.1)
							minX -= padX
							maxX += padX
							minY -= 2
							maxY += 2
							if maxX > 0 and minX < vpX and maxY > 0 and minY < vpY then
								local e = espEntries[char]
								if not e then
									e = createEntry()
									espEntries[char] = e
								end
								local vis = true
								local headPos = info.head.Position
								if needVis then
									local interval = dist > 90 and 0.5 or 0.25
									if not e.visAt or now - e.visAt > interval then
										if dist > 220 then
											e.visible = true
										elseif visBudget > 0 then
											visBudget -= 1
											e.visible = isPointVisible(camPos, headPos, char)
										end
										e.visAt = now
									end
									vis = e.visible ~= false
								end
								if cfg.espOnlyVisible and not vis then
									hideEntry(e)
								else
									activeSet[char] = true
									local color = (cfg.espUseVisibleColor and vis) and visColor or occColor
									local pos = Vector2.new(minX, minY)
									local size = Vector2.new(maxX - minX, maxY - minY)
									local cx = (minX + maxX) * 0.5
									local boxOn = cfg.espBox == true
									local healthOn = cfg.espHealth == true and boxOn
									local w, hh = maxX - minX, maxY - minY
									if e.box then
										drawSet(e, "boxPos", e.box, "Position", pos)
										drawSet(e, "boxSize", e.box, "Size", size)
										drawSet(e, "boxCol", e.box, "Color", color)
										drawSet(e, "boxThick", e.box, "Thickness", 2)
										drawSet(e, "boxVis", e.box, "Visible", boxOn)
									end
									if e.fill then
										drawSet(e, "fillPos", e.fill, "Position", pos)
										drawSet(e, "fillSize", e.fill, "Size", size)
										drawSet(e, "fillCol", e.fill, "Color", color)
										drawSet(e, "fillVis", e.fill, "Visible", cfg.espFill == true and boxOn)
									end
									if e.healthBg then
										drawSet(e, "hbPos", e.healthBg, "Position", Vector2.new(minX - 6, minY))
										drawSet(e, "hbSize", e.healthBg, "Size", Vector2.new(3, hh))
										drawSet(e, "hbVis", e.healthBg, "Visible", healthOn)
									end
									if e.healthBar then
										local frac = math.clamp((info.hum.Health or 1) / math.max(info.hum.MaxHealth or 1, 1), 0, 1)
										local bh = hh * frac
										drawSet(e, "hbrPos", e.healthBar, "Position", Vector2.new(minX - 6, maxY - bh))
										drawSet(e, "hbrSize", e.healthBar, "Size", Vector2.new(3, bh))
										drawSet(e, "hbrCol", e.healthBar, "Color", Color3.fromRGB(255, 70, 70):Lerp(Color3.fromRGB(90, 240, 120), frac))
										drawSet(e, "hbrVis", e.healthBar, "Visible", healthOn)
									end
									local nameY = minY - 4 - textSize * 0.62
									local distY = maxY + 4 + distSize * 0.62
									if e.name then
										drawSet(e, "nameTxt", e.name, "Text", info.name)
										drawSet(e, "nameSize", e.name, "Size", textSize)
										drawSet(e, "namePos", e.name, "Position", Vector2.new(cx, nameY))
										drawSet(e, "nameCol", e.name, "Color", color)
										drawSet(e, "nameVis", e.name, "Visible", cfg.espName == true)
									end
									if e.state then
										local tag = info.state or ""
										drawSet(e, "stateTxt", e.state, "Text", tag)
										drawSet(e, "stateSize", e.state, "Size", distSize)
										drawSet(e, "statePos", e.state, "Position", Vector2.new(cx, nameY - (textSize + 1)))
										drawSet(e, "stateCol", e.state, "Color", Color3.fromRGB(255, 214, 110))
										drawSet(e, "stateVis", e.state, "Visible", cfg.espStateTags == true and tag ~= "")
									end
									if e.dist then
										drawSet(e, "distTxt", e.dist, "Text", formatDistance(dist))
										drawSet(e, "distSize", e.dist, "Size", distSize)
										drawSet(e, "distPos", e.dist, "Position", Vector2.new(cx, distY))
										drawSet(e, "distCol", e.dist, "Color", color)
										drawSet(e, "distVis", e.dist, "Visible", cfg.espDistance == true)
									end
									if e.style then
										local st = info.style or ""
										drawSet(e, "styleTxt", e.style, "Text", st)
										drawSet(e, "styleSize", e.style, "Size", distSize)
										drawSet(e, "stylePos", e.style, "Position", Vector2.new(cx, distY + (distSize + 1)))
										drawSet(e, "styleCol", e.style, "Color", Color3.fromRGB(120, 200, 255))
										drawSet(e, "styleVis", e.style, "Visible", cfg.espStyle == true and st ~= "")
									end
									if e.tracer then
										drawSet(e, "trFrom", e.tracer, "From", tracerOrigin)
										drawSet(e, "trTo", e.tracer, "To", Vector2.new(cx, maxY))
										drawSet(e, "trCol", e.tracer, "Color", color)
										drawSet(e, "trVis", e.tracer, "Visible", cfg.espTracer == true)
									end
									if e.headDot then
										local hsp, onScreen = cam:WorldToViewportPoint(headPos)
										if onScreen and hsp.Z > 0 then
											drawSet(e, "hdPos", e.headDot, "Position", Vector2.new(hsp.X, hsp.Y))
											drawSet(e, "hdRad", e.headDot, "Radius", math.max(2, textSize * 0.16))
											drawSet(e, "hdCol", e.headDot, "Color", color)
											drawSet(e, "hdVis", e.headDot, "Visible", cfg.espHeadDot == true)
										elseif e.cache.hdVis ~= false then
											e.cache.hdVis = false
											e.headDot.Visible = false
										end
									end
									if cfg.espHighlight then
										ensureHighlight(e, char, color)
									elseif e.highlight and e.highlight.Enabled then
										e.highlight.Enabled = false
									end
								end
							end
						end
					end
				end
			end
		end

		for char, e in pairs(espEntries) do
			if not char.Parent or not char:IsDescendantOf(workspace) then
				destroyEntry(char)
			elseif not activeSet[char] then
				hideEntry(e)
			end
		end
	end

	

	local hitboxAdorns = {}
	local function updateHitboxEsp()
		local hb = bridge.hitboxes
		if not hb then
			return
		end
		if not cfg.espHitboxes then
			if next(hitboxAdorns) ~= nil then
				for part, adorn in pairs(hitboxAdorns) do
					pcall(function()
						adorn:Destroy()
					end)
					hitboxAdorns[part] = nil
				end
			end
			return
		end
		for _, part in ipairs(hb:GetChildren()) do
			if part:IsA("BasePart") and not hitboxAdorns[part] then
				local owner = part:GetAttribute("Owner")
				if owner ~= LP.Name then
					local ok, adorn = pcall(function()
						local a = Instance.new("BoxHandleAdornment")
						a.Name = "LunariumHitbox"
						a.Adornee = part
						a.Size = part.Size
						a.AlwaysOnTop = true
						a.ZIndex = 5
						a.Transparency = 0.55
						a.Color3 = Color3.fromRGB(255, 70, 90)
						a.Parent = part
						return a
					end)
					if ok and adorn then
						hitboxAdorns[part] = adorn
					end
				end
			end
		end
		for part, adorn in pairs(hitboxAdorns) do
			if not part.Parent then
				pcall(function()
					adorn:Destroy()
				end)
				hitboxAdorns[part] = nil
			end
		end
	end

	
	
	

	local parryQueue = {}
	local evadeQueue = {}
	local blockActive = false
	local blockStartedAt = 0
	local blockHoldUntil = 0
	local blockCooldownUntil = 0
	local blockSentT = nil
	local lastEvadeCall = 0
	local attackLockUntil = 0
	local tokenChar = nil
	local lastTokenValue = nil
	local lastEnemyWindup = {}
	local parryPunishUntil = 0

	
	
	
	local function trackToken(ch)
		if ch ~= tokenChar then
			tokenChar = ch
			lastTokenValue = ch and ch:GetAttribute("CombatActionToken")
			return
		end
		if not ch then
			return
		end
		local tok = ch:GetAttribute("CombatActionToken")
		if tok ~= lastTokenValue then
			lastTokenValue = tok
			attackLockUntil = os.clock() + 0.55
		end
	end

	local function inAttackLock(now)
		return now < attackLockUntil
	end

	local function clearLocalBlocking()
		local ch = LP.Character
		if ch then
			pcall(function()
				ch:SetAttribute("Blocking", nil)
			end)
		end
	end

	local function blockStart()
		local now = os.clock()
		if blockActive then
			blockHoldUntil = math.max(blockHoldUntil, now + 0.04)
			return "active"
		end
		if now < attackLockUntil then
			return "locked"
		end
		if now < blockCooldownUntil then
			return "cooldown"
		end
		local t = workspace:GetServerTimeNow()
		if not fireRaw("Block", "Activated", t, t) then
			return "fail"
		end
		blockActive = true
		blockStartedAt = now
		blockSentT = t
		local lead = math.clamp((tonumber(cfg.parryLeadMs) or 40) / 1000, 0, 0.14)
		blockHoldUntil = math.max(blockHoldUntil, now + lead + 0.09)
		local ch = LP.Character
		if ch then
			pcall(function()
				ch:SetAttribute("Blocking", true)
			end)
		end
		if debugOn() then
			log(string.format("block start (cd %.0fms)", math.max(0, (blockCooldownUntil - now) * 1000)))
		end
		task.delay(0.20, function()
			if blockSentT ~= t then
				return
			end
			local chk = LP.Character
			local ack = chk and chk:GetAttribute("BlockAck")
			if ack ~= t then
				
				
				stats.blockRejects += 1
				if blockActive and blockSentT == t then
					blockActive = false
					clearLocalBlocking()
				end
				if debugOn() then
					log("block rejected ack=" .. tostring(ack) .. " sent=" .. string.format("%.3f", t))
				end
			else
				stats.blockAcks += 1
				if debugOn() then
					log("block ack OK")
				end
			end
		end)
		return "started"
	end

	local function blockStop()
		if not blockActive then
			return
		end
		if fireRaw("Block", "Deactivated") then
			blockActive = false
			blockCooldownUntil = os.clock() + 0.515
			clearLocalBlocking()
		end
	end

	local function doEvade()
		local now = os.clock()
		if now - lastEvadeCall < 0.25 then
			return
		end
		lastEvadeCall = now
		local Ev = getCombatModule("Evasive")
		if Ev and type(Ev.Evasive) == "function" then
			pcall(Ev.Evasive)
			stats.evades += 1
			if debugOn() then
				log("auto evade")
			end
		end
	end

	local function scheduleParry(delay)
		local now = os.clock()
		local lead = math.clamp((tonumber(cfg.parryLeadMs) or 40) / 1000, 0, 0.14)
		local item = {
			at = now + math.max(0, delay - lead),
			hitAt = now + delay + 0.05,
		}
		
		
		if cfg.autoEvadeEnabled and delay > 0.14 and blockCooldownUntil > now + delay - 0.02 then
			item.evadeAt = now + delay - 0.10
		end
		parryQueue[#parryQueue + 1] = item
		if #parryQueue > 12 then
			table.remove(parryQueue, 1)
		end
	end

	
	
	local function defensePending(now)
		if blockActive then
			return true
		end
		for i = 1, #parryQueue do
			local item = parryQueue[i]
			local hitAt = item.hitAt or (item.at + 0.09)
			if hitAt + 0.10 > now then
				return true
			end
		end
		return false
	end

	local function scheduleEvade(delay)
		local at = os.clock() + math.max(0, delay - 0.08)
		evadeQueue[#evadeQueue + 1] = { at = at }
		if #evadeQueue > 8 then
			table.remove(evadeQueue, 1)
		end
	end

	local function attackerIsIgnored(attackerModel)
		if not cfg.ignoreFriends then
			return false
		end
		local p = Players:GetPlayerFromCharacter(attackerModel)
		if not p then
			local wp = workspace:FindFirstChild("Players")
			p = wp and Players:FindFirstChild(attackerModel.Name) or nil
		end
		return p ~= nil and isFriendPlayer(p)
	end

	local function handleWindup(attacker, animId, tAnnounce, tHit, animDelay, animSpeed)
		if typeof(attacker) ~= "Instance" or not attacker:IsA("Model") then
			return
		end
		if not (cfg.autoParryEnabled or cfg.autoEvadeEnabled) then
			return
		end
		local ch, hum, hrp = getChar()
		if not ch or attacker == ch then
			return
		end
		local ah = attacker:FindFirstChildOfClass("Humanoid")
		local ahrp = attacker:FindFirstChild("HumanoidRootPart")
		if not ah or not ahrp or ah.Health <= 0 then
			return
		end
		if attackerIsIgnored(attacker) then
			return
		end
		local myPos = hrp.Position
		local aPos = ahrp.Position
		local dist = (aPos - myPos).Magnitude
		local maxRange = math.clamp(tonumber(cfg.autoParryEnabled and cfg.parryRange or cfg.evadeRange) or 10, 2, 40)
		local dot = 1
		if dist > 0.01 then
			dot = ahrp.CFrame.LookVector:Dot((myPos - aPos).Unit)
		end
		if debugOn() and dist <= 18 then
			log(string.format("windup near %s dist=%.1f dot=%.2f", attacker.Name, dist, dot))
		end
		if dist > maxRange then
			return
		end
		if cfg.parryFacingCheck and not cfg.parryRageEnabled and dot < 0.2 then
			return
		end
		local delay = (type(tHit) == "number") and (tHit - workspace:GetServerTimeNow()) or 0.3
		if delay > 1.5 or delay < -0.3 then
			return
		end
		stats.windupsMatched += 1
		lastEnemyWindup[attacker.Name] = { at = os.clock(), char = attacker }
		if debugOn() then
			log(string.format("windup %s dist=%.1f hitIn=%.0fms", attacker.Name, dist, delay * 1000))
		end
		if cfg.autoParryEnabled then
			if delay > 0.02 then
				scheduleParry(delay)
			else
				blockStart()
			end
		elseif cfg.autoEvadeEnabled then
			if delay > 0.10 then
				scheduleEvade(delay)
			else
				doEvade()
			end
		end
	end

	local function hitboxOverlapsMe(part, hrp)
		local rel = part.CFrame:PointToObjectSpace(hrp.Position)
		local half = part.Size * 0.5
		return math.abs(rel.X) <= half.X + 1.8 and math.abs(rel.Y) <= half.Y + 2.6 and math.abs(rel.Z) <= half.Z + 1.8
	end

	local function handleHitbox(part)
		if not part:IsA("BasePart") then
			return
		end
		local owner = part:GetAttribute("Owner")
		if type(owner) ~= "string" or owner == LP.Name then
			return
		end
		if not (cfg.autoParryEnabled and cfg.hitboxGuardEnabled) and not (cfg.autoEvadeEnabled and not cfg.autoParryEnabled) then
			return
		end
		local ch, hum, hrp = getChar()
		if not ch or not hitboxOverlapsMe(part, hrp) then
			return
		end
		if cfg.ignoreFriends then
			local p = Players:FindFirstChild(owner)
			if p and isFriendPlayer(p) then
				return
			end
		end
		local now = os.clock()
		if cfg.autoParryEnabled and cfg.hitboxGuardEnabled then
			stats.hitboxGuards += 1
			if debugOn() then
				log("hitbox guard: " .. owner .. (blockActive and " (already blocking)" or ""))
			end
			if not blockActive then
				local res = blockStart()
				if res == "started" then
					stats.parryTriggers += 1
				end
			end
		elseif cfg.autoEvadeEnabled then
			doEvade()
		end
	end

	local punishTarget = nil
	local function handlePunish(attackerName)
		if type(attackerName) ~= "string" or attackerName == "" then
			return
		end
		if not cfg.autoPunishEnabled then
			return
		end
		punishTarget = { name = attackerName, expires = os.clock() + 0.8 }
	end

	local function findCharByName(name)
		local lpChar = LP.Character
		local wp = workspace:FindFirstChild("Players")
		if wp then
			local m = wp:FindFirstChild(name)
			if m and m:IsA("Model") and m ~= lpChar then
				return m
			end
		end
		local p = Players:FindFirstChild(name)
		if p and p ~= LP and p.Character then
			return p.Character
		end
		return nil
	end

	local function processDefense(now)
		if not cfg.autoParryEnabled then
			if #parryQueue > 0 then
				table.clear(parryQueue)
			end
			if blockActive then
				blockStop()
			end
		else
			for i = #parryQueue, 1, -1 do
				local item = parryQueue[i]
				if item.evadeAt and now >= item.evadeAt and now < item.at then
					
					table.remove(parryQueue, i)
					if not inAttackLock(now) and not blockActive then
						doEvade()
					end
				elseif now >= item.at then
					local res = blockStart()
					if res == "cooldown" then
						
						
						if now - item.at > 0.10 or blockCooldownUntil - now > 0.09 then
							table.remove(parryQueue, i)
						end
					elseif res == "locked" then
						
						
						if attackLockUntil - now > 0.05 then
							table.remove(parryQueue, i)
						end
					else
						table.remove(parryQueue, i)
						if res == "started" then
							stats.parryTriggers += 1
						end
					end
				end
			end
			if blockActive and now >= blockHoldUntil then
				blockStop()
			end
		end
		if not cfg.autoEvadeEnabled then
			if #evadeQueue > 0 then
				table.clear(evadeQueue)
			end
		else
			for i = #evadeQueue, 1, -1 do
				if now >= evadeQueue[i].at then
					table.remove(evadeQueue, i)
					doEvade()
				end
			end
		end
	end

	
	
	

	local lastAttackTry = 0
	local lastM2Try = 0
	local orbitAngle = 0

	local function facePosition(hrp, targetPos)
		local my = hrp.Position
		local flat = Vector3.new(targetPos.X, my.Y, targetPos.Z)
		local dir = flat - my
		local m = dir.Magnitude
		if m > 0.05 then
			
			
			if hrp.CFrame.LookVector:Dot(dir / m) < 0.995 then
				hrp.CFrame = CFrame.lookAt(my, flat)
			end
		end
	end

	local function findAttackTarget(range)
		local ch, hum, hrp = getChar()
		if not ch then
			return nil
		end
		local myPos = hrp.Position
		local best, bestD
		for _, t in ipairs(getPlayerTargets()) do
			if not (t.player and cfg.ignoreFriends and isFriendPlayer(t.player)) then
				local d = (t.root.Position - myPos).Magnitude
				if d <= range and (not bestD or d < bestD) then
					best, bestD = t, d
				end
			end
		end
		return best, bestD
	end

	local function canSwing(ch)
		if ch:GetAttribute("Equip") ~= true then
			return false
		end
		if ch:GetAttribute("Greenzone") == true or ch:GetAttribute("RpCombatLocked") == true then
			return false
		end
		return true
	end

	local function targetIsDisabled(tch)
		if not tch or not tch.Parent then
			return true
		end
		local names = { "Stunned", "Ragdoll", "Downed", "GuardBroken", "Parried", "CantAnything", "IFRAMES" }
		for i = 1, #names do
			if tch:GetAttribute(names[i]) == true then
				return true
			end
		end
		return false
	end

	local function targetFacingMe(tch, hrp)
		local tr = tch:FindFirstChild("HumanoidRootPart")
		if not tr then
			return false
		end
		local toMe = hrp.Position - tr.Position
		local m = toMe.Magnitude
		if m < 0.01 then
			return true
		end
		return tr.CFrame.LookVector:Dot(toMe.Unit) > 0.3
	end

	
	local function enemyAggro(now, tch, hrp)
		local e = lastEnemyWindup[tch.Name]
		if e and now - e.at < 2.0 then
			return true
		end
		local myPos = hrp.Position
		for name, info in pairs(lastEnemyWindup) do
			if now - info.at > 2.5 then
				lastEnemyWindup[name] = nil
			elseif info.char and info.char.Parent then
				local ar = info.char:FindFirstChild("HumanoidRootPart")
				if ar and (ar.Position - myPos).Magnitude < 9 then
					return true
				end
			end
		end
		return false
	end

	local function targetHardDisabled(tch)
		if not tch or not tch.Parent then
			return true
		end
		local names = { "Stunned", "Ragdoll", "Downed", "GuardBroken" }
		for i = 1, #names do
			if tch:GetAttribute(names[i]) == true then
				return true
			end
		end
		return false
	end

	
	
	
	
	
	local function safeToSwing(tch, hrp, now)
		if not cfg.autoParryEnabled then
			return true
		end
		if cfg.parryRageEnabled then
			if targetHardDisabled(tch) then
				return true
			end
			if not enemyAggro(now, tch, hrp) then
				return true
			end
			return false
		end
		if targetIsDisabled(tch) then
			return true
		end
		if now < parryPunishUntil then
			return true
		end
		if not enemyAggro(now, tch, hrp) then
			return true
		end
		return false
	end

	local function swingNow(now, withM2, tch, hrp)
		if cfg.autoParryEnabled and defensePending(now) then
			return
		end
		if cfg.autoParryEnabled and tch and hrp and not safeToSwing(tch, hrp, now) then
			return
		end
		
		
		if not inAttackLock(now) and now - lastAttackTry >= 0.13 then
			lastAttackTry = now
			if fireRaw("M1", "ServerCheck", nextSwingCount()) then
				stats.attackTries += 1
			end
		end
		if withM2 and now - lastM2Try >= 0.5 and not inAttackLock(now) then
			local ch = LP.Character
			if ch and ch:GetAttribute("M2Cooldown") ~= true then
				lastM2Try = now
				local cam = workspace.CurrentCamera
				local _, _, chrp = getChar()
				fireRaw("M2", "ServerCheck", cam and cam.CFrame.Position or (chrp and chrp.Position) or Vector3.zero, nil)
			end
		end
	end

	local function pickAutoTarget(hrp)
		local myPos = hrp.Position
		local best, bestD
		for _, t in ipairs(getPlayerTargets()) do
			local allowed = not (t.player and cfg.ignoreFriends and isFriendPlayer(t.player))
			if allowed and t.char:GetAttribute("Greenzone") ~= true then
				local d = (t.root.Position - myPos).Magnitude
				if not bestD or d < bestD then
					best, bestD = t, d
				end
			end
		end
		return best
	end

	local function processTargetRage(now, dt)
		if not cfg.targetRageEnabled then
			runtime.orbitTarget = nil
			return false
		end
		local ch, hum, hrp = getChar()
		if not ch then
			runtime.orbitTarget = nil
			return false
		end
		local targetName = cfg.targetPlayer
		local explicit = type(targetName) == "string" and targetName ~= "" and targetName ~= "(none)"
		local tch, th, tr
		if explicit then
			tch = findCharByName(targetName)
			th = tch and tch:FindFirstChildOfClass("Humanoid")
			tr = tch and tch:FindFirstChild("HumanoidRootPart")
			local tpPlayer = Players:FindFirstChild(targetName)
			if tpPlayer and cfg.ignoreFriends and isFriendPlayer(tpPlayer) then
				runtime.orbitTarget = nil
				return false
			end
			if th and tr and th.Health > 0 and tch:GetAttribute("Greenzone") == true then
				runtime.orbitTarget = tch.Name .. " (safe zone)"
				return true
			end
			if not (th and tr and th.Health > 0) then
				tch, th, tr = nil, nil, nil
			end
		end
		if not tch then
			
			local best = pickAutoTarget(hrp)
			if not best then
				runtime.orbitTarget = nil
				return false
			end
			tch, th, tr = best.char, best.hum, best.root
		end
		if not (th and tr) then
			runtime.orbitTarget = nil
			return false
		end
		local tp = tr.Position
		local radius = math.clamp(tonumber(cfg.orbitRadius) or 3.5, 1.5, 10)
		local spin = math.clamp(tonumber(cfg.orbitSpeed) or 12, 0, 40)
		orbitAngle = (orbitAngle + spin * math.clamp(dt or 0.016, 0.001, 0.1)) % (math.pi * 2)
		local dest = Vector3.new(tp.X + math.cos(orbitAngle) * radius, tp.Y, tp.Z + math.sin(orbitAngle) * radius)
		local jumpDist = (dest - hrp.Position).Magnitude
		
		
		if jumpDist > 5 or frameId % 2 == 0 then
			hrp.CFrame = CFrame.lookAt(dest, Vector3.new(tp.X, tp.Y, tp.Z))
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
		runtime.orbitTarget = tch.Name
		runtime.orbitAngle = orbitAngle
		if wantCombatEquip() then
			ensureEquipped()
		end
		if hum and hum.Sit then
			pcall(function()
				hum.Sit = false
				hum.Jump = true
			end)
		end
		if canSwing(ch) and tch:GetAttribute("IFRAMES") ~= true then
			swingNow(now, cfg.autoM2Enabled == true, tch, hrp)
		end
		return true
	end

	local function processCombat(now, dt)
		local ch, hum, hrp = getChar()
		if not ch then
			punishTarget = nil
			runtime.orbitTarget = nil
			return
		end
		if processTargetRage(now, dt) then
			return
		end
		local punishing = punishTarget ~= nil and now < punishTarget.expires
		if punishTarget and not punishing then
			punishTarget = nil
		end
		if not cfg.autoAttackEnabled and not punishing then
			if wantCombatEquip() then
				ensureEquipped()
			end
			return
		end
		if wantCombatEquip() then
			ensureEquipped()
		end
		local range = math.clamp(tonumber(cfg.autoAttackRange) or 7, 2, 30)
		local target, dist
		if punishing then
			local pch = findCharByName(punishTarget.name)
			local ph = pch and pch:FindFirstChildOfClass("Humanoid")
			local pr = pch and pch:FindFirstChild("HumanoidRootPart")
			if ph and pr and ph.Health > 0 then
				dist = (pr.Position - hrp.Position).Magnitude
				if dist <= range + 6 then
					target = { char = pch, root = pr, name = punishTarget.name }
				else
					punishTarget = nil
				end
			else
				punishTarget = nil
			end
		end
		if not target and cfg.autoAttackEnabled then
			target, dist = findAttackTarget(range)
		end
		if not target then
			return
		end
		facePosition(hrp, target.root.Position)
		local tch = target.char
		if not tch or not tch.Parent then
			return
		end
		if tch:GetAttribute("IFRAMES") == true then
			return
		end
		if not canSwing(ch) then
			return
		end
		swingNow(now, cfg.autoM2Enabled == true, tch, hrp)
	end

	
	
	

	local moveState = {
		walkHum = nil,
		savedWS = nil,
		jumpHum = nil,
		savedJP = nil,
		savedUseJP = nil,
		fly = false,
		flyHum = nil,
		flyHrp = nil,
	}

	local STUN_ATTRS = { "Stunned", "CantAnything", "Parried", "Ragdoll", "GrappleWinnerStun", "SpecTimeSlowed", "ParryAttackLockout", "BlockAttackLockout" }
	local function applyAntiStun()
		if not cfg.antiStunEnabled then
			return
		end
		local ch = LP.Character
		if not ch then
			return
		end
		local attacking = ch:GetAttribute("CombatAttacking") == true
		local clearedAny = false
		local clearedRagdoll = false
		for i = 1, #STUN_ATTRS do
			local name = STUN_ATTRS[i]
			if not (name == "CantAnything" and attacking) then
				local v = ch:GetAttribute(name)
				if v ~= nil and v ~= false then
					if name == "Ragdoll" then
						clearedRagdoll = true
					end
					clearedAny = true
					pcall(function()
						ch:SetAttribute(name, nil)
					end)
					stats.stunsCleared += 1
					if debugOn() then
						log("anti-stun cleared " .. name)
					end
				end
			end
		end
		if clearedAny then
			local hum = ch:FindFirstChildOfClass("Humanoid")
			if hum then
				
				
				local desired = cfg.walkSpeedEnabled and (tonumber(cfg.walkSpeed) or 24) or 16
				if (hum.WalkSpeed or 0) < desired then
					pcall(function()
						hum.WalkSpeed = desired
					end)
				end
				if clearedRagdoll then
					pcall(function()
						if not moveState.fly then
							hum.PlatformStand = false
						end
					end)
				end
				local st = hum:GetState()
				if clearedRagdoll
					or st == Enum.HumanoidStateType.Ragdoll
					or st == Enum.HumanoidStateType.FallingDown
					or st == Enum.HumanoidStateType.PlatformStanding
				then
					pcall(function()
						hum:ChangeState(Enum.HumanoidStateType.GettingUp)
					end)
				end
			end
		end
	end

	local function updateMovement(now, dt)
		applyAntiStun()
		local c = LP.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		local hrp = c and c:FindFirstChild("HumanoidRootPart")
		local alive = hum ~= nil and hrp ~= nil and hum.Health > 0

		if cfg.walkSpeedEnabled and alive then
			if moveState.walkHum ~= hum then
				moveState.walkHum = hum
				moveState.savedWS = hum.WalkSpeed
			end
			hum.WalkSpeed = math.clamp(tonumber(cfg.walkSpeed) or 24, 1, 500)
		elseif moveState.walkHum then
			if moveState.walkHum.Parent and moveState.savedWS then
				pcall(function()
					moveState.walkHum.WalkSpeed = moveState.savedWS
				end)
			end
			moveState.walkHum = nil
			moveState.savedWS = nil
		end

		if cfg.jumpPowerEnabled and alive then
			if moveState.jumpHum ~= hum then
				moveState.jumpHum = hum
				moveState.savedJP = hum.JumpPower
				moveState.savedUseJP = hum.UseJumpPower
			end
			hum.UseJumpPower = true
			hum.JumpPower = math.clamp(tonumber(cfg.jumpPower) or 60, 1, 1000)
		elseif moveState.jumpHum then
			local h = moveState.jumpHum
			if h.Parent then
				pcall(function()
					h.UseJumpPower = moveState.savedUseJP
					h.JumpPower = moveState.savedJP
				end)
			end
			moveState.jumpHum = nil
		end

		if cfg.flyEnabled and alive and not retreat.active then
			if not moveState.fly or moveState.flyHum ~= hum then
				moveState.fly = true
				moveState.flyHum = hum
				moveState.flyHrp = hrp
				pcall(function()
					hum.PlatformStand = true
				end)
			end
			local cam = workspace.CurrentCamera
			local dir = Vector3.zero
			if cam then
				local cf = cam.CFrame
				if UIS:IsKeyDown(Enum.KeyCode.W) then
					dir += cf.LookVector
				end
				if UIS:IsKeyDown(Enum.KeyCode.S) then
					dir -= cf.LookVector
				end
				if UIS:IsKeyDown(Enum.KeyCode.D) then
					dir += cf.RightVector
				end
				if UIS:IsKeyDown(Enum.KeyCode.A) then
					dir -= cf.RightVector
				end
			end
			if UIS:IsKeyDown(Enum.KeyCode.Space) then
				dir += Vector3.new(0, 1, 0)
			end
			if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
				dir -= Vector3.new(0, 1, 0)
			end
			local speed = math.clamp(tonumber(cfg.flySpeed) or 55, 5, 500)
			if dir.Magnitude > 0 then
				dir = dir.Unit * speed
			end
			local step = math.clamp(dt or 0.016, 0.001, 0.1)
			local newPos = hrp.Position + dir * step
			local floor = (workspace.FallenPartsDestroyHeight or -500) + 10
			if newPos.Y < floor then
				newPos = Vector3.new(newPos.X, floor, newPos.Z)
			end
			hrp.CFrame = CFrame.new(newPos) * (hrp.CFrame - hrp.Position)
			hrp.AssemblyLinearVelocity = dir
		elseif moveState.fly then
			local h = moveState.flyHum
			if h and h.Parent then
				pcall(function()
					h.PlatformStand = false
				end)
			end
			local r = moveState.flyHrp
			if r and r.Parent then
				pcall(function()
					r.AssemblyLinearVelocity = Vector3.zero
				end)
			end
			moveState.fly = false
			moveState.flyHum = nil
			moveState.flyHrp = nil
		end
	end

	local jumpConn = UIS.JumpRequest:Connect(function()
		if not running or not cfg.infiniteJumpEnabled then
			return
		end
		local ch, hum = getChar()
		if hum then
			pcall(function()
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end)
		end
	end)

	
	
	

	local teleportList = { "(none)" }
	local function refreshTeleportList()
		local names = { "(none)" }
		local others = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP then
				others[#others + 1] = p.Name
			end
		end
		table.sort(others)
		for _, n in ipairs(others) do
			names[#names + 1] = n
		end
		local changed = #names ~= #teleportList
		if not changed then
			for i = 1, #names do
				if names[i] ~= teleportList[i] then
					changed = true
					break
				end
			end
		end
		if not changed then
			return
		end
		teleportList = names
		for _, flag in ipairs({ "teleportTarget", "targetPlayer" }) do
			local info = elements[flag]
			if info and info.el then
				pcall(function()
					if type(info.el.Refresh) == "function" then
						info.el:Refresh(names)
					end
				end)
			end
		end
	end
	runtime.refreshPlayerLists = refreshTeleportList

	runtime.teleportTo = function(name)
		local ch, hum, hrp = getChar()
		if not ch then
			return false, "you are not spawned"
		end
		local target = findCharByName(name)
		local thrp = target and target:FindFirstChild("HumanoidRootPart")
		if not thrp then
			return false, tostring(name) .. " is not nearby"
		end
		hrp.CFrame = thrp.CFrame * CFrame.new(0, 0, 3)
		if moveState.flyHrp and moveState.fly then
			pcall(function()
				hrp.AssemblyLinearVelocity = Vector3.zero
			end)
		end
		return true, nil
	end

	
	
	

	local lastSafeCF = nil

	local function forceUnseat(hum)
		if hum and hum.Sit then
			pcall(function()
				hum.Sit = false
				hum.Jump = true
			end)
		end
	end

	local function processRetreat(now)
		local ch, hum, hrp = getChar()
		if not ch then
			if retreat.active then
				retreat.active = false
				retreat.returnCF = nil
				retreat.dest = nil
			end
			return false
		end
		local hpPct = (hum.Health / math.max(hum.MaxHealth, 1)) * 100
		if ch:GetAttribute("Greenzone") == true and not retreat.active then
			lastSafeCF = hrp.CFrame
		end
		if not cfg.autoRetreatEnabled then
			if retreat.active then
				retreat.active = false
				retreat.dest = nil
			end
			return false
		end
		if not retreat.active then
			local wantRetreat = cfg.targetRageEnabled or cfg.autoAttackEnabled or cfg.autoParryEnabled
			local lowAt = tonumber(cfg.retreatHpPercent) or 35
			if wantRetreat and hpPct <= lowAt and ch:GetAttribute("Greenzone") ~= true then
				retreat.active = true
				retreat.startedAt = now
				retreat.returnCF = hrp.CFrame
				local destPos
				if lastSafeCF then
					destPos = lastSafeCF.Position + Vector3.new(0, 3, 0)
				else
					destPos = hrp.Position + Vector3.new(0, 400, 0)
				end
				retreat.dest = CFrame.new(destPos)
				if blockActive then
					blockStop()
				end
				table.clear(parryQueue)
				table.clear(evadeQueue)
				stats.retreats = (stats.retreats or 0) + 1
				if debugOn() then
					log(string.format("retreat start hp=%.0f%% dest=%s", hpPct, tostring(destPos)))
				end
			else
				return false
			end
		end
		
		
		
		forceUnseat(hum)
		hrp.CFrame = retreat.dest
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		local elapsed = now - (retreat.startedAt or now)
		local returnAt = tonumber(cfg.retreatReturnHpPercent) or 80
		local maxWait = tonumber(cfg.retreatMaxWait) or 15
		if hpPct >= returnAt or elapsed >= maxWait then
			retreat.active = false
			local tch
			if cfg.targetRageEnabled then
				local targetName = cfg.targetPlayer
				if type(targetName) == "string" and targetName ~= "" and targetName ~= "(none)" then
					tch = findCharByName(targetName)
				end
				if not tch then
					local best = pickAutoTarget(hrp)
					if best then
						tch = best.char
					end
				end
			end
			local tr = tch and tch:FindFirstChild("HumanoidRootPart")
			if cfg.targetRageEnabled and tr then
				hrp.CFrame = tr.CFrame * CFrame.new(0, 0, 3)
			elseif retreat.returnCF then
				hrp.CFrame = retreat.returnCF
			end
			forceUnseat(hum)
			retreat.returnCF = nil
			retreat.dest = nil
			if debugOn() then
				log(string.format("retreat end hp=%.0f%% after %.1fs", hpPct, elapsed))
			end
		end
		return true
	end

	
	
	

	local reviveState = { char = nil, stage = 0, nextTryAt = 0 }

	local function processAutoRevive(now)
		if not cfg.autoReviveEnabled then
			reviveState.stage = 0
			return
		end
		local ch = LP.Character
		if not ch then
			return
		end
		local downed = ch:GetAttribute("Downed") == true
		if not downed then
			if reviveState.char == ch and reviveState.stage > 0 then
				stats.revives += 1
				if debugOn() then
					log("auto revive finished")
				end
			end
			reviveState.char = ch
			reviveState.stage = 0
			return
		end
		if reviveState.char ~= ch then
			reviveState.char = ch
			reviveState.stage = 0
			reviveState.nextTryAt = 0
		end
		if now < reviveState.nextTryAt then
			return
		end
		local remotes = RS:FindFirstChild("Remotes")
		if not remotes then
			return
		end
		if reviveState.stage == 0 then
			reviveState.stage = 1
			reviveState.nextTryAt = now + 0.6
			local rev = remotes:FindFirstChild("Revive")
			if rev then
				pcall(function()
					rev:FireServer()
				end)
			end
			if debugOn() then
				log("auto revive: tried self revive")
			end
		elseif reviveState.stage == 1 then
			reviveState.stage = 2
			reviveState.nextTryAt = now + 1.2
			local giveUp = remotes:FindFirstChild("KnockedGiveUp")
			if giveUp then
				pcall(function()
					giveUp:FireServer()
				end)
			end
			if debugOn() then
				log("auto revive: fired give up")
			end
		elseif reviveState.stage == 2 then
			reviveState.stage = 3
			reviveState.nextTryAt = now + 2.0
			local giveUp = remotes:FindFirstChild("KnockedGiveUp")
			if giveUp then
				pcall(function()
					giveUp:FireServer(0)
				end)
			end
			if debugOn() then
				log("auto revive: fired give up (0)")
			end
		else
			reviveState.stage = 1
			reviveState.nextTryAt = now + 2.0
			local giveUp = remotes:FindFirstChild("KnockedGiveUp")
			if giveUp then
				pcall(function()
					giveUp:FireServer(0.01, true)
				end)
			end
			if debugOn() then
				log("auto revive: fired give up (0.01, true)")
			end
		end
	end

	
	
	

	local function processLockOn(now)
		if not cfg.lockOnEnabled or retreat.active then
			return
		end
		if cfg.targetRageEnabled and runtime.orbitTarget ~= nil and not tostring(runtime.orbitTarget):find("safe zone") then
			return 
		end
		local ch, hum, hrp = getChar()
		if not ch then
			return
		end
		local tch
		local targetName = cfg.targetPlayer
		if type(targetName) == "string" and targetName ~= "" and targetName ~= "(none)" then
			tch = findCharByName(targetName)
			local th = tch and tch:FindFirstChildOfClass("Humanoid")
			if not (th and th.Health > 0) then
				tch = nil
			end
		end
		if not tch then
			local best, bestD
			for _, t in ipairs(getPlayerTargets()) do
				local d = (t.root.Position - hrp.Position).Magnitude
				if d <= 30 and (not bestD or d < bestD) then
					best, bestD = t, d
				end
			end
			tch = best and best.char
		end
		if not tch then
			return
		end
		local tr = tch:FindFirstChild("HumanoidRootPart")
		if not tr then
			return
		end
		facePosition(hrp, tr.Position)
	end

	
	
	

	local broadcastConn = nil
	local hitboxConn = nil

	local function installCombatListeners()
		if not bridge.ready then
			initBridge()
		end
		if not bridge.ready then
			return
		end
		if not broadcastConn and bridge.broadcast then
			broadcastConn = bridge.broadcast.OnClientEvent:Connect(function(key, a, b, c, d, e, f)
				if key == "M1Windup" then
					stats.windupsSeen += 1
					handleWindup(a, b, c, d, e, f)
				elseif key == "M1PerfectBlocked" or key == "M2PerfectBlocked" then
					if b == LP.Name then
						stats.parries += 1
						parryPunishUntil = os.clock() + 0.45
						if debugOn() then
							log("PARRIED " .. tostring(a) .. " (" .. tostring(key) .. ")")
						end
						if blockActive then
							blockStop()
						end
						handlePunish(a)
					end
				elseif key == "M1Blocked" or key == "M2Blocked" then
					if b == LP.Name then
						stats.blocks += 1
					end
				elseif key == "M1Hit" or key == "M2Hit" then
					if a == LP.Name then
						stats.hitsDealt += 1
					elseif b == LP.Name then
						stats.hitsTaken += 1
					end
				end
			end)
		end
		if not hitboxConn and bridge.hitboxes then
			hitboxConn = bridge.hitboxes.ChildAdded:Connect(function(part)
				if frameId < 0 then
					return
				end
				local ok, err = pcall(handleHitbox, part)
				if not ok and debugOn() then
					log("hitbox handler error:", err)
				end
			end)
		end
	end
	installCombatListeners()

	
	
	

	local lastHitboxEspAt = 0

	local function runtimeStep(dt)
		if not running then
			return
		end
		frameId += 1
		if not broadcastConn or not hitboxConn or not bridge.ready then
			installCombatListeners()
		end
		local now = os.clock()
		trackToken(LP.Character)
		pcall(processAutoRevive, now)
		local okRet, retreating = pcall(processRetreat, now)
		if not okRet then
			retreating = false
			if debugOn() then
				log("retreat error:", retreating)
			end
		end
		if not retreating then
			local okDef, errDef = pcall(processDefense, now)
			if not okDef and debugOn() then
				log("defense error:", errDef)
			end
			local okCmb, errCmb = pcall(processCombat, now, dt)
			if not okCmb and debugOn() then
				log("combat error:", errCmb)
			end
			local okLck, errLck = pcall(processLockOn, now)
			if not okLck and debugOn() then
				log("lockon error:", errLck)
			end
		end
		local okMov, errMov = pcall(updateMovement, now, dt)
		if not okMov and debugOn() then
			log("movement error:", errMov)
		end
		
		
		if frameId % 4 == 0 then
			renderESP()
		end
		if now - lastHitboxEspAt >= 0.25 then
			lastHitboxEspAt = now
			updateHitboxEsp()
		end
	end

	runtime.getQuickStats = function()
		local list = getPlayerTargets()
		local ch, hum, hrp = getChar()
		local origin = hrp and hrp.Position
		if not origin then
			local cam = workspace.CurrentCamera
			origin = cam and cam.CFrame.Position or Vector3.zero
		end
		local nearest = math.huge
		for _, info in ipairs(list) do
			local d = (info.root.Position - origin).Magnitude
			if d < nearest then
				nearest = d
			end
		end
		return #list, nearest
	end

	runtime.cleanupAll = function()
		if parryQueue then
			table.clear(parryQueue)
		end
		table.clear(evadeQueue)
		if blockActive then
			pcall(function()
				if bridge.server then
					bridge.server:FireServer({ Type = "Combat", Action = "Block", Func = "Deactivated" })
				end
			end)
			blockActive = false
			local ch = LP.Character
			if ch then
				pcall(function()
					ch:SetAttribute("Blocking", nil)
				end)
			end
		end
		if broadcastConn then
			pcall(function()
				broadcastConn:Disconnect()
			end)
			broadcastConn = nil
		end
		if hitboxConn then
			pcall(function()
				hitboxConn:Disconnect()
			end)
			hitboxConn = nil
		end
		if jumpConn then
			pcall(function()
				jumpConn:Disconnect()
			end)
			jumpConn = nil
		end
		if moveState.flyHum and moveState.flyHum.Parent then
			pcall(function()
				moveState.flyHum.PlatformStand = false
			end)
		end
		moveState.fly = false
		if moveState.walkHum and moveState.walkHum.Parent and moveState.savedWS then
			pcall(function()
				moveState.walkHum.WalkSpeed = moveState.savedWS
			end)
		end
		if moveState.jumpHum and moveState.jumpHum.Parent then
			pcall(function()
				moveState.jumpHum.UseJumpPower = moveState.savedUseJP
				moveState.jumpHum.JumpPower = moveState.savedJP
			end)
		end
		for char, _ in pairs(espEntries) do
			destroyEntry(char)
		end
		for part, adorn in pairs(hitboxAdorns) do
			pcall(function()
				adorn:Destroy()
			end)
			hitboxAdorns[part] = nil
		end
	end

	local okLoop = pcall(function()
		RunService.RenderStepped:Connect(function(dt)
			if not running then
				return
			end
			local ok, err = pcall(runtimeStep, dt)
			if not ok and not renderWarned then
				renderWarned = true
				log("render error:", err)
			end
		end)
	end)
	if not okLoop then
		log("failed to connect render loop")
	end
	bootMark("loops-started")
end





do
	local paraWarned = {}
	local paraLast = {}
	local function setParaDesc(el, text)
		if not el then
			return
		end
		if paraLast[el] == text then
			return
		end
		paraLast[el] = text
		local ok, err = pcall(function()
			el:SetDesc(text)
		end)
		if not ok then
			local key = tostring(el.Title)
			if not paraWarned[key] then
				paraWarned[key] = true
				log("Paragraph update failed (" .. key .. "):", err)
			end
		end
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
					value = tonumber(value) or default
					value = math.clamp(value, info.min, info.max)
					cfg[flag] = value
				elseif type(value) == type(default) then
					cfg[flag] = value
				end
			end
		end
		suppress -= 1

		
		if not COLOR_BY_NAME[cfg.espColorVisible] then
			cfg.espColorVisible = DEFAULTS.espColorVisible
		end
		if not COLOR_BY_NAME[cfg.espColorOccluded] then
			cfg.espColorOccluded = DEFAULTS.espColorOccluded
		end
		cfg.espMaxDist = math.clamp(tonumber(cfg.espMaxDist) or DEFAULTS.espMaxDist, 50, 2000)
		cfg.espTextSize = math.clamp(tonumber(cfg.espTextSize) or DEFAULTS.espTextSize, 10, 26)
		cfg.parryRange = math.clamp(tonumber(cfg.parryRange) or DEFAULTS.parryRange, 4, 30)
		cfg.parryLeadMs = math.clamp(tonumber(cfg.parryLeadMs) or DEFAULTS.parryLeadMs, 0, 140)
		cfg.evadeRange = math.clamp(tonumber(cfg.evadeRange) or DEFAULTS.evadeRange, 4, 30)
		cfg.autoAttackRange = math.clamp(tonumber(cfg.autoAttackRange) or DEFAULTS.autoAttackRange, 3, 20)
		cfg.orbitRadius = math.clamp(tonumber(cfg.orbitRadius) or DEFAULTS.orbitRadius, 2, 8)
		cfg.orbitSpeed = math.clamp(tonumber(cfg.orbitSpeed) or DEFAULTS.orbitSpeed, 0, 24)
		cfg.retreatHpPercent = math.clamp(tonumber(cfg.retreatHpPercent) or DEFAULTS.retreatHpPercent, 10, 80)
		cfg.retreatReturnHpPercent = math.clamp(tonumber(cfg.retreatReturnHpPercent) or DEFAULTS.retreatReturnHpPercent, 30, 100)
		cfg.retreatMaxWait = math.clamp(tonumber(cfg.retreatMaxWait) or DEFAULTS.retreatMaxWait, 3, 40)
		cfg.walkSpeed = math.clamp(tonumber(cfg.walkSpeed) or DEFAULTS.walkSpeed, 8, 200)
		cfg.jumpPower = math.clamp(tonumber(cfg.jumpPower) or DEFAULTS.jumpPower, 10, 400)
		cfg.flySpeed = math.clamp(tonumber(cfg.flySpeed) or DEFAULTS.flySpeed, 10, 300)
		if type(cfg.menuKey) ~= "string" then
			cfg.menuKey = DEFAULTS.menuKey
		end
		if type(cfg.teleportTarget) ~= "string" then
			cfg.teleportTarget = DEFAULTS.teleportTarget
		end
		if type(cfg.targetPlayer) ~= "string" then
			cfg.targetPlayer = DEFAULTS.targetPlayer
		end
		for _, flag in ipairs(ACTIVE_FLAGS) do
			cfg[flag] = cfg[flag] == true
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

	applyMenuKey = function()
		local name = cfg.menuKey
		local okK, keyCode = pcall(function()
			return Enum.KeyCode[name]
		end)
		if not okK or typeof(keyCode) ~= "EnumItem" then
			name = "RightShift"
			keyCode = Enum.KeyCode.RightShift
			cfg.menuKey = name
		end
		if Window then
			pcall(function()
				Window:SetToggleKey(keyCode)
			end)
		end
		setParaDesc(heroPara, "ESP, Auto Parry, Auto Evade and combat tools for Gakuran.\nPress " .. name .. " to open or close this menu. Unload lives in Settings.")
		setParaDesc(controlsPara, name .. " opens and closes the window. Drag the title bar to move it. The close (x) button only closes the window; use Unload below to stop the script cleanly.")
	end

	local function applyRuntimeFromConfig()
		applyMenuKey()
		if elements.menuKey then
			elements.menuKey.lastValue = cfg.menuKey
		end
		
		for _, flag in ipairs(ACTIVE_FLAGS) do
			if cfg[flag] then
				cfg[flag] = false
				setToggleProgrammatic(flag, false)
			end
		end
		activePreset = nil
		if refreshStatusUI then
			refreshStatusUI()
		end
	end

	local saveToken = 0

	saveConfigNow = function()
		if not configObj then
			return false
		end
		
		
		local staged = {}
		for _, flag in ipairs(ACTIVE_FLAGS) do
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
		notify("Config loaded", "Saved settings were applied. Active tools stay off until you turn them on.", "folder-open", 4, false)
	end

	resetConfigDefaults = function()
		suppress += 1
		for flag, info in pairs(elements) do
			local default = DEFAULTS[flag]
			cfg[flag] = default
			if info.kind == "slider" then
				suppress -= 1
				setSliderProgrammatic(flag, default)
				suppress += 1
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

	refreshStatusUI = function()
		if not running then
			return
		end
		local count, nearest = 0, math.huge
		if runtime.getQuickStats then
			local okS, c, n = pcall(runtime.getQuickStats)
			if okS then
				count = tonumber(c) or 0
				nearest = tonumber(n) or math.huge
			end
		end
		local active = {}
		if cfg.espEnabled then
			active[#active + 1] = "ESP"
		end
		if cfg.autoParryEnabled then
			active[#active + 1] = "Auto Parry"
		end
		if cfg.parryRageEnabled and cfg.autoParryEnabled then
			active[#active + 1] = "Rage parry"
		end
		if cfg.hitboxGuardEnabled and cfg.autoParryEnabled then
			active[#active + 1] = "Hitbox guard"
		end
		if cfg.autoEvadeEnabled then
			active[#active + 1] = "Auto Evade"
		end
		if cfg.antiStunEnabled then
			active[#active + 1] = "Anti-stun"
		end
		if cfg.autoPunishEnabled then
			active[#active + 1] = "Auto Punish"
		end
		if cfg.autoAttackEnabled then
			active[#active + 1] = "Auto Attack"
		end
		if cfg.targetRageEnabled then
			local tn = cfg.targetPlayer
			if type(tn) == "string" and tn ~= "" and tn ~= "(none)" then
				active[#active + 1] = "Rage on " .. tn
			else
				active[#active + 1] = "Rage target (pick a player)"
			end
		end
		if cfg.autoRetreatEnabled then
			active[#active + 1] = "Retreat when low"
		end
		if cfg.autoReviveEnabled then
			active[#active + 1] = "Auto revive"
		end
		if cfg.autoM2Enabled then
			active[#active + 1] = "Auto M2"
		end
		if cfg.walkSpeedEnabled then
			active[#active + 1] = "Walk speed"
		end
		if cfg.jumpPowerEnabled then
			active[#active + 1] = "Jump power"
		end
		if cfg.infiniteJumpEnabled then
			active[#active + 1] = "Infinite jump"
		end
		if cfg.flyEnabled then
			active[#active + 1] = "Fly"
		end
		local preset = activePreset
		if not preset then
			for _, flag in ipairs(ACTIVE_FLAGS) do
				if cfg[flag] then
					preset = "Custom"
					break
				end
			end
		end
		setParaDesc(overviewStatus, #active > 0 and table.concat(active, "  ·  ") or "Nothing active - pick a preset or turn features on.")
		setParaDesc(overviewPreset, "Preset: " .. tostring(preset or "none"))
		setParaDesc(
			overviewTargets,
			string.format(
				"Targets: %d  |  Nearest: %s  |  Session %s",
				count,
				nearest < math.huge and formatDistance(nearest) or "-",
				formatDuration(os.clock() - stats.sessionStart)
			)
		)
		setParaDesc(
			overviewStats,
			string.format(
				"Parries: %d  |  Blocks: %d  |  Hits: %d  |  Hits taken: %d  |  Attacks sent: %d  |  Teleports: %d",
				stats.parries,
				stats.blocks,
				stats.hitsDealt,
				stats.hitsTaken,
				stats.attackTries,
				stats.teleports
			)
		)
		setParaDesc(espTrackedPara, string.format("Tracking %d target%s  |  Nearest %s", count, count == 1 and "" or "s", nearest < math.huge and formatDistance(nearest) or "-"))
		do
			local parts = {}
			if cfg.autoParryEnabled then
				parts[#parts + 1] = string.format(
					"Auto Parry on  ·  range %d  ·  lead %dms  ·  %s",
					math.floor(tonumber(cfg.parryRange) or 10),
					math.floor(tonumber(cfg.parryLeadMs) or 40),
					cfg.parryFacingCheck and "facing check on" or "facing check off"
				)
				parts[#parts + 1] = cfg.hitboxGuardEnabled and "Hitbox guard on" or "Hitbox guard off"
				if cfg.parryRageEnabled then
					parts[#parts + 1] = "Rage parry on"
				end
			else
				parts[#parts + 1] = "Auto Parry: off"
			end
			parts[#parts + 1] = cfg.autoEvadeEnabled and string.format("Auto Evade on (range %d)", math.floor(tonumber(cfg.evadeRange) or 14)) or "Auto Evade off"
			parts[#parts + 1] = cfg.antiStunEnabled and "Anti-stun on" or "Anti-stun off"
			parts[#parts + 1] = cfg.autoPunishEnabled and "Auto Punish on" or "Auto Punish off"
			parts[#parts + 1] = string.format("Parries %d  ·  Parry blocks %d  ·  Evades %d", stats.parries, stats.parryTriggers, stats.evades)
			setParaDesc(parryStatusPara, table.concat(parts, "  ·  "))
		end
		do
			local parts = {}
			parts[#parts + 1] = cfg.autoAttackEnabled and string.format("Auto Attack on (range %d)", math.floor(tonumber(cfg.autoAttackRange) or 7)) or "Auto Attack: off"
			if cfg.targetRageEnabled then
				local tn = cfg.targetPlayer
				if type(tn) == "string" and tn ~= "" and tn ~= "(none)" then
					parts[#parts + 1] = string.format("Rage on %s  ·  orbit %.1f  ·  spin %d", tn, tonumber(cfg.orbitRadius) or 3.5, math.floor(tonumber(cfg.orbitSpeed) or 12))
				else
					parts[#parts + 1] = "Rage on target: pick a player below"
				end
			end
			if cfg.autoRetreatEnabled then
				parts[#parts + 1] = string.format("Retreat < %.0f%%  ·  return > %.0f%%", tonumber(cfg.retreatHpPercent) or 35, tonumber(cfg.retreatReturnHpPercent) or 80)
			end
			parts[#parts + 1] = cfg.autoM2Enabled and "Auto M2 on" or "Auto M2 off"
			setParaDesc(combatStatusPara, table.concat(parts, "  ·  "))
		end
		do
			local parts = {}
			if cfg.walkSpeedEnabled then
				parts[#parts + 1] = "Walk speed " .. tostring(math.floor(tonumber(cfg.walkSpeed) or 24))
			end
			if cfg.jumpPowerEnabled then
				parts[#parts + 1] = "Jump power " .. tostring(math.floor(tonumber(cfg.jumpPower) or 60))
			end
			if cfg.infiniteJumpEnabled then
				parts[#parts + 1] = "Infinite jump"
			end
			if cfg.flyEnabled then
				parts[#parts + 1] = "Fly " .. tostring(math.floor(tonumber(cfg.flySpeed) or 55))
			end
			setParaDesc(moveStatusPara, #parts > 0 and table.concat(parts, "  ·  ") or "Movement mods: off")
		end
	end

	applyPreset = function(name)
		if not running then
			return
		end
		local T = setToggleProgrammatic
		local S = setSliderProgrammatic
		local function clearActive()
			for _, flag in ipairs(ACTIVE_FLAGS) do
				T(flag, false)
			end
		end
		if name == "Legit (safe)" then
			clearActive()
			T("espEnabled", true)
			T("espBox", true)
			T("espFill", false)
			T("espName", true)
			T("espDistance", true)
			T("espHealth", true)
			T("espStyle", true)
			T("espStateTags", true)
			T("espHeadDot", true)
			T("espTracer", false)
			T("espHighlight", false)
			T("espOnlyVisible", false)
			T("espUseVisibleColor", true)
			T("espHitboxes", false)
			S("espMaxDist", 600)
			S("espTextSize", 15)
		elseif name == "Semi-legit" then
			clearActive()
			T("espEnabled", true)
			T("espBox", true)
			T("espFill", true)
			T("espName", true)
			T("espDistance", true)
			T("espHealth", true)
			T("espStyle", true)
			T("espStateTags", true)
			T("espHeadDot", true)
			T("espTracer", true)
			T("espHighlight", false)
			T("espOnlyVisible", false)
			T("espUseVisibleColor", true)
			T("espHitboxes", false)
			S("espMaxDist", 1000)
			S("espTextSize", 15)
			T("autoParryEnabled", true)
			T("hitboxGuardEnabled", true)
			T("autoEquipEnabled", true)
			T("autoEvadeEnabled", true)
			T("antiStunEnabled", true)
			T("autoPunishEnabled", false)
			T("autoAttackEnabled", false)
			T("targetRageEnabled", false)
			T("autoM2Enabled", false)
		elseif name == "Rage" then
			clearActive()
			T("espEnabled", true)
			T("espBox", true)
			T("espFill", true)
			T("espName", true)
			T("espDistance", true)
			T("espHealth", true)
			T("espStyle", true)
			T("espStateTags", true)
			T("espHeadDot", true)
			T("espTracer", true)
			T("espHighlight", false)
			T("espOnlyVisible", false)
			T("espUseVisibleColor", true)
			T("espHitboxes", false)
			S("espMaxDist", 450)
			S("espTextSize", 15)
			T("autoParryEnabled", true)
			T("parryRageEnabled", true)
			T("hitboxGuardEnabled", true)
			T("autoEquipEnabled", true)
			T("autoEvadeEnabled", true)
			T("antiStunEnabled", true)
			T("parryFacingCheck", true)
			T("ignoreFriends", true)
			S("parryLeadMs", 25)
			S("parryRange", 12)
			T("autoPunishEnabled", false)
			T("autoAttackEnabled", true)
			T("targetRageEnabled", true)
			T("lockOnEnabled", true)
			T("autoRetreatEnabled", true)
			S("retreatHpPercent", 35)
			S("retreatReturnHpPercent", 80)
			S("retreatMaxWait", 15)
			T("autoReviveEnabled", true)
			T("autoM2Enabled", true)
			T("walkSpeedEnabled", true)
			S("walkSpeed", 24)
			T("jumpPowerEnabled", true)
			S("jumpPower", 60)
			T("infiniteJumpEnabled", true)
			T("flyEnabled", false)
		else
			return
		end
		activePreset = name
		refreshStatusUI()
		scheduleSave()
		notify("Preset applied", name, "circle-play", 4, false)
	end

	applyParryPreset = function()
		if not running then
			return
		end
		local T = setToggleProgrammatic
		local S = setSliderProgrammatic
		T("autoParryEnabled", true)
		T("parryRageEnabled", true)
		T("hitboxGuardEnabled", true)
		T("autoEquipEnabled", true)
		T("autoEvadeEnabled", true)
		T("antiStunEnabled", true)
		T("parryFacingCheck", true)
		T("ignoreFriends", true)
		S("parryLeadMs", 25)
		S("parryRange", 12)
		activePreset = "Rage parry"
		refreshStatusUI()
		scheduleSave()
		notify("Max parry ready", "Rage parry is on: every swing in range gets parried and attacks hold back so you are always free to block.", "shield", 5, false)
	end

	panicAll = function()
		if not running then
			return
		end
		for _, flag in ipairs(ACTIVE_FLAGS) do
			setToggleProgrammatic(flag, false)
		end
		setToggleProgrammatic("espEnabled", false)
		activePreset = nil
		refreshStatusUI()
		scheduleSave()
		notify("Panic", "ESP and every combat and movement tool are off.", "circle-pause", 4, false)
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

	
	api.Unload = function()
		if not running then
			return
		end
		running = false
		if runtime.cleanupAll then
			pcall(runtime.cleanupAll)
		end
		if configObj then
			pcall(function()
				saveConfigNow()
			end)
		end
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

	api.Refresh = function()
		refreshStatusUI()
	end
	api.Preset = function(name)
		if name == "Rage parry" then
			applyParryPreset()
		else
			applyPreset(name)
		end
	end
	api.Panic = function()
		panicAll()
	end
	api.GetPreset = function()
		return activePreset
	end
	api.SaveConfig = function()
		return saveConfigNow()
	end
	api.LoadConfig = reloadConfigFromDisk
	api.ResetConfig = resetConfigDefaults
	api.TeleportTo = function(name)
		local ok, err = runtime.teleportTo(name)
		if ok then
			stats.teleports += 1
		end
		return ok, err
	end
	api.Config = cfg
	api.State = runtime
	api.Stats = stats
	api.Elements = elements
	api.Window = Window
	api.Version = VERSION
	genv[SCRIPT_KEY] = api

	
	applyMenuKey()
	if elements.menuKey then
		elements.menuKey.lastValue = cfg.menuKey
	end
	refreshStatusUI()

	
	if configObj then
		task.delay(0.9, function()
			if not running then
				configLoading = false
				return
			end
			syncConfigFromElements()
			configLoading = false
			applyRuntimeFromConfig()
			log("Config ready:", tostring(configObj.Path))
		end)
	else
		configLoading = false
	end

	
	task.spawn(function()
		local lastStatus = 0
		local lastList = 0
		while running do
			task.wait(0.35)
			if running then
				local now = os.clock()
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
							scheduleSave()
						else
							pcall(function()
								info.el:Set(info.lastValue)
							end)
							notify("Key not supported", "Choose a keyboard key for the menu toggle.", "triangle-alert", 4, false)
						end
					end
				end
				if now - lastStatus >= 0.4 then
					lastStatus = now
					refreshStatusUI()
				end
				if now - lastList >= 2.5 then
					lastList = now
					if runtime.refreshPlayerLists then
						pcall(runtime.refreshPlayerLists)
					end
				end
			end
		end
	end)

	bootMark("done")
	log(string.format("Loaded v%s for Gakuran. Press %s to toggle the menu; Unload is in Settings.", VERSION, tostring(cfg.menuKey)))
end
