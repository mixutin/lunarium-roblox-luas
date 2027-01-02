local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local Workspace = workspace
local LocalPlayer = Players.LocalPlayer
local genv = (type(getgenv) == "function" and getgenv()) or _G

local SCRIPT_NAME = "lunarium.space"
local SCRIPT_KEY = "LunariumSniperArena"
local OLD_SCRIPT_KEYS = { "LunariumSniperArena" }
local WINDUI_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/main.lua"
local CONFIG_FILE = "lunarium_sniperarena_config.json"
local VERSION = "1.2.0"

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
}

local DEFAULTS = {
	espEnabled = true,
	espBox = true,
	espFill = false,
	espName = true,
	espDistance = true,
	espHealth = true,
	espHeadDot = true,
	espTracer = true,
	espHighlight = false,
	espUseVisibleColor = true,
	espOnlyVisible = false,
	espShowTeammates = false,
	espShowBots = true,
	espShowPlayers = true,
	espColorVisible = "Lime",
	espColorOccluded = "Crimson",
	espColorTeam = "Cyan",
	espTextSize = 14,
	espMaxDist = 1500,
	silentEnabled = false,
	silentFov = 140,
	silentMaxDist = 1500,
	silentBone = "Head",
	silentWallCheck = true,
	silentTeamCheck = true,
	silentShowFov = true,
}

local cfg = {}
for k, v in pairs(DEFAULTS) do
	cfg[k] = v
end

local running = true
local suppress = 0
local elements = {}
local saveScheduled = false
local Window = nil
local WindUI = nil
local statusPara, espTrackedPara, silentStatusPara

local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print(string.format("[%s] %s", SCRIPT_NAME, table.concat(parts, " ")))
end

local function formatDistance(d)
	if type(d) ~= "number" or d == math.huge then
		return "-"
	end
	if d >= 1000 then
		return string.format("%.2fm", d)
	end
	return string.format("%dm", math.floor(d + 0.5))
end

for _, key in ipairs(OLD_SCRIPT_KEYS) do
	local old = genv[key]
	if type(old) == "table" and type(old.Unload) == "function" then
		pcall(old.Unload)
	end
end

local function loadConfig()
	if type(isfile) ~= "function" or type(readfile) ~= "function" then
		return
	end
	local okFile, exists = pcall(isfile, CONFIG_FILE)
	if not okFile or not exists then
		return
	end
	local okRead, raw = pcall(readfile, CONFIG_FILE)
	if not okRead or type(raw) ~= "string" then
		return
	end
	local okDecode, data = pcall(function()
		return HttpService:JSONDecode(raw)
	end)
	if not okDecode or type(data) ~= "table" then
		return
	end
	for k, default in pairs(DEFAULTS) do
		if type(data[k]) == type(default) then
			cfg[k] = data[k]
		end
	end
	for _, flag in ipairs(ACTIVE_FLAGS) do
		cfg[flag] = false
	end
	if not COLOR_BY_NAME[cfg.espColorVisible] then
		cfg.espColorVisible = DEFAULTS.espColorVisible
	end
	if not COLOR_BY_NAME[cfg.espColorOccluded] then
		cfg.espColorOccluded = DEFAULTS.espColorOccluded
	end
	if not COLOR_BY_NAME[cfg.espColorTeam] then
		cfg.espColorTeam = DEFAULTS.espColorTeam
	end
	local validBone = false
	for _, b in ipairs(BONE_OPTIONS) do
		if b == cfg.silentBone then
			validBone = true
			break
		end
	end
	if not validBone then
		cfg.silentBone = DEFAULTS.silentBone
	end
	cfg.espTextSize = math.clamp(tonumber(cfg.espTextSize) or DEFAULTS.espTextSize, 10, 26)
	cfg.espMaxDist = math.clamp(tonumber(cfg.espMaxDist) or DEFAULTS.espMaxDist, 50, 3000)
	cfg.silentFov = math.clamp(tonumber(cfg.silentFov) or DEFAULTS.silentFov, 10, 800)
	cfg.silentMaxDist = math.clamp(tonumber(cfg.silentMaxDist) or DEFAULTS.silentMaxDist, 20, 3000)
