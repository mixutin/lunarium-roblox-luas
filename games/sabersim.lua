local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local genv = (type(getgenv) == "function" and getgenv()) or _G





local SCRIPT_NAME = "lunarium.sabersim"
local SCRIPT_KEY = "LunariumSaberSim"
local WINDUI_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/main.lua"
local CONFIG_NAME = "default"
local VERSION = "1.0.0"

local DEFAULTS = {
	
	menuKey = "RightShift",

	
	swingEnabled = false,
	swingAutoEquip = true,
	swingUseGameCooldown = true,
	swingInterval = 0.6,
	swingExtraDelay = 0.03,
	swingHumanize = true,
	swingJitter = 0.05,

	
	sellEnabled = false,
	sellInterval = 60,
	sellJitter = 5,
	sellOnlyWhenStrength = true,
	sellWhenFull = true,
	sellImmediate = true,
}

local cfg = {}
for key, value in pairs(DEFAULTS) do
	cfg[key] = value
end

local NO_FLAG = {
	swingEnabled = true,
	sellEnabled = true,
}





local running = true
local Window = nil
local WindUI = nil
local api = {}

local elements = {}
local suppress = 0
local configLoading = false
local configObj = nil
local configInfo = nil

local overviewSwingStatus, overviewSellStatus, overviewStats, overviewWallet
local swingStatus, swingStats, swingToolInfo, swingTimingInfo
local sellStatus, sellStats, sellWalletInfo
local heroPara, controlsPara

local scheduleSave, saveConfigNow
local applyMenuKey
local startSwing, stopSwing, startSell, stopSell
local manualSell
local reloadConfigFromDisk, resetConfigDefaults
local refreshStatusUI, refreshStatsUI, refreshWalletUI

local swing = {
	running = false,
	status = "Idle - auto swing is off.",
	nextAt = 0,
	lastSwingAt = 0,
	cooldown = 0.6,
	effective = 0.6,
	toolName = nil,
}

local sell = {
	running = false,
	status = "Idle - auto sell is off.",
	nextAt = 0,
	lastSellAt = 0,
	selling = false,
	waiting = false,
	fullCooldownUntil = 0,
}

local stats = {
	swings = 0,
	sells = 0,
	strengthSold = 0,
	coinsEarned = 0,
	errors = 0,
	lastEarned = 0,
	lastSellAt = nil,
	sessionStart = os.clock(),
}





local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print(string.format("[%s] %s", SCRIPT_NAME, table.concat(parts, " ")))
end

local function formatDuration(seconds)
	seconds = math.max(0, math.floor(seconds))
	local h = math.floor(seconds / 3600)
	local m = math.floor((seconds % 3600) / 60)
	local s = seconds % 60
	if h > 0 then
		return string.format("%d:%02d:%02d", h, m, s)
	end
	return string.format("%02d:%02d", m, s)
end

local SUFFIXES = {
	"K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "Dc",
	"Ud", "Dd", "Td", "Qad", "Qid", "Sxd", "Spd", "Ocd", "Nod", "Vg",
}

