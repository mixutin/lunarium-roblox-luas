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
local CONFIG_NAME = "knifeforanimals"
local GAME_NAME = "Knife For Animals"

local okRemotes, Remotes = pcall(function()
	return ReplicatedStorage:WaitForChild("Remotes", 15)
end)
if not okRemotes then
	Remotes = nil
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

local SharedGame = nil
do
	local shared = ReplicatedStorage:FindFirstChild("Shared")
	SharedGame = shared and shared:FindFirstChild("Game") or nil
end

local ContentConfig = SharedGame and safeRequire(SharedGame:FindFirstChild("ContentConfig")) or nil
local KnifeCatalog = SharedGame and safeRequire(SharedGame:FindFirstChild("KnifeCatalog")) or nil
local KnifeField = SharedGame and safeRequire(SharedGame:FindFirstChild("KnifeField")) or nil
local BaitLib = SharedGame and safeRequire(SharedGame:FindFirstChild("Bait")) or nil
local KnifeMultiplierLib = SharedGame and safeRequire(SharedGame:FindFirstChild("KnifeMultiplier")) or nil
local FormatNumberLib = SharedGame and safeRequire(SharedGame:FindFirstChild("FormatNumber")) or nil
local PlaytimeGiftsLib = SharedGame and safeRequire(SharedGame:FindFirstChild("PlaytimeGifts")) or nil
local DailyRewardsLib = SharedGame and safeRequire(SharedGame:FindFirstChild("DailyRewards")) or nil
local GiftEggLib = SharedGame and safeRequire(SharedGame:FindFirstChild("GiftEgg")) or nil
local LimitedAnimalLib = SharedGame and safeRequire(SharedGame:FindFirstChild("LimitedAnimal")) or nil
local FavoriteLib = SharedGame and safeRequire(SharedGame:FindFirstChild("Favorite")) or nil
local DataClient = nil
if SharedGame then
	local data = safeRequire(SharedGame:FindFirstChild("Data"))
	if type(data) == "table" and type(data.client) == "table" then
		DataClient = data.client
	end
end





