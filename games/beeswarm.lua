local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = workspace
local LocalPlayer = Players.LocalPlayer
local genv = (type(getgenv) == "function" and getgenv()) or _G

local SCRIPT_NAME = "lunarium.space"
local SCRIPT_KEY = "LunariumSpace"
local WINDUI_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/main.lua"
local CONFIG_NAME = "beeswarm"
local GAME_NAME = "Bee Swarm Simulator"
local CLAIM_SETTLE = 0.35
local CLAIM_VERIFY = 1.2
local CLAIM_RETRY_COOLDOWN = 6
local IDLE_STATUS = "Idle - turn on Auto Claim Hive"

local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print(string.format("[%s] %s", SCRIPT_NAME, table.concat(parts, " ")))
end





local GameLib = {
	eventsFolder = nil,
	claimHive = nil,
	honeycombs = nil,
	platforms = nil,
}

local function ensureGameLib()
	if not GameLib.eventsFolder then
		GameLib.eventsFolder = ReplicatedStorage:FindFirstChild("Events")
	end
	if not GameLib.claimHive and GameLib.eventsFolder then
		GameLib.claimHive = GameLib.eventsFolder:FindFirstChild("ClaimHive")
	end
	if not GameLib.honeycombs then
		local hc = Workspace:FindFirstChild("Honeycombs")
		if hc then
			GameLib.honeycombs = hc
		end
	end
	if not GameLib.platforms then
		local hp = Workspace:FindFirstChild("HivePlatforms")
		if hp then
			GameLib.platforms = hp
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

local function teleportToHive(st)
	local char, _, hrp = getCharacter()
	if not char then
		return false
	end
	local target = st.spawnPos
	if not target and st.platform then
		local part = st.platform:FindFirstChild("Platform") or st.platform:FindFirstChildWhichIsA("BasePart")
		if part then
			target = CFrame.new(part.Position + Vector3.new(0, 4, 0))
		end
	end
	if not target then
		return false
	end
	local ok = pcall(function()
		char:PivotTo(target)
	end)
	if ok then
		pcall(function()
			hrp.AssemblyLinearVelocity = Vector3.zero
		end)
	end
	return ok
end





local function getHiveId(hive)
	local idValue = hive:FindFirstChild("HiveID")
	local id = idValue and tonumber(idValue.Value)
	if not id then
		id = tonumber(string.match(hive.Name, "%d+"))
	end
	return id
end

local function getPlatformFor(hive)
	local platforms = GameLib.platforms or Workspace:FindFirstChild("HivePlatforms")
	if not platforms then
		return nil
	end
	for _, platform in ipairs(platforms:GetChildren()) do
		local hiveRef = platform:FindFirstChild("Hive")
		if hiveRef and hiveRef.Value == hive then
			return platform
		end
	end
	return nil
end

local function getHiveState(hive)
	local ownerValue = hive:FindFirstChild("Owner")
	local owner = ownerValue and ownerValue.Value or nil
	local platform = getPlatformFor(hive)
	local playerRefValue = platform and platform:FindFirstChild("PlayerRef")
	local playerRef = playerRefValue and playerRefValue.Value or nil
	local spawnValue = hive:FindFirstChild("SpawnPos")
	local spawnPos = nil
	if spawnValue and typeof(spawnValue.Value) == "CFrame" then
		spawnPos = spawnValue.Value
	end
	return {
		hive = hive,
		id = getHiveId(hive),
		owner = owner,
		playerRef = playerRef,
		platform = platform,
		spawnPos = spawnPos,
		claimed = owner ~= nil or playerRef ~= nil,
		mine = owner == LocalPlayer or playerRef == LocalPlayer,
	}
end