local function formatNumber(n)
	n = tonumber(n) or 0
	if n ~= n then
		return "0"
	end
	if n == math.huge then
		return "inf"
	end
	if n == -math.huge then
		return "-inf"
	end
	local neg = n < 0
	local abs = math.abs(n)
	local out
	if abs < 1000 then
		if abs >= 100 or abs == math.floor(abs) then
			out = string.format("%d", math.floor(abs + 0.5))
		else
			out = string.format("%.1f", abs)
		end
	else
		local idx = math.floor(math.log(abs, 1000))
		idx = math.clamp(idx, 1, #SUFFIXES)
		local scaled = abs / (1000 ^ idx)
		if scaled >= 1000 and idx < #SUFFIXES then
			idx += 1
			scaled = abs / (1000 ^ idx)
		end
		out = string.format("%.2f%s", scaled, SUFFIXES[idx])
	end
	return neg and ("-" .. out) or out
end


local function bigParts(v)
	if type(v) == "number" then
		return v, 0
	end
	if type(v) ~= "table" then
		return 0, 0
	end
	local mantissa = tonumber(v[1] or v.first) or 0
	local exponent = tonumber(v[2] or v.second) or 0
	return mantissa, exponent
end

local function bigToNumber(v)
	local mantissa, exponent = bigParts(v)
	if mantissa == 0 then
		return 0
	end
	local scale = 10 ^ exponent
	if scale == math.huge then
		return math.huge
	end
	return mantissa * scale
end

local function formatBig(v)
	if type(v) == "number" then
		return formatNumber(v)
	end
	if type(v) ~= "table" then
		return "0"
	end
	local mantissa, exponent = bigParts(v)
	if mantissa == 0 then
		return "0"
	end
	if exponent > -3 and exponent < 3 then
		return formatNumber(mantissa * (10 ^ exponent))
	end
	local group = math.floor(exponent / 3)
	local rem = exponent % 3
	local scaled = mantissa * (10 ^ rem)
	if group >= 1 and group <= #SUFFIXES then
		if scaled >= 1000 and group < #SUFFIXES then
			scaled /= 1000
			group += 1
		end
		return string.format("%.2f%s", scaled, SUFFIXES[group])
	end
	return string.format("%.2fe%d", mantissa, exponent)
end





local moduleCache = {}

local function getMainClient()
	local ps = LocalPlayer:FindFirstChild("PlayerScripts")
	return ps and ps:FindFirstChild("MainClient")
end

local function requireClientModule(name)
	local cached = moduleCache[name]
	if cached then
		return cached
	end
	local mc = getMainClient()
	local mod = mc and mc:FindFirstChild(name)
	if not mod then
		return nil
	end
	local ok, res = pcall(require, mod)
	if ok and type(res) == "table" then
		moduleCache[name] = res
		return res
	end
	return nil
end

local function getClientData()
	local cdm = requireClientModule("ClientDataManager")
	local data = cdm and cdm.Data
	if type(data) == "table" then
		return data
	end
	return nil
end

local function getCharacter()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then
		return nil
	end
	return char, hum
end

local function getSellRemote()
	local events = ReplicatedStorage:FindFirstChild("Events")
	return events and events:FindFirstChild("SellStrength")
end





local old = genv[SCRIPT_KEY]
if type(old) == "table" and type(old.Unload) == "function" then
	pcall(old.Unload)
end

local okFetch, winduiSource = pcall(function()
	return game:HttpGet(WINDUI_URL)
end)
if not okFetch or type(winduiSource) ~= "string" then
	warn(string.format("[%s] Failed to download WindUI: %s", SCRIPT_NAME, tostring(winduiSource)))
	return
end

local winduiChunk, compileErr = loadstring(winduiSource)
if not winduiChunk then
	warn(string.format("[%s] Failed to compile WindUI: %s", SCRIPT_NAME, tostring(compileErr)))
	return
end

local okExec, winduiResult = pcall(winduiChunk)
if not okExec or type(winduiResult) ~= "table" then
	warn(string.format("[%s] Failed to start WindUI: %s", SCRIPT_NAME, tostring(winduiResult)))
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
		Author = "lunarium.space",
		Folder = "lunarium_sabersim",
		Icon = "moon",
		Theme = "Lunarium Blue",
		Size = UDim2.fromOffset(620, 540),
		ToggleKey = Enum.KeyCode.RightShift,
		Resizable = true,
		NewElements = true,
		Topbar = { Height = 44, ButtonsType = "Mac" },
	})
end)
if not okWindow or not windowResult then
	warn(string.format("[%s] Failed to create WindUI window: %s", SCRIPT_NAME, tostring(windowResult)))
	return
end
Window = windowResult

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
	elements[flag] = { kind = "toggle", el = el, default = default, noFlag = noFlag == true }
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