end

local function saveConfigNow()
	if type(writefile) ~= "function" then
		return
	end
	local data = {}
	for k, v in pairs(cfg) do
		if table.find(ACTIVE_FLAGS, k) == nil then
			data[k] = v
		end
	end
	local okEncode, encoded = pcall(function()
		return HttpService:JSONEncode(data)
	end)
	if okEncode and type(encoded) == "string" then
		pcall(writefile, CONFIG_FILE, encoded)
	end
end

local function scheduleSave()
	if suppress > 0 then
		return
	end
	if saveScheduled then
		return
	end
	saveScheduled = true
	task.delay(0.5, function()
		saveScheduled = false
		saveConfigNow()
	end)
end

loadConfig()

local winduiSource = nil
do
	local okFetch, fetched = pcall(function()
		return game:HttpGet(WINDUI_URL)
	end)
	if okFetch and type(fetched) == "string" and #fetched > 1000 then
		winduiSource = fetched
	else
		warn(string.format("[%s] Failed to download WindUI: %s", SCRIPT_NAME, tostring(fetched)))
		return
	end
end

local compile = loadstring or load
local chunk, compileErr = compile(winduiSource)
if not chunk then
	warn(string.format("[%s] Interface compile error: %s", SCRIPT_NAME, tostring(compileErr)))
	return
end

local okExec, winduiResult = pcall(chunk)
if not okExec or type(winduiResult) ~= "table" then
	warn(string.format("[%s] Interface error: %s", SCRIPT_NAME, tostring(winduiResult)))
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

pcall(function()
	Window = WindUI:CreateWindow({
		Title = "lunarium.space",
		Author = "Sniper Arena",
		Folder = "lunarium",
		Icon = "moon",
		Theme = "Lunarium Blue",
		Size = UDim2.fromOffset(600, 540),
		ToggleKey = Enum.KeyCode.RightShift,
		Resizable = true,
		NewElements = true,
		Topbar = { Height = 44, ButtonsType = "Mac" },
	})
end)
if not Window then
	warn(string.format("[%s] Menu error", SCRIPT_NAME))
	return
end

local function addToggle(parent, flag, title, desc, noSave)
	suppress += 1
	local el = parent:Toggle({
		Title = title,
		Desc = desc,
		Value = cfg[flag],
		Flag = (not noSave) and flag or nil,
		Callback = function(value)
			cfg[flag] = value == true
			if suppress > 0 then
				return
			end
			if not noSave then
				scheduleSave()
			end
		end,
	})
	suppress -= 1
	elements[flag] = { kind = "toggle", el = el }
	return el
end

local function addSlider(parent, flag, title, desc, min, max, step)
	suppress += 1
	local el = parent:Slider({
		Title = title,
		Desc = desc,
		Value = { Min = min, Max = max, Default = cfg[flag] },
		Step = step,
		Flag = flag,
		Callback = function(value)
			local number = tonumber(value) or cfg[flag]
			if type(value) == "table" then
				number = tonumber(value.Default) or cfg[flag]
			end
			cfg[flag] = math.clamp(number, min, max)
			if suppress > 0 then
				return
			end
			scheduleSave()
		end,
	})
	suppress -= 1
	elements[flag] = { kind = "slider", el = el, min = min, max = max }
	return el
end

local function addDropdown(parent, flag, title, desc, values)
	suppress += 1
	local el = parent:Dropdown({
		Title = title,
		Desc = desc,
		Values = values,
		Value = cfg[flag],
		Flag = flag,
		Callback = function(value)
			cfg[flag] = value
			if suppress > 0 then
				return
			end
			scheduleSave()
		end,
	})
	suppress -= 1
	elements[flag] = { kind = "dropdown", el = el }
	return el
end