local DEFAULTS = {
	
	menuKey = "RightShift",

	
	farmNotify = true,
	farmRareToast = true,
	farmAutoSellLow = true,
	farmSellWorst = true,
	farmSellTriggerPct = 55,
	farmSellKeepPct = 35,

	
	trainAutoTap = true,

	
	autoBuyKnives = true,
	autoUpgrades = true,
	autoEquipBest = true,
	autoClaimPlaytime = true,
	autoClaimDaily = true,
	autoSkipFilms = true,

	
	afkTrainSeconds = 30,
	afkCatchSeconds = 45,

	
	farmEnabled = false,
	trainEnabled = false,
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
local controlsPara = nil
local heroPara = nil

local farmStatusPara, farmStatsPara
local trainStatusPara, trainStatsPara
local overviewStatusPara, overviewStatsPara
local progStatusPara, afkStatusPara, afkPhasePara

local scheduleSave, saveConfigNow, reloadConfigFromDisk, resetConfigDefaults
local applyMenuKey
local startFarm, stopFarm, startTrain, stopTrain, startAFK, stopAFK
local runProgressionSweep, teleportToDeck, goToTreadmill
local sellBadPetsNow, processBadPetSell

local DECK_STAND = Vector3.new(11.5, 7, -24.5)

local sessionStats = {
	startedAt = os.clock(),
	catches = 0,
	coinsStart = 0,
}

local farmStats = {
	catches = 0,
	attempts = 0,
	sold = 0,
	best = nil,
	bestIncome = 0,
	sessionStart = os.clock(),
}

local farm = {
	running = false,
	status = "Idle",
	detail = "Auto Farm is off",
	waiting = false,
	waitDeadline = 0,
	nextThrowAt = 0,
	gap = 3.25,
	targetId = nil,
	targetSpecies = nil,
	lastProgAt = 0,
	managedAutoSell = false,
	lastSellAt = 0,
	lastSellCount = 0,
	lastSellTotal = 0,
}

local train = {
	running = false,
	status = "Idle",
	detail = "Auto Train is off",
	sessionStart = 0,
	startLevel = 1,
	taps = 0,
	lastOffer = nil,
	nextTeleportAt = 0,
}

local afk = {
	running = false,
	phase = "idle",
	status = "Idle",
	detail = "AFK loop is off",
	phaseStart = 0,
	cycles = 0,
	lastProgAt = 0,
	trainTaps = 0,
	catches = 0,
	catchBaseline = 0,
	sessionStart = 0,
}

local prog = {
	lastAction = "Idle - nothing bought yet",
	lastSweepAt = 0,
	lastUpgradeAt = 0,
	lastKnifeAt = 0,
	lastEquipAt = 0,
	nextEquipAt = 0,
	nextKnifeAt = 0,
	nextSellCheckAt = 0,
	nextCapacityTryAt = 0,
	lastQoLAt = 0,
	lastPlaytimeTryAt = 0,
	lastNoSellNoticeAt = 0,
}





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
	if FormatNumberLib and type(FormatNumberLib.short) == "function" then
		local ok, res = pcall(FormatNumberLib.short, n, 2)
		if ok and type(res) == "string" and #res > 0 then
			return res
		end
	end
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

local function getSnapshot()
	if DataClient then
		local ok, snap = pcall(DataClient)
		if ok and type(snap) == "table" then
			return snap
		end
	end
	return {}
end

local function getCoins()
	if DataClient then
		local ok, coins = pcall(function()
			return DataClient.coins()
		end)
		if ok and type(coins) == "number" then
			return coins
		end
	end
	local snap = getSnapshot()
	return tonumber(snap.coins) or 0
end

local function rarityRank(rarity)
	local rarities = ContentConfig and ContentConfig.Rarities
	local info = rarities and rarities[rarity]
	return tonumber(info and info.Order) or 0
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

local function getMyBase()
	local map = Workspace:FindFirstChild("Map")
	local bases = map and map:FindFirstChild("Bases")
	if not bases then
		return nil
	end
	for _, b in ipairs(bases:GetChildren()) do
		if b:GetAttribute("OwnerUserId") == LocalPlayer.UserId then
			return b
		end
	end
	return nil
end

local function findButtonTop(model)
	if not model then
		return nil
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and d.Name == "ButtonTop" then
			return d
		end
	end
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") and (d.Name == "Display" or d.Name == "UpgradeButton") then
			return d
		end
	end
	return nil
end

local function getDeck()
	if KnifeField and type(KnifeField.deck) == "function" then
		local ok, deck = pcall(KnifeField.deck)
		if ok and type(deck) == "table" then
			return deck
		end
	end
	return nil
end

local controllerCache = {}
local function getController(name)
	local cached = controllerCache[name]
	if cached ~= nil then
		return cached or nil
	end
	local ps = LocalPlayer:FindFirstChild("PlayerScripts")
	local client = ps and ps:FindFirstChild("Client")
	local folder = client and client:FindFirstChild("Controllers")
	local mod = folder and folder:FindFirstChild(name)
	local res = mod and safeRequire(mod) or nil
	controllerCache[name] = res or false
	return res or nil
end

local function teleportTo(pos, look)
	local char = getCharacter()
	if not char then
		return false
	end
	local ok
	if look then
		ok = pcall(function()
			char:PivotTo(CFrame.lookAt(pos, look))
		end)
	else
		ok = pcall(function()
			char:PivotTo(CFrame.new(pos))
		end)
	end
	return ok
end

local function isOnDeck(char)
	local deck = getDeck()
	local pos = (char or getCharacter())
	if not pos then
		return false
	end
	if char and char.GetPivot then
		pos = char:GetPivot().Position
	end
	if deck then
		return pos.X >= deck.x0 - 4
			and pos.X <= deck.x1 + 4
			and pos.Z >= deck.z0 - 4
			and pos.Z <= deck.z1 + 8
			and math.abs(pos.Y - (deck.y + 3)) <= 9
	end
	return (pos - DECK_STAND).Magnitude < 28
end

local function ensureKnifeEquipped()
	local char, hum = getCharacter()
	if not char then
		return false
	end
	if char:FindFirstChild("Knife") then
		return true
	end
	local backpack = LocalPlayer:FindFirstChild("Backpack")
	local tool = backpack and backpack:FindFirstChild("Knife")
	if tool and tool:IsA("Tool") and hum then
		pcall(function()
			hum:EquipTool(tool)
		end)
		local deadline = os.clock() + 1.2
		while os.clock() < deadline do
			if char:FindFirstChild("Knife") then
				return true
			end
			task.wait(0.05)
		end
	end
	return char:FindFirstChild("Knife") ~= nil
end

teleportToDeck = function()
	local char = getCharacter()
	if not char then
		return false
	end
	local stage = getController("KnifeStage")
	if stage and type(stage.stop) == "function" then
		pcall(stage.stop)
	end
	local deck = getDeck()
	local spot = DECK_STAND
	if deck then
		spot = Vector3.new((deck.x0 + deck.x1) / 2, deck.y + 3, deck.z0 + 6.5)
	end
	local ok = teleportTo(spot, Vector3.new(spot.X, spot.Y, spot.Z + 30))
	task.wait(0.55)
	return ok
end

goToTreadmill = function(manual)
	local base = getMyBase()
	if not base then
		return false
	end
	local treadmill = base:FindFirstChild("_Treadmill")
	local circle = nil
	if treadmill then
		local tc = treadmill:FindFirstChild("TrainingCircle")
		circle = tc and tc:FindFirstChild("Circle") or nil
	end
	local pos = circle and circle.Position or Vector3.new(-33, 4, -79)
	if manual then
		if LocalPlayer:GetAttribute("OnTreadmill") == true then
			return true
		end
		teleportTo(pos + Vector3.new(0, 3.2, 0))
		task.wait(1.0)
		local nowOn = LocalPlayer:GetAttribute("OnTreadmill") == true
		if nowOn then
			log("On treadmill - training started")
		else
			log("Could not enter treadmill circle")
		end
		return nowOn
	end
	return teleportTo(pos + Vector3.new(0, 3.2, 0))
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

local function notify(title, content, icon, duration, robloxToast)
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

local function setToggleProgrammatic(flag, value)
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


local overviewTab = addTab({ Title = "Overview", Icon = "house" })
local overviewHero = overviewTab:Section({ Title = "lunarium.space" })
heroPara = overviewHero:Paragraph({
	Title = "Knife For Animals hub",
	Desc = "Auto Farm, Auto Train, Auto Equip Best, Auto Buy Knives, Auto Upgrades and a full AFK progression loop.\nPress RightShift to open or close this menu. Unload lives in Settings.",
})
local overviewQuick = overviewTab:Section({ Title = "Quick Actions" })
overviewQuick:Button({
	Title = "Start Full AFK Loop",
	Desc = "Does everything: progression sweep, treadmill training, best-animal catching and rewards",
	Icon = "play",
	Callback = function()
		startAFK()
	end,
})
overviewQuick:Button({
	Title = "Stop Full AFK Loop",
	Desc = "Stops the AFK loop and exits the treadmill if needed",
	Icon = "square",
	Callback = function()
		stopAFK("Stopped from Overview")
	end,
})
local overviewLive = overviewTab:Section({ Title = "Live Status" })
overviewStatusPara = overviewLive:Paragraph({ Title = "Status", Desc = "Idle - no automation running." })
overviewStatsPara = overviewLive:Paragraph({ Title = "Session", Desc = "Coins $0  |  Income $0/s  |  Throw Level 1  |  Pets 0/10" })


local farmTab = addTab({ Title = "Auto Farm", Icon = "crosshair" })
local farmControl = farmTab:Section({
	Title = "Auto Farm",
	Desc = "Throws at the best reachable animal on the deck. Throws and catches skip all animations and cutscenes, so you just stand still and get a notification for every catch with its rarity and $/s.",
	Icon = "crosshair",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(farmControl, "farmEnabled", "Enable Auto Farm (start / stop)", "Catches the highest-income reachable animal over and over", function(value)
	if value then
		startFarm()
	else
		stopFarm("Switched off")
	end
end, true)
farmStatusPara = farmControl:Paragraph({ Title = "Status", Desc = "Idle - Auto Farm is off." })
farmStatsPara = farmControl:Paragraph({ Title = "Session", Desc = "Catches 0  |  Attempts 0  |  Best: none" })
farmControl:Button({
	Title = "Go to deck",
	Desc = "Teleport to the throwing deck",
	Icon = "map-pin",
	Callback = function()
		teleportToDeck()
		notify("Deck", "Teleported to the throwing deck.", "map-pin", 3, false)
	end,
})

local farmOptions = farmTab:Section({ Title = "Catch Options", Icon = "sliders-horizontal" })
addToggle(farmOptions, "farmNotify", "Catch notifications", "Shows a notification for every catch with its rarity and $/s income")
addToggle(farmOptions, "farmRareToast", "Roblox toast for Epic+ / new catches", "Also uses the native Roblox notification for rare or new animals")
addToggle(farmOptions, "farmAutoSellLow", "Auto-sell Common & Uncommon", "Uses the game's own auto-sell setting for Common and Uncommon so your backpack stays free for better animals")
addToggle(farmOptions, "farmSellWorst", "Auto-sell bad pets from inventory", "Continuously sells the lowest-income pets from your backpack (never favorites or special pets) to clear space. Forced on by the Full AFK Loop.")
addSlider(farmOptions, "farmSellTriggerPct", "Start selling at backpack %", "When PetInventory reaches this % of its limit, start selling bad pets", 25, 90, 5)
addSlider(farmOptions, "farmSellKeepPct", "Keep best pets down to %", "Sell lowest-income pets until the backpack is at or below this % of its limit", 5, 60, 5)
farmOptions:Button({
	Title = "Sell bad pets now",
	Desc = "Sort PetInventory by income and sell the lowest-income non-favorite pets immediately to clear space",
	Icon = "refresh-cw",
	Callback = function()
		if sellBadPetsNow then
			sellBadPetsNow()
		end
	end,
})

local farmHelp = farmTab:Section({ Title = "How it works", Icon = "info", Opened = false })
farmHelp:Paragraph({
	Title = "No animations",
	Desc = "Throws are sent directly and the game's Skip Cutscenes setting is enabled, so your character stands still on the deck and you never have to click Continue.",
})
farmHelp:Paragraph({
	Title = "Best animal",
	Desc = "Every throw targets the reachable animal with the highest base $/s. Higher Throw Level from Auto Train extends your range and unlocks better areas.",
})
farmHelp:Paragraph({
	Title = "Notifications",
	Desc = "Each catch shows the animal name, rarity, $/s income, mutations/size, and whether it was NEW or auto-sold.",
})
farmHelp:Paragraph({
	Title = "Bad pet cleanup",
	Desc = "Auto-sell bad pets sorts PetInventory by IncomePerSecond and sells the lowest-income non-favorite pets whenever the backpack reaches the start %, or immediately when BackpackFull stops you throwing. It skips favorited pets and special Gift Egg / Limited animals, sells in batches of 200 and keeps your best pets down to the keep %. The Full AFK Loop forces this on.",
})


local trainTab = addTab({ Title = "Auto Train", Icon = "zap" })
local trainControl = trainTab:Section({
	Title = "Auto Train (Treadmill)",
	Desc = "Teleports to your base treadmill and trains Throw Level automatically. Treadmill tap boosts are claimed the moment they appear.",
	Icon = "zap",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(trainControl, "trainEnabled", "Enable Auto Train (start / stop)", "Stays on the treadmill and trains Throw Level until switched off", function(value)
	if value then
		startTrain()
	else
		stopTrain("Switched off")
	end
end, true)
trainStatusPara = trainControl:Paragraph({ Title = "Status", Desc = "Idle - Auto Train is off." })
trainStatsPara = trainControl:Paragraph({ Title = "Progress", Desc = "Throw Level -  |  Taps 0  |  Session 00:00" })
trainControl:Button({
	Title = "Go to Treadmill",
	Desc = "Teleport onto your base treadmill circle",
	Icon = "map-pin",
	Callback = function()
		goToTreadmill(true)
	end,
})

local trainOptions = trainTab:Section({ Title = "Training Options", Icon = "sliders-horizontal" })
addToggle(trainOptions, "trainAutoTap", "Auto-claim treadmill tap boosts", "Claims the Treadmill Tap offer as soon as it appears")

local trainHelp = trainTab:Section({ Title = "How it works", Icon = "info", Opened = false })
trainHelp:Paragraph({
	Title = "Throw Level",
	Desc = "Treadmill steps award Throw XP. Higher Throw Level increases Throw Power (knife reach). Treadmill upgrades raise the XP per step.",
})
trainHelp:Paragraph({
	Title = "Upgrades",
	Desc = "With Auto Upgrades on, the AFK loop leaves the treadmill at the end of a training phase, upgrades it at your base sign when affordable, then resumes training.",
})


local progTab = addTab({ Title = "Progression", Icon = "trending-up" })
local progAuto = progTab:Section({
	Title = "Auto Progression",
	Desc = "Buys better knives/baits, equips your best pets, upgrades your pen capacity, treadmill and base, and claims rewards automatically.",
	Icon = "trending-up",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(progAuto, "autoBuyKnives", "Auto-buy & equip best knives / baits", "Buys the best affordable bait (which unlocks its knife) and always equips your best owned knife")
addToggle(progAuto, "autoUpgrades", "Auto upgrades", "Upgrades pet capacity, treadmill and base level whenever you can afford them")
addToggle(progAuto, "autoEquipBest", "Auto equip best pets", "Uses the game's Equip Best whenever you have unplaced pets or after catches")
addToggle(progAuto, "autoClaimPlaytime", "Auto claim playtime rewards", "Claims every ready playtime gift (cash and boosts)")
addToggle(progAuto, "autoClaimDaily", "Auto claim daily reward", "Claims the daily reward the moment it becomes ready")
addToggle(progAuto, "autoSkipFilms", "Skip throw / catch cutscenes", "Enables the game's Skip Cutscenes setting so automation stays instant")
progStatusPara = progAuto:Paragraph({ Title = "Last action", Desc = "Idle - nothing bought yet." })
progAuto:Button({
	Title = "Run progression check now",
	Desc = "Buy knives, equip best, upgrade and sell worst right now",
	Icon = "refresh-cw",
	Callback = function()
		task.spawn(function()
			runProgressionSweep(true, false)
		end)
	end,
})

local progHelp = progTab:Section({ Title = "What gets automated", Icon = "info", Opened = false })
progHelp:Paragraph({
	Title = "Knives / baits",
	Desc = "Buys the most expensive affordable upgrade from the bait shop and equips it. Each bait unlocks its matching knife and higher $/s multiplier.",
})
progHelp:Paragraph({
	Title = "Upgrades",
	Desc = "Pet capacity (+1 equip slot), Treadmill level (more Throw XP per step) and Base level (+1 pen slot and deeper pen). Base upgrades need you near your base sign, so they happen while idle or during the AFK loop.",
})
progHelp:Paragraph({
	Title = "Pets",
	Desc = "Equip Best fills your free pen slots with the highest-income animals. Auto-sell bad pets keeps the backpack under the start % by selling the lowest-income non-favorite pets down to the keep %, and clears space immediately if BackpackFull blocks throwing. The Full AFK Loop forces it on.",
})


local afkTab = addTab({ Title = "AFK Loop", Icon = "repeat" })
local afkControl = afkTab:Section({
	Title = "Full Auto Farm Loop",
	Desc = "One toggle that does everything to progress: buys knives, upgrades, claims rewards, trains Throw Level on the treadmill and catches the best reachable animals on a repeating loop.",
	Icon = "repeat",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(afkControl, "afkLoopEnabled", "Enable Full AFK Loop (start / stop)", "Cycles: progression sweep -> treadmill training -> best-animal catching -> repeat", function(value)
	if value then
		startAFK()
	else
		stopAFK("Switched off")
	end
end, true)
afkStatusPara = afkControl:Paragraph({ Title = "Status", Desc = "Idle - AFK loop is off." })
afkPhasePara = afkControl:Paragraph({ Title = "Current phase", Desc = "Phase: idle  |  Cycles 0" })
addSlider(afkControl, "afkTrainSeconds", "Training phase length", "Seconds spent on the treadmill each cycle", 10, 180, 5)
addSlider(afkControl, "afkCatchSeconds", "Catch phase length", "Seconds spent catching animals on the deck each cycle", 15, 240, 5)

local afkHelp = afkTab:Section({ Title = "What the loop does", Icon = "info", Opened = false })
afkHelp:Paragraph({
	Title = "Cycle",
	Desc = "1) Progression sweep: claims playtime/daily rewards, equips best pets, auto-sells bad pets from the backpack down to the keep %, upgrades pet capacity / treadmill / base and buys the best affordable knife. 2) Training: teleports to your treadmill, claims tap boosts and trains Throw Level. 3) Catching: teleports to the deck, keeps selling bad pets after catches (and immediately if BackpackFull blocks throwing) and catches the highest-income reachable animal, notifying you with rarity and $/s for every catch.",
})
afkHelp:Paragraph({
	Title = "AFK friendly",
	Desc = "While catching you stay standing still on the deck, all throw/catch cutscenes are skipped and no Continue prompts ever appear. Starts with every progression helper switched on so it truly does everything.",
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





local function applyMenuKey()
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
		heroPara:SetDesc("Auto Farm, Auto Train, Auto Equip Best, Auto Buy Knives, Auto Upgrades and a full AFK progression loop.\nPress " .. name .. " to open or close this menu. Unload lives in Settings.")
	end
	if controlsPara then
		controlsPara:SetDesc(name .. " opens and closes the window. Drag the title bar to move it. The close (x) button only closes the window; use Unload below to stop the script cleanly.")
	end
end





local function handleCatchResult(payload)
	if not running or type(payload) ~= "table" then
		return
	end
	local now = os.clock()
	farm.waiting = false
	if payload.caught == true then
		local speciesId = payload.speciesId
		local info = ContentConfig and ContentConfig.Animals and ContentConfig.Animals[speciesId] or nil
		local rarity = tostring(payload.rarity or (info and info.Rarity) or "Common")
		local income = tonumber(payload.income) or tonumber(info and info.IncomePerSecond) or 0
		local displayName = (info and info.DisplayName) or tostring(speciesId)
		local mutName = payload.mutationName
		if type(mutName) == "string" and mutName ~= "" and not displayName:lower():find(mutName:lower(), 1, true) then
			displayName = "[" .. mutName:upper() .. "] " .. displayName
		end
		local sizeTag = ""
		if type(payload.size) == "string" and payload.size ~= "" and payload.size ~= "NORMAL" then
			sizeTag = "  -  " .. payload.size
		end
		local sold = tonumber(payload.autoSold)
		local isNew = payload.isNew == true

		farmStats.catches += 1
		sessionStats.catches += 1
		if afk.running and afk.phase == "catch" then
			afk.catches += 1
		end
		if income > (farmStats.bestIncome or 0) then
			farmStats.bestIncome = income
			farmStats.best = {
				name = displayName,
				rarity = rarity,
				income = income,
				speciesId = speciesId,
				mutation = mutName,
				isNew = isNew,
			}
		end

		local title = string.format("%s %s", rarity, isNew and "NEW catch!" or "catch")
		local content = string.format("%s  -  $%s/s%s%s", displayName, fmt(income), sold and ("  -  sold +$" .. fmt(sold)) or "", sizeTag)
		log("[catch]", tostring(speciesId), rarity, "$" .. fmt(income) .. "/s", tostring(mutName or ""), isNew and "NEW" or "", sold and ("autoSold=" .. tostring(sold)) or "")

		if cfg.farmNotify then
			notify(title, content, "trophy", 3, false)
		end
		if cfg.farmRareToast and (isNew or rarityRank(rarity) >= 4) then
			task.spawn(function()
				pcall(function()
					StarterGui:SetCore("SendNotification", {
						Title = title,
						Text = content,
						Duration = 4,
					})
				end)
			end)
		end

		if (farm.gap or 3.25) < 3.25 then
			farm.gap = 3.25
		end
		farm.nextThrowAt = now + (farm.gap or 3.25)
		if cfg.autoEquipBest and not sold then
			prog.nextEquipAt = math.min(prog.nextEquipAt or 0, now + 0.25)
		end
		if cfg.farmSellWorst then
			prog.nextSellCheckAt = math.min(prog.nextSellCheckAt or 0, now + 0.2)
		end
	else
		local reason = tostring(payload.reason or "missed")
		if reason == "TooSoon" then
			farm.gap = math.min(4.5, math.max(3.25, farm.gap or 3.25) + 0.2)
			farm.nextThrowAt = now + 0.5
		elseif reason == "BackpackFull" then
			farm.nextThrowAt = now + 1.0
			prog.nextSellCheckAt = 0
		else
			farm.nextThrowAt = now + 0.8
		end
		log("[catch] missed:", reason)
	end
end

if Remotes then
	local catchResult = Remotes:FindFirstChild("CatchResult")
	if catchResult and catchResult:IsA("RemoteEvent") then
		catchResult.OnClientEvent:Connect(handleCatchResult)
	end
end





local function animalInfo(animal)
	local animals = ContentConfig and ContentConfig.Animals
	local info = animals and animals[animal.speciesId] or nil
	if type(info) ~= "table" then
		return nil
	end
	return info
end

local function pickBestTarget()
	local FC = getController("FieldController")
	if not FC or type(FC.list) ~= "function" then
		return nil
	end
	local ok, list = pcall(FC.list)
	if not ok or type(list) ~= "table" then
		return nil
	end
	local _, _, hrp = getCharacter()
	local myPos = hrp and hrp.Position or Vector3.new()
	local best, bestInc, bestRank, bestDist
	for _, a in ipairs(list) do
		if type(a) == "table" and a.reachable and a.root and a.root.Parent then
			local info = animalInfo(a)
			local inc = tonumber(info and info.IncomePerSecond) or 0
			local rank = rarityRank(info and info.Rarity or a.rarity)
			local dist = (a.root.Position - myPos).Magnitude
			local better = false
			if not best then
				better = true
			elseif inc > bestInc then
				better = true
			elseif inc == bestInc and rank > bestRank then
				better = true
			elseif inc == bestInc and rank == bestRank and dist < bestDist then
				better = true
			end
			if better then
				best, bestInc, bestRank, bestDist = a, inc, rank, dist
			end
		end
	end
	return best, bestInc
end

local function getThrowFrom(char)
	local head = char:FindFirstChild("Head")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local basePos = head and head.Position or (hrp and hrp.Position + Vector3.new(0, 1.5, 0)) or Vector3.new()
	local cam = Workspace.CurrentCamera
	if cam then
		return basePos + cam.CFrame:VectorToWorldSpace(Vector3.new(0.6, -0.5, -1.5))
	end
	return basePos
end

local function getAimPoint(animal)
	local FC = getController("FieldController")
	if FC and type(FC.aimPoint) == "function" then
		local ok, point = pcall(FC.aimPoint, animal)
		if ok and typeof(point) == "Vector3" then
			return point
		end
	end
	return animal.root and animal.root.Position or Vector3.new()
end

local function throwAtAnimal(animal)
	local knifeThrow = Remotes and Remotes:FindFirstChild("KnifeThrow")
	if not knifeThrow then
		return false, "KnifeThrow remote missing"
	end
	local char = getCharacter()
	if not char then
		return false, "No character"
	end
	if not ensureKnifeEquipped() then
		return false, "Knife tool not equipped"
	end
	farm.waiting = true
	farm.waitDeadline = os.clock() + 2.6
	farm.targetId = animal.id
	farm.targetSpecies = animal.speciesId
	knifeThrow:FireServer("throw", {
		id = animal.id,
		from = getThrowFrom(char),
		to = getAimPoint(animal),
	})
	return true
end

local function farmTick(now)
	local char = getCharacter()
	if not char then
		farm.status = "Waiting to respawn"
		farm.detail = "No living character"
		return
	end
	if cfg.farmSellWorst then
		processBadPetSell(now)
		if LocalPlayer:GetAttribute("BackpackFull") == true then
			farm.status = "Backpack full"
			farm.detail = "Selling bad pets to clear space..."
			return
		end
	elseif LocalPlayer:GetAttribute("BackpackFull") == true then
		farm.status = "Backpack full"
		farm.detail = "Turn on Auto-sell bad pets to clear space"
		return
	end
	if not isOnDeck(char) then
		farm.status = "Going to deck"
		farm.detail = "Teleporting to the throwing deck"
		teleportToDeck()
		farm.nextThrowAt = math.max(farm.nextThrowAt or 0, os.clock() + 0.5)
		return
	end
	if farm.waiting then
		if now >= (farm.waitDeadline or 0) then
			farm.waiting = false
			farm.nextThrowAt = now + 0.4
			farm.detail = "Throw timed out, retrying"
		end
		return
	end
	if now < (farm.nextThrowAt or 0) then
		return
	end
	if now - (farm.lastProgAt or 0) > 2.5 then
		farm.lastProgAt = now
		runProgressionSweep(false, true)
		if not isOnDeck(char) then
			return
		end
	end
	if not ensureKnifeEquipped() then
		farm.status = "Equipping knife"
		farm.detail = "Waiting for the Knife tool"
		return
	end
	local target, inc = pickBestTarget()
	if not target then
		farm.status = "Waiting for animals"
		farm.detail = "No reachable animal right now"
		return
	end
	farm.status = "Throwing at " .. tostring((animalInfo(target) or {}).DisplayName or target.speciesId)
	farm.detail = string.format("Target base $%s/s  |  %s", fmt(inc or 0), tostring(target.rarity or "?"))
	local ok, err = throwAtAnimal(target)
	if ok then
		farmStats.attempts += 1
	else
		farm.detail = tostring(err)
		farm.nextThrowAt = now + 0.5
	end
end





local function leaveTreadmill(waitFor)
	if LocalPlayer:GetAttribute("OnTreadmill") ~= true then
		return
	end
	local exitRemote = Remotes and Remotes:FindFirstChild("ExitTreadmill")
	if exitRemote then
		pcall(function()
			exitRemote:FireServer()
		end)
	end
	if waitFor then
		local deadline = os.clock() + 2.0
		while os.clock() < deadline and LocalPlayer:GetAttribute("OnTreadmill") == true do
			task.wait(0.1)
		end
	end
end

local function treadmillTick(now)
	local char = getCharacter()
	if not char then
		train.status = "Waiting to respawn"
		train.detail = "No living character"
		return false
	end
	local on = LocalPlayer:GetAttribute("OnTreadmill") == true
	if not on then
		train.status = "Going to treadmill"
		train.detail = "Teleporting to your base treadmill"
		if now >= (train.nextTeleportAt or 0) then
			goToTreadmill(false)
			train.nextTeleportAt = now + 1.3
		end
		return false
	end
	local offer = LocalPlayer:GetAttribute("TreadmillTapOffer")
	local endsAt = tonumber(LocalPlayer:GetAttribute("TreadmillTapOfferEndsAt")) or 0
	if cfg.trainAutoTap and type(offer) == "number" and Workspace:GetServerTimeNow() < endsAt then
		if train.lastOffer ~= offer then
			local tap = Remotes and Remotes:FindFirstChild("TreadmillTap")
			if tap then
				pcall(function()
					tap:FireServer(offer)
				end)
				train.lastOffer = offer
				train.taps += 1
				if afk.running and afk.phase == "train" then
					afk.trainTaps += 1
				end
				log("[train] tap boost claimed", offer)
			end
		end
	elseif offer == nil then
		train.lastOffer = nil
	end
	local lvl = tonumber(LocalPlayer:GetAttribute("ThrowLevel")) or 1
	local xp = tonumber(LocalPlayer:GetAttribute("ThrowXp")) or 0
	local xpNext = tonumber(LocalPlayer:GetAttribute("ThrowXpNext")) or 0
	train.status = "Training on treadmill"
	train.detail = string.format("Throw Level %d  |  XP %s / %s  |  Taps %d", lvl, fmt(xp), fmt(xpNext), train.taps)
	return true
end





local function applyQoLSettings()
	local now = os.clock()
	if now - (prog.lastQoLAt or 0) < 1.5 then
		return false
	end
	prog.lastQoLAt = now
	local settingsRemote = Remotes and Remotes:FindFirstChild("SettingsAction")
	if not settingsRemote then
		return false
	end
	local snap = getSnapshot()
	local settings = type(snap.settings) == "table" and snap.settings or {}
	local changed = false
	if cfg.autoSkipFilms and settings.skipFilms ~= true then
		pcall(function()
			settingsRemote:FireServer("skipFilms", true)
		end)
		changed = true
	end
	local autoSell = type(settings.autoSell) == "table" and settings.autoSell or {}
	local wantLow = cfg.farmAutoSellLow == true
	if wantLow then
		for _, rarity in ipairs({ "Common", "Uncommon" }) do
			if autoSell[rarity] ~= true then
				pcall(function()
					settingsRemote:FireServer("autoSell", rarity, true)
				end)
				changed = true
			end
		end
		farm.managedAutoSell = true
	elseif farm.managedAutoSell then
		for _, rarity in ipairs({ "Common", "Uncommon" }) do
			if autoSell[rarity] == true then
				pcall(function()
					settingsRemote:FireServer("autoSell", rarity, false)
				end)
				changed = true
			end
		end
		farm.managedAutoSell = false
	end
	if changed then
		task.wait(0.2)
	end
	return changed
end

local function processAutoEquip(now)
	if not cfg.autoEquipBest then
		return false
	end
	if now < (prog.nextEquipAt or 0) then
		return false
	end
	local pi = LocalPlayer:FindFirstChild("PetInventory")
	local count = pi and #pi:GetChildren() or 0
	if count == 0 then
		prog.nextEquipAt = now + 2.0
		return false
	end
	local pe = Remotes and Remotes:FindFirstChild("PetEquipmentAction")
	if not pe then
		return false
	end
	pcall(function()
		pe:FireServer("EquipBest")
	end)
	prog.lastEquipAt = now
	prog.nextEquipAt = now + 1.5
	log("[equip] EquipBest fired, backpack pets:", count)
	return true
end

local function isPetFavorite(child)
	if FavoriteLib and type(FavoriteLib.on) == "function" then
		local ok, res = pcall(FavoriteLib.on, child)
		if ok and res == true then
			return true
		end
	end
	return child:GetAttribute("Favorite") == true
		or child:GetAttribute("Favourite") == true
		or child:GetAttribute("Favorited") == true
		or child:GetAttribute("Favourited") == true
		or child:GetAttribute("Fav") == true
end

local function isPetKeptForGood(child)
	local asset = if child:IsA("StringValue") then child.Value else child:GetAttribute("AssetId")
	if type(asset) ~= "string" or asset == "" then
		return false
	end
	if LimitedAnimalLib and type(LimitedAnimalLib.is) == "function" then
		local ok, res = pcall(LimitedAnimalLib.is, asset)
		if ok and res == true then
			return true
		end
	end
	if GiftEggLib and type(GiftEggLib.entry) == "function" then
		local ok, res = pcall(GiftEggLib.entry, asset)
		if ok and res ~= nil then
			return true
		end
	end
	return false
end

local function inventoryLimit()
	return tonumber(ContentConfig and ContentConfig.Progression and ContentConfig.Progression.InventoryLimit) or 250
end

local function sellSettings()
	local limit = inventoryLimit()
	local triggerPct = math.clamp(tonumber(cfg.farmSellTriggerPct) or DEFAULTS.farmSellTriggerPct, 25, 90)
	local keepPct = math.clamp(tonumber(cfg.farmSellKeepPct) or DEFAULTS.farmSellKeepPct, 5, 60)
	keepPct = math.min(keepPct, math.max(5, triggerPct - 5))
	local triggerCount = math.max(1, math.floor(limit * triggerPct / 100 + 0.5))
	local keepCount = math.max(1, math.floor(limit * keepPct / 100 + 0.5))
	return limit, triggerCount, keepCount, triggerPct, keepPct
end

local function petBagCount()
	local pi = LocalPlayer:FindFirstChild("PetInventory")
	if not pi then
		return 0
	end
	local count = 0
	for _, c in ipairs(pi:GetChildren()) do
		if c:IsA("StringValue") then
			count += 1
		end
	end
	return count
end

local function sellWorstPets(targetRemaining, reason)
	local inv = LocalPlayer:FindFirstChild("PetInventory")
	if not inv then
		return 0, 0
	end
	local totalCount = 0
	local items = {}
	for _, c in ipairs(inv:GetChildren()) do
		totalCount += 1
		if c:IsA("StringValue") and not isPetFavorite(c) and not isPetKeptForGood(c) then
			items[#items + 1] = {
				id = c.Name,
				income = tonumber(c:GetAttribute("IncomePerSecond")) or 0,
				sell = tonumber(c:GetAttribute("SellValue")) or 0,
				rarity = tostring(c:GetAttribute("Rarity") or ""),
			}
		end
	end
	if #items == 0 then
		return 0, 0
	end
	table.sort(items, function(a, b)
		if a.income ~= b.income then
			return a.income < b.income
		end
		if a.sell ~= b.sell then
			return a.sell < b.sell
		end
		return a.id < b.id
	end)
	local protectedCount = totalCount - #items
	local targetTotal = math.max(0, tonumber(targetRemaining) or 0)
	local targetSellable = math.max(0, targetTotal - protectedCount)
	local sellCount = #items - targetSellable
	if sellCount <= 0 then
		return 0, 0
	end
	local sellRF = Remotes and Remotes:FindFirstChild("SellInventoryItems")
	if not sellRF then
		return 0, 0
	end
	local soldTotal = 0
	local cashTotal = 0
	local index = 1
	while index <= sellCount do
		local last = math.min(sellCount, index + 199)
		local batch = {}
		for i = index, last do
			batch[#batch + 1] = items[i].id
		end
		local ok, res = pcall(function()
			return sellRF:InvokeServer(batch)
		end)
		local sold = ok and type(res) == "table" and tonumber(res.sold) or 0
		local cash = ok and type(res) == "table" and tonumber(res.total) or 0
		if sold <= 0 then
			break
		end
		soldTotal += sold
		cashTotal += cash
		if sold < #batch then
			break
		end
		index = last + 1
		if index <= sellCount then
			task.wait(0.4)
		end
	end
	if soldTotal > 0 then
		farmStats.sold += soldTotal
		prog.lastAction = string.format("Sold %d bad pet%s for +$%s", soldTotal, soldTotal == 1 and "" or "s", fmt(cashTotal))
		log("[sell]", "sold", soldTotal, "total", cashTotal, reason or "")
		notify("Bad pets sold", string.format("Sold %d bad pet%s for +$%s%s", soldTotal, soldTotal == 1 and "" or "s", fmt(cashTotal), reason and (" (" .. reason .. ")") or ""), "coins", 4, false)
	end
	return soldTotal, cashTotal
end

processBadPetSell = function(now)
	if not cfg.farmSellWorst then
		return 0, 0
	end
	if now < (prog.nextSellCheckAt or 0) then
		return 0, 0
	end
	local limit, triggerCount, keepCount = sellSettings()
	local count = petBagCount()
	local full = LocalPlayer:GetAttribute("BackpackFull") == true
	if not full and count < triggerCount then
		return 0, 0
	end
	local sold, total = sellWorstPets(keepCount, full and "backpack full" or string.format("backpack %d/%d", count, limit))
	if sold > 0 then
		farm.lastSellAt = os.clock()
		farm.lastSellCount = sold
		farm.lastSellTotal = total
		prog.nextSellCheckAt = os.clock() + 1.5
	else
		prog.nextSellCheckAt = os.clock() + (full and 4.0 or 8.0)
		if full and os.clock() - (prog.lastNoSellNoticeAt or 0) > 20 then
			prog.lastNoSellNoticeAt = os.clock()
			notify("Backpack full", "No sellable pets left - every pet is favorited or special.", "triangle-alert", 5, false)
		end
	end
	return sold, total
end

sellBadPetsNow = function()
	prog.nextSellCheckAt = 0
	local _, _, keepCount = sellSettings()
	local sold, total = sellWorstPets(keepCount, "manual")
	if sold > 0 then
		farm.lastSellAt = os.clock()
		farm.lastSellCount = sold
		farm.lastSellTotal = total
		prog.nextSellCheckAt = os.clock() + 1.5
	else
		notify("Sell bad pets", "Nothing sold - the backpack is empty, already at or below the keep target, or every pet is favorited or special.", "info", 4, false)
	end
	return sold, total
end

local function upgradePetCapacity(now)
	if not cfg.autoUpgrades then
		return false
	end
	if now < (prog.nextCapacityTryAt or 0) then
		return false
	end
	local cost = tonumber(LocalPlayer:GetAttribute("PetCapacityUpgradeCost"))
	local capacity = tonumber(LocalPlayer:GetAttribute("PetCapacity")) or 0
	local slots = tonumber(LocalPlayer:GetAttribute("PetCapacityUpgradeSlots")) or 1
	if not cost or cost < 0 then
		return false
	end
	local coins = getCoins()
	if coins < cost then
		return false
	end
	local pe = Remotes and Remotes:FindFirstChild("PetEquipmentAction")
	if not pe then
		return false
	end
	pcall(function()
		pe:FireServer("Upgrade")
	end)
	task.wait(0.5)
	local newCap = tonumber(LocalPlayer:GetAttribute("PetCapacity")) or capacity
	if newCap > capacity then
		prog.lastAction = string.format("Pet capacity upgraded to %d (+%d slots) for $%s", newCap, newCap - capacity, fmt(cost))
		log("[upgrade] pet capacity ->", newCap)
		notify("Pet capacity upgraded", string.format("+%d equip slots (now %d) for $%s", newCap - capacity, newCap, fmt(cost)), "circle-check", 4, false)
		return true
	end
	prog.nextCapacityTryAt = now + 4.0
	return false
end

local function upgradeTreadmill()
	if not cfg.autoUpgrades then
		return false
	end
	local base = getMyBase()
	if not base then
		return false
	end
	local lvl = tonumber(LocalPlayer:GetAttribute("TreadmillLevel")) or 1
	local levels = ContentConfig and ContentConfig.Progression and ContentConfig.Progression.TreadmillLevels
	local nextDef = levels and levels[lvl + 1] or nil
	if not nextDef then
		return false
	end
	local cost = tonumber(nextDef.CashCost) or tonumber(base:GetAttribute("TreadmillUpgradeCost"))
	if not cost or getCoins() < cost then
		return false
	end
	local button = findButtonTop(base:FindFirstChild("TreadmillSign"))
	local progAction = Remotes and Remotes:FindFirstChild("ProgressionAction")
	if not button or not progAction then
		return false
	end
	teleportTo(button.Position + Vector3.new(0, 4, 0))
	task.wait(0.5)
	pcall(function()
		progAction:FireServer("UpgradeTreadmill")
	end)
	task.wait(0.8)
	local newLvl = tonumber(LocalPlayer:GetAttribute("TreadmillLevel")) or lvl
	if newLvl > lvl then
		local step = base:GetAttribute("TreadmillStepReward")
		prog.lastAction = string.format("Treadmill upgraded to Lv %d (step reward %s)", newLvl, tostring(step))
		log("[upgrade] treadmill ->", newLvl)
		notify("Treadmill upgraded", string.format("Dummy Lv %d - XP per step reward is now %s.", newLvl, tostring(step)), "zap", 4, false)
		return true
	end
	return false
end

local function upgradeBase()
	if not cfg.autoUpgrades then
		return false
	end
	local base = getMyBase()
	if not base then
		return false
	end
	local lvl = tonumber(LocalPlayer:GetAttribute("BaseLevel")) or 1
	local levels = ContentConfig and ContentConfig.Progression and ContentConfig.Progression.BaseLevels
	local nextDef = levels and levels[lvl + 1] or nil
	if not nextDef then
		return false
	end
	local cost = tonumber(nextDef.CashCost) or tonumber(base:GetAttribute("BaseUpgradeCost"))
	if not cost or getCoins() < cost then
		return false
	end
	local button = findButtonTop(base:FindFirstChild("BaseSign"))
	local progAction = Remotes and Remotes:FindFirstChild("ProgressionAction")
	if not button or not progAction then
		return false
	end
	teleportTo(button.Position + Vector3.new(0, 4, 0))
	task.wait(0.5)
	pcall(function()
		progAction:FireServer("UpgradeBase")
	end)
	task.wait(0.8)
	local newLvl = tonumber(LocalPlayer:GetAttribute("BaseLevel")) or lvl
	if newLvl > lvl then
		prog.lastAction = string.format("Base upgraded to Lv %d (+1 pen slot)", newLvl)
		log("[upgrade] base ->", newLvl)
		notify("Base upgraded", string.format("Base level %d - +1 pen slot and deeper pen.", newLvl), "circle-check", 4, false)
		return true
	end
	return false
end

local function getBaitList()
	local list = {}
	local baits = ContentConfig and ContentConfig.Baits
	if type(baits) == "table" then
		local maxI = 0
		for i in pairs(baits) do
			if type(i) == "number" and i > maxI then
				maxI = i
			end
		end
		for i = 1, maxI do
			list[i] = baits[i]
		end
	end
	return list
end

local function bestOwnedBait(snap)
	local owned = type(snap.foodsOwned) == "table" and snap.foodsOwned or {}
	local baits = getBaitList()
	for i = #baits, 1, -1 do
		local b = baits[i]
		if b and owned[b.Id] == true then
			return i, b.Id
		end
	end
	return 1, baits[1] and baits[1].Id or nil
end

local function knifeLabelForBait(baitId)
	local knife = KnifeCatalog and type(KnifeCatalog.byBait) == "function" and KnifeCatalog.byBait(baitId) or nil
	local mult = 1
	if KnifeMultiplierLib and type(KnifeMultiplierLib.ofBait) == "function" then
		local ok, m = pcall(KnifeMultiplierLib.ofBait, baitId)
		if ok and tonumber(m) then
			mult = tonumber(m)
		end
	end
	local name = knife and knife.DisplayName or tostring(baitId)
	return name, mult
end

local function buyOrEquipKnife(allowBuy)
	if not cfg.autoBuyKnives then
		return false
	end
	local baitRemote = Remotes and Remotes:FindFirstChild("BaitAction")
	if not baitRemote then
		return false
	end
	local now = os.clock()
	if now < (prog.nextKnifeAt or 0) then
		return false
	end
	local snap = getSnapshot()
	local owned = type(snap.foodsOwned) == "table" and snap.foodsOwned or {}
	local baits = getBaitList()
	local bestIdx, bestId = bestOwnedBait(snap)
	local equipped = snap.equippedFood or LocalPlayer:GetAttribute("EquippedBait")
	if bestId and equipped ~= bestId then
		local ok, res = pcall(function()
			return baitRemote:InvokeServer("Equip", bestId)
		end)
		if ok and type(res) == "table" and res.ok then
			local name, mult = knifeLabelForBait(bestId)
			prog.lastAction = string.format("Equipped %s (x%s)", name, tostring(mult))
			log("[knife] equipped", bestId, "x" .. tostring(mult))
			prog.nextKnifeAt = now + 1.2
			ensureKnifeEquipped()
			return true
		end
	end
	if not allowBuy then
		return false
	end
	local buyId = nil
	local buyPrice = nil
	if BaitLib and type(BaitLib.bestToBuy) == "function" then
		local okB, id = pcall(BaitLib.bestToBuy, snap)
		if okB and type(id) == "string" then
			buyId = id
			if type(BaitLib.price) == "function" then
				local okP, price = pcall(BaitLib.price, id)
				buyPrice = okP and tonumber(price) or nil
			end
		end
	end
	if not buyId then
		local coins = tonumber(snap.coins) or getCoins()
		for i = #baits, bestIdx + 1, -1 do
			local b = baits[i]
			if b and not owned[b.Id] then
				local sellable = true
				if BaitLib and type(BaitLib.price) == "function" then
					local okP, price = pcall(BaitLib.price, b.Id)
					sellable = okP and type(price) == "number"
					if sellable then
						buyPrice = tonumber(price)
					end
				else
					buyPrice = tonumber(b.Price)
				end
				if sellable and buyPrice and buyPrice <= coins then
					buyId = b.Id
					break
				end
			end
		end
	end
	if not buyId then
		return false
	end
	local ok, res = pcall(function()
		return baitRemote:InvokeServer("Buy", buyId)
	end)
	if ok and type(res) == "table" and res.ok then
		local name, mult = knifeLabelForBait(buyId)
		prog.lastAction = string.format("Bought %s knife for $%s (x%s)", name, fmt(buyPrice or 0), tostring(mult))
		log("[knife] bought", buyId, "price", tostring(buyPrice or "?"), "x" .. tostring(mult))
		notify("Knife unlocked!", string.format("Bought %s%s - multiplier x%s", name, buyPrice and (" for $" .. fmt(buyPrice)) or "", tostring(mult)), "trophy", 5, false)
		prog.nextKnifeAt = os.clock() + 2.0
		task.wait(0.4)
		local snap2 = getSnapshot()
		if snap2.equippedFood ~= buyId then
			pcall(function()
				baitRemote:InvokeServer("Equip", buyId)
			end)
		end
		ensureKnifeEquipped()
		return true
	end
	prog.nextKnifeAt = os.clock() + 2.5
	return false
end

runProgressionSweep = function(allowTeleport, silent)
	if not running then
		return 0
	end
	local now = os.clock()
	local actions = 0
	applyQoLSettings()
	if processAutoEquip(now) then
		actions += 1
	end
	local soldNow = select(1, processBadPetSell(now))
	if soldNow > 0 then
		actions += 1
	end
	if not prog.lastUpgradeAt or now - prog.lastUpgradeAt >= 2.5 then
		local didUpgrade = false
		if upgradePetCapacity(now) then
			didUpgrade = true
		end
		if not didUpgrade and allowTeleport then
			if upgradeTreadmill() then
				didUpgrade = true
			elseif upgradeBase() then
				didUpgrade = true
			end
		end
		if didUpgrade then
			prog.lastUpgradeAt = os.clock()
			actions += 1
		end
	end
	if buyOrEquipKnife(true) then
		actions += 1
	end
	if actions == 0 and not silent then
		prog.lastAction = "Everything is up to date"
	end
	return actions
end





local function claimPlaytime()
	if not cfg.autoClaimPlaytime or not PlaytimeGiftsLib or type(PlaytimeGiftsLib.state) ~= "function" then
		return false
	end
	local pt = Remotes and Remotes:FindFirstChild("PlaytimeAction")
	if not pt then
		return false
	end
	local ok, st = pcall(PlaytimeGiftsLib.state, getSnapshot(), Workspace:GetServerTimeNow())
	if not ok or type(st) ~= "table" or type(st.gifts) ~= "table" then
		return false
	end
	for _, g in ipairs(st.gifts) do
		if type(g) == "table" and g.ready == true and g.claimed ~= true then
			local arg = g.seconds or g.at or g.index or g.id
			if arg ~= nil then
				local okC, res = pcall(function()
					return pt:InvokeServer("Claim", arg)
				end)
				if okC and type(res) == "table" and res.ok == true then
					local reward = res.reward
					local desc = "Playtime reward claimed"
					if type(reward) == "table" then
						if reward.kind == "Cash" and tonumber(reward.amount) then
							desc = "Playtime reward: +$" .. fmt(reward.amount)
						else
							desc = string.format("Playtime reward: %s %s", tostring(reward.kind or "reward"), tostring(reward.amount or ""))
						end
					end
					prog.lastAction = desc
					log("[claim] playtime", tostring(arg), desc)
					notify("Playtime reward", desc, "coins", 4, false)
					return true
				elseif okC and type(res) == "table" and res.reason == "Busy" then
					return false
				end
			end
		end
	end
	return false
end

local function claimDaily()
	if not cfg.autoClaimDaily then
		return false
	end
	local dr = Remotes and Remotes:FindFirstChild("DailyRewardAction")
	if not dr then
		return false
	end
	if DailyRewardsLib and type(DailyRewardsLib.state) == "function" then
		local okS, st = pcall(DailyRewardsLib.state, getSnapshot().dailyRewards, Workspace:GetServerTimeNow())
		if okS and type(st) == "table" and st.ready ~= true then
			return false
		end
	end
	local ok, res = pcall(function()
		return dr:InvokeServer("Claim")
	end)
	if ok and type(res) == "table" and res.ok == true then
		prog.lastAction = "Daily reward claimed"
		log("[claim] daily reward claimed")
		notify("Daily reward", "Daily reward claimed!", "circle-check", 4, false)
		return true
	end
	return false
end

task.spawn(function()
	while running do
		local okLoop, errLoop = pcall(function()
			applyQoLSettings()
			if claimPlaytime() then
				task.wait(1.2)
			end
			if claimDaily() then
				task.wait(0.8)
			end
		end)
		if not okLoop then
			log("rewards loop error:", errLoop)
		end
		task.wait(1.6)
	end
end)





startFarm = function()
	if not running or farm.running then
		return
	end
	if afk.running then
		stopAFK("Auto Farm started manually", true)
	end
	if train.running then
		stopTrain("Auto Farm started manually", true)
	end
	local stage = getController("KnifeStage")
	if stage and type(stage.stop) == "function" then
		pcall(stage.stop)
	end
	farm.running = true
	cfg.farmEnabled = true
	setToggleProgrammatic("farmEnabled", true)
	farmStats.sessionStart = os.clock()
	farm.waiting = false
	farm.nextThrowAt = 0
	farm.gap = 3.25
	farm.status = "Starting Auto Farm"
	farm.detail = "Teleporting to the throwing deck"
	log("[farm] started")
	notify("Auto Farm", "Catching the best reachable animals on the deck.", "crosshair", 4, false)
end

stopFarm = function(reason, silent)
	local was = farm.running
	farm.running = false
	cfg.farmEnabled = false
	setToggleProgrammatic("farmEnabled", false)
	if was then
		farm.waiting = false
		farm.status = "Stopped"
		farm.detail = reason or "Auto Farm is off"
		log("[farm] stopped", reason or "")
		if not silent then
			notify("Auto Farm", "Stopped.", "circle-pause", 3, false)
		end
	end
end

startTrain = function()
	if not running or train.running then
		return
	end
	if afk.running then
		stopAFK("Auto Train started manually", true)
	end
	if farm.running then
		stopFarm("Auto Train started manually", true)
	end
	local stage = getController("KnifeStage")
	if stage and type(stage.stop) == "function" then
		pcall(stage.stop)
	end
	train.running = true
	cfg.trainEnabled = true
	setToggleProgrammatic("trainEnabled", true)
	train.sessionStart = os.clock()
	train.startLevel = tonumber(LocalPlayer:GetAttribute("ThrowLevel")) or 1
	train.taps = 0
	train.nextTeleportAt = 0
	train.status = "Starting Auto Train"
	train.detail = "Teleporting to your base treadmill"
	log("[train] started")
	notify("Auto Train", "Training Throw Level on your treadmill.", "zap", 4, false)
end

stopTrain = function(reason, silent)
	local was = train.running
	train.running = false
	cfg.trainEnabled = false
	setToggleProgrammatic("trainEnabled", false)
	if was then
		leaveTreadmill(true)
		train.status = "Stopped"
		train.detail = reason or "Auto Train is off"
		log("[train] stopped", reason or "")
		if not silent then
			notify("Auto Train", "Stopped.", "circle-pause", 3, false)
		end
	end
end

local AFK_FORCE_FLAGS = {
	"farmNotify",
	"farmRareToast",
	"farmAutoSellLow",
	"farmSellWorst",
	"trainAutoTap",
	"autoEquipBest",
	"autoBuyKnives",
	"autoUpgrades",
	"autoClaimPlaytime",
	"autoClaimDaily",
	"autoSkipFilms",
}

startAFK = function()
	if not running or afk.running then
		return
	end
	if farm.running then
		stopFarm("AFK loop started", true)
	end
	if train.running then
		stopTrain("AFK loop started", true)
	end
	local stage = getController("KnifeStage")
	if stage and type(stage.stop) == "function" then
		pcall(stage.stop)
	end
	for _, flag in ipairs(AFK_FORCE_FLAGS) do
		if elements[flag] then
			setToggleProgrammatic(flag, true)
		end
	end
	afk.running = true
	cfg.afkLoopEnabled = true
	setToggleProgrammatic("afkLoopEnabled", true)
	afk.phase = "progression"
	afk.phaseStart = os.clock()
	afk.cycles = 0
	afk.trainTaps = 0
	afk.catches = 0
	afk.catchBaseline = farmStats.catches
	afk.lastProgAt = 0
	afk.sessionStart = os.clock()
	afk.status = "Starting AFK loop"
	afk.detail = "Progression sweep (with bad pet selling), then training, then catching"
	sessionStats.startedAt = os.clock()
	sessionStats.catches = 0
	sessionStats.coinsStart = getCoins()
	farm.waiting = false
	farm.nextThrowAt = 0
	farm.gap = 3.25
	log("[afk] started")
	notify("AFK Loop", "Full AFK progression loop started.", "repeat", 4, false)
end

stopAFK = function(reason, silent)
	local was = afk.running
	afk.running = false
	cfg.afkLoopEnabled = false
	setToggleProgrammatic("afkLoopEnabled", false)
	if was then
		leaveTreadmill(true)
		farm.waiting = false
		afk.phase = "idle"
		afk.status = "Stopped"
		afk.detail = reason or "AFK loop stopped"
		log("[afk] stopped", reason or "")
		if not silent then
			notify("AFK Loop", "Stopped.", "circle-pause", 3, false)
		end
	end
end





local function afkTick(now)
	local phase = afk.phase
	if phase == "progression" then
		afk.status = "Progression sweep"
		afk.detail = "Buying knives, upgrading, equipping best pets, selling bad pets and claiming rewards"
		runProgressionSweep(true, true)
		afk.phase = "train"
		afk.phaseStart = os.clock()
		train.nextTeleportAt = 0
		train.lastOffer = nil
		log("[afk] cycle", afk.cycles + 1, "-> training phase")
	elseif phase == "train" then
		local on = treadmillTick(now)
		local lvl = tostring(LocalPlayer:GetAttribute("ThrowLevel") or "?")
		local left = math.max(0, math.ceil((tonumber(cfg.afkTrainSeconds) or 30) - (now - afk.phaseStart)))
		afk.status = "Training phase"
		afk.detail = on and string.format("Throw Level %s  |  %d s left  |  taps %d", lvl, left, afk.trainTaps) or "Heading to the treadmill"
		if now - (afk.lastProgAt or 0) > 4 then
			afk.lastProgAt = now
			runProgressionSweep(false, true)
		end
		if on and (now - afk.phaseStart) >= (tonumber(cfg.afkTrainSeconds) or 30) then
			leaveTreadmill(true)
			afk.phase = "catch"
			afk.phaseStart = os.clock()
			afk.catchBaseline = farmStats.catches
			farm.waiting = false
			farm.nextThrowAt = os.clock() + 0.5
			teleportToDeck()
			farm.nextThrowAt = os.clock() + 0.5
			log("[afk] training done -> catch phase")
		end
	elseif phase == "catch" then
		local total = tonumber(cfg.afkCatchSeconds) or 45
		local left = math.max(0, math.ceil(total - (now - afk.phaseStart)))
		afk.status = "Catch phase"
		afk.detail = string.format("Catches this phase: %d  |  %d s left", math.max(0, farmStats.catches - (afk.catchBaseline or farmStats.catches)), left)
		farmTick(now)
		if farm.lastSellAt and now - farm.lastSellAt < 4 then
			afk.detail = string.format("Sold %d bad pets for +$%s  |  %d s left", farm.lastSellCount or 0, fmt(farm.lastSellTotal or 0), left)
		elseif LocalPlayer:GetAttribute("BackpackFull") == true and cfg.farmSellWorst then
			afk.detail = string.format("Backpack full - clearing bad pets  |  %d s left", left)
		end
		if (now - afk.phaseStart) >= total then
			if farm.waiting and now < (farm.waitDeadline or 0) then
				return
			end
			farm.waiting = false
			afk.cycles += 1
			afk.phase = "progression"
			afk.phaseStart = os.clock()
			log("[afk] catch phase done -> cycle", afk.cycles, "complete")
		end
	else
		afk.phase = "progression"
		afk.phaseStart = now
	end
end

task.spawn(function()
	while running do
		local okTick, errTick = pcall(function()
			local now = os.clock()
			if afk.running then
				afkTick(now)
			elseif train.running then
				treadmillTick(now)
				if now - (prog.lastSweepAt or 0) >= 3.0 then
					prog.lastSweepAt = now
					if LocalPlayer:GetAttribute("OnTreadmill") ~= true then
						runProgressionSweep(false, true)
					else
						processAutoEquip(now)
						buyOrEquipKnife(true)
					end
				end
			elseif farm.running then
				farmTick(now)
			else
				if now - (prog.lastSweepAt or 0) >= 2.5 then
					prog.lastSweepAt = now
					runProgressionSweep(true, true)
				end
			end
		end)
		if not okTick then
			log("loop error:", errTick)
		end
		task.wait(0.08)
	end
end)





local function computeIncomeRate()
	local total = 0
	local ep = LocalPlayer:FindFirstChild("EquippedPets")
	if ep then
		for _, c in ipairs(ep:GetChildren()) do
			total += tonumber(c:GetAttribute("IncomePerSecond")) or 0
		end
	end
	return total
end

task.spawn(function()
	local lastUI = 0
	while running do
		local okUI, errUI = pcall(function()
			local now = os.clock()
			local coins = getCoins()
			local income = computeIncomeRate()
			local throwLvl = tonumber(LocalPlayer:GetAttribute("ThrowLevel")) or 1
			local throwXp = tonumber(LocalPlayer:GetAttribute("ThrowXp")) or 0
			local throwXpNext = tonumber(LocalPlayer:GetAttribute("ThrowXpNext")) or 0
			local equippedCount = tonumber(LocalPlayer:GetAttribute("EquippedPetCount")) or 0
			local petCap = tonumber(LocalPlayer:GetAttribute("PetCapacity")) or 0
			local pi = LocalPlayer:FindFirstChild("PetInventory")
			local bagCount = pi and #pi:GetChildren() or 0
			local elapsed = now - (sessionStats.startedAt or now)

			if afk.running then
				if overviewStatusPara then
					overviewStatusPara:SetDesc(string.format("AFK Loop: %s  -  %s", tostring(afk.status), tostring(afk.detail)))
				end
			elseif train.running then
				if overviewStatusPara then
					overviewStatusPara:SetDesc(string.format("Auto Train: %s  -  %s", tostring(train.status), tostring(train.detail)))
				end
			elseif farm.running then
				if overviewStatusPara then
					overviewStatusPara:SetDesc(string.format("Auto Farm: %s  -  %s", tostring(farm.status), tostring(farm.detail)))
				end
			else
				if overviewStatusPara then
					overviewStatusPara:SetDesc("Idle - start Auto Farm, Auto Train or the Full AFK Loop.")
				end
			end
			if overviewStatsPara then
				overviewStatsPara:SetDesc(string.format(
					"Coins $%s  |  Income $%s/s  |  Throw Level %d  |  Pets %d/%d  |  Backpack %d  |  Session catches %d  |  %s",
					fmt(coins),
					fmt(income),
					throwLvl,
					equippedCount,
					petCap,
					bagCount,
					sessionStats.catches or 0,
					formatDuration(elapsed)
				))
			end

			if farmStatusPara then
				if afk.running then
					farmStatusPara:SetDesc(string.format("Managed by AFK Loop  -  %s  -  %s", tostring(afk.status), tostring(afk.detail)))
				else
					farmStatusPara:SetDesc(string.format("%s  -  %s", tostring(farm.status), tostring(farm.detail)))
				end
			end
			if farmStatsPara then
				local best = farmStats.best
				local bestText = best and string.format("%s (%s) $%s/s", tostring(best.name), tostring(best.rarity), fmt(best.income)) or "none"
				farmStatsPara:SetDesc(string.format(
					"Catches %d  |  Attempts %d  |  Sold %d  |  Best: %s  |  Backpack %d",
					farmStats.catches,
					farmStats.attempts,
					farmStats.sold,
					bestText,
					bagCount
				))
			end

			if trainStatusPara then
				if afk.running and afk.phase == "train" then
					trainStatusPara:SetDesc(string.format("AFK training  -  %s", tostring(train.detail)))
				else
					trainStatusPara:SetDesc(string.format("%s  -  %s", tostring(train.status), tostring(train.detail)))
				end
			end
			if trainStatsPara then
				local startLvl = train.startLevel or throwLvl
				trainStatsPara:SetDesc(string.format(
					"Throw Level %d  |  XP %s / %s  |  Taps %d  |  Gain +%d levels this session  |  Session %s",
					throwLvl,
					fmt(throwXp),
					fmt(throwXpNext),
					train.taps,
					math.max(0, throwLvl - startLvl),
					formatDuration((train.running or (afk.running and afk.phase == "train")) and (now - (train.sessionStart > 0 and train.sessionStart or now)) or 0)
				))
			end

			if progStatusPara then
				local prefix = ""
				if afk.running then
					prefix = "AFK: "
				end
				progStatusPara:SetDesc(prefix .. tostring(prog.lastAction or "Idle"))
			end

			if afkStatusPara then
				afkStatusPara:SetDesc(string.format("%s  -  %s", tostring(afk.status), tostring(afk.detail)))
			end
			if afkPhasePara then
				local phaseName = afk.phase
				local extra = ""
				if afk.phase == "train" then
					extra = string.format("  |  %d s left in training", math.max(0, math.ceil((tonumber(cfg.afkTrainSeconds) or 30) - (now - afk.phaseStart))))
				elseif afk.phase == "catch" then
					extra = string.format("  |  %d s left in catching", math.max(0, math.ceil((tonumber(cfg.afkCatchSeconds) or 45) - (now - afk.phaseStart))))
				end
				afkPhasePara:SetDesc(string.format("Phase: %s  |  Cycles completed: %d  |  Taps %d  |  Catches %d%s", tostring(phaseName), afk.cycles or 0, afk.trainTaps or 0, afk.catches or 0, extra))
			end
		end)
		if not okUI then
			
		end
		task.wait(0.3)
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
	cfg.afkTrainSeconds = math.clamp(tonumber(cfg.afkTrainSeconds) or DEFAULTS.afkTrainSeconds, 10, 180)
	cfg.afkCatchSeconds = math.clamp(tonumber(cfg.afkCatchSeconds) or DEFAULTS.afkCatchSeconds, 15, 240)
	cfg.farmSellTriggerPct = math.clamp(tonumber(cfg.farmSellTriggerPct) or DEFAULTS.farmSellTriggerPct, 25, 90)
	cfg.farmSellKeepPct = math.clamp(tonumber(cfg.farmSellKeepPct) or DEFAULTS.farmSellKeepPct, 5, 60)
	if type(cfg.menuKey) ~= "string" then
		cfg.menuKey = DEFAULTS.menuKey
	end
	if elements.afkTrainSeconds and readElementValue(elements.afkTrainSeconds) ~= cfg.afkTrainSeconds then
		setSliderProgrammatic("afkTrainSeconds", cfg.afkTrainSeconds)
	end
	if elements.afkCatchSeconds and readElementValue(elements.afkCatchSeconds) ~= cfg.afkCatchSeconds then
		setSliderProgrammatic("afkCatchSeconds", cfg.afkCatchSeconds)
	end
	if elements.farmSellTriggerPct and readElementValue(elements.farmSellTriggerPct) ~= cfg.farmSellTriggerPct then
		setSliderProgrammatic("farmSellTriggerPct", cfg.farmSellTriggerPct)
	end
	if elements.farmSellKeepPct and readElementValue(elements.farmSellKeepPct) ~= cfg.farmSellKeepPct then
		setSliderProgrammatic("farmSellKeepPct", cfg.farmSellKeepPct)
	end
end

local function applyRuntimeFromConfig()
	applyMenuKey()
	if not farm.running and cfg.farmEnabled then
		cfg.farmEnabled = false
		setToggleProgrammatic("farmEnabled", false)
	end
	if not train.running and cfg.trainEnabled then
		cfg.trainEnabled = false
		setToggleProgrammatic("trainEnabled", false)
	end
	if not afk.running and cfg.afkLoopEnabled then
		cfg.afkLoopEnabled = false
		setToggleProgrammatic("afkLoopEnabled", false)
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
	if farm.running then
		stopFarm("Reloading config", true)
	end
	if train.running then
		stopTrain("Reloading config", true)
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
	if farm.running then
		stopFarm("Defaults restored", true)
	end
	if train.running then
		stopTrain("Defaults restored", true)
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
	if farm.running then
		pcall(stopFarm, "Unloaded", true)
	end
	if train.running then
		pcall(stopTrain, "Unloaded", true)
	end
	pcall(function()
		leaveTreadmill(false)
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

api.Refresh = function()
	runProgressionSweep(false, true)
end
api.StartFarm = function()
	startFarm()
end
api.StopFarm = function()
	stopFarm()
end
api.ToggleFarm = function()
	if farm.running then
		stopFarm()
	else
		startFarm()
	end
end
api.StartTrain = function()
	startTrain()
end
api.StopTrain = function()
	stopTrain()
end
api.ToggleTrain = function()
	if train.running then
		stopTrain()
	else
		startTrain()
	end
end
api.StartAFK = function()
	startAFK()
end
api.StopAFK = function()
	stopAFK()
end
api.ToggleAFK = function()
	if afk.running then
		stopAFK()
	else
		startAFK()
	end
end
api.RunProgression = function(allowTeleport)
	return runProgressionSweep(allowTeleport == true, false)
end
api.EquipBest = function()
	local pe = Remotes and Remotes:FindFirstChild("PetEquipmentAction")
	if pe then
		pcall(function()
			pe:FireServer("EquipBest")
		end)
		prog.nextEquipAt = os.clock() + 1.0
		return true
	end
	return false
end
api.SellBadPets = function()
	if sellBadPetsNow then
		return sellBadPetsNow()
	end
	return 0, 0
end
api.SaveConfig = function()
	return saveConfigNow()
end
api.LoadConfig = reloadConfigFromDisk
api.ResetConfig = resetConfigDefaults
api.Config = cfg
api.Farm = farm
api.Train = train
api.AFK = afk
api.Progression = prog
api.FarmStats = farmStats
api.Session = sessionStats
api.Elements = elements
api.Window = Window
api.Version = "1.1.0"
genv[SCRIPT_KEY] = api


applyMenuKey()
if elements.menuKey then
	elements.menuKey.lastValue = cfg.menuKey
end
sessionStats.coinsStart = getCoins()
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