local overviewTab = Window:Tab({ Title = "Overview", Icon = "house" })
local overviewHero = overviewTab:Section({ Title = "lunarium.space" })
heroPara = overviewHero:Paragraph({
	Title = "Saber Simulator hub",
	Desc = "Auto Swing + Auto Sell.\nPress RightShift to open or close this menu. Unload lives in Settings.",
})
local overviewQuick = overviewTab:Section({ Title = "Quick Actions" })
overviewQuick:Button({
	Title = "Start auto swing",
	Desc = "Swings automatically for you",
	Icon = "circle-play",
	Callback = function()
		startSwing()
	end,
})
overviewQuick:Button({
	Title = "Stop auto swing",
	Desc = "Stops swinging",
	Icon = "circle-pause",
	Callback = function()
		stopSwing()
	end,
})
overviewQuick:Button({
	Title = "Sell Strength now",
	Desc = "Sells your Strength from anywhere",
	Icon = "hand-coins",
	Callback = function()
		task.spawn(function()
			manualSell()
		end)
	end,
})
local overviewLive = overviewTab:Section({ Title = "Live Status" })
overviewSwingStatus = overviewLive:Paragraph({ Title = "Auto Swing", Desc = "Idle - auto swing is off." })
overviewSellStatus = overviewLive:Paragraph({ Title = "Auto Sell", Desc = "Idle - auto sell is off." })
overviewStats = overviewLive:Paragraph({ Title = "Session", Desc = "Swings 0  |  Sells 0  |  Strength sold 0  |  Coins earned 0" })
overviewWallet = overviewLive:Paragraph({ Title = "Character", Desc = "Strength -  |  Coins -  |  Equipped: none" })