local overviewTab = Window:Tab({ Title = "Overview", Icon = "house" })
local overviewHero = overviewTab:Section({ Title = "lunarium.space" })
overviewHero:Paragraph({
	Title = "Sniper Arena hub",
	Desc = "Silent aim and ESP for Sniper Arena.\nPress RightShift to open or close the menu. Unload lives in Settings.",
})
statusPara = overviewHero:Paragraph({ Title = "Status", Desc = "Loaded. Silent aim: off" })
overviewHero:Paragraph({
	Title = "How silent aim works here",
	Desc = "Your shot state is rewritten on its way to the server: direction, target player and target-local hit point are replaced so the server resolves the hit on your chosen enemy while your camera never moves. Use Head for one-shot kills, or Closest for the most legit feel.",
})
local overviewQuick = overviewTab:Section({ Title = "Quick actions", Icon = "zap" })
overviewQuick:Button({
	Title = "Panic - turn everything off",
	Desc = "Disables ESP and silent aim",
	Icon = "circle-pause",
	Callback = function()
		cfg.silentEnabled = false
		cfg.espEnabled = false
		for flag, info in pairs(elements) do
			if info.kind == "toggle" and (flag == "silentEnabled" or flag == "espEnabled") then
				pcall(function()
					info.el:Set(false, false, false)
				end)
			end
		end
		scheduleSave()
	end,
})