local function listHives()
	ensureGameLib()
	local out = {}
	local hc = GameLib.honeycombs or Workspace:FindFirstChild("Honeycombs")
	if hc then
		for _, hive in ipairs(hc:GetChildren()) do
			out[#out + 1] = getHiveState(hive)
		end
	end
	return out
end

local function findHiveState(id)
	if not id then
		return nil
	end
	for _, st in ipairs(listHives()) do
		if st.id == id then
			return st
		end
	end
	return nil
end

local function getOwnedHive()
	for _, st in ipairs(listHives()) do
		if st.mine then
			return st
		end
	end
	return nil
end

local function getUnclaimedHives()
	local out = {}
	for _, st in ipairs(listHives()) do
		if not st.claimed and st.id then
			out[#out + 1] = st
		end
	end
	return out
end

local function hivePosition(st)
	if st.spawnPos then
		return st.spawnPos.Position
	end
	if st.platform then
		local part = st.platform:FindFirstChild("Platform") or st.platform:FindFirstChildWhichIsA("BasePart")
		if part then
			return part.Position
		end
	end
	return nil
end





local DEFAULTS = {
	
	notifyEnabled = true,

	
	autoClaimHive = false,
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
local hiveStatusPara, hiveInfoPara
local setToggleProgrammatic
local claimTick, startAutoClaim, stopAutoClaim
local scheduleSave, saveConfigNow, reloadConfigFromDisk, resetConfigDefaults

local runtime = {
	claimState = "idle",
	statusText = IDLE_STATUS,
	myHiveId = nil,
	pendingClaim = nil,
	teleportFor = nil,
	failedUntil = {},
	claims = 0,
	attempts = 0,
	lastClaimId = nil,
	lastLibTry = 0,
}





local function notify(title, content, icon, duration)
	if not running or not cfg.notifyEnabled then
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





local function resetClaimRuntime()
	runtime.pendingClaim = nil
	runtime.teleportFor = nil
	runtime.failedUntil = {}
end

local function finishClaimedHive(st)
	resetClaimRuntime()
	runtime.claims += 1
	runtime.lastClaimId = st.id
	runtime.myHiveId = st.id
	runtime.claimState = "claimed"
	runtime.statusText = string.format("Claimed Hive %s!", tostring(st.id or "?"))
	cfg.autoClaimHive = false
	setToggleProgrammatic("autoClaimHive", false)
	notify("Hive", "Claimed Hive " .. tostring(st.id) .. "!", "circle-play", 5)
	log("Claimed hive", tostring(st.id))
end

startAutoClaim = function()
	resetClaimRuntime()
	cfg.autoClaimHive = true
	setToggleProgrammatic("autoClaimHive", true)
	runtime.claimState = "searching"
	runtime.statusText = "Looking for an unclaimed hive..."
	notify("Hive", "Searching for an unclaimed hive...", "package", 3)
end

stopAutoClaim = function()
	cfg.autoClaimHive = false
	setToggleProgrammatic("autoClaimHive", false)
	resetClaimRuntime()
	runtime.claimState = "idle"
	runtime.statusText = IDLE_STATUS
	notify("Hive", "Auto Claim Hive stopped", "square", 3)
end

claimTick = function(now)
	ensureGameLib()

	
	local owned = getOwnedHive()
	if owned then
		runtime.myHiveId = owned.id
		if cfg.autoClaimHive then
			local claimedByUs = runtime.pendingClaim ~= nil
				or runtime.teleportFor ~= nil
				or runtime.claimState == "teleporting"
				or runtime.claimState == "claiming"
			if claimedByUs then
				finishClaimedHive(owned)
			else
				runtime.pendingClaim = nil
				runtime.teleportFor = nil
				runtime.claimState = "claimed"
				runtime.statusText = string.format("You already have a hive: Hive %s", tostring(owned.id or "?"))
				cfg.autoClaimHive = false
				setToggleProgrammatic("autoClaimHive", false)
				notify("Hive", runtime.statusText, "info", 4)
			end
		end
		return
	end
	runtime.myHiveId = nil
	if not cfg.autoClaimHive then
		return
	end

	local char, hum, hrp = getCharacter()
	if not char then
		runtime.claimState = "waitchar"
		runtime.statusText = "Waiting for your character to load..."
		return
	end
	if hum.Health <= 0 then
		runtime.claimState = "waitchar"
		runtime.statusText = "You are down - waiting to respawn..."
		return
	end

	
	if runtime.pendingClaim then
		local pending = runtime.pendingClaim
		local st = findHiveState(pending.id)
		if st and st.mine then
			finishClaimedHive(st)
			return
		elseif st and st.claimed then
			
			runtime.pendingClaim = nil
			runtime.failedUntil[pending.id] = now + CLAIM_RETRY_COOLDOWN
		elseif now - pending.at < CLAIM_VERIFY then
			runtime.claimState = "claiming"
			runtime.statusText = string.format("Claiming Hive %s...", tostring(pending.id))
			return
		else
			runtime.pendingClaim = nil
			runtime.attempts += 1
			runtime.failedUntil[pending.id] = now + CLAIM_RETRY_COOLDOWN
			log("Claim attempt for hive", tostring(pending.id), "was not confirmed, retrying")
		end
	end

	
	if runtime.teleportFor then
		local move = runtime.teleportFor
		local st = findHiveState(move.id)
		if not st or st.claimed then
			runtime.teleportFor = nil
		elseif now - move.at >= CLAIM_SETTLE then
			runtime.teleportFor = nil
			if GameLib.claimHive then
				local ok = pcall(function()
					GameLib.claimHive:FireServer(st.id)
				end)
				if ok then
					runtime.pendingClaim = { id = st.id, at = now }
					runtime.claimState = "claiming"
					runtime.statusText = string.format("Claiming Hive %s...", tostring(st.id))
				else
					runtime.failedUntil[st.id] = now + CLAIM_RETRY_COOLDOWN
				end
			else
				runtime.failedUntil[st.id] = now + CLAIM_RETRY_COOLDOWN
			end
			return
		else
			runtime.claimState = "teleporting"
			runtime.statusText = string.format("Moving to Hive %s...", tostring(move.id))
			return
		end
	end

	
	local unclaimed = getUnclaimedHives()
	local best, bestDist
	for _, st in ipairs(unclaimed) do
		if not (runtime.failedUntil[st.id] and now < runtime.failedUntil[st.id]) then
			local pos = hivePosition(st)
			local dist = pos and (pos - hrp.Position).Magnitude or 1e9
			if not bestDist or dist < bestDist then
				best, bestDist = st, dist
			end
		end
	end
	if not best then
		runtime.claimState = "no_hives"
		if #unclaimed == 0 then
			runtime.statusText = "All hives are taken right now - watching for one to free up..."
		else
			runtime.statusText = "Waiting a few seconds before retrying..."
		end
		return
	end

	
	local platformPart = best.platform and (best.platform:FindFirstChild("Platform") or best.platform:FindFirstChildWhichIsA("BasePart"))
	local refPos = (platformPart and platformPart.Position) or (best.spawnPos and best.spawnPos.Position)
	local alreadyNear = false
	if refPos then
		local dxz = Vector2.new(hrp.Position.X - refPos.X, hrp.Position.Z - refPos.Z).Magnitude
		alreadyNear = dxz <= 7 and hrp.Position.Y >= refPos.Y - 2 and hrp.Position.Y <= refPos.Y + 35
	end
	if alreadyNear then
		if GameLib.claimHive then
			local ok = pcall(function()
				GameLib.claimHive:FireServer(best.id)
			end)
			if ok then
				runtime.pendingClaim = { id = best.id, at = now }
				runtime.claimState = "claiming"
				runtime.statusText = string.format("Claiming Hive %s...", tostring(best.id))
			else
				runtime.failedUntil[best.id] = now + CLAIM_RETRY_COOLDOWN
			end
		else
			runtime.statusText = "Waiting for the game's ClaimHive event..."
		end
		return
	end

	
	if teleportToHive(best) then
		runtime.teleportFor = { id = best.id, at = now }
		runtime.claimState = "teleporting"
		runtime.statusText = string.format("Moving to Hive %s...", tostring(best.id))
	else
		runtime.statusText = string.format("Could not reach Hive %s, trying again...", tostring(best.id))
		runtime.failedUntil[best.id] = now + CLAIM_RETRY_COOLDOWN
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





suppress += 1


local overviewTab = addTab({ Title = "Overview", Icon = "house" })
local heroSection = overviewTab:Section({ Title = "lunarium.space", Opened = true })
heroSection:Paragraph({
	Title = "Bee Swarm Simulator",
	Desc = "Auto Claim Hive: finds an unclaimed hive in the Hive Hub, moves your character onto its spawn point and claims it with the game's own ClaimHive event. If every hive is taken it keeps watching and claims the first one that frees up. The toggle switches itself off as soon as you have a hive.\nPress RightShift to open or close the menu.",
})
heroSection:Paragraph({
	Title = "Disclaimer",
	Desc = "Use at your own risk. Not responsible for bans. Educational purposes only.",
})
overviewStatusPara = heroSection:Paragraph({ Title = "Status", Desc = IDLE_STATUS })
overviewStatsPara = heroSection:Paragraph({ Title = "Hive summary", Desc = "Loading..." })

local quickSection = overviewTab:Section({ Title = "Quick actions", Opened = true })
quickSection:Button({
	Title = "Claim a hive for me",
	Desc = "Finds an unclaimed hive, moves to it and claims it (same as the Auto Claim Hive toggle)",
	Icon = "play",
	Callback = function()
		startAutoClaim()
	end,
})
quickSection:Button({
	Title = "Stop",
	Desc = "Stop looking for a hive",
	Icon = "square",
	Callback = function()
		stopAutoClaim()
	end,
})


local hiveTab = addTab({ Title = "Hive", Icon = "package" })
local hiveSection = hiveTab:Section({
	Title = "Auto Claim Hive",
	Opened = true,
	Desc = "Claims an unclaimed hive in the Hive Hub. The game's own Claim Hive button fires Events.ClaimHive with the hive's ID while you stand on the hive platform, so the script moves your character to that hive's own spawn point first, then sends the same ClaimHive request. Works for the 6 hives in workspace.Honeycombs (Hive1 - Hive6). If all hives are taken the script keeps watching and claims the first free one. Turns itself off once you own a hive.",
})
addToggle(hiveSection, "autoClaimHive", "Auto Claim Hive", "Finds an unclaimed hive, moves to its platform and claims it - switches off once you have a hive", function(value)
	if value then
		startAutoClaim()
	else
		stopAutoClaim()
	end
end, true)
hiveStatusPara = hiveSection:Paragraph({ Title = "Status", Desc = IDLE_STATUS })
hiveInfoPara = hiveSection:Paragraph({ Title = "Hives in this server", Desc = "Loading..." })
hiveSection:Paragraph({
	Title = "Notes",
	Desc = "Hives are the 6 platforms in the Hive Hub. Each hive shows its Owner (PlayerRef on its platform) - a hive with no owner is free. The server only accepts a claim while you are standing at the hive, so the script always moves you to that hive first. If you already own a hive the script tells you which one and does nothing else.",
})


local settingsTab = addTab({ Title = "Settings", Icon = "settings" })
local settingsSection = settingsTab:Section({ Title = "Settings", Opened = true, Desc = "Notifications, saved config and unload." })
addToggle(settingsSection, "notifyEnabled", "Notifications", "Show Lunarium notifications")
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
	return value
end

local function syncConfigFromElements()
	suppress += 1
	for flag, info in pairs(elements) do
		local value = readElementValue(info)
		local default = DEFAULTS[flag]
		if value ~= nil and type(value) == type(default) then
			cfg[flag] = value
		end
	end
	suppress -= 1
end

local function applyRuntimeFromConfig()
	cfg.autoClaimHive = false
	setToggleProgrammatic("autoClaimHive", false)
	runtime.pendingClaim = nil
	runtime.teleportFor = nil
	if runtime.claimState == "searching" or runtime.claimState == "teleporting" or runtime.claimState == "claiming" or runtime.claimState == "no_hives" or runtime.claimState == "waitchar" then
		runtime.claimState = "idle"
		runtime.statusText = IDLE_STATUS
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
		if info.kind == "toggle" then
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
			claimTick(now)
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
			if overviewStatusPara then
				overviewStatusPara:SetDesc(tostring(runtime.statusText))
			end
			local hives = listHives()
			table.sort(hives, function(a, b)
				return (a.id or 0) < (b.id or 0)
			end)
			local mine, unclaimed, claimed = nil, 0, 0
			local bits = {}
			for _, st in ipairs(hives) do
				if st.mine then
					mine = st
				end
				if st.claimed then
					claimed += 1
				else
					unclaimed += 1
				end
				local ownerText
				if st.mine then
					ownerText = "you"
				elseif st.owner then
					ownerText = st.owner.Name
				elseif st.playerRef then
					ownerText = st.playerRef.Name
				else
					ownerText = "free"
				end
				bits[#bits + 1] = string.format("Hive %s: %s", tostring(st.id or "?"), ownerText)
			end
			if overviewStatsPara then
				overviewStatsPara:SetDesc(string.format(
					"Your hive: %s  |  Unclaimed hives: %d  |  Claimed by players: %d  |  Claims this session: %d",
					mine and ("Hive " .. tostring(mine.id)) or "none",
					unclaimed,
					claimed,
					runtime.claims
				))
			end
			if hiveStatusPara then
				hiveStatusPara:SetDesc(string.format(
					"%s  |  Attempts: %d  |  Claims this session: %d",
					tostring(runtime.statusText),
					runtime.attempts,
					runtime.claims
				))
			end
			if hiveInfoPara then
				hiveInfoPara:SetDesc(#hives > 0 and table.concat(bits, "  |  ") or "Waiting for workspace.Honeycombs...")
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
	cfg.autoClaimHive = false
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

api.StartAutoClaim = function()
	startAutoClaim()
	return true
end
api.StopAutoClaim = function()
	stopAutoClaim()
	return true
end
api.GetHives = function()
	local out = {}
	for _, st in ipairs(listHives()) do
		out[#out + 1] = {
			Id = st.id,
			Name = st.hive.Name,
			Owner = st.owner and st.owner.Name or nil,
			PlayerRef = st.playerRef and st.playerRef.Name or nil,
			Mine = st.mine,
			Claimed = st.claimed,
			Position = hivePosition(st),
		}
	end
	return out
end
api.GetOwnedHive = function()
	local st = getOwnedHive()
	if not st then
		return nil
	end
	return { Id = st.id, Name = st.hive.Name, Position = hivePosition(st) }
end
api.GetUnclaimedHives = function()
	local out = {}
	for _, st in ipairs(getUnclaimedHives()) do
		out[#out + 1] = { Id = st.id, Name = st.hive.Name, Position = hivePosition(st) }
	end
	return out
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
api.Version = "1.0.0"
genv[SCRIPT_KEY] = api

log("Loaded. Press RightShift to toggle the menu; Unload is in Settings.")