local swingTab = Window:Tab({ Title = "Auto Swing", Icon = "zap" })
local swingMaster = swingTab:Section({
	Title = "Auto Swing",
	Desc = "Swings automatically for you, with humanized timing and auto-equip.",
	Icon = "moon",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(
	swingMaster,
	"swingEnabled",
	"Auto swing enabled",
	"Swings automatically while enabled. Never auto-starts on load.",
	function(value)
		if value then
			startSwing()
		else
			stopSwing()
		end
	end,
	true
)
swingStatus = swingMaster:Paragraph({ Title = "Status", Desc = "Idle - auto swing is off." })
swingStats = swingMaster:Paragraph({ Title = "Session Stats", Desc = "Swings 0  |  Errors 0" })

local swingTiming = swingTab:Section({ Title = "Swing · Timing", Icon = "timer" })
addToggle(
	swingTiming,
	"swingUseGameCooldown",
	"Use game swing cooldown",
	"Swing as fast as the game allows"
)
addSlider(
	swingTiming,
	"swingInterval",
	"Manual swing interval",
	"Seconds between swings when game cooldown is off",
	0.1,
	3.0,
	0.05
)
addSlider(swingTiming, "swingExtraDelay", "Extra delay after swing", "Extra delay added after every swing", 0, 1.0, 0.02)
addToggle(swingTiming, "swingHumanize", "Humanized timing", "Adds random jitter and occasional short pauses between swings")
addSlider(swingTiming, "swingJitter", "Random jitter", "Max random extra delay per swing", 0, 0.5, 0.01)
swingTimingInfo = swingTiming:Paragraph({ Title = "Timing", Desc = "Game cooldown: 0.60s  |  Last swing delay: 0.60s" })

local swingTool = swingTab:Section({ Title = "Swing · Tool", Icon = "moon" })
addToggle(swingTool, "swingAutoEquip", "Auto-equip saber when unequipped", "Equips a saber from your backpack if none is equipped")
swingToolInfo = swingTool:Paragraph({ Title = "Equipped", Desc = "Equipped: none  |  Sabers in backpack: 0" })


local sellTab = Window:Tab({ Title = "Auto Sell", Icon = "coins" })
local sellMaster = sellTab:Section({
	Title = "Auto Sell",
	Desc = "Sells your Strength from anywhere - on a timer or the moment Strength is full.",
	Icon = "hand-coins",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(
	sellMaster,
	"sellEnabled",
	"Auto sell enabled",
	"Sells Strength automatically while enabled. Never auto-starts on load.",
	function(value)
		if value then
			startSell()
		else
			stopSell()
		end
	end,
	true
)
sellStatus = sellMaster:Paragraph({ Title = "Status", Desc = "Idle - auto sell is off." })
sellStats = sellMaster:Paragraph({ Title = "Session Stats", Desc = "Sells 0  |  Strength sold 0  |  Coins earned 0" })

local sellTiming = sellTab:Section({ Title = "Sell · Timing", Icon = "timer" })
addToggle(
	sellTiming,
	"sellWhenFull",
	"Sell instantly when Strength is full",
	"Sells the moment Strength reaches the cap, without waiting for the timer"
)
addSlider(sellTiming, "sellInterval", "Sell interval (seconds)", "Time between scheduled sells", 5, 600, 5)
addSlider(sellTiming, "sellJitter", "Random extra delay (seconds)", "Up to this many extra seconds added after each sell", 0, 60, 1)
addToggle(sellTiming, "sellOnlyWhenStrength", "Only sell when Strength > 0", "Skip the sell when there is nothing to sell")
addToggle(sellTiming, "sellImmediate", "Sell shortly after enabling", "First sell happens about a second after enabling")

local sellWallet = sellTab:Section({ Title = "Sell · Wallet", Icon = "wallet" })
sellWalletInfo = sellWallet:Paragraph({ Title = "Wallet", Desc = "Strength: -  |  Coins: -" })
sellWallet:Button({
	Title = "Sell Strength now",
	Desc = "Sells your Strength once right now",
	Icon = "hand-coins",
	Callback = function()
		task.spawn(function()
			manualSell()
		end)
	end,
})
sellWallet:Paragraph({
	Title = "Works anywhere",
	Desc = "Sell Strength from anywhere on the map - no need to walk to the Sell zone.",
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
	Desc = "Stop auto swing and auto sell, close the menu and clear the API",
	Icon = "power",
	Justify = "Center",
	Color = Color3.fromHex("#ef4444"),
	Callback = function()
		api.Unload()
	end,
})

local settingsAbout = settingsTab:Section({ Title = "About", Icon = "info" })
settingsAbout:Paragraph({
	Title = "lunarium.space",
	Desc = string.format(
		"Saber Simulator hub v%s\nAPI: getgenv().%s (Start, Stop, Toggle, StartSell, StopSell, ToggleSell, SellNow, Unload, Config, State, Stats, Window).",
		VERSION,
		SCRIPT_KEY
	),
})


suppress -= 1





local function computeSwingDelay(gameCooldown)
	local base
	if cfg.swingUseGameCooldown then
		base = gameCooldown
	else
		base = math.max(gameCooldown, tonumber(cfg.swingInterval) or 0.6)
	end
	local delay = base + math.max(0, tonumber(cfg.swingExtraDelay) or 0)
	if cfg.swingHumanize then
		local jitter = math.max(0, tonumber(cfg.swingJitter) or 0)
		if jitter > 0 then
			delay += math.random() * jitter
		end
		if math.random() < 0.03 then
			delay += 0.5 + math.random() * 1.5
		end
	end
	return delay
end

startSwing = function()
	if not running then
		return
	end
	if swing.running and cfg.swingEnabled then
		return
	end
	local ct = requireClientModule("ClientTool")
	if not ct or type(ct.Swing) ~= "function" then
		notify("Swing module unavailable", "The game's swing module is not ready yet. Try again in a moment.", "triangle-alert", 5, false)
		cfg.swingEnabled = false
		setToggleProgrammatic("swingEnabled", false)
		return
	end
	swing.running = true
	swing.nextAt = 0
	swing.status = "Starting - looking for a saber..."
	cfg.swingEnabled = true
	setToggleProgrammatic("swingEnabled", true)
	notify("Auto swing started", "Swinging automatically.", "zap", 4, false)
	if refreshStatusUI then
		pcall(refreshStatusUI)
	end
end

stopSwing = function(reason)
	swing.running = false
	swing.nextAt = 0
	swing.status = reason or "Idle - auto swing is off."
	cfg.swingEnabled = false
	setToggleProgrammatic("swingEnabled", false)
	if refreshStatusUI then
		pcall(refreshStatusUI)
	end
end



task.spawn(function()
	while running do
		local ok, err = pcall(function()
			if not cfg.swingEnabled then
				if swing.running then
					swing.running = false
				end
				swing.nextAt = 0
				swing.status = "Idle - auto swing is off."
				task.wait(0.1)
				return
			end
			swing.running = true
			local char, hum = getCharacter()
			if not char then
				swing.status = "Waiting for character..."
				swing.nextAt = 0
				task.wait(0.25)
				return
			end
			local ct = requireClientModule("ClientTool")
			if not ct or type(ct.Swing) ~= "function" then
				swing.status = "Waiting for the game to load..."
				swing.nextAt = 0
				task.wait(0.5)
				return
			end
			local tool = char:FindFirstChildOfClass("Tool")
			if not tool then
				local backpack = LocalPlayer:FindFirstChild("Backpack")
				local bpTool = backpack and backpack:FindFirstChildOfClass("Tool")
				if bpTool and cfg.swingAutoEquip then
					pcall(function()
						hum:EquipTool(bpTool)
					end)
					swing.status = "Equipping " .. bpTool.Name .. "..."
					swing.nextAt = 0
					task.wait(0.15)
					return
				end
				swing.status = "Waiting for a saber to be equipped..."
				swing.nextAt = 0
				task.wait(0.3)
				return
			end
			swing.toolName = tool.Name

			local okSwing, res = pcall(ct.Swing)
			if okSwing and res == true then
				local now = os.clock()
				stats.swings += 1
				swing.lastSwingAt = now
				local data = getClientData()
				local gameCooldown = data and tonumber(data.SwingCooldown) or 0.6
				gameCooldown = math.clamp(tonumber(gameCooldown) or 0.6, 0.05, 5)
				swing.cooldown = gameCooldown
				local delay = computeSwingDelay(gameCooldown)
				swing.effective = delay
				swing.nextAt = now + delay
				swing.status = "Swinging"
				local target = swing.nextAt
				while running and cfg.swingEnabled and os.clock() < target do
					task.wait(0.03)
				end
			elseif okSwing then
				
				swing.status = "Waiting for swing cooldown..."
				swing.nextAt = 0
				task.wait(0.05)
			else
				stats.errors += 1
				swing.status = "Swing error: " .. tostring(res)
				swing.nextAt = 0
				task.wait(0.5)
			end
		end)
		if not ok then
			log("Auto swing loop error:", err)
			swing.status = "Recovered from an error - retrying..."
			swing.nextAt = 0
			task.wait(0.5)
		end
	end
end)







local function isStrengthFull(data)
	if not data then
		return false
	end
	local strength = bigToNumber(data.Strength)
	local maxStrength = bigToNumber(data.MaxStrength)
	return maxStrength > 0 and strength >= maxStrength
end

local function doSell(manual)
	if sell.selling then
		return false
	end
	local remote = getSellRemote()
	if not remote then
		sell.status = "SellStrength event not found."
		return false
	end
	sell.selling = true
	local dataBefore = getClientData()
	local strengthBefore = dataBefore and bigToNumber(dataBefore.Strength) or 0
	local coinsBefore = dataBefore and bigToNumber(dataBefore.Coins) or 0

	local ok, err = pcall(function()
		remote:FireServer()
	end)
	if not ok then
		sell.selling = false
		stats.errors += 1
		sell.status = "Sell error: " .. tostring(err)
		return false
	end

	task.wait(0.5)

	local dataAfter = getClientData()
	local coinsAfter = dataAfter and bigToNumber(dataAfter.Coins) or coinsBefore
	local earned = coinsAfter - coinsBefore
	if earned ~= earned or earned < 0 then
		earned = 0
	end
	sell.lastSellAt = os.clock()

	if strengthBefore > 0 then
		stats.sells += 1
		stats.lastEarned = earned
		stats.lastSellAt = sell.lastSellAt
		if strengthBefore < math.huge then
			stats.strengthSold += strengthBefore
		end
		if earned < math.huge then
			stats.coinsEarned += earned
		end
		sell.status = string.format("Sold %s Strength -> +%s Coins", formatNumber(strengthBefore), formatNumber(earned))
	else
		sell.status = manual and "Sell sent - no Strength to sell." or "Nothing to sell - no Strength."
	end
	sell.selling = false
	return true
end

manualSell = function()
	if not running then
		return false
	end
	local ok = doSell(true)
	if refreshStatusUI then
		pcall(refreshStatusUI)
	end
	if refreshStatsUI then
		pcall(refreshStatsUI)
	end
	if refreshWalletUI then
		pcall(refreshWalletUI)
	end
	return ok
end

startSell = function()
	if not running then
		return
	end
	if sell.running and cfg.sellEnabled then
		return
	end
	local remote = getSellRemote()
	if not remote then
		notify("SellStrength unavailable", "Could not find ReplicatedStorage.Events.SellStrength.", "triangle-alert", 5, false)
		cfg.sellEnabled = false
		setToggleProgrammatic("sellEnabled", false)
		return
	end
	sell.running = true
	sell.waiting = false
	sell.nextAt = 0
	sell.status = "Arming - waiting for first sell"
	cfg.sellEnabled = true
	setToggleProgrammatic("sellEnabled", true)
	local firstDelay = cfg.sellImmediate and 1.0 or math.max(1, tonumber(cfg.sellInterval) or 60)
	local fullNote = cfg.sellWhenFull and ", and instantly when Strength is full" or ""
	notify(
		"Auto sell started",
		string.format("First sell in about %.0fs, then every %ds (+ up to %ds random)%s.", firstDelay, cfg.sellInterval, cfg.sellJitter, fullNote),
		"coins",
		4,
		false
	)
	if refreshStatusUI then
		pcall(refreshStatusUI)
	end
end

stopSell = function(reason)
	sell.running = false
	sell.waiting = false
	sell.nextAt = 0
	sell.status = reason or "Idle - auto sell is off."
	cfg.sellEnabled = false
	setToggleProgrammatic("sellEnabled", false)
	if refreshStatusUI then
		pcall(refreshStatusUI)
	end
end


task.spawn(function()
	local wasEnabled = false
	while running do
		local ok, err = pcall(function()
			if not cfg.sellEnabled then
				wasEnabled = false
				sell.running = false
				sell.waiting = false
				sell.nextAt = 0
				sell.status = "Idle - auto sell is off."
				task.wait(0.1)
				return
			end
			sell.running = true
			local now = os.clock()
			if not wasEnabled then
				wasEnabled = true
				local delay = cfg.sellImmediate and 1.0 or math.max(1, tonumber(cfg.sellInterval) or 60)
				sell.nextAt = now + delay
				sell.waiting = false
				sell.status = "Armed - waiting for first sell"
				task.wait(0.05)
				return
			end
			local data = getClientData()
			if not data then
				sell.waiting = true
				sell.status = "Waiting for client data..."
				sell.nextAt = now + 1
				task.wait(0.2)
				return
			end
			local strength = bigToNumber(data.Strength)
			local maxStrength = bigToNumber(data.MaxStrength)
			local full = cfg.sellWhenFull and maxStrength > 0 and strength >= maxStrength
			if full and strength > 0 and now >= (sell.fullCooldownUntil or 0) then
				
				sell.waiting = false
				sell.status = string.format("Strength full (%s / %s) - selling now", formatBig(data.Strength), formatBig(data.MaxStrength))
				doSell(false)
				sell.fullCooldownUntil = os.clock() + 1.0
				local jitter = 0
				if cfg.sellJitter > 0 then
					jitter = math.random() * cfg.sellJitter
				end
				local waitTime = math.max(1, (tonumber(cfg.sellInterval) or 60) + jitter)
				sell.nextAt = os.clock() + waitTime
				task.wait(0.1)
				return
			end
			if now < sell.nextAt then
				task.wait(0.1)
				return
			end
			if strength <= 0 and cfg.sellOnlyWhenStrength then
				sell.waiting = true
				sell.status = "Waiting - no Strength to sell yet"
				sell.nextAt = now + 1.5
				task.wait(0.1)
				return
			end
			sell.waiting = false
			doSell(false)
			local jitter = 0
			if cfg.sellJitter > 0 then
				jitter = math.random() * cfg.sellJitter
			end
			local waitTime = math.max(1, (tonumber(cfg.sellInterval) or 60) + jitter)
			sell.nextAt = os.clock() + waitTime
			task.wait(0.1)
		end)
		if not ok then
			log("Auto sell loop error:", err)
			sell.selling = false
			sell.status = "Recovered from an error - retrying..."
			sell.nextAt = os.clock() + 1
			task.wait(1)
		end
	end
end)





do
	refreshStatusUI = function()
		if not running then
			return
		end
		local swingText = swing.status
		if cfg.swingEnabled and swing.running and swing.status == "Swinging" then
			local remaining = swing.nextAt - os.clock()
			if remaining > 0 then
				swingText = string.format("Swinging - next swing in %.2fs", remaining)
			end
		end
		local sellText = sell.status
		if cfg.sellEnabled and sell.running then
			local data = getClientData()
			if cfg.sellWhenFull and data and isStrengthFull(data) then
				if sell.selling then
					sellText = "Selling Strength..."
				else
					sellText = string.format("Strength full (%s / %s) - selling now", formatBig(data.Strength), formatBig(data.MaxStrength))
				end
			else
				local remaining = sell.nextAt - os.clock()
				if remaining > 0 then
					if sell.waiting then
						sellText = string.format("%s  |  Rechecking in %ds", sellText, math.ceil(remaining))
					else
						sellText = string.format("%s  |  Next sell in %ds", sellText, math.ceil(remaining))
					end
				end
			end
		end
		if overviewSwingStatus then
			overviewSwingStatus:SetDesc(swingText)
		end
		if swingStatus then
			swingStatus:SetDesc(swingText)
		end
		if overviewSellStatus then
			overviewSellStatus:SetDesc(sellText)
		end
		if sellStatus then
			sellStatus:SetDesc(sellText)
		end
	end

	refreshStatsUI = function()
		if not running then
			return
		end
		local elapsed = formatDuration(os.clock() - stats.sessionStart)
		local overviewText = string.format(
			"Swings %d  |  Sells %d  |  Strength sold %s  |  Coins earned %s  |  Session %s",
			stats.swings,
			stats.sells,
			formatNumber(stats.strengthSold),
			formatNumber(stats.coinsEarned),
			elapsed
		)
		if overviewStats then
			overviewStats:SetDesc(overviewText)
		end
		if swingStats then
			swingStats:SetDesc(string.format("Swings %d  |  Errors %d  |  Session %s", stats.swings, stats.errors, elapsed))
		end
		if sellStats then
			sellStats:SetDesc(string.format(
				"Sells %d  |  Strength sold %s  |  Coins earned %s",
				stats.sells,
				formatNumber(stats.strengthSold),
				formatNumber(stats.coinsEarned)
			))
		end
	end

	refreshWalletUI = function()
		if not running then
			return
		end
		local data = getClientData()
		local strengthText = data and formatBig(data.Strength) or "-"
		if data and data.MaxStrength ~= nil then
			strengthText = strengthText .. " / " .. formatBig(data.MaxStrength)
		end
		local coinsText = data and formatBig(data.Coins) or "-"
		local cooldown = data and tonumber(data.SwingCooldown) or 0.6
		cooldown = math.clamp(tonumber(cooldown) or 0.6, 0.05, 5)
		local char = LocalPlayer.Character
		local tool = char and char:FindFirstChildOfClass("Tool")
		local backpack = LocalPlayer:FindFirstChild("Backpack")
		local bagCount = 0
		if backpack then
			for _, c in ipairs(backpack:GetChildren()) do
				if c:IsA("Tool") then
					bagCount += 1
				end
			end
		end
		if swingToolInfo then
			swingToolInfo:SetDesc(string.format("Equipped: %s  |  Sabers in backpack: %d", tool and tool.Name or "none", bagCount))
		end
		if swingTimingInfo then
			swingTimingInfo:SetDesc(string.format("Game cooldown: %.2fs  |  Last swing delay: %.2fs", cooldown, swing.effective))
		end
		if sellWalletInfo then
			sellWalletInfo:SetDesc(string.format("Strength: %s  |  Coins: %s", strengthText, coinsText))
		end
		if overviewWallet then
			overviewWallet:SetDesc(string.format("Strength %s  |  Coins %s  |  Equipped: %s", strengthText, coinsText, tool and tool.Name or "none"))
		end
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
		if heroPara then
			heroPara:SetDesc("Auto Swing + Auto Sell (anywhere).\nPress " .. name .. " to open or close this menu. Unload lives in Settings.")
		end
		if controlsPara then
			controlsPara:SetDesc(name .. " opens and closes the window. Drag the title bar to move it. The close (x) button only closes the window; use Unload below to stop the script cleanly.")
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

		
		cfg.swingInterval = math.clamp(tonumber(cfg.swingInterval) or DEFAULTS.swingInterval, 0.1, 3.0)
		cfg.swingExtraDelay = math.clamp(tonumber(cfg.swingExtraDelay) or DEFAULTS.swingExtraDelay, 0, 1.0)
		cfg.swingJitter = math.clamp(tonumber(cfg.swingJitter) or DEFAULTS.swingJitter, 0, 0.5)
		cfg.sellInterval = math.clamp(tonumber(cfg.sellInterval) or DEFAULTS.sellInterval, 5, 600)
		cfg.sellJitter = math.clamp(tonumber(cfg.sellJitter) or DEFAULTS.sellJitter, 0, 60)
		if type(cfg.menuKey) ~= "string" then
			cfg.menuKey = DEFAULTS.menuKey
		end

		
		for flag, info in pairs(elements) do
			if not NO_FLAG[flag] then
				if info.kind == "slider" then
					local v = cfg[flag]
					if type(v) == "number" and readElementValue(info) ~= v then
						setSliderProgrammatic(flag, v)
					end
				elseif info.kind == "toggle" then
					if info.el.Value ~= cfg[flag] then
						setToggleProgrammatic(flag, cfg[flag])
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
	end

	local function applyRuntimeFromConfig()
		applyMenuKey()
		if elements.menuKey then
			elements.menuKey.lastValue = cfg.menuKey
		end
		
		
		if not swing.running and cfg.swingEnabled then
			cfg.swingEnabled = false
			setToggleProgrammatic("swingEnabled", false)
		elseif swing.running and not cfg.swingEnabled then
			cfg.swingEnabled = true
			setToggleProgrammatic("swingEnabled", true)
		end
		if not sell.running and cfg.sellEnabled then
			cfg.sellEnabled = false
			setToggleProgrammatic("sellEnabled", false)
		elseif sell.running and not cfg.sellEnabled then
			cfg.sellEnabled = true
			setToggleProgrammatic("sellEnabled", true)
		end
		if refreshStatusUI then
			refreshStatusUI()
		end
		if refreshStatsUI then
			refreshStatsUI()
		end
		if refreshWalletUI then
			refreshWalletUI()
		end
	end

	local saveToken = 0

	saveConfigNow = function()
		if not configObj then
			return false
		end
		local ok, err = pcall(function()
			configObj:Save()
		end)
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
		notify("Config loaded", "Saved settings were applied.", "folder-open", 3, false)
	end

	resetConfigDefaults = function()
		if swing.running or cfg.swingEnabled then
			stopSwing()
		end
		if sell.running or cfg.sellEnabled then
			stopSell()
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

	
	api.Unload = function()
		if not running then
			return
		end
		running = false
		swing.running = false
		sell.running = false
		cfg.swingEnabled = false
		cfg.sellEnabled = false
		
		if configObj then
			pcall(function()
				configObj:Save()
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

	api.Start = function()
		startSwing()
	end
	api.Stop = function()
		stopSwing()
	end
	api.Toggle = function()
		if cfg.swingEnabled or swing.running then
			stopSwing()
		else
			startSwing()
		end
	end
	api.StartSell = function()
		startSell()
	end
	api.StopSell = function()
		stopSell()
	end
	api.ToggleSell = function()
		if cfg.sellEnabled or sell.running then
			stopSell()
		else
			startSell()
		end
	end
	api.SellNow = function()
		return manualSell()
	end
	api.SaveConfig = function()
		return saveConfigNow()
	end
	api.LoadConfig = reloadConfigFromDisk
	api.ResetConfig = resetConfigDefaults
	api.Config = cfg
	api.State = { swing = swing, sell = sell }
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
	refreshStatsUI()
	refreshWalletUI()

	
	LocalPlayer.CharacterAdded:Connect(function()
		task.delay(0.75, function()
			if running and refreshWalletUI then
				refreshWalletUI()
			end
		end)
	end)

	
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
		local lastUI = 0
		while running do
			task.wait(0.25)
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

				if now - lastUI >= 0.5 then
					lastUI = now
					refreshStatusUI()
					refreshStatsUI()
					refreshWalletUI()
				end
			end
		end
	end)

	log(string.format("Loaded v%s. Press RightShift to toggle the menu; Unload is in Settings.", VERSION))
end