local espTab = Window:Tab({ Title = "ESP", Icon = "eye" })
local espMain = espTab:Section({
	Title = "ESP",
	Desc = "Overlay drawn over every enemy in the match.",
	Icon = "eye",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(espMain, "espEnabled", "ESP enabled", "Master switch for every ESP element")
addToggle(espMain, "espBox", "Box", "2D box around the target's hitbox")
addToggle(espMain, "espFill", "Box fill", "Translucent fill inside the box")
addToggle(espMain, "espName", "Name", "Target display name above the box")
addToggle(espMain, "espDistance", "Distance", "Live distance below the box")
addToggle(espMain, "espHealth", "Health bar", "Vertical health bar beside the box")
addToggle(espMain, "espHeadDot", "Head marker", "Dot on the target's head")
addToggle(espMain, "espTracer", "Snapline", "Line from the bottom of your screen to the target")
addToggle(espMain, "espHighlight", "Chams (Highlight)", "Colored highlight over the target's body")
addToggle(espMain, "espUseVisibleColor", "Different color when visible", "Use the visible color for targets in line of sight")
addToggle(espMain, "espOnlyVisible", "Only visible targets", "Hide targets that are behind cover")
addToggle(espMain, "espShowTeammates", "Show teammates", "Also draw your teammates in team modes")
addToggle(espMain, "espShowBots", "Show bots", "Draw bots (Arcade / bot-fill enemies) on the ESP overlay")
addToggle(espMain, "espShowPlayers", "Show players", "Draw real players on the ESP overlay")
espTrackedPara = espMain:Paragraph({ Title = "Tracked", Desc = "Tracking 0 targets" })

local espAppearance = espTab:Section({ Title = "ESP - Appearance", Icon = "palette" })
addDropdown(espAppearance, "espColorVisible", "Visible color", "Color for targets you can see", COLOR_NAMES)
addDropdown(espAppearance, "espColorOccluded", "Enemy color", "Color for targets behind cover", COLOR_NAMES)
addDropdown(espAppearance, "espColorTeam", "Teammate color", "Color for teammates when shown", COLOR_NAMES)
addSlider(espAppearance, "espTextSize", "Text size", "Name and distance text size", 10, 26, 1)
addSlider(espAppearance, "espMaxDist", "Max ESP distance", "Hide targets farther than this", 50, 3000, 10)

local silentTab = Window:Tab({ Title = "Silent Aim", Icon = "moon-star" })
local silentMain = silentTab:Section({
	Title = "Silent Aim",
	Desc = "Your shots land on the selected hit point while your camera stays where you look.",
	Icon = "moon-star",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(silentMain, "silentEnabled", "Silent aim", "Rewrites your shot direction and target to the best enemy inside the circle", nil, true)
addSlider(silentMain, "silentFov", "FOV radius (pixels)", "Circle around the middle of the screen. Targets are capped to a 14-degree cone around your view", 10, 800, 5)
addSlider(silentMain, "silentMaxDist", "Max distance", "Ignore targets farther than this", 20, 3000, 10)
addDropdown(silentMain, "silentBone", "Hit part", "Head: one-shot headshots. Body: torso. Closest: nearest hitbox point to your crosshair.", BONE_OPTIONS)
addToggle(silentMain, "silentWallCheck", "Wall check", "Only target enemies you can actually see")
addToggle(silentMain, "silentTeamCheck", "Team check", "Never target teammates in team modes")
addToggle(silentMain, "silentShowFov", "Show FOV circle", "Draw the silent aim circle on screen")
silentStatusPara = silentMain:Paragraph({ Title = "Status", Desc = "Silent aim: off" })

local settingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })
local settingsMain = settingsTab:Section({ Title = "Menu & script", Icon = "settings", Opened = true })
settingsMain:Paragraph({
	Title = "Controls",
	Desc = "RightShift opens and closes the window. Drag the title bar to move it. The close (x) button only closes the window; use Unload below to stop the script cleanly and restore the shot hook.",
})
settingsMain:Button({
	Title = "Save config",
	Desc = "Write settings to " .. CONFIG_FILE,
	Icon = "save",
	Callback = function()
		saveConfigNow()
		log("Config saved.")
	end,
})
settingsMain:Button({
	Title = "Unload lunarium.space",
	Desc = "Restores the shot hook, removes every drawing and closes the menu",
	Icon = "trash",
	Callback = function()
		local api = genv[SCRIPT_KEY]
		if type(api) == "table" and type(api.Unload) == "function" then
			api.Unload()
		end
	end,
})
local settingsAbout = settingsTab:Section({ Title = "About", Icon = "info", Opened = true })
settingsAbout:Paragraph({
	Title = "lunarium.space v" .. VERSION,
	Desc = "Sniper Arena ESP + silent aim. Built for Frost and Volt.\nGame place: 122446657157717 (Sniper Arena).",
})

local hasDrawing = type(Drawing) == "table" and type(Drawing.new) == "function"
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
			h.Name = "LunariumSniperArenaHighlight"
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

local CollectionService = game:GetService("CollectionService")

local function readTeamAttr(instance)
	if not instance then
		return nil
	end
	local ok, t = pcall(function()
		return instance:GetAttribute("Team")
	end)
	if ok and typeof(t) == "string" and #t > 0 then
		return t
	end
	return nil
end

local targetCache = setmetatable({}, { __mode = "k" })

local function getTargetInfo(char)
	if char == nil or char == LocalPlayer.Character then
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
		local collider = char:FindFirstChild("Collider")
		local head = (collider and collider:FindFirstChild("Head")) or char:FindFirstChild("Head")
		local body = (collider and (collider:FindFirstChild("Body") or collider:FindFirstChild("UpperTorso")))
			or char:FindFirstChild("UpperTorso")
			or char:FindFirstChild("Torso")
			or root
		if not (hum and root and head and body) then
			head = nil
			body = nil
			local visual = nil
			for _, child in ipairs(char:GetChildren()) do
				if child:IsA("Model") and child.Name ~= "Collider" and child:FindFirstChild("Head") then
					visual = child
					break
				end
			end
			if visual then
				head = visual:FindFirstChild("Head")
				body = visual:FindFirstChild("UpperTorso") or visual:FindFirstChild("Torso") or visual:FindFirstChild("HumanoidRootPart") or root
				if not hum then
					hum = visual:FindFirstChildOfClass("Humanoid")
				end
			end
		end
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
		if not player and not char:HasTag("Bot") then
			local n = char.Name
			local p = Players:FindFirstChild(n)
			if p and p:IsA("Player") then
				player = p
			end
		end
		local isBot = player == nil and (char:HasTag("Bot") or char:HasTag("Entity"))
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
			player = player,
			isBot = isBot,
			targetInstance = player or char,
			teamSource = player or char,
			name = name,
		}
		targetCache[char] = info
	end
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
	return info
end

local function distinctTeamCount(list)
	local seen = {}
	local n = 0
	for _, info in ipairs(list) do
		local t = readTeamAttr(info.teamSource)
		if t and not seen[t] then
			seen[t] = true
			n += 1
		end
	end
	return n
end

local function collectTargets(includeTeammates, includeDead, includeBots, includePlayers)
	if includeBots == nil then
		includeBots = true
	end
	if includePlayers == nil then
		includePlayers = true
	end
	local out = {}
	local localChar = LocalPlayer.Character
	local seen = {}
	if includePlayers then
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer then
				local char = player.Character
				if char and not seen[char] then
					seen[char] = true
					local info = getTargetInfo(char)
					if info and (info.alive or includeDead) then
						out[#out + 1] = info
					end
				end
			end
		end
	end
	if includeBots then
		for _, bot in ipairs(CollectionService:GetTagged("Bot")) do
			if bot:IsA("Model") and not seen[bot] then
				seen[bot] = true
				local info = getTargetInfo(bot)
				if info and (info.alive or includeDead) then
					out[#out + 1] = info
				end
			end
		end
	end
	local teams = distinctTeamCount(out)
	local myTeam = readTeamAttr(LocalPlayer)
	local result = {}
	for _, info in ipairs(out) do
		local theirTeam = readTeamAttr(info.teamSource)
		info.teammate = teams > 1 and myTeam ~= nil and theirTeam ~= nil and myTeam == theirTeam
		info.enemy = not info.teammate
		if info.enemy or (info.teammate and includeTeammates) then
			if info.alive then
				result[#result + 1] = info
			end
		end
	end
	return result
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
	local viewModel = Workspace:FindFirstChild("Camera")
	if viewModel then
		filter[#filter + 1] = viewModel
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
		return { info.head }
	elseif bone == "Body" then
		return { info.body, info.root }
	end
	return { info.head, info.body, info.root }
end

local function hitboxPointForRay(cam, part, origin, dir, center)
	local cf = part.CFrame
	local half = part.Size * 0.5
	local o = cf:PointToObjectSpace(origin)
	local d = cf:VectorToObjectSpace(dir)
	local tmin, tmax = 0, math.huge
	local intersects = true
	for _, axis in ipairs({ "X", "Y", "Z" }) do
		local oa, da, ha = o[axis], d[axis], half[axis]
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
		local t = math.clamp(-o:Dot(d), 0, 2000)
		local rayPoint = o + d * t
		localPoint = Vector3.new(
			math.clamp(rayPoint.X, -half.X, half.X),
			math.clamp(rayPoint.Y, -half.Y, half.Y),
			math.clamp(rayPoint.Z, -half.Z, half.Z)
		)
	end
	local worldPoint = cf:PointToWorldSpace(localPoint)
	local sp = cam:WorldToViewportPoint(worldPoint)
	if sp.Z <= 0 then
		return worldPoint, math.huge
	end
	local pixelDist = (Vector2.new(sp.X, sp.Y) - center).Magnitude
	return worldPoint, pixelDist
end

local SILENT_CONE_DOT = math.cos(math.rad(14))

local function pointInAimCone(origin, look, point)
	local offset = point - origin
	if offset.Magnitude < 0.001 then
		return true
	end
	return look:Dot(offset.Unit) >= SILENT_CONE_DOT
end

local function selectTargetInFov(fovPx, maxDist, bone, wallCheck, teamCheck)
	local cam = Workspace.CurrentCamera
	if not cam then
		return nil
	end
	local vp = cam.ViewportSize
	local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	local fov = math.clamp(tonumber(fovPx) or 140, 1, 5000)
	local maxD = tonumber(maxDist) or 1500
	local camCF = cam.CFrame
	local camPos = camCF.Position
	local camDir = camCF.LookVector
	local localChar = LocalPlayer.Character
	local visOrigin = camPos
	local closestMode = bone ~= "Head" and bone ~= "Body"
	local bestPart, bestName, bestDist, bestScore, bestPoint, bestInfo = nil, nil, 0, math.huge, nil, nil
	for _, info in ipairs(collectTargets(teamCheck == false, false)) do
		local dist = (info.root.Position - camPos).Magnitude
		if dist <= maxD then
			for _, part in ipairs(getHitboxParts(info, bone)) do
				if part and part:IsA("BasePart") and part.Parent then
					if closestMode then
						local point, score = hitboxPointForRay(cam, part, camPos, camDir, center)
						if score <= fov and score < bestScore and pointInAimCone(camPos, camDir, point) then
							if (not wallCheck) or isPointVisible(visOrigin, point, info.char, localChar) then
								bestScore = score
								bestPart = part
								bestName = info.name
								bestDist = dist
								bestPoint = point
								bestInfo = info
							end
						end
					else
						local sp, onScreen = cam:WorldToViewportPoint(part.Position)
						if onScreen and sp.Z > 0 then
							local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
							if d <= fov and d < bestScore and pointInAimCone(camPos, camDir, part.Position) then
								if (not wallCheck) or isPointVisible(visOrigin, part.Position, info.char, localChar) then
									bestScore = d
									bestPart = part
									bestName = info.name
									bestDist = dist
									bestPoint = part.Position
									bestInfo = info
								end
							end
						end
					end
				end
			end
		end
	end
	if bestInfo then
		return bestPart, bestName, bestDist, bestPoint, bestInfo
	end
	return nil
end

local runtime = {
	silentTargetPart = nil,
	silentTargetName = nil,
	silentTargetDist = nil,
	silentTargetPoint = nil,
	silentTargetInfo = nil,
	hookCalls = 0,
	hookHits = 0,
	hookInstalled = false,
	hookError = nil,
}

local ClientShootableModule = nil
local originalShoot = nil
local originalOriginFn = nil
local originUpvalueIndex = nil
local redirectedOrigin = nil
local preparedShot = nil
local shootWithTarget = nil

local function acquireSilentTarget(originPos, originLook)
	local wallCheck = cfg.silentWallCheck == true
	local part, name, dist, point, info = selectTargetInFov(cfg.silentFov, cfg.silentMaxDist, cfg.silentBone, wallCheck, cfg.silentTeamCheck)
	if not (part and point and info and info.targetInstance and info.char) then
		return nil
	end
	if not pointInAimCone(originPos, originLook, point) then
		return nil
	end
	return info, point, part, dist
end

local function shootHookWrapper(component, start, direction, context)
	if not (running and cfg.silentEnabled) then
		return originalShoot(component, start, direction, context)
	end
	runtime.hookCalls += 1
	local okOrigin, originCF = pcall(originalOriginFn)
	if not okOrigin or typeof(originCF) ~= "CFrame" then
		return originalShoot(component, start, direction, context)
	end
	local info, point, part, dist = acquireSilentTarget(originCF.Position, originCF.LookVector)
	if not (info and point and part) then
		return originalShoot(component, start, direction, context)
	end
	local offset = point - originCF.Position
	if offset.Magnitude <= 0.001 or originCF.LookVector:Dot(offset.Unit) < SILENT_CONE_DOT then
		return originalShoot(component, start, direction, context)
	end
	local ctx = context or {}
	ctx.Target = info.targetInstance
	ctx.TargetPos = info.root.CFrame:PointToObjectSpace(point)
	ctx.TargetHeadshot = (part == info.head)
	runtime.hookHits += 1
	runtime.silentTargetPart = part
	runtime.silentTargetName = info.name
	runtime.silentTargetDist = dist
	runtime.silentTargetPoint = point
	runtime.silentTargetInfo = info
	runtime.lastShot = {
		name = info.name,
		isBot = info.isBot,
		targetClass = info.targetInstance.ClassName,
		origin = originCF.Position,
		point = point,
		direction = offset.Unit,
	}
	preparedShot = point
	local okShoot, result = pcall(originalShoot, component, start, direction, ctx)
	preparedShot = nil
	if not okShoot then
		error(result, 0)
	end
	return result
end

local function installHook()
	if runtime.hookInstalled then
		return true
	end
	local okC, csc = pcall(function()
		return require(ReplicatedStorage:WaitForChild("Client"):WaitForChild("CombatController"):WaitForChild("ClientComponent"):WaitForChild("ClientShootableComponent"))
	end)
	if not okC or type(csc) ~= "table" or type(csc.Shoot) ~= "function" or type(csc.LocalShoot) ~= "function" then
		runtime.hookError = "ClientShootableComponent not found: " .. tostring(csc)
		return false
	end
	local orig = csc.Shoot
	local upvals = nil
	if type(debug) == "table" and type(debug.getupvalues) == "function" then
		local okU, u = pcall(debug.getupvalues, orig)
		if okU and type(u) == "table" then
			upvals = u
		end
	end
	if not upvals then
		runtime.hookError = "debug.getupvalues unavailable"
		return false
	end
	local fnIndex, fnValue = nil, nil
	for i, value in pairs(upvals) do
		if type(value) == "function" then
			if fnIndex ~= nil then
				runtime.hookError = "Multiple function upvalues in Shoot"
				return false
			end
			fnIndex, fnValue = i, value
		end
	end
	if fnIndex == nil or type(fnValue) ~= "function" then
		runtime.hookError = "Combat origin upvalue not found"
		return false
	end
	ClientShootableModule = csc
	originalShoot = orig
	originalOriginFn = fnValue
	originUpvalueIndex = fnIndex
	redirectedOrigin = function(...)
		local origin, detectedAt, cameraData = originalOriginFn(...)
		if running and cfg.silentEnabled and preparedShot and typeof(origin) == "CFrame" then
			return CFrame.lookAt(origin.Position, preparedShot), detectedAt, cameraData
		end
		return origin, detectedAt, cameraData
	end
	local okSet, err = pcall(function()
		debug.setupvalue(orig, fnIndex, redirectedOrigin)
	end)
	if not okSet then
		runtime.hookError = "debug.setupvalue failed: " .. tostring(err)
		ClientShootableModule = nil
		originalShoot = nil
		originalOriginFn = nil
		originUpvalueIndex = nil
		redirectedOrigin = nil
		return false
	end
	local okPatch, patchErr = pcall(function()
		csc.Shoot = shootHookWrapper
	end)
	if not okPatch then
		pcall(function()
			debug.setupvalue(orig, fnIndex, originalOriginFn)
		end)
		runtime.hookError = "Could not wrap Shoot: " .. tostring(patchErr)
		ClientShootableModule = nil
		originalShoot = nil
		originalOriginFn = nil
		originUpvalueIndex = nil
		redirectedOrigin = nil
		return false
	end
	runtime.hookInstalled = true
	runtime.hookError = nil
	log("Silent aim hook installed (ClientShootableComponent.Shoot + combat origin).")
	return true
end

local function restoreHook()
	if ClientShootableModule then
		pcall(function()
			if originalShoot then
				debug.setupvalue(originalShoot, originUpvalueIndex, originalOriginFn)
			end
		end)
		pcall(function()
			if shootHookWrapper and ClientShootableModule.Shoot == shootHookWrapper then
				ClientShootableModule.Shoot = originalShoot
			end
		end)
	end
	preparedShot = nil
	runtime.hookInstalled = false
	ClientShootableModule = nil
	originalShoot = nil
	originalOriginFn = nil
	originUpvalueIndex = nil
	redirectedOrigin = nil
end

local silentCircle = nil
if hasDrawing then
	silentCircle = makeDrawing("Circle", {
		Filled = false,
		Thickness = 1.5,
		Transparency = 1,
		NumSides = 64,
		Visible = false,
		ZIndex = 2,
	})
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

local trackedCount = 0
local warnCooldown = 0

local function renderESP()
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	if not hasDrawing then
		return
	end
	local vp = cam.ViewportSize
	local vpX, vpY = vp.X, vp.Y
	local camCF = cam.CFrame
	local camPos = camCF.Position
	local camLook = camCF.LookVector
	local activeSet = {}

	if cfg.espEnabled then
		local list = collectTargets(cfg.espShowTeammates == true, false, cfg.espShowBots ~= false, cfg.espShowPlayers ~= false)
		local localChar = LocalPlayer.Character
		local maxDist = tonumber(cfg.espMaxDist) or 1500
		local textSize = math.clamp(tonumber(cfg.espTextSize) or 14, 8, 32)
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
		if not activeSet[char] then
			hideEntry(e)
			if not char.Parent or not char:IsDescendantOf(Workspace) then
				destroyEntry(char)
			end
		end
	end
	trackedCount = 0
	for _ in pairs(activeSet) do
		trackedCount += 1
	end
	if silentCircle then
		if running and cfg.silentEnabled and cfg.silentShowFov then
			silentCircle.Position = Vector2.new(vpX * 0.5, vpY * 0.5)
			silentCircle.Radius = math.clamp(tonumber(cfg.silentFov) or 140, 4, 2000)
			silentCircle.Color = Color3.fromHex("#f59e0b")
			silentCircle.Visible = true
		else
			silentCircle.Visible = false
		end
	end
end

local uiTick = 0
local lastStatus = 0
local function updateStatus()
	local now = os.clock()
	if now - lastStatus < 0.2 then
		return
	end
	lastStatus = now
	if espTrackedPara then
		pcall(function()
			espTrackedPara:SetDesc(string.format("Tracking %d targets", trackedCount))
		end)
	end
	if silentStatusPara then
		local targetText = runtime.silentTargetName and (runtime.silentTargetName .. " @ " .. formatDistance(runtime.silentTargetDist or 0)) or "-"
		pcall(function()
			silentStatusPara:SetDesc(string.format(
				"Silent aim: %s | hook: %s | shots redirected: %d | target: %s",
				cfg.silentEnabled and "on" or "off",
				runtime.hookInstalled and "installed" or (runtime.hookError or "not installed"),
				runtime.hookHits,
				targetText
			))
		end)
	end
	if statusPara then
		pcall(function()
			statusPara:SetDesc(string.format(
				"v%s loaded. ESP: %s (%d tracked). Silent aim: %s.",
				VERSION,
				cfg.espEnabled and "on" or "off",
				trackedCount,
				cfg.silentEnabled and "on" or "off"
			))
		end)
	end
end

local function runtimeStep(dt)
	if not running then
		return
	end
	local ok, err = pcall(renderESP)
	if not ok then
		local now = os.clock()
		if now - warnCooldown > 5 then
			warnCooldown = now
			log("render error:", err)
		end
	end
	updateStatus()
end

pcall(installHook)

local conn = RunService.RenderStepped:Connect(runtimeStep)

local api = {
	Version = VERSION,
	Config = cfg,
	State = runtime,
	Elements = elements,
	Window = Window,
	ResolveTarget = function()
		local part, name, dist, point, info = selectTargetInFov(cfg.silentFov, cfg.silentMaxDist, cfg.silentBone, cfg.silentWallCheck, cfg.silentTeamCheck)
		return part, name, dist, point, info
	end,
	SaveConfig = saveConfigNow,
}

local function cleanupAll()
	for char, _ in pairs(espEntries) do
		destroyEntry(char)
	end
	removeDrawing(silentCircle)
	silentCircle = nil
	restoreHook()
	runtime.silentTargetPart = nil
	runtime.silentTargetName = nil
	runtime.silentTargetDist = nil
	runtime.silentTargetPoint = nil
	runtime.silentTargetInfo = nil
end

api.Unload = function()
	if not running then
		return
	end
	running = false
	pcall(saveConfigNow)
	if conn then
		pcall(function()
			conn:Disconnect()
		end)
		conn = nil
	end
	cleanupAll()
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

genv[SCRIPT_KEY] = api
log(string.format("Loaded v%s for Sniper Arena. RightShift toggles the menu; Unload is in Settings.", VERSION))
