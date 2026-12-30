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
local SCRIPT_KEY = "LunariumRivals"
local OLD_SCRIPT_KEYS = { "LunariumRivals" }
local WINDUI_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/main.lua"
local CONFIG_NAME = "rivals"
local VERSION = "1.1.0"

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

local BONE_OPTIONS = { "Head", "Body", "Closest" }

local ACTIVE_FLAGS = {
	"silentEnabled",
	"autoShootEnabled",
	"wallbangEnabled",
	"rapidFireEnabled",
	"infiniteAmmoEnabled",
	"noRecoilEnabled",
	"noSpreadEnabled",
	"fastReloadEnabled",
	"instantEquipEnabled",
	"infiniteJumpsEnabled",
	"fastProjectilesEnabled",
	"autoRespawnEnabled",
}

local DEFAULTS = {
	
	espEnabled = true,
	espBox = true,
	espFill = false,
	espName = true,
	espDistance = true,
	espHealth = true,
	espHeadDot = true,
	espTracer = false,
	espHighlight = false,
	espOnlyVisible = false,
	espShowTeammates = false,
	espUseVisibleColor = true,
	espColorVisible = "Lime",
	espColorOccluded = "Crimson",
	espColorTeam = "Cyan",
	espMaxDist = 800,
	espTextSize = 15,

	
	silentEnabled = false,
	silentFov = 180,
	silentMaxDist = 600,
	silentBone = "Closest",
	silentWallCheck = true,
	silentTeamCheck = true,
	silentShowFov = true,

	
	autoShootEnabled = false,
	autoShootFov = 120,
	autoShootMaxDist = 500,

	
	antiKatanaEnabled = true,
	wallbangEnabled = false,
	rapidFireEnabled = false,
	rapidFireMul = 5,
	infiniteAmmoEnabled = false,
	noRecoilEnabled = false,
	noSpreadEnabled = false,
	fastReloadEnabled = false,
	instantEquipEnabled = false,
	infiniteJumpsEnabled = false,
	fastProjectilesEnabled = false,
	autoRespawnEnabled = false,

	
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

local overviewStatus, overviewTargets, overviewPreset, espTrackedPara
local silentStatusPara, rageStatusPara, gunModsPara
local heroPara, controlsPara

local scheduleSave, saveConfigNow
local applyMenuKey
local reloadConfigFromDisk, resetConfigDefaults
local refreshStatusUI
local applyPreset, panicAll

local activePreset = nil
local runtime = {}
local stats = {
	sessionStart = os.clock(),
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
	if genv.__lunariumRivalsDebug == true then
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
		Author = "Rivals",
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






local overviewTab = Window:Tab({ Title = "Overview", Icon = "house" })
local overviewHero = overviewTab:Section({ Title = "lunarium.space" })
heroPara = overviewHero:Paragraph({
	Title = "Rivals hub",
	Desc = "ESP, silent aim and rage tools for Rivals.\nPress RightShift to open or close this menu. Unload lives in Settings.",
})
local overviewPresets = overviewTab:Section({ Title = "Presets", Icon = "zap", Opened = true })
overviewPresets:Paragraph({
	Title = "One click setups",
	Desc = "Legit (safe): ESP only.\nSemi-legit: ESP + silent aim with wall check.\nRage: full ESP, wide silent aim, wallbang, auto shoot, Anti-Katana and all gun mods.\nSilent aim targets the Closest hitbox to your crosshair by default.",
})
overviewPresets:Button({
	Title = "Legit (safe)",
	Desc = "ESP only, nothing touches your shots",
	Icon = "circle-play",
	Callback = function()
		applyPreset("Legit (safe)")
	end,
})
overviewPresets:Button({
	Title = "Semi-legit",
	Desc = "ESP + silent aim with wall check",
	Icon = "circle-play",
	Callback = function()
		applyPreset("Semi-legit")
	end,
})
overviewPresets:Button({
	Title = "Rage",
	Desc = "Wide silent aim, wallbang, auto shoot, Anti-Katana and every gun mod",
	Icon = "zap",
	Callback = function()
		applyPreset("Rage")
	end,
})
overviewPresets:Button({
	Title = "Panic - switch everything off",
	Desc = "Turns ESP, silent aim, auto shoot and every rage mod off",
	Icon = "circle-pause",
	Callback = function()
		panicAll()
	end,
})
overviewPreset = overviewPresets:Paragraph({ Title = "Current preset", Desc = "Preset: none" })

local overviewLive = overviewTab:Section({ Title = "Live Status" })
overviewStatus = overviewLive:Paragraph({ Title = "Active", Desc = "Nothing active - pick a preset or turn features on." })
overviewTargets = overviewLive:Paragraph({ Title = "Targets", Desc = "Targets: 0  |  Nearest: -" })


local espTab = Window:Tab({ Title = "ESP", Icon = "eye" })
local espMain = espTab:Section({
	Title = "ESP",
	Desc = "Target overlay drawn over every enemy in the match.",
	Icon = "eye",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(espMain, "espEnabled", "ESP enabled", "Master switch for every ESP element")
addToggle(espMain, "espBox", "Box", "2D box around each target's hitbox")
addToggle(espMain, "espFill", "Box fill", "Translucent fill inside the box")
addToggle(espMain, "espName", "Name", "Target name above the box")
addToggle(espMain, "espDistance", "Distance", "Live distance below the box")
addToggle(espMain, "espHealth", "Health bar", "Vertical health bar beside the box")
addToggle(espMain, "espHeadDot", "Head marker", "Dot on the target's head hitbox")
addToggle(espMain, "espTracer", "Snapline", "Line from the bottom of your screen to the target")
addToggle(espMain, "espHighlight", "3D highlight (chams)", "Colored highlight over the target's body")
addToggle(espMain, "espUseVisibleColor", "Different color when visible", "Use the visible color for targets in line of sight")
addToggle(espMain, "espOnlyVisible", "Only visible targets", "Hide targets that are behind cover")
addToggle(espMain, "espShowTeammates", "Show teammates", "Also draw your teammates")
espTrackedPara = espMain:Paragraph({ Title = "Tracked", Desc = "Tracking 0 targets" })

local espAppearance = espTab:Section({ Title = "ESP - Appearance", Icon = "palette" })
addDropdown(espAppearance, "espColorVisible", "Visible color", "Color for targets you can see", COLOR_NAMES)
addDropdown(espAppearance, "espColorOccluded", "Enemy color", "Color for targets behind cover", COLOR_NAMES)
addDropdown(espAppearance, "espColorTeam", "Teammate color", "Color for teammates when shown", COLOR_NAMES)
addSlider(espAppearance, "espTextSize", "Text size", "Name and distance text size", 10, 26, 1)
addSlider(espAppearance, "espMaxDist", "Max ESP distance", "Hide targets farther than this", 50, 2000, 10)


local silentTab = Window:Tab({ Title = "Silent Aim", Icon = "moon-star" })
local silentMain = silentTab:Section({
	Title = "Silent Aim",
	Desc = "Your shots land on the selected hitbox while your camera stays where you look.",
	Icon = "moon-star",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(silentMain, "silentEnabled", "Silent aim", "Redirects your shots to the best target inside the circle")
addSlider(silentMain, "silentFov", "FOV radius (pixels)", "Circle around the middle of the screen to look for targets", 10, 800, 5)
addSlider(silentMain, "silentMaxDist", "Max distance", "Ignore targets farther than this", 20, 1500, 10)
addDropdown(silentMain, "silentBone", "Hit part", "Closest: lands on the hitbox point nearest your crosshair. Head always aims for the head, Body for the body.", BONE_OPTIONS)
addToggle(silentMain, "silentWallCheck", "Wall check", "Only target enemies you can actually see")
addToggle(silentMain, "silentTeamCheck", "Team check", "Never target teammates")
addToggle(silentMain, "silentShowFov", "Show FOV circle", "Draw the silent aim circle on screen")
silentStatusPara = silentMain:Paragraph({ Title = "Status", Desc = "Silent aim: off" })
silentMain:Paragraph({
	Title = "Tip",
	Desc = "Closest (default) lands the shot on whichever hitbox is nearest your crosshair, without favoring the head - the most legit option. Head always targets the head for critical hits, Body targets the torso. Works with guns, the Bow and the Crossbow.",
})


local rageTab = Window:Tab({ Title = "Rage", Icon = "zap" })
local rageMain = rageTab:Section({
	Title = "Rage bot",
	Desc = "Automatic fire and target rules used by silent aim and auto shoot.",
	Icon = "zap",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(rageMain, "autoShootEnabled", "Auto shoot", "Fires your equipped weapon automatically when a target is inside the FOV")
addSlider(rageMain, "autoShootFov", "Auto shoot FOV radius (pixels)", "Circle around the middle of the screen for auto shoot", 10, 800, 5)
addSlider(rageMain, "autoShootMaxDist", "Auto shoot max distance", "Ignore targets farther than this", 20, 1500, 10)
addToggle(rageMain, "antiKatanaEnabled", "Anti-Katana", "Never targets enemies holding a Katana (they deflect shots back)")
addToggle(rageMain, "wallbangEnabled", "Wallbang", "Shoots through walls by starting the ray right in front of the target")
rageStatusPara = rageMain:Paragraph({ Title = "Status", Desc = "Auto shoot: off" })

local rageGunMods = rageTab:Section({
	Title = "Gun mods",
	Desc = "Weapon tweaks applied to every gun on your client.",
	Icon = "settings",
	Box = true,
	BoxBorder = true,
})
addToggle(rageGunMods, "rapidFireEnabled", "Rapid fire", "Cuts weapon fire cooldowns so guns shoot much faster")
addSlider(rageGunMods, "rapidFireMul", "Rapid fire multiplier", "How much faster weapons fire", 2, 20, 1)
addToggle(rageGunMods, "infiniteAmmoEnabled", "Infinite ammo", "Keeps your magazines full")
addToggle(rageGunMods, "noRecoilEnabled", "No recoil", "Removes weapon and camera recoil")
addToggle(rageGunMods, "noSpreadEnabled", "No spread", "Removes bullet spread")
addToggle(rageGunMods, "fastReloadEnabled", "Fast reload", "Shortens reload times")
addToggle(rageGunMods, "instantEquipEnabled", "Instant equip", "Almost no equip delay when switching weapons")
addToggle(rageGunMods, "infiniteJumpsEnabled", "Infinite double jumps", "Unlimited double jumps while holding a weapon")
addToggle(rageGunMods, "fastProjectilesEnabled", "Fast projectiles", "Makes arrows, rockets and other projectiles much faster")
gunModsPara = rageGunMods:Paragraph({ Title = "Status", Desc = "Gun mods: off" })

local rageAuto = rageTab:Section({ Title = "Automation", Icon = "refresh-cw" })
addToggle(rageAuto, "autoRespawnEnabled", "Auto respawn", "Presses respawn for you while you are waiting to respawn")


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
	local CS = CollectionService

	local renderWarned = false

	
	
	

	local gameModules = nil
	local hookInfo = {
		installed = false,
		startShoot = nil,
		finishShoot = nil,
		startAim = nil,
		finishAim = nil,
		debug = false,
		calls = 0,
		replaced = 0,
	}

	local function getGameModules()
		if gameModules then
			return gameModules
		end
		local okPS, ps = pcall(function()
			return LP:FindFirstChild("PlayerScripts")
		end)
		if not okPS or not ps then
			return nil
		end
		local mods = {}
		local function req(root, path)
			if not root then
				return nil
			end
			local node = root
			for _, part in ipairs(string.split(path, ".")) do
				node = node and node:FindFirstChild(part)
			end
			if not node then
				return nil
			end
			local ok, res = pcall(require, node)
			if ok then
				return res
			end
			return nil
		end
		mods.Utility = req(ReplicatedStorage, "Modules.Utility")
		mods.EnumLibrary = req(ReplicatedStorage, "Modules.EnumLibrary")
		mods.GameplayUtility = req(ReplicatedStorage, "Modules.GameplayUtility")
		mods.ItemLibrary = req(ReplicatedStorage, "Modules.ItemLibrary")
		mods.FighterController = req(ps, "Controllers.FighterController")
		mods.MechanicsController = req(ps, "Controllers.MechanicsController")
		local okUse, useItem = pcall(function()
			return ReplicatedStorage.Remotes.Replication.Fighter.UseItem
		end)
		mods.UseItem = okUse and useItem or nil
		local okRespawn, respawn = pcall(function()
			return ReplicatedStorage.Remotes.Duels.RespawnNow
		end)
		mods.RespawnRemote = okRespawn and respawn or nil
		gameModules = mods
		return mods
	end

	
	
	

	local function readTeamAttr(player)
		if not player then
			return nil
		end
		local ok, t = pcall(function()
			return player:GetAttribute("TeamID")
		end)
		if ok and typeof(t) == "string" and #t > 0 then
			return t
		end
		return nil
	end

	local function getLocalTeam()
		return readTeamAttr(LP)
	end

	local targetCache = setmetatable({}, { __mode = "k" })
	local entityStamp = -1
	local entityList = nil
	local frameId = 0

	local function getEntities()
		if entityStamp ~= frameId or entityList == nil then
			entityStamp = frameId
			entityList = CS:GetTagged("Entity")
		end
		return entityList
	end

	local function getTargetInfo(char)
		if char == nil or char == LP.Character then
			return nil
		end
		if not char.Parent or not char:IsDescendantOf(Workspace) then
			targetCache[char] = nil
			return nil
		end
		local info = targetCache[char]
		if info then
			if info.hum.Parent ~= char or info.root.Parent ~= char or info.head.Parent ~= char or info.body.Parent ~= char then
				targetCache[char] = nil
				info = nil
			end
		end
		if not info then
			local hum = char:FindFirstChildOfClass("Humanoid")
			local root = char:FindFirstChild("HumanoidRootPart")
			local head = char:FindFirstChild("HitboxHead") or char:FindFirstChild("Head")
			local body = char:FindFirstChild("HitboxBody") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
			if not (hum and root and head and body) then
				return nil
			end
			if not (head:IsA("BasePart") and body:IsA("BasePart") and root:IsA("BasePart")) then
				return nil
			end
			local player = nil
			pcall(function()
				player = Players:GetPlayerFromCharacter(char)
			end)
			local name = char.Name
			if player then
				local okDn, dn = pcall(function()
					return player.DisplayName
				end)
				if okDn and type(dn) == "string" and dn ~= "" then
					name = dn
				end
			end
			info = {
				char = char,
				hum = hum,
				root = root,
				head = head,
				body = body,
				headSmall = char:FindFirstChild("HitboxHeadSmall"),
				bodySmall = char:FindFirstChild("HitboxBodySmall"),
				player = player,
				name = name,
				fighter = nil,
				fighterAt = 0,
			}
			targetCache[char] = info
		end

		local myTeam = getLocalTeam()
		local theirTeam = readTeamAttr(info.player)
		info.teammate = myTeam ~= nil and theirTeam ~= nil and myTeam == theirTeam
		info.enemy = not info.teammate

		local hp = info.hum.Health
		local maxHp = info.hum.MaxHealth
		if type(hp) ~= "number" then
			hp = 100
		end
		if type(maxHp) ~= "number" or maxHp <= 0 then
			maxHp = 100
		end
		info.alive = hp > 0
		info.health = hp
		info.maxHealth = maxHp

		
		if info.player then
			local now = os.clock()
			if info.fighter == nil and now - info.fighterAt > 1 then
				info.fighterAt = now
				local m = gameModules or getGameModules()
				local fc = m and m.FighterController
				if fc and type(fc.GetFighter) == "function" then
					local okF, f = pcall(function()
						return fc:GetFighter(char)
					end)
					if okF and type(f) == "table" then
						info.fighter = f
					end
				end
			end
			local eq = info.fighter and info.fighter.EquippedItem
			info.equipped = eq and eq.Name or nil
			info.hasKatana = info.equipped == "Katana"
		else
			info.equipped = nil
			info.hasKatana = false
		end
		return info
	end

	local function collectTargets(includeTeammates, includeDead)
		local out = {}
		local localChar = LP.Character
		local seen = {}
		for _, char in ipairs(getEntities()) do
			if char ~= localChar and char:IsA("Model") and not seen[char] and char:IsDescendantOf(Workspace) then
				seen[char] = true
				local info = getTargetInfo(char)
				if info and (info.alive or includeDead) then
					if info.enemy then
						if info.alive then
							out[#out + 1] = info
						end
					elseif info.teammate and includeTeammates and info.alive then
						out[#out + 1] = info
					end
				end
			end
		end
		return out
	end

	
	
	

	local visParams = RaycastParams.new()
	visParams.IgnoreWater = true
	visParams.FilterType = Enum.RaycastFilterType.Exclude

	local function isPointVisible(origin, point, targetChar, localChar)
		local filter = {}
		if localChar then
			filter[#filter + 1] = localChar
		end
		local vm = Workspace:FindFirstChild("ViewModels")
		if vm then
			filter[#filter + 1] = vm
		end
		local proj = Workspace:FindFirstChild("CoreProjectile")
		if proj then
			filter[#filter + 1] = proj
		end
		visParams.FilterDescendantsInstances = filter
		local dir = point - origin
		if dir.Magnitude < 0.05 then
			return true
		end
		local ok, res = pcall(function()
			return Workspace:Raycast(origin, dir, visParams)
		end)
		if not ok or res == nil then
			return true
		end
		local hit = res.Instance
		if hit == targetChar or (hit and hit:IsDescendantOf(targetChar)) then
			return true
		end
		return false
	end

	
	
	

	
	local function getHitboxParts(info, bone)
		if bone == "Head" then
			local cached = info._partsHead
			if not cached then
				cached = { info.head }
				info._partsHead = cached
			end
			return cached
		elseif bone == "Body" then
			local cached = info._partsBody
			if not cached then
				cached = { info.body }
				info._partsBody = cached
			end
			return cached
		end
		local cached = info._partsClosest
		if cached then
			return cached
		end
		local parts = {}
		local seen = {}
		local function add(p)
			if p and p:IsA("BasePart") and p.Parent and not seen[p] then
				seen[p] = true
				parts[#parts + 1] = p
			end
		end
		add(info.head)
		add(info.body)
		add(info.headSmall)
		add(info.bodySmall)
		info._partsClosest = parts
		return parts
	end

	
	
	
	local function hitboxPointForRay(cam, part, origin, dir, center)
		local cf = part.CFrame
		local half = part.Size * 0.5
		local o = cf:PointToObjectSpace(origin)
		local d = cf:VectorToObjectSpace(dir)
		local tmin, tmax = 0, math.huge
		local intersects = true
		for _, axis in ipairs({ "X", "Y", "Z" }) do
			local oa = o[axis]
			local da = d[axis]
			local ha = half[axis]
			if math.abs(da) < 1e-6 then
				if oa < -ha or oa > ha then
					intersects = false
					break
				end
			else
				local t1 = (-ha - oa) / da
				local t2 = (ha - oa) / da
				if t1 > t2 then
					t1, t2 = t2, t1
				end
				if t1 > tmin then
					tmin = t1
				end
				if t2 < tmax then
					tmax = t2
				end
				if tmin > tmax then
					intersects = false
					break
				end
			end
		end

		local localPoint
		if intersects and tmax >= 0 then
			local t = tmin > 0 and tmin or tmax
			localPoint = o + d * t
		else
			intersects = false
			
			local t = math.clamp(-o:Dot(d), 0, 2000)
			local rayPoint = o + d * t
			localPoint = Vector3.new(
				math.clamp(rayPoint.X, -half.X, half.X),
				math.clamp(rayPoint.Y, -half.Y, half.Y),
				math.clamp(rayPoint.Z, -half.Z, half.Z)
			)
		end
		
		
		localPoint = Vector3.new(localPoint.X * 0.8, localPoint.Y * 0.8, localPoint.Z * 0.8)
		local worldPoint = cf:PointToWorldSpace(localPoint)
		local sp = cam:WorldToViewportPoint(worldPoint)
		if sp.Z <= 0 then
			return worldPoint, math.huge
		end
		local pixelDist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
		return worldPoint, pixelDist
	end

	local function selectTargetInFov(fovPx, maxDist, bone, wallCheck, teamCheck)
		local cam = Workspace.CurrentCamera
		if not cam then
			return nil
		end
		local vp = cam.ViewportSize
		local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
		local fov = math.clamp(tonumber(fovPx) or 180, 1, 5000)
		local maxD = tonumber(maxDist) or 600
		local camCF = cam.CFrame
		local camPos = camCF.Position
		local camDir = camCF.LookVector
		local localChar = LP.Character
		local localRoot = localChar and localChar:FindFirstChild("HumanoidRootPart")
		
		local visOrigin = (localRoot and localRoot:IsA("BasePart")) and localRoot.Position or camPos
		local includeMates = teamCheck == false
		local closestMode = bone ~= "Head" and bone ~= "Body"
		local skipKatana = cfg.antiKatanaEnabled == true
		local bestPart, bestName, bestDist, bestScore, bestPoint = nil, nil, 0, math.huge, nil
		for _, info in ipairs(collectTargets(includeMates, false)) do
			if not (skipKatana and info.hasKatana) then
				local dist = (info.root.Position - camPos).Magnitude
				if dist <= maxD then
					for _, part in ipairs(getHitboxParts(info, bone)) do
						if part and part:IsA("BasePart") and part.Parent then
							if closestMode then
								local point, score = hitboxPointForRay(cam, part, camPos, camDir, center)
								if score <= fov and score < bestScore then
									if (not wallCheck) or isPointVisible(visOrigin, point, info.char, localChar) then
										bestScore = score
										bestPart = part
										bestName = info.name
										bestDist = dist
										bestPoint = point
									end
								end
							else
								local sp, onScreen = cam:WorldToViewportPoint(part.Position)
								if onScreen and sp.Z > 0 then
									local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
									if d <= fov and d < bestScore then
										if (not wallCheck) or isPointVisible(visOrigin, part.Position, info.char, localChar) then
											bestScore = d
											bestPart = part
											bestName = info.name
											bestDist = dist
											bestPoint = part.Position
										end
									end
								end
							end
						end
					end
				end
			end
		end
		return bestPart, bestName, bestDist, bestPoint
	end

	local function buildAimCamData(origin, part, aimPoint, wallbang)
		if not (origin and part and part.Parent) then
			return nil
		end
		local m = getGameModules()
		local U = m and m.Utility
		if not (U and type(U.EncodeCFrame) == "function") then
			return nil
		end
		local targetPos = aimPoint or part.Position
		local shotOrigin = origin
		if wallbang then
			
			
			local dir = targetPos - origin
			local mag = dir.Magnitude
			if mag > 1.5 then
				shotOrigin = targetPos - (dir / mag) * 2.5
			end
		end
		local ok, data = pcall(function()
			local cf = part.CFrame
			local look = CFrame.lookAt(shotOrigin, targetPos)
			local d = {}
			d[utf8.char(1)] = {
				[utf8.char(0)] = U:EncodeCFrame(look),
				[utf8.char(1)] = U:EncodeCFrame(look),
				[utf8.char(2)] = part,
				[utf8.char(3)] = U:EncodeCFrame(cf:ToObjectSpace(CFrame.new(targetPos))),
			}
			return d
		end)
		if ok then
			return data
		end
		return nil
	end

	
	
	local function computeSilentCamData()
		local wallCheck = cfg.silentWallCheck == true and not cfg.wallbangEnabled
		local part, name, dist, point = selectTargetInFov(cfg.silentFov, cfg.silentMaxDist, cfg.silentBone, wallCheck, cfg.silentTeamCheck)
		runtime.silentTargetPart = part
		runtime.silentTargetName = name
		runtime.silentTargetDist = dist
		runtime.silentTargetPoint = point
		if part and part.Parent then
			local char = LP.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") then
				runtime.silentCamData = buildAimCamData(root.Position, part, point, cfg.wallbangEnabled == true)
				return runtime.silentCamData
			end
		end
		runtime.silentCamData = nil
		return nil
	end

	
	
	
	
	
	
	
	
	

	local oldIndex = nil
	local wrappedFire = nil

	local function describeCam(v)
		if type(v) ~= "table" then
			return typeof(v)
		end
		local parts = {}
		local n = 0
		for k, val in pairs(v) do
			n += 1
			if n <= 8 then
				local ks = (type(k) == "string" and #k <= 2) and tostring(string.byte(k, 1)) or tostring(k)
				local extra = ""
				if type(val) == "table" then
					extra = "{" .. tostring(val[utf8.char(0)]) .. "}"
				end
				parts[#parts + 1] = ks .. ":" .. typeof(val) .. extra
			end
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	end

	local function installHook()
		if hookInfo.installed then
			return true
		end
		if type(hookmetamethod) ~= "function" then
			return false
		end
		local m = getGameModules()
		if not m then
			return false
		end
		local UseItem = m.UseItem
		local EL = m.EnumLibrary
		if not (UseItem and EL and type(EL.ToEnum) == "function") then
			return false
		end
		local okEnum, startShoot = pcall(function()
			return EL:ToEnum("StartShooting")
		end)
		if not okEnum or startShoot == nil then
			return false
		end
		local okRelease, finishAim = pcall(function()
			return EL:ToEnum("FinishAiming")
		end)
		local okFinishShoot, finishShoot = pcall(function()
			return EL:ToEnum("FinishShooting")
		end)
		local okStartAim, startAim = pcall(function()
			return EL:ToEnum("StartAiming")
		end)
		hookInfo.startShoot = startShoot
		hookInfo.finishShoot = okFinishShoot and finishShoot or nil
		hookInfo.startAim = okStartAim and startAim or nil
		hookInfo.finishAim = okRelease and finishAim or nil
		hookInfo.debug = genv.__lunariumRivalsDebug == true
		local camKey = utf8.char(1)

		local function getWrapper(orig)
			if wrappedFire ~= nil then
				return wrappedFire
			end
			if type(orig) ~= "function" then
				return orig
			end
			wrappedFire = newcclosure(function(...)
				local args = table.pack(...)
				local offset = (args[1] == UseItem) and 1 or 0
				local enumVal = args[offset + 2]
				local camIdx = offset + 3
				local camArg = args[camIdx]
				
				local camShaped = type(camArg) == "table" and type(camArg[camKey]) == "table"
				local kind = nil
				if enumVal ~= nil then
					if enumVal == hookInfo.startShoot then
						kind = "StartShooting"
					elseif hookInfo.finishAim ~= nil and enumVal == hookInfo.finishAim and camArg ~= nil then
						kind = "FinishAiming"
					elseif hookInfo.finishShoot ~= nil and enumVal == hookInfo.finishShoot and camShaped then
						kind = "FinishShooting"
					elseif hookInfo.startAim ~= nil and enumVal == hookInfo.startAim and camShaped then
						kind = "StartAiming"
					end
				end
				local replaced = false
				if running and cfg.silentEnabled and kind ~= nil then
					
					
					local newCam = computeSilentCamData()
					if newCam ~= nil then
						if hookInfo.debug then
							log("UseItem", kind, "orig:", describeCam(camArg))
						end
						args[camIdx] = newCam
						replaced = true
					end
				end
				if kind ~= nil then
					hookInfo.calls += 1
					if replaced then
						hookInfo.replaced += 1
					end
					if hookInfo.debug then
						log(
							"UseItem",
							kind,
							"silent=" .. tostring(cfg.silentEnabled),
							"replaced=" .. tostring(replaced),
							"target=" .. tostring(runtime.silentTargetName)
						)
					end
				end
				if replaced then
					return orig(table.unpack(args, 1, args.n))
				end
				return orig(...)
			end)
			return wrappedFire
		end

		local okHook = pcall(function()
			oldIndex = hookmetamethod(game, "__index", function(self, key)
				if self == UseItem and key == "FireServer" then
					return getWrapper(oldIndex(self, key))
				end
				return oldIndex(self, key)
			end)
		end)
		if not okHook or oldIndex == nil then
			oldIndex = nil
			return false
		end
		hookInfo.installed = true
		log("Silent aim hook installed.")
		return true
	end

	
	
	

	local WEAPON_FIELDS = {
		"ShootCooldown", "BurstCooldown", "QuickShotCooldown", "AttackCooldown", "EquipCooldown",
		"ShootRecoil", "ShootSpread", "AimSpreadMultiplier", "ShootSpreadPerVelocityUnit",
		"ShootSpreadPerVelocityLimit", "QuickShotSpread", "MaxAmmo", "MaxAmmoReserve",
		"ProjectileSpeed", "MaxDoubleJumps", "ShootCameraDisplacementRecoil",
		"ShootCameraDisplacementRecoilWhileAiming",
	}

	local weaponOriginals = setmetatable({}, { __mode = "k" })

	local function cloneReloadTables(tbl)
		local out = {}
		for key, list in pairs(tbl) do
			if type(list) == "table" then
				local listClone = {}
				for i, file in pairs(list) do
					if type(file) == "table" then
						local fc = {}
						for fk, fv in pairs(file) do
							fc[fk] = fv
						end
						listClone[i] = fc
					else
						listClone[i] = file
					end
				end
				out[key] = listClone
			else
				out[key] = list
			end
		end
		return out
	end

	local function snapshotWeaponInfo(info)
		local originals = { fields = {}, reloadRef = nil, reloadFiles = nil }
		for _, field in ipairs(WEAPON_FIELDS) do
			local v = info[field]
			if v ~= nil then
				originals.fields[field] = v
			end
		end
		if type(info.ReloadFiles) == "table" then
			originals.reloadRef = info.ReloadFiles
			originals.reloadFiles = cloneReloadTables(info.ReloadFiles)
		end
		weaponOriginals[info] = originals
		return originals
	end

	local function applyWeaponModsTo(info)
		local originals = weaponOriginals[info]
		if not originals then
			originals = snapshotWeaponInfo(info)
		end
		
		for field, value in pairs(originals.fields) do
			info[field] = value
		end
		if originals.reloadRef ~= nil then
			info.ReloadFiles = originals.reloadRef
		end

		local function setNum(field, value)
			if type(originals.fields[field]) == "number" then
				info[field] = value
			end
		end

		if cfg.rapidFireEnabled then
			local mul = math.clamp(tonumber(cfg.rapidFireMul) or 5, 1, 50)
			if mul > 1 then
				for _, field in ipairs({ "ShootCooldown", "BurstCooldown", "QuickShotCooldown", "AttackCooldown" }) do
					local base = originals.fields[field]
					if type(base) == "number" and base > 0 then
						info[field] = math.max(base / mul, 0.01)
					end
				end
			end
		end
		if cfg.instantEquipEnabled then
			setNum("EquipCooldown", 0.01)
		end
		if cfg.noRecoilEnabled then
			setNum("ShootRecoil", 0)
			if typeof(originals.fields.ShootCameraDisplacementRecoil) == "Vector2" then
				info.ShootCameraDisplacementRecoil = Vector2.new(0, 0)
			end
			if typeof(originals.fields.ShootCameraDisplacementRecoilWhileAiming) == "Vector2" then
				info.ShootCameraDisplacementRecoilWhileAiming = Vector2.new(0, 0)
			end
		end
		if cfg.noSpreadEnabled then
			setNum("ShootSpread", 0)
			setNum("QuickShotSpread", 0)
			setNum("AimSpreadMultiplier", 0)
			setNum("ShootSpreadPerVelocityUnit", 0)
			setNum("ShootSpreadPerVelocityLimit", 0)
		end
		if cfg.infiniteJumpsEnabled then
			setNum("MaxDoubleJumps", math.huge)
		end
		if cfg.fastProjectilesEnabled and type(originals.fields.ProjectileSpeed) == "number" then
			info.ProjectileSpeed = 5000
		end
		if cfg.infiniteAmmoEnabled then
			setNum("MaxAmmo", 9999)
			setNum("MaxAmmoReserve", 9999)
		end
		if cfg.fastReloadEnabled and originals.reloadFiles ~= nil then
			local clone = cloneReloadTables(originals.reloadFiles)
			for _, list in pairs(clone) do
				if type(list) == "table" then
					for _, file in pairs(list) do
						if type(file) == "table" then
							for _, field in ipairs({ "Length", "StartLength", "SegmentLength", "FinishLength" }) do
								if type(file[field]) == "number" and file[field] > 0 then
									file[field] = 0.05
								end
							end
							for _, field in ipairs({ "ActionTimestamp", "StartActionTimestamp", "SegmentActionTimestamp", "FinishActionTimestamp" }) do
								if type(file[field]) == "number" and file[field] > 0 then
									file[field] = 0.01
								end
							end
						end
					end
				end
			end
			info.ReloadFiles = clone
		end
	end

	local lastModsSig = nil

	local function refreshWeaponMods()
		local sig = table.concat({
			tostring(cfg.rapidFireEnabled), tostring(cfg.rapidFireMul),
			tostring(cfg.instantEquipEnabled), tostring(cfg.noRecoilEnabled), tostring(cfg.noSpreadEnabled),
			tostring(cfg.infiniteJumpsEnabled), tostring(cfg.fastProjectilesEnabled),
			tostring(cfg.infiniteAmmoEnabled), tostring(cfg.fastReloadEnabled),
		}, "|")
		if sig == lastModsSig then
			return
		end
		lastModsSig = sig
		local m = getGameModules()
		local IL = m and m.ItemLibrary
		if not (IL and type(IL.Items) == "table") then
			return
		end
		for _, info in pairs(IL.Items) do
			if type(info) == "table" then
				pcall(applyWeaponModsTo, info)
			end
		end
	end

	local function restoreWeaponMods()
		lastModsSig = nil
		for info, originals in pairs(weaponOriginals) do
			if type(info) == "table" then
				for field, value in pairs(originals.fields) do
					pcall(function()
						info[field] = value
					end)
				end
				if originals.reloadRef ~= nil then
					pcall(function()
						info.ReloadFiles = originals.reloadRef
					end)
				end
			end
		end
		weaponOriginals = setmetatable({}, { __mode = "k" })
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
	local ESP_KEYS = { "fill", "box", "tracer", "healthBg", "healthBar", "headDot", "name", "dist" }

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

	local function renderESP()
		if not hasDrawing then
			return
		end
		local cam = Workspace.CurrentCamera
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
			local list = collectTargets(cfg.espShowTeammates == true, false)
			local localChar = LP.Character
			local maxDist = tonumber(cfg.espMaxDist) or 800
			local textSize = math.clamp(tonumber(cfg.espTextSize) or 15, 8, 32)
			local visColor = COLOR_BY_NAME[cfg.espColorVisible] or Color3.fromRGB(110, 255, 110)
			local occColor = COLOR_BY_NAME[cfg.espColorOccluded] or Color3.fromRGB(255, 70, 80)
			local teamColor = COLOR_BY_NAME[cfg.espColorTeam] or Color3.fromRGB(0, 230, 255)
			local needVis = cfg.espUseVisibleColor == true or cfg.espOnlyVisible == true
			local now = os.clock()
			local tracerOrigin = Vector2.new(vpX * 0.5, vpY)

			for _, info in ipairs(list) do
				local char = info.char
				local rootPos = info.root.Position
				local toRoot = rootPos - camPos
				local dist = toRoot.Magnitude
				local draw = false
				if dist <= maxDist and toRoot:Dot(camLook) > -2 then
					
					
					local csp, con = cam:WorldToViewportPoint(rootPos)
					draw = con
						or (csp.X > -vpX * 0.5 and csp.X < vpX * 1.5 and csp.Y > -vpY * 0.5 and csp.Y < vpY * 1.5)
				end
				if draw then
					local pts = {}
					addHitboxCorners(info.body, pts, cam)
					addHitboxCorners(info.head, pts, cam)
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
									if not e.visAt or now - e.visAt > 0.09 then
										e.visible = isPointVisible(camPos, headPos, char, localChar)
										e.visAt = now
									end
									vis = e.visible ~= false
								end
								if cfg.espOnlyVisible and not vis then
									hideEntry(e)
								else
									activeSet[char] = true
									local color = info.teammate and teamColor or ((cfg.espUseVisibleColor and vis) and visColor or occColor)
									local pos = Vector2.new(minX, minY)
									local size = Vector2.new(maxX - minX, maxY - minY)
									local cx = (minX + maxX) * 0.5
									if e.box then
										e.box.Position = pos
										e.box.Size = size
										e.box.Color = color
										e.box.Thickness = 2
										e.box.Visible = cfg.espBox == true
									end
									if e.fill then
										e.fill.Position = pos
										e.fill.Size = size
										e.fill.Color = color
										e.fill.Visible = cfg.espFill == true and cfg.espBox == true
									end
									if e.healthBg then
										e.healthBg.Position = Vector2.new(minX - 6, minY)
										e.healthBg.Size = Vector2.new(3, maxY - minY)
										e.healthBg.Visible = cfg.espHealth == true and cfg.espBox == true
									end
									if e.healthBar then
										local frac = math.clamp((info.health or 1) / (info.maxHealth or 1), 0, 1)
										local bh = (maxY - minY) * frac
										e.healthBar.Position = Vector2.new(minX - 6, maxY - bh)
										e.healthBar.Size = Vector2.new(3, bh)
										e.healthBar.Color = Color3.fromRGB(255, 70, 70):Lerp(Color3.fromRGB(90, 240, 120), frac)
										e.healthBar.Visible = cfg.espHealth == true and cfg.espBox == true
									end
									if e.name then
										e.name.Text = info.name
										e.name.Size = textSize
										e.name.Position = Vector2.new(cx, minY - 4 - textSize * 0.62)
										e.name.Color = color
										e.name.Visible = cfg.espName == true
									end
									if e.dist then
										local ds = math.max(11, textSize - 3)
										e.dist.Text = formatDistance(dist)
										e.dist.Size = ds
										e.dist.Position = Vector2.new(cx, maxY + 4 + ds * 0.62)
										e.dist.Color = color
										e.dist.Visible = cfg.espDistance == true
									end
									if e.tracer then
										e.tracer.From = tracerOrigin
										e.tracer.To = Vector2.new(cx, maxY)
										e.tracer.Color = color
										e.tracer.Visible = cfg.espTracer == true
									end
									if e.headDot then
										local hsp, onScreen = cam:WorldToViewportPoint(headPos)
										if onScreen and hsp.Z > 0 then
											e.headDot.Position = Vector2.new(hsp.X, hsp.Y)
											e.headDot.Radius = math.max(2, textSize * 0.16)
											e.headDot.Color = color
											e.headDot.Visible = cfg.espHeadDot == true
										else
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
			if not char.Parent or not char:IsDescendantOf(Workspace) then
				destroyEntry(char)
			elseif not activeSet[char] then
				hideEntry(e)
			end
		end
	end

	
	
	

	local silentCircle = makeDrawing("Circle", { Filled = false, Thickness = 1.5, Transparency = 1, NumSides = 64, Visible = false, ZIndex = 2 })
	local autoCircle = makeDrawing("Circle", { Filled = false, Thickness = 1.5, Transparency = 1, NumSides = 64, Visible = false, ZIndex = 2 })

	local function updateFovCircles()
		if not hasDrawing then
			return
		end
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
		if silentCircle then
			if cfg.silentEnabled and cfg.silentShowFov then
				silentCircle.Position = center
				silentCircle.Radius = math.clamp(tonumber(cfg.silentFov) or 180, 4, 2000)
				silentCircle.Color = Color3.fromHex("#f59e0b")
				silentCircle.Visible = true
			else
				silentCircle.Visible = false
			end
		end
		if autoCircle then
			if cfg.autoShootEnabled then
				autoCircle.Position = center
				autoCircle.Radius = math.clamp(tonumber(cfg.autoShootFov) or 120, 4, 2000)
				autoCircle.Color = Color3.fromHex("#ef4444")
				autoCircle.Visible = true
			else
				autoCircle.Visible = false
			end
		end
	end

	
	
	

	local lastAutoShoot = 0
	local lastAutoRespawn = 0
	local lastModsCheck = 0

	local function runtimeStep()
		if not running then
			return
		end
		frameId += 1
		local now = os.clock()

		
		if now - lastModsCheck >= 0.2 then
			lastModsCheck = now
			pcall(refreshWeaponMods)
		end

		
		
		if cfg.silentEnabled then
			computeSilentCamData()
		else
			runtime.silentTargetPart = nil
			runtime.silentTargetName = nil
			runtime.silentTargetDist = nil
			runtime.silentTargetPoint = nil
			runtime.silentCamData = nil
		end

		
		if cfg.autoShootEnabled then
			local wallCheck = cfg.silentWallCheck == true and not cfg.wallbangEnabled
			local part, name, dist = selectTargetInFov(cfg.autoShootFov, cfg.autoShootMaxDist, cfg.silentBone, wallCheck, true)
			runtime.autoShootTargetPart = part
			runtime.autoShootTargetName = name
			runtime.autoShootTargetDist = dist
		else
			runtime.autoShootTargetPart = nil
			runtime.autoShootTargetName = nil
		end

		renderESP()
		updateFovCircles()

		
		
		if cfg.autoShootEnabled and runtime.autoShootTargetPart and runtime.autoShootTargetPart.Parent then
			local interval = cfg.rapidFireEnabled and 0.02 or 0.06
			if now - lastAutoShoot >= interval and not runtime.autoCharging then
				local m = getGameModules()
				local MC = m and m.MechanicsController
				local FC = m and m.FighterController
				local lf = FC and FC.LocalFighter
				local okLf, equipped = pcall(function()
					return lf and lf.EquippedItem
				end)
				if MC and type(MC.EquippedItemInput) == "function" and okLf and equipped ~= nil then
					local okInfo, info = pcall(function()
						return equipped.Info
					end)
					local chargeWeapon = okInfo and type(info) == "table" and info.ChargeLevelTimestamps ~= nil
					if chargeWeapon then
						local okStart = pcall(function()
							MC:EquippedItemInput("StartAiming")
						end)
						if okStart then
							lastAutoShoot = now
							runtime.autoCharging = true
							task.delay(0.45, function()
								runtime.autoCharging = false
								lastAutoShoot = os.clock()
								if running and cfg.autoShootEnabled and runtime.autoShootTargetPart and runtime.autoShootTargetPart.Parent then
									pcall(function()
										MC:EquippedItemInput("FinishAiming")
									end)
								end
							end)
						end
					else
						local okStart = pcall(function()
							MC:EquippedItemInput("StartShooting")
						end)
						if okStart then
							lastAutoShoot = now
						end
					end
				end
			end
		end

		
		if cfg.autoRespawnEnabled and now - lastAutoRespawn >= 1 then
			lastAutoRespawn = now
			local m = getGameModules()
			local fc = m and m.FighterController
			local lf = fc and fc.LocalFighter
			if lf and m.RespawnRemote then
				local okAlive, alive = pcall(function()
					return lf:IsAlive()
				end)
				if okAlive and alive == false then
					pcall(function()
						m.RespawnRemote:FireServer()
					end)
				end
			end
		end
	end

	
	
	

	runtime.getQuickStats = function()
		local list = collectTargets(true, false)
		local cam = Workspace.CurrentCamera
		local camPos = cam and cam.CFrame.Position or Vector3.zero
		local nearest = math.huge
		for _, info in ipairs(list) do
			local d = (info.root.Position - camPos).Magnitude
			if d < nearest then
				nearest = d
			end
		end
		return #list, nearest
	end

	runtime.cleanupAll = function()
		runtime.autoCharging = false
		for char, _ in pairs(espEntries) do
			destroyEntry(char)
		end
		removeDrawing(silentCircle)
		removeDrawing(autoCircle)
		silentCircle = nil
		autoCircle = nil
		if oldIndex then
			local old = oldIndex
			oldIndex = nil
			pcall(function()
				hookmetamethod(game, "__index", old)
			end)
		end
		wrappedFire = nil
		pcall(restoreWeaponMods)
	end

	
	
	

	pcall(installHook)

	local okLoop = pcall(function()
		RunService.RenderStepped:Connect(function()
			if not running then
				return
			end
			local ok, err = pcall(runtimeStep)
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
	local function setParaDesc(el, text)
		if not el then
			return
		end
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
		if not COLOR_BY_NAME[cfg.espColorTeam] then
			cfg.espColorTeam = DEFAULTS.espColorTeam
		end
		local function validBone(v)
			for _, b in ipairs(BONE_OPTIONS) do
				if b == v then
					return true
				end
			end
			return false
		end
		if not validBone(cfg.silentBone) then
			cfg.silentBone = DEFAULTS.silentBone
		end
		cfg.espMaxDist = math.clamp(tonumber(cfg.espMaxDist) or DEFAULTS.espMaxDist, 50, 2000)
		cfg.espTextSize = math.clamp(tonumber(cfg.espTextSize) or DEFAULTS.espTextSize, 10, 26)
		cfg.silentFov = math.clamp(tonumber(cfg.silentFov) or DEFAULTS.silentFov, 10, 800)
		cfg.silentMaxDist = math.clamp(tonumber(cfg.silentMaxDist) or DEFAULTS.silentMaxDist, 20, 1500)
		cfg.autoShootFov = math.clamp(tonumber(cfg.autoShootFov) or DEFAULTS.autoShootFov, 10, 800)
		cfg.autoShootMaxDist = math.clamp(tonumber(cfg.autoShootMaxDist) or DEFAULTS.autoShootMaxDist, 20, 1500)
		cfg.rapidFireMul = math.clamp(tonumber(cfg.rapidFireMul) or DEFAULTS.rapidFireMul, 2, 20)
		if type(cfg.menuKey) ~= "string" then
			cfg.menuKey = DEFAULTS.menuKey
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
		setParaDesc(heroPara, "ESP, silent aim and rage tools for Rivals.\nPress " .. name .. " to open or close this menu. Unload lives in Settings.")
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
		if cfg.silentEnabled then
			active[#active + 1] = "Silent aim"
		end
		if cfg.autoShootEnabled then
			active[#active + 1] = "Auto shoot"
		end
		if cfg.wallbangEnabled then
			active[#active + 1] = "Wallbang"
		end
		if cfg.rapidFireEnabled then
			active[#active + 1] = "Rapid fire"
		end
		if cfg.infiniteAmmoEnabled then
			active[#active + 1] = "Infinite ammo"
		end
		if cfg.noRecoilEnabled or cfg.noSpreadEnabled or cfg.fastReloadEnabled or cfg.instantEquipEnabled or cfg.infiniteJumpsEnabled or cfg.fastProjectilesEnabled then
			active[#active + 1] = "Gun mods"
		end
		if cfg.autoRespawnEnabled then
			active[#active + 1] = "Auto respawn"
		end
		if cfg.espEnabled then
			active[#active + 1] = "ESP"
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
		setParaDesc(espTrackedPara, string.format("Tracking %d target%s  |  Nearest %s", count, count == 1 and "" or "s", nearest < math.huge and formatDistance(nearest) or "-"))
		do
			local f = math.floor(tonumber(cfg.silentFov) or 180)
			setParaDesc(
				silentStatusPara,
				cfg.silentEnabled and string.format("Silent aim: on  ·  FOV %dpx  ·  %s  ·  %s  ·  %s", f, tostring(cfg.silentBone), cfg.silentWallCheck and "wall check on" or "through walls", cfg.silentTeamCheck and "team check on" or "team check off") or "Silent aim: off"
			)
		end
		do
			local rageParts = {}
			if cfg.autoShootEnabled then
				rageParts[#rageParts + 1] = string.format("Auto shoot on  ·  FOV %dpx  ·  max %s", math.floor(tonumber(cfg.autoShootFov) or 120), formatDistance(tonumber(cfg.autoShootMaxDist) or 500))
			end
			if cfg.wallbangEnabled then
				rageParts[#rageParts + 1] = "Wallbang on"
			end
			if cfg.antiKatanaEnabled then
				rageParts[#rageParts + 1] = "Anti-Katana on"
			else
				rageParts[#rageParts + 1] = "Anti-Katana off"
			end
			if cfg.autoRespawnEnabled then
				rageParts[#rageParts + 1] = "Auto respawn on"
			end
			setParaDesc(rageStatusPara, #rageParts > 0 and table.concat(rageParts, "  ·  ") or "Auto shoot: off")
		end
		do
			local modParts = {}
			if cfg.rapidFireEnabled then
				modParts[#modParts + 1] = "Rapid fire x" .. tostring(math.floor(tonumber(cfg.rapidFireMul) or 5))
			end
			if cfg.infiniteAmmoEnabled then
				modParts[#modParts + 1] = "Infinite ammo"
			end
			if cfg.noRecoilEnabled then
				modParts[#modParts + 1] = "No recoil"
			end
			if cfg.noSpreadEnabled then
				modParts[#modParts + 1] = "No spread"
			end
			if cfg.fastReloadEnabled then
				modParts[#modParts + 1] = "Fast reload"
			end
			if cfg.instantEquipEnabled then
				modParts[#modParts + 1] = "Instant equip"
			end
			if cfg.infiniteJumpsEnabled then
				modParts[#modParts + 1] = "Infinite jumps"
			end
			if cfg.fastProjectilesEnabled then
				modParts[#modParts + 1] = "Fast projectiles"
			end
			setParaDesc(gunModsPara, #modParts > 0 and table.concat(modParts, "  ·  ") or "Gun mods: off")
		end
	end

	local function setRageMods(enabled, presetMul)
		local T = setToggleProgrammatic
		local S = setSliderProgrammatic
		T("wallbangEnabled", enabled)
		T("rapidFireEnabled", enabled)
		if presetMul then
			S("rapidFireMul", presetMul)
		end
		T("infiniteAmmoEnabled", enabled)
		T("noRecoilEnabled", enabled)
		T("noSpreadEnabled", enabled)
		T("fastReloadEnabled", enabled)
		T("instantEquipEnabled", enabled)
		T("infiniteJumpsEnabled", enabled)
		T("fastProjectilesEnabled", enabled)
		T("autoRespawnEnabled", enabled)
		T("antiKatanaEnabled", true)
	end

	applyPreset = function(name)
		if not running then
			return
		end
		local T = setToggleProgrammatic
		local S = setSliderProgrammatic
		local D = setDropdownProgrammatic
		if name == "Legit (safe)" then
			T("espEnabled", true)
			T("espBox", true)
			T("espFill", false)
			T("espName", true)
			T("espDistance", true)
			T("espHealth", true)
			T("espHeadDot", true)
			T("espTracer", false)
			T("espHighlight", false)
			T("espOnlyVisible", false)
			T("espShowTeammates", false)
			T("espUseVisibleColor", true)
			S("espMaxDist", 600)
			S("espTextSize", 15)
			T("silentEnabled", false)
			T("silentShowFov", false)
			T("autoShootEnabled", false)
			setRageMods(false)
		elseif name == "Semi-legit" then
			T("espEnabled", true)
			T("espBox", true)
			T("espFill", true)
			T("espName", true)
			T("espDistance", true)
			T("espHealth", true)
			T("espHeadDot", true)
			T("espTracer", true)
			T("espHighlight", false)
			T("espOnlyVisible", false)
			T("espShowTeammates", false)
			T("espUseVisibleColor", true)
			S("espMaxDist", 1000)
			S("espTextSize", 15)
			T("silentEnabled", true)
			S("silentFov", 220)
			S("silentMaxDist", 700)
			D("silentBone", "Closest")
			T("silentWallCheck", true)
			T("silentTeamCheck", true)
			T("silentShowFov", true)
			T("autoShootEnabled", false)
			setRageMods(false)
		elseif name == "Rage" then
			T("espEnabled", true)
			T("espBox", true)
			T("espFill", true)
			T("espName", true)
			T("espDistance", true)
			T("espHealth", true)
			T("espHeadDot", true)
			T("espTracer", true)
			T("espHighlight", true)
			T("espOnlyVisible", false)
			T("espShowTeammates", false)
			T("espUseVisibleColor", true)
			S("espMaxDist", 2000)
			S("espTextSize", 15)
			T("silentEnabled", true)
			S("silentFov", 800)
			S("silentMaxDist", 1500)
			D("silentBone", "Closest")
			T("silentWallCheck", false)
			T("silentTeamCheck", true)
			T("silentShowFov", false)
			T("autoShootEnabled", true)
			S("autoShootFov", 450)
			S("autoShootMaxDist", 1200)
			setRageMods(true, 6)
		else
			return
		end
		activePreset = name
		refreshStatusUI()
		scheduleSave()
		notify("Preset applied", name, "circle-play", 4, false)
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
		notify("Panic", "ESP, silent aim, auto shoot and every rage mod are off.", "circle-pause", 4, false)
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
		if configObj then
			pcall(function()
				configObj:Save()
			end)
		end
		if runtime.cleanupAll then
			pcall(runtime.cleanupAll)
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
		applyPreset(name)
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
			end
		end
	end)

	bootMark("done")
	log(string.format("Loaded v%s for Rivals. Press %s to toggle the menu; Unload is in Settings.", VERSION, tostring(cfg.menuKey)))
end
