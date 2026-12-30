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
local SCRIPT_KEY = "LunariumKillstreak"
local OLD_SCRIPT_KEYS = { "LunariumKillstreak" }
local WINDUI_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/main.lua"
local CONFIG_NAME = "killstreak"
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

local BONE_OPTIONS = { "Head", "Chest", "Nearest" }
local PRESET_NAMES = { "Legit (safe)", "Semi-legit", "Rage" }
local PRESET_BADGES = {
	["Legit (safe)"] = "LEGIT",
	["Semi-legit"] = "SEMI-LEGIT",
	["Rage"] = "RAGE",
	["Custom"] = "CUSTOM",
}

local ACTIVE_FLAGS = { "aimEnabled", "silentEnabled", "triggerEnabled", "noSpread", "noRecoil" }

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
	espShowBots = true,
	espShowTeammates = false,
	espUseVisibleColor = true,
	espColorVisible = "Lime",
	espColorOccluded = "Crimson",
	espColorTeam = "Cyan",
	espMaxDist = 600,
	espTextSize = 15,

	
	aimEnabled = false,
	aimFov = 8,
	aimMaxDist = 250,
	aimSmooth = 0.22,
	aimBone = "Chest",
	aimOnlyAiming = true,
	aimVisibleOnly = true,
	aimShowFov = true,

	
	silentEnabled = false,
	silentFov = 20,
	silentMaxDist = 300,
	silentBone = "Chest",
	silentWallCheck = true,
	silentShowFov = true,

	
	triggerEnabled = false,
	triggerFov = 4,
	triggerMaxDist = 300,
	noSpread = false,
	noRecoil = false,

	
	hudEnabled = true,

	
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
local loader = nil

local elements = {}
local suppress = 0
local configLoading = false
local configObj = nil
local configInfo = nil

local overviewStatus, overviewTargets, overviewPreset, espTrackedPara
local aimStatusPara, silentStatusPara, rageStatusPara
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





local LOADER_KEY = "LunariumKillstreakLoader"

local LC = {
	bgTop = Color3.fromHex("#0a1733"),
	bgMid = Color3.fromHex("#060d1f"),
	bgBottom = Color3.fromHex("#03060f"),
	accent = Color3.fromHex("#2563eb"),
	accentLight = Color3.fromHex("#60a5fa"),
	cyan = Color3.fromHex("#38bdf8"),
	text = Color3.fromHex("#e6f0ff"),
	textDim = Color3.fromHex("#9db9e8"),
	muted = Color3.fromHex("#5c82c4"),
	title = Color3.fromHex("#f2f7ff"),
	titleShade = Color3.fromHex("#9ec5ff"),
	moon = Color3.fromHex("#f8fbff"),
	moonShade = Color3.fromHex("#b9d4ff"),
	cut = Color3.fromHex("#060d1f"),
	error = Color3.fromHex("#f87171"),
}

local function lNew(className, props, children)
	local obj = Instance.new(className)
	for k, v in pairs(props or {}) do
		obj[k] = v
	end
	for _, child in ipairs(children or {}) do
		child.Parent = obj
	end
	return obj
end

local function lCircle(size, color, transparency, zindex)
	local f = lNew("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = color,
		BackgroundTransparency = transparency,
		BorderSizePixel = 0,
		ZIndex = zindex or 1,
	})
	lNew("UICorner", { CornerRadius = UDim.new(1, 0) }).Parent = f
	return f
end

local function createLoader(gameName, features)
	local rng = Random.new()

	local guiParent
	do
		local okHui, hui = pcall(function()
			return (type(gethui) == "function" and gethui()) or nil
		end)
		if okHui and hui then
			guiParent = hui
		else
			local okPg, pg = pcall(function()
				return LocalPlayer:WaitForChild("PlayerGui", 5)
			end)
			guiParent = okPg and pg or nil
		end
	end
	if not guiParent then
		return nil
	end

	local gui = lNew("ScreenGui", {
		Name = "LunariumLoader",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 999998,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local root = lNew("CanvasGroup", {
		Name = "Root",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		GroupTransparency = 0,
	})
	root.Parent = gui

	local bg = lNew("Frame", {
		Name = "Backdrop",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = LC.bgMid,
		BorderSizePixel = 0,
	}, {
		lNew("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, LC.bgTop),
				ColorSequenceKeypoint.new(0.55, LC.bgMid),
				ColorSequenceKeypoint.new(1, LC.bgBottom),
			}),
		}),
	})
	bg.Parent = root

	local starLayer = lNew("Frame", { Name = "Stars", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	starLayer.Parent = root
	local particleLayer = lNew("Frame", { Name = "Particles", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	particleLayer.Parent = root

	local stars = {}
	for i = 1, 60 do
		local size = rng:NextNumber(1, 2.6)
		local tint = rng:NextNumber()
		local color = Color3.fromRGB(255, 255, 255)
		if tint < 0.3 then
			color = LC.accentLight
		elseif tint < 0.42 then
			color = LC.cyan
		end
		local base = rng:NextNumber(0.2, 0.68)
		local star = lNew("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(rng:NextNumber(0, 1), rng:NextNumber(0, 1)),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = color,
			BackgroundTransparency = base,
			BorderSizePixel = 0,
		}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		star.Parent = starLayer
		stars[i] = {
			frame = star,
			phase = rng:NextNumber(0, math.pi * 2),
			speed = rng:NextNumber(0.7, 2.6),
			base = base,
			amp = rng:NextNumber(0.12, 0.3),
		}
	end

	local particles = {}
	for i = 1, 22 do
		local size = rng:NextNumber(2, 5.5)
		local pick = rng:NextNumber()
		local color = Color3.fromRGB(255, 255, 255)
		if pick < 0.45 then
			color = LC.accentLight
		elseif pick < 0.7 then
			color = LC.cyan
		end
		local p = lNew("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(rng:NextNumber(0, 1), rng:NextNumber(0, 1)),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = color,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		p.Parent = particleLayer
		particles[i] = {
			frame = p,
			x = rng:NextNumber(0, 1),
			y = rng:NextNumber(-0.05, 1.05),
			speed = rng:NextNumber(0.03, 0.085),
			sway = rng:NextNumber(0.01, 0.04),
			swaySpeed = rng:NextNumber(0.5, 1.6),
			phase = rng:NextNumber(0, math.pi * 2),
			life = rng:NextNumber(3.5, 7.5),
			age = rng:NextNumber(0, 7.5),
			drift = rng:NextNumber(-0.012, 0.012),
		}
	end

	local center = lNew("Frame", {
		Name = "Center",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.47),
		Size = UDim2.fromOffset(560, 420),
		BackgroundTransparency = 1,
	})
	center.Parent = root

	local moonContainer = lNew("Frame", {
		Name = "Moon",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromOffset(210, 210),
		BackgroundTransparency = 1,
	})
	moonContainer.Parent = center

	local nebula1 = lCircle(470, LC.accent, 0.93, 0)
	nebula1.Parent = moonContainer
	local nebula2 = lCircle(300, LC.accent, 0.9, 0)
	nebula2.Parent = moonContainer
	local glow3 = lCircle(206, Color3.fromHex("#3b82f6"), 0.9, 1)
	glow3.Parent = moonContainer
	local glow2 = lCircle(162, LC.accentLight, 0.84, 1)
	glow2.Parent = moonContainer
	local glow1 = lCircle(124, Color3.fromHex("#bfdbfe"), 0.66, 1)
	glow1.Parent = moonContainer

	local moonGroup = lNew("CanvasGroup", {
		Name = "MoonDisc",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(96, 96),
		BackgroundColor3 = LC.moon,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	}, {
		lNew("UICorner", { CornerRadius = UDim.new(1, 0) }),
		lNew("UIGradient", { Rotation = 45, Color = ColorSequence.new(LC.moon, LC.moonShade) }),
	})
	local cutout = lNew("Frame", {
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(34, -10),
		Size = UDim2.fromOffset(86, 86),
		BackgroundColor3 = LC.cut,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	cutout.Parent = moonGroup
	for _, c in ipairs({
		{ x = 20, y = 40, size = 7 },
		{ x = 31, y = 65, size = 5 },
		{ x = 15, y = 57, size = 4 },
		{ x = 26, y = 27, size = 3.5 },
	}) do
		lNew("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(c.x, c.y),
			Size = UDim2.fromOffset(c.size, c.size),
			BackgroundColor3 = Color3.fromHex("#c7dcff"),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) }).Parent = moonGroup
	end
	moonGroup.Parent = moonContainer

	local orbits = {}
	for i, def in ipairs({
		{ rx = 116, ry = 46, speed = 0.9, phase = 0.4, size = 4 },
		{ rx = 100, ry = 40, speed = -0.7, phase = 2.1, size = 3 },
		{ rx = 128, ry = 52, speed = 0.55, phase = 4.0, size = 5 },
		{ rx = 92, ry = 36, speed = 1.15, phase = 5.3, size = 3 },
	}) do
		local core = lNew("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(105, 105),
			Size = UDim2.fromOffset(def.size, def.size),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		core.Parent = moonContainer
		local halo = lNew("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(def.size * 3.4, def.size * 3.4),
			BackgroundColor3 = Color3.fromHex("#93c5fd"),
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		halo.Parent = moonContainer
		orbits[i] = { frame = core, halo = halo, rx = def.rx, ry = def.ry, speed = def.speed, phase = def.phase }
	end

	local title = lNew("TextLabel", {
		Name = "Title",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 222),
		Size = UDim2.fromOffset(520, 46),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 38,
		TextColor3 = LC.title,
		Text = "lunarium.space",
	}, {
		lNew("UIGradient", { Rotation = 90, Color = ColorSequence.new(LC.title, LC.titleShade) }),
		lNew("UIStroke", { Color = Color3.fromHex("#3b82f6"), Thickness = 1.5, Transparency = 0.35 }),
	})
	title.Parent = center

	lNew("TextLabel", {
		Name = "Subtitle",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 274),
		Size = UDim2.fromOffset(420, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = LC.accentLight,
		Text = "P U B L I C   S C R I P T   H U B",
		Parent = center,
	})
	lNew("TextLabel", {
		Name = "Game",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 298),
		Size = UDim2.fromOffset(520, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextColor3 = Color3.fromHex("#c7d8f5"),
		Text = gameName or "Fisch",
		Parent = center,
	})

	local featureList = features or {}
	for i, feature in ipairs(featureList) do
		lNew("TextLabel", {
			Name = "Feature" .. i,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 322 + (i - 1) * 21),
			Size = UDim2.fromOffset(520, 18),
			BackgroundTransparency = 1,
			RichText = true,
			Font = Enum.Font.Gotham,
			TextSize = 13,
			TextColor3 = LC.textDim,
			Text = string.format('<font color="#93c5fd">%s</font>  ·  %s', feature[1], feature[2]),
			Parent = center,
		})
	end
	local featureOffset = #featureList > 0 and (#featureList * 21 + 8) or 0

	lNew("TextLabel", {
		Name = "Caption",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0.5, -210, 0, 323 + featureOffset),
		Size = UDim2.fromOffset(160, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = LC.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "L O A D I N G",
		Parent = center,
	})
	local percentLabel = lNew("TextLabel", {
		Name = "Percent",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(0.5, 210, 0, 321 + featureOffset),
		Size = UDim2.fromOffset(120, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = LC.text,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "0%",
		Parent = center,
	})
	local barBg = lNew("Frame", {
		Name = "Bar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 344 + featureOffset),
		Size = UDim2.fromOffset(420, 12),
		BackgroundColor3 = Color3.fromHex("#0c1b36"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, {
		lNew("UICorner", { CornerRadius = UDim.new(1, 0) }),
		lNew("UIStroke", { Color = Color3.fromHex("#1e3a8a"), Thickness = 1, Transparency = 0.35 }),
	})
	barBg.Parent = center

	local fill = lNew("Frame", {
		Name = "Fill",
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = LC.cyan,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	local fillGradient = lNew("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, LC.accent),
			ColorSequenceKeypoint.new(0.55, LC.cyan),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#93c5fd")),
		}),
	})
	fillGradient.Parent = fill
	local shimmer = lNew("Frame", {
		Name = "Shimmer",
		Size = UDim2.new(0.32, 0, 1, 0),
		Position = UDim2.new(-0.4, 0, 0, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
	}, {
		lNew("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.35),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})
	shimmer.Parent = fill
	fill.Parent = barBg

	local statusLabel = lNew("TextLabel", {
		Name = "Status",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 366 + featureOffset),
		Size = UDim2.fromOffset(520, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 14,
		TextColor3 = LC.textDim,
		Text = "Preparing...",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	statusLabel.Parent = center

	gui.Parent = guiParent

	local controller = { alive = true, failed = false, progress = 0.05, target = 0.05 }
	local conn = nil

	function controller:SetStage(target, status)
		if not self.alive then
			return
		end
		self.target = math.clamp(target or self.target, 0, 1)
		if status then
			self.status = status
			if not self.failed then
				statusLabel.Text = status
			end
		end
	end

	function controller:SetStatus(status)
		if not self.alive or not status then
			return
		end
		self.status = status
		if not self.failed then
			statusLabel.Text = status
		end
	end

	function controller:GetProgress()
		return self.progress
	end

	function controller:Fail(message)
		if not self.alive then
			return
		end
		self.failed = true
		self.target = self.progress
		statusLabel.Text = tostring(message)
		statusLabel.TextColor3 = Color3.fromHex("#fca5a5")
		percentLabel.TextColor3 = Color3.fromHex("#fca5a5")
		fillGradient.Color = ColorSequence.new(Color3.fromHex("#b91c1c"), LC.error)
		shimmer.Visible = false
	end

	function controller:FadeOut(duration)
		if not self.alive then
			self:Destroy()
			return
		end
		self.alive = false
		if conn then
			pcall(function()
				conn:Disconnect()
			end)
			conn = nil
		end
		local tween = TweenService:Create(
			root,
			TweenInfo.new(duration or 0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ GroupTransparency = 1 }
		)
		tween:Play()
		tween.Completed:Wait()
		self:Destroy()
	end

	function controller:Destroy()
		if conn then
			pcall(function()
				conn:Disconnect()
			end)
			conn = nil
		end
		self.alive = false
		if gui then
			pcall(function()
				gui:Destroy()
			end)
			gui = nil
		end
		local entry = genv[LOADER_KEY]
		if type(entry) == "table" and entry.Loader == self then
			genv[LOADER_KEY] = nil
		end
	end

	local time = 0
	conn = RunService.RenderStepped:Connect(function(dt)
		if not controller.alive then
			return
		end
		dt = math.min(dt, 0.1)
		time += dt

		local diff = controller.target - controller.progress
		if diff > 0.0004 then
			controller.progress += diff * math.min(1, dt * 4.5)
			if controller.target - controller.progress < 0.0012 then
				controller.progress = controller.target
			end
		elseif diff < 0 then
			controller.progress = controller.target
		end

		local progress = math.clamp(controller.progress, 0, 1)
		fill.Size = UDim2.new(progress, 0, 1, 0)
		percentLabel.Text = string.format("%d%%", math.floor(progress * 100 + 0.5))
		shimmer.Position = UDim2.new(((time * 0.85) % 1.5) - 0.4, 0, 0, 0)

		local pulse = 0.5 + 0.5 * math.sin(time * 1.8)
		glow3.BackgroundTransparency = 0.9 - pulse * 0.07
		glow2.BackgroundTransparency = 0.84 - pulse * 0.09
		glow1.BackgroundTransparency = 0.66 - pulse * 0.09
		nebula1.BackgroundTransparency = 0.94 - pulse * 0.03
		nebula2.BackgroundTransparency = 0.91 - pulse * 0.04
		moonGroup.Rotation = math.sin(time * 0.8) * 3

		for i = 1, #stars do
			local s = stars[i]
			local alpha = s.base + math.sin(time * s.speed + s.phase) * s.amp
			s.frame.BackgroundTransparency = math.clamp(alpha, 0.05, 0.95)
		end

		for i = 1, #particles do
			local p = particles[i]
			p.age += dt
			if p.age >= p.life then
				p.age = 0
				p.x = rng:NextNumber(0, 1)
				p.y = 1.06
				p.life = rng:NextNumber(3.5, 7.5)
				p.speed = rng:NextNumber(0.03, 0.085)
				p.sway = rng:NextNumber(0.01, 0.04)
				p.swaySpeed = rng:NextNumber(0.5, 1.6)
				p.phase = rng:NextNumber(0, math.pi * 2)
				p.drift = rng:NextNumber(-0.012, 0.012)
			end
			p.y -= p.speed * dt
			local lifeT = p.age / p.life
			local alpha = math.sin(lifeT * math.pi)
			local twinkle = 0.75 + 0.25 * math.sin(time * 3 + p.phase)
			p.frame.BackgroundTransparency = math.clamp(1 - alpha * twinkle * 0.85, 0.05, 1)
			local px = p.x + math.sin(p.age * p.swaySpeed + p.phase) * p.sway + p.drift * p.age
			p.frame.Position = UDim2.fromScale(px, p.y)
		end

		for i = 1, #orbits do
			local o = orbits[i]
			local ang = time * o.speed + o.phase
			local x = 105 + math.cos(ang) * o.rx
			local y = 105 + math.sin(ang) * o.ry
			local depth = (math.sin(ang) + 1) * 0.5
			local z = depth > 0.5 and 4 or 1
			o.frame.Position = UDim2.fromOffset(x, y)
			o.halo.Position = UDim2.fromOffset(x, y)
			o.frame.ZIndex = z
			o.halo.ZIndex = z
			o.frame.BackgroundTransparency = 0.1 + (1 - depth) * 0.5
			o.halo.BackgroundTransparency = 0.72 + (1 - depth) * 0.2
		end
	end)

	return controller
end





for _, key in ipairs(OLD_SCRIPT_KEYS) do
	local old = genv[key]
	if type(old) == "table" and type(old.Unload) == "function" then
		pcall(old.Unload)
	end
end



do
	local prev = genv[LOADER_KEY]
	if type(prev) == "table" and type(prev.Destroy) == "function" then
		pcall(prev.Destroy)
	end
	local hub = genv.LunariumHub
	local hubHasLoader = type(hub) == "table" and (hub.Loader ~= nil or hub.NoLoader == true)
	if not hubHasLoader then
		local ld = createLoader("Killstreak", {
			{ "ESP", "customizable target overlay" },
			{ "Aim Assist", "legit camera help" },
			{ "Silent Aim", "shots land on target" },
			{ "Rage", "auto shoot, no spread" },
		})
		loader = ld
		if ld then
			genv[LOADER_KEY] = {
				Loader = ld,
				Destroy = function()
					if ld then
						ld:Destroy()
					end
				end,
			}
			ld:SetStage(0.16, "Preparing...")
		end
	end
end

local function startupFail(message, detail)
	warn(string.format("[%s] %s: %s", SCRIPT_NAME, message, tostring(detail)))
	if loader then
		loader:Fail(message .. "  ·  " .. tostring(detail))
		task.wait(2.2)
		loader:FadeOut(0.4)
		loader = nil
	end
end

if loader then
	loader:SetStage(0.24, "Loading interface...")
end
local okFetch, winduiSource = pcall(function()
	return game:HttpGet(WINDUI_URL)
end)
if not okFetch or type(winduiSource) ~= "string" then
	startupFail("Download failed", winduiSource)
	return
end

if loader then
	loader:SetStage(0.55, string.format("Downloaded %.0f KB  ·  compiling...", #winduiSource / 1024))
end
local winduiChunk, compileErr = loadstring(winduiSource)
if not winduiChunk then
	startupFail("Compile error", compileErr)
	return
end

if loader then
	loader:SetStage(0.63, "Starting interface...")
end
local okExec, winduiResult = pcall(winduiChunk)
if not okExec or type(winduiResult) ~= "table" then
	startupFail("Interface error", winduiResult)
	return
end
WindUI = winduiResult
if loader then
	loader:SetStage(0.72, "Building menu...")
end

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
if loader then
	loader:SetStage(0.84, "Loading features...")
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
	Title = "Killstreak hub",
	Desc = "ESP, aim assist, silent aim and rage tools.\nPress RightShift to open or close this menu. Unload lives in Settings.",
})
local overviewPresets = overviewTab:Section({ Title = "Presets", Icon = "zap", Opened = true })
overviewPresets:Paragraph({
	Title = "One click setups",
	Desc = "Legit (safe): ESP + light aim assist while aiming, no silent aim.\nSemi-legit: ESP + silent aim.\nRage: full tools with auto shoot, no spread and no recoil.",
})
overviewPresets:Button({
	Title = "Legit (safe)",
	Desc = "ESP + light aim assist while aiming",
	Icon = "circle-play",
	Callback = function()
		applyPreset("Legit (safe)")
	end,
})
overviewPresets:Button({
	Title = "Semi-legit",
	Desc = "ESP + silent aim",
	Icon = "circle-play",
	Callback = function()
		applyPreset("Semi-legit")
	end,
})
overviewPresets:Button({
	Title = "Rage",
	Desc = "Wide silent aim, headshots, auto shoot, no spread, no recoil, full ESP",
	Icon = "zap",
	Callback = function()
		applyPreset("Rage")
	end,
})
overviewPresets:Button({
	Title = "Panic - switch everything off",
	Desc = "Turns ESP, aim assist, silent aim, auto shoot and spread/recoil tools off",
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
	Desc = "Target overlay drawn over every enemy in the round.",
	Icon = "eye",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(espMain, "espEnabled", "ESP enabled", "Master switch for every ESP element", markCustom)
addToggle(espMain, "espBox", "Box", "2D box around each target", markCustom)
addToggle(espMain, "espFill", "Box fill", "Translucent fill inside the box", markCustom)
addToggle(espMain, "espName", "Name", "Target name above the box", markCustom)
addToggle(espMain, "espDistance", "Distance", "Live distance below the box", markCustom)
addToggle(espMain, "espHealth", "Health bar", "Vertical health bar beside the box", markCustom)
addToggle(espMain, "espHeadDot", "Head marker", "Dot on the target's head", markCustom)
addToggle(espMain, "espTracer", "Snapline", "Line from the bottom of your screen to the target", markCustom)
addToggle(espMain, "espHighlight", "3D highlight (chams)", "Colored highlight over the target's body", markCustom)
addToggle(espMain, "espUseVisibleColor", "Different color when visible", "Use the visible color for targets in line of sight", markCustom)
addToggle(espMain, "espOnlyVisible", "Only visible targets", "Hide targets that are behind cover", markCustom)
addToggle(espMain, "espShowBots", "Show bots", "Also draw bot targets", markCustom)
addToggle(espMain, "espShowTeammates", "Show teammates", "Also draw your teammates", markCustom)
espTrackedPara = espMain:Paragraph({ Title = "Tracked", Desc = "Tracking 0 targets" })

local espAppearance = espTab:Section({ Title = "ESP · Appearance", Icon = "palette" })
addDropdown(espAppearance, "espColorVisible", "Visible color", "Color for targets you can see", COLOR_NAMES)
addDropdown(espAppearance, "espColorOccluded", "Enemy color", "Color for targets behind cover", COLOR_NAMES)
addDropdown(espAppearance, "espColorTeam", "Teammate color", "Color for teammates when shown", COLOR_NAMES)
addSlider(espAppearance, "espTextSize", "Text size", "Name and distance text size", 10, 26, 1)
addSlider(espAppearance, "espMaxDist", "Max ESP distance", "Hide targets farther than this", 50, 2000, 10)


local aimTab = Window:Tab({ Title = "Aim Assist", Icon = "crosshair" })
local aimMain = aimTab:Section({
	Title = "Aim Assist",
	Desc = "Smooth camera aim assist for legit play. No silent aim here.",
	Icon = "crosshair",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(aimMain, "aimEnabled", "Aim assist (camera)", "Gently pulls your view toward the best target inside the cone", markCustom)
addSlider(aimMain, "aimFov", "Aim cone (FOV)", "Cone in degrees around your crosshair", 1, 90, 1)
addSlider(aimMain, "aimSmooth", "Smoothness", "Lower = slower and more legit, higher = faster", 0.05, 1.0, 0.01)
addSlider(aimMain, "aimMaxDist", "Max distance", "Ignore targets farther than this", 20, 600, 10)
addDropdown(aimMain, "aimBone", "Target bone", "Where aim assist pulls your view", BONE_OPTIONS)
addToggle(aimMain, "aimOnlyAiming", "Only while aiming (RMB)", "Only helps while you hold aim on a weapon", markCustom)
addToggle(aimMain, "aimVisibleOnly", "Visible targets only", "Never pull toward targets behind cover", markCustom)
addToggle(aimMain, "aimShowFov", "Show FOV circle", "Draw the aim cone on screen", markCustom)
aimStatusPara = aimMain:Paragraph({ Title = "Status", Desc = "Aim assist: off" })


local silentTab = Window:Tab({ Title = "Silent Aim", Icon = "moon-star" })
local silentMain = silentTab:Section({
	Title = "Silent Aim",
	Desc = "Your shots land on the selected target while your camera stays where you look.",
	Icon = "moon-star",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(silentMain, "silentEnabled", "Silent aim", "Redirects your shots to the best target", markCustom)
addSlider(silentMain, "silentFov", "Silent aim FOV", "180 = full circle, any direction", 1, 180, 1)
addSlider(silentMain, "silentMaxDist", "Max distance", "Ignore targets farther than this", 20, 600, 10)
addDropdown(silentMain, "silentBone", "Target bone", "Where silent aim lands your shots", BONE_OPTIONS)
addToggle(silentMain, "silentWallCheck", "Wall check", "Only targets you can actually see", markCustom)
addToggle(silentMain, "silentShowFov", "Show FOV circle", "Draw the silent aim cone on screen", markCustom)
silentStatusPara = silentMain:Paragraph({ Title = "Status", Desc = "Silent aim: off" })
silentMain:Paragraph({
	Title = "Tip",
	Desc = "Semi-legit uses a small cone. Rage opens it to the full circle and targets heads.",
})


local rageTab = Window:Tab({ Title = "Rage", Icon = "zap" })
local rageMain = rageTab:Section({
	Title = "Rage Tools",
	Desc = "Blatant extras. Combine with Silent Aim for the full Rage preset.",
	Icon = "zap",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(rageMain, "triggerEnabled", "Auto shoot (triggerbot)", "Fires automatically when a target is inside the trigger cone", markCustom)
addSlider(rageMain, "triggerFov", "Trigger FOV", "Cone in degrees for auto shoot (180 = full circle)", 1, 180, 1)
addSlider(rageMain, "triggerMaxDist", "Trigger max distance", "Ignore targets farther than this", 20, 600, 10)
addToggle(rageMain, "noSpread", "No spread", "Removes weapon spread while on", markCustom)
addToggle(rageMain, "noRecoil", "No recoil (camera shake)", "Removes the camera kick from firing", markCustom)
rageStatusPara = rageMain:Paragraph({ Title = "Status", Desc = "Auto shoot: off  |  No spread: off  |  No recoil: off" })


local settingsTab = Window:Tab({ Title = "Settings", Icon = "settings" })
local settingsMenu = settingsTab:Section({ Title = "Menu" })
addKeybind(settingsMenu, "menuKey", "Menu toggle key", "Default: RightShift. Click, then press the new key. Applies immediately.")
controlsPara = settingsMenu:Paragraph({
	Title = "Controls",
	Desc = "RightShift opens and closes the window. Drag the title bar to move it. The close (x) button only closes the window; use Unload below to stop the script cleanly.",
})
addToggle(settingsMenu, "hudEnabled", "Show on-screen pill", "Small always-on pill with the current preset, active tools and a PANIC button")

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





do
	local LP = LocalPlayer
	local UIS = UserInputService
	local CS = CollectionService

	local renderWarned = false
	local hudWarned = false
	local espShownCount = 0

	
	
	

	local gameG = nil
	local modCache = {}

	local function getG()
		if gameG then
			return gameG
		end
		local ok, renv = pcall(getrenv)
		if ok and type(renv) == "table" and type(renv._G) == "table" and type(renv._G.require) == "function" then
			gameG = renv._G
		end
		return gameG
	end

	local function getMod(name)
		local cached = modCache[name]
		if cached ~= nil then
			return cached
		end
		local g = getG()
		if not g then
			return nil
		end
		local ok, mod = pcall(function()
			return g:require(name)
		end)
		if ok and mod ~= nil then
			modCache[name] = mod
			return mod
		end
		return nil
	end

	
	
	

	local function getCurrentWeapon()
		local wc = getMod("WeaponClient")
		local w = wc and wc.CurrentWeapon
		if w == nil or w.Destroyed then
			return nil
		end
		return w
	end

	local function isAliveChar(char)
		if not char or not char.Parent then
			return false
		end
		local state = char:GetAttribute("CharacterState")
		if state == "Dead" or state == "None" then
			return false
		end
		local hp = char:GetAttribute("Health")
		if type(hp) == "number" and hp <= 0 then
			return false
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health <= 0 then
			return false
		end
		return true
	end

	local function getLocalAlive()
		local char = LP.Character
		if not char then
			return false
		end
		local state = char:GetAttribute("CharacterState")
		if state == "Dead" or state == "None" then
			return false
		end
		local hp = char:GetAttribute("Health")
		if type(hp) == "number" and hp <= 0 then
			return false
		end
		return true
	end

	local function getCharactersFolder()
		local gl = Workspace:FindFirstChild("GameLogic")
		return gl and gl:FindFirstChild("Characters")
	end

	local function isTeammateOfLocal(player)
		if not player then
			return false
		end
		local myTeam = LP:GetAttribute("Team")
		local theirTeam = player:GetAttribute("Team")
		return myTeam ~= nil and theirTeam ~= nil and myTeam == theirTeam
	end

	local function getTargetInfo(char)
		local head = char:FindFirstChild("Head")
		local upper = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
		local lower = char:FindFirstChild("LowerTorso")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local root = hrp or upper or lower or head
		if not (head and head:IsA("BasePart") and root and root:IsA("BasePart")) then
			return nil
		end

		local player = nil
		pcall(function()
			player = Players:GetPlayerFromCharacter(char)
		end)

		local isBot = false
		if player == nil then
			local bots = ReplicatedStorage:FindFirstChild("BotPlayers")
			if bots and bots:FindFirstChild(char.Name) then
				isBot = true
			end
		end

		local name = char.Name
		if player then
			local okDn, dn = pcall(function()
				return player.DisplayName
			end)
			if okDn and type(dn) == "string" and dn ~= "" then
				name = dn
			end
		end

		local hp = char:GetAttribute("Health")
		local maxHp = char:GetAttribute("MaxHealth")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if type(hp) ~= "number" then
			hp = hum and hum.Health or 100
		end
		if type(maxHp) ~= "number" or maxHp <= 0 then
			maxHp = (hum and hum.MaxHealth) or 100
		end

		local teammate = isTeammateOfLocal(player)
		local enemy = (not teammate) and CS:HasTag(char, "AimAssistTarget") and isAliveChar(char)

		return {
			char = char,
			head = head,
			upper = upper,
			lower = lower,
			root = root,
			player = player,
			name = name,
			isBot = isBot,
			enemy = enemy,
			teammate = teammate,
			health = hp,
			maxHealth = math.max(maxHp, 1),
		}
	end

	local function collectTargets(includeTeammates, includeBots, includeDead)
		local out = {}
		local folder = getCharactersFolder()
		if not folder then
			return out
		end
		local localChar = LP.Character
		for _, char in ipairs(folder:GetChildren()) do
			if char:IsA("Model") and char ~= localChar then
				local alive = isAliveChar(char)
				if alive or includeDead then
					local info = getTargetInfo(char)
					if info then
						if info.enemy then
							if alive and (not info.isBot or includeBots) then
								out[#out + 1] = info
							end
						elseif info.teammate and includeTeammates and alive then
							out[#out + 1] = info
						end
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
		local gl = Workspace:FindFirstChild("GameLogic")
		local filter = {}
		if localChar then
			filter[#filter + 1] = localChar
		end
		if gl then
			for _, n in ipairs({ "Tracers", "BulletHoles", "CombatWalls" }) do
				local inst = gl:FindFirstChild(n)
				if inst then
					filter[#filter + 1] = inst
				end
			end
		end
		local wc = getMod("WeaponClient")
		local w = wc and wc.CurrentWeapon
		local vm = w and w.ViewModel and w.ViewModel.Model
		if vm then
			filter[#filter + 1] = vm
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
		if gl and hit and hit:IsDescendantOf(gl) then
			return true
		end
		return false
	end

	local function nearestPointOnPart(part, origin)
		local p = part.Position
		local ok, cp = pcall(function()
			return part:GetClosestPointOnSurface(origin)
		end)
		if ok and typeof(cp) == "Vector3" then
			p = cp
		end
		return p
	end

	local function getAimPoint(info, boneMode, origin)
		if boneMode == "Head" then
			return info.head.Position
		elseif boneMode == "Chest" then
			if info.upper and info.lower then
				return (info.upper.Position + info.lower.Position) * 0.5
			elseif info.upper then
				return info.upper.Position
			end
			return info.head.Position
		end
		
		local best, bestD = nil, math.huge
		for _, part in ipairs({ info.head, info.upper, info.lower, info.root }) do
			if part and part:IsA("BasePart") then
				local p = nearestPointOnPart(part, origin)
				local d = (p - origin).Magnitude
				if d < bestD then
					best, bestD = p, d
				end
			end
		end
		return best or info.head.Position
	end

	
	local function selectBestTarget(opts)
		local origin = opts.origin
		local look = opts.look
		if not origin or not look then
			return nil, nil
		end
		local fov = math.clamp(tonumber(opts.fov) or 10, 0, 180)
		local maxDist = tonumber(opts.maxDist) or 300
		local fullCircle = fov >= 179.5
		local cosHalf = fullCircle and -2 or math.cos(math.rad(fov * 0.5))
		local localChar = LP.Character
		local bone = opts.bone or "Chest"
		local bestInfo, bestPoint, bestScore = nil, nil, math.huge
		for _, info in ipairs(collectTargets(false, true, false)) do
			if info.enemy then
				local point = getAimPoint(info, bone, origin)
				if point then
					local delta = point - origin
					local dist = delta.Magnitude
					if dist >= 0.5 and dist <= maxDist then
						local dot = look:Dot(delta / dist)
						if fullCircle or dot >= cosHalf then
							local score = fullCircle and dist or ((1 - dot) + dist * 0.0001)
							if score < bestScore then
								if (not opts.visibleOnly) or isPointVisible(origin, point, info.char, localChar) then
									bestScore = score
									bestInfo = info
									bestPoint = point
								end
							end
						end
					end
				end
			end
		end
		return bestInfo, bestPoint
	end

	
	
	

	local hud = {
		gui = nil,
		root = nil,
		main = nil,
		detail = nil,
		badge = nil,
		badgeBg = nil,
		panicBtn = nil,
	}

	local function hudNew(className, props)
		local o = Instance.new(className)
		for k, v in pairs(props or {}) do
			o[k] = v
		end
		return o
	end

	local function createHUD()
		if hud.gui then
			return
		end
		local parent
		pcall(function()
			parent = (type(gethui) == "function" and gethui()) or nil
		end)
		if not parent then
			parent = LP:FindFirstChild("PlayerGui")
		end
		if not parent then
			return
		end

		local gui = hudNew("ScreenGui", {
			Name = "LunariumKillstreakHUD",
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			DisplayOrder = 500,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		})
		local root = hudNew("CanvasGroup", {
			Name = "Root",
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.new(0, 14, 0, 48),
			Size = UDim2.fromOffset(384, 78),
			BackgroundColor3 = Color3.fromHex("#0c1e42"),
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			GroupTransparency = 0,
		})
		local rc = Instance.new("UICorner")
		rc.CornerRadius = UDim.new(0, 14)
		rc.Parent = root
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromHex("#1e3a8a")
		stroke.Thickness = 1
		stroke.Transparency = 0.35
		stroke.Parent = root
		root.Parent = gui

		local accent = hudNew("Frame", {
			Size = UDim2.new(0, 3, 1, -16),
			Position = UDim2.new(0, 8, 0, 8),
			BackgroundColor3 = Color3.fromHex("#3b82f6"),
			BorderSizePixel = 0,
		})
		local ac = Instance.new("UICorner")
		ac.CornerRadius = UDim.new(1, 0)
		ac.Parent = accent
		accent.Parent = root

		local moonDot = hudNew("Frame", {
			Position = UDim2.fromOffset(20, 10),
			Size = UDim2.fromOffset(13, 13),
			BackgroundColor3 = Color3.fromHex("#f8fbff"),
			BorderSizePixel = 0,
			ZIndex = 2,
		})
		local mc = Instance.new("UICorner")
		mc.CornerRadius = UDim.new(1, 0)
		mc.Parent = moonDot
		moonDot.Parent = root
		local cut = hudNew("Frame", {
			Position = UDim2.fromOffset(4, -3),
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = Color3.fromHex("#0c1e42"),
			BorderSizePixel = 0,
			ZIndex = 3,
		})
		local cc = Instance.new("UICorner")
		cc.CornerRadius = UDim.new(1, 0)
		cc.Parent = cut
		cut.Parent = moonDot

		local title = hudNew("TextLabel", {
			Position = UDim2.fromOffset(40, 8),
			Size = UDim2.fromOffset(110, 16),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = Color3.fromHex("#9ec5ff"),
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "lunarium.space",
		})
		title.Parent = root

		local badgeBg = hudNew("Frame", {
			Position = UDim2.fromOffset(150, 8),
			Size = UDim2.fromOffset(96, 18),
			BackgroundColor3 = Color3.fromHex("#1d4ed8"),
			BorderSizePixel = 0,
			Visible = false,
		})
		local bc = Instance.new("UICorner")
		bc.CornerRadius = UDim.new(1, 0)
		bc.Parent = badgeBg
		badgeBg.Parent = root
		local badge = hudNew("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextColor3 = Color3.fromHex("#ffffff"),
			Text = "LEGIT",
		})
		badge.Parent = badgeBg

		local main = hudNew("TextLabel", {
			Position = UDim2.fromOffset(20, 29),
			Size = UDim2.fromOffset(286, 20),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 15,
			TextColor3 = Color3.fromHex("#f2f7ff"),
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "Idle - nothing active",
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		main.Parent = root

		local detail = hudNew("TextLabel", {
			Position = UDim2.fromOffset(20, 52),
			Size = UDim2.fromOffset(286, 16),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			TextSize = 12,
			TextColor3 = Color3.fromHex("#9db9e8"),
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "",
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		detail.Parent = root

		local panicBtn = hudNew("TextButton", {
			Name = "PanicButton",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(56, 56),
			BackgroundColor3 = Color3.fromHex("#b91c1c"),
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			AutoButtonColor = true,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = Color3.fromHex("#ffffff"),
			Text = "PANIC",
			ZIndex = 5,
		})
		local pc2 = Instance.new("UICorner")
		pc2.CornerRadius = UDim.new(0, 12)
		pc2.Parent = panicBtn
		panicBtn.Parent = root
		panicBtn.Activated:Connect(function()
			if running and type(panicAll) == "function" then
				panicAll()
			end
		end)

		gui.Parent = parent
		hud.gui = gui
		hud.root = root
		hud.main = main
		hud.detail = detail
		hud.badge = badge
		hud.badgeBg = badgeBg
		hud.panicBtn = panicBtn
	end

	local function destroyHUD()
		if hud.gui then
			pcall(function()
				hud.gui:Destroy()
			end)
		end
		hud.gui = nil
		hud.root = nil
		hud.main = nil
		hud.detail = nil
		hud.badge = nil
		hud.badgeBg = nil
		hud.panicBtn = nil
	end

	local function getEffectivePreset()
		if activePreset then
			return activePreset
		end
		for _, flag in ipairs(ACTIVE_FLAGS) do
			if cfg[flag] then
				return "Custom"
			end
		end
		return nil
	end

	local function updateHud()
		if not running or not hud.gui then
			return
		end
		hud.root.Visible = cfg.hudEnabled == true
		if not cfg.hudEnabled then
			return
		end
		local active = {}
		if cfg.aimEnabled then active[#active + 1] = "Aim assist" end
		if cfg.silentEnabled then active[#active + 1] = "Silent aim" end
		if cfg.triggerEnabled then active[#active + 1] = "Auto shoot" end
		if cfg.noSpread then active[#active + 1] = "No spread" end
		if cfg.noRecoil then active[#active + 1] = "No recoil" end
		if cfg.espEnabled then active[#active + 1] = "ESP" end
		hud.main.Text = #active > 0 and table.concat(active, " + ") or "Idle - nothing active"
		hud.main.TextColor3 = Color3.fromHex(#active > 0 and "#86efac" or "#9db9e8")
		local sf = tonumber(cfg.silentFov) or 20
		hud.detail.Text = string.format(
			"ESP %d  ·  Aim %d°  ·  Silent %s",
			espShownCount or 0,
			math.floor(tonumber(cfg.aimFov) or 8),
			cfg.silentEnabled and (sf >= 179.5 and "360°" or (math.floor(sf) .. "°")) or "off"
		)
		local preset = getEffectivePreset()
		if preset then
			hud.badge.Text = PRESET_BADGES[preset] or "CUSTOM"
			local color = "#475569"
			if preset == "Rage" then
				color = "#b91c1c"
			elseif preset == "Semi-legit" then
				color = "#b45309"
			elseif preset == "Legit (safe)" then
				color = "#1d4ed8"
			end
			hud.badgeBg.BackgroundColor3 = Color3.fromHex(color)
			hud.badgeBg.Visible = true
		else
			hud.badgeBg.Visible = false
		end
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
		local camPos = cam.CFrame.Position
		local activeSet = {}
		espShownCount = 0

		if cfg.espEnabled then
			local list = collectTargets(cfg.espShowTeammates == true, cfg.espShowBots == true, false)
			local localChar = LP.Character
			local maxDist = tonumber(cfg.espMaxDist) or 600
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
				local dist = (rootPos - camPos).Magnitude
				if dist <= maxDist then
					local pts = {}
					local headPos = info.head.Position
					local spTop = cam:WorldToViewportPoint(headPos + Vector3.new(0, info.head.Size.Y * 0.35, 0))
					if spTop.Z > 0 then
						pts[#pts + 1] = spTop
					end
					for _, part in ipairs({ info.upper, info.lower, info.root }) do
						if part then
							local sp = cam:WorldToViewportPoint(part.Position)
							if sp.Z > 0 then
								pts[#pts + 1] = sp
							end
						end
					end
					for _, footName in ipairs({ "LeftFoot", "RightFoot" }) do
						local foot = char:FindFirstChild(footName)
						if foot then
							local sp = cam:WorldToViewportPoint(foot.Position + Vector3.new(0, -0.35, 0))
							if sp.Z > 0 then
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
						if w < 6 then
							local c = (minX + maxX) * 0.5
							minX, maxX = c - 3, c + 3
							w = 6
						end
						if h < 10 then
							local c = (minY + maxY) * 0.5
							minY, maxY = c - 5, c + 5
							h = 10
						end
						local padX = math.max(3, w * 0.18)
						minX -= padX
						maxX += padX
						minY -= 3
						maxY += 2
						if maxX > 0 and minX < vpX and maxY > 0 and minY < vpY then
							local e = espEntries[char]
							if not e then
								e = createEntry()
								espEntries[char] = e
							end
							local vis = true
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
								espShownCount += 1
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
									local label = info.name
									if info.isBot then
										label ..= " [BOT]"
									end
									e.name.Text = label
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
									local hsp = cam:WorldToViewportPoint(headPos)
									if hsp.Z > 0 then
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

		for char, e in pairs(espEntries) do
			if not char.Parent or not char:IsDescendantOf(Workspace) then
				destroyEntry(char)
			elseif not activeSet[char] then
				hideEntry(e)
			end
		end
	end

	
	
	

	local aimCircle = makeDrawing("Circle", { Filled = false, Thickness = 1.5, Transparency = 1, NumSides = 64, Visible = false, ZIndex = 2 })
	local silentCircle = makeDrawing("Circle", { Filled = false, Thickness = 1.5, Transparency = 1, NumSides = 64, Visible = false, ZIndex = 2 })

	local function updateFovCircles()
		if not hasDrawing then
			return
		end
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local vfov = math.rad(cam.FieldOfView)
		local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)

		local function radiusFor(fovDeg)
			if fovDeg >= 179.5 then
				return nil
			end
			local r = (vp.Y * 0.5) * math.tan(math.rad(fovDeg * 0.5)) / math.tan(vfov * 0.5)
			return math.clamp(r, 4, vp.Y)
		end

		if aimCircle then
			if cfg.aimEnabled and cfg.aimShowFov then
				local r = radiusFor(tonumber(cfg.aimFov) or 8)
				if r then
					aimCircle.Position = center
					aimCircle.Radius = r
					aimCircle.Color = Color3.fromHex("#60a5fa")
					aimCircle.Visible = true
				else
					aimCircle.Visible = false
				end
			else
				aimCircle.Visible = false
			end
		end
		if silentCircle then
			if cfg.silentEnabled and cfg.silentShowFov then
				local r = radiusFor(tonumber(cfg.silentFov) or 20)
				if r then
					silentCircle.Position = center
					silentCircle.Radius = r
					silentCircle.Color = Color3.fromHex("#f59e0b")
					silentCircle.Visible = true
				else
					silentCircle.Visible = false
				end
			else
				silentCircle.Visible = false
			end
		end
	end

	
	
	

	local oldNamecall = nil

	local function installHook()
		if oldNamecall then
			return true
		end
		if type(hookmetamethod) ~= "function" then
			return false
		end
		local ok = pcall(function()
			oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
				if getnamecallmethod() == "Raycast" and self == Workspace then
					local origin, dir, params = ...
					
					
					
					if running and cfg.silentEnabled and typeof(origin) == "Vector3" and typeof(dir) == "Vector3" then
						local aimPoint = runtime.silentAimPoint
						local tracers = runtime.tracersRef
						if aimPoint ~= nil and tracers ~= nil and math.abs(dir.Magnitude - 500) < 0.75 and typeof(params) == "RaycastParams" then
							local filter = params.FilterDescendantsInstances
							if type(filter) == "table" then
								local isShot = false
								for i = 1, #filter do
									if filter[i] == tracers then
										isShot = true
										break
									end
								end
								if isShot then
									local delta = aimPoint - origin
									if delta.Magnitude > 0.05 then
										dir = delta.Unit * dir.Magnitude
									end
								end
							end
						end
					end
					return oldNamecall(self, origin, dir, params)
				end
				return oldNamecall(self, ...)
			end)
		end)
		if not ok then
			oldNamecall = nil
			return false
		end
		return true
	end

	
	
	

	local origMathCone = nil
	local mathUtilMod = nil
	local origShakeAttack = nil
	local camCtrlMod = nil

	local function ensurePatches()
		if not origMathCone then
			local mu = getMod("MathUtil")
			if mu and type(mu.randomUnitVectorInCone) == "function" then
				mathUtilMod = mu
				origMathCone = mu.randomUnitVectorInCone
				mu.randomUnitVectorInCone = function(look, cone)
					if running and cfg.noSpread then
						return look.Unit
					end
					return origMathCone(look, cone)
				end
			end
		end
		if not origShakeAttack then
			local cc = getMod("CameraController")
			if cc and type(cc.shakeAttack) == "function" then
				camCtrlMod = cc
				origShakeAttack = cc.shakeAttack
				cc.shakeAttack = function(self, ...)
					if running and cfg.noRecoil then
						return nil
					end
					return origShakeAttack(self, ...)
				end
			end
		end
	end

	
	
	

	local function getAutoShoot()
		local mod = getMod("AutoShoot")
		if mod and type(mod.getInstance) == "function" then
			local ok, inst = pcall(function()
				return mod:getInstance()
			end)
			if ok then
				return inst
			end
		end
		return nil
	end

	local function updateTrigger()
		local as = getAutoShoot()
		if not as then
			return
		end
		local weapon = getCurrentWeapon()
		local want = false
		if running and cfg.triggerEnabled and weapon and weapon.Equipped and weapon.InputEnabled ~= false and getLocalAlive() then
			if as.Weapon ~= weapon then
				as.Weapon = weapon
			end
			local cam = Workspace.CurrentCamera
			if cam then
				local ok, target = pcall(selectBestTarget, {
					fov = cfg.triggerFov,
					maxDist = cfg.triggerMaxDist,
					bone = "Chest",
					visibleOnly = false,
					origin = cam.CFrame.Position,
					look = cam.CFrame.LookVector,
				})
				want = ok and target ~= nil
			end
		end
		if as.AutoTriggerHeld ~= want then
			as.AutoTriggerHeld = want
			pcall(function()
				as:syncWeaponTriggerHeld()
			end)
		end
	end

	
	
	

	local AIM_BIND = "LunariumAimAssist"
	local function onRenderAim(dt)
		if not running then
			return
		end
		
		local camNow = Workspace.CurrentCamera
		local gl = Workspace.GameLogic
		runtime.tracersRef = gl and gl.Tracers
		if cfg.silentEnabled and camNow and getLocalAlive() then
			local okS, _, point = pcall(selectBestTarget, {
				fov = cfg.silentFov,
				maxDist = cfg.silentMaxDist,
				bone = cfg.silentBone,
				visibleOnly = cfg.silentWallCheck == true,
				origin = camNow.CFrame.Position,
				look = camNow.CFrame.LookVector,
			})
			runtime.silentAimPoint = (okS and typeof(point) == "Vector3") and point or nil
		else
			runtime.silentAimPoint = nil
		end
		updateFovCircles()
		if cfg.aimEnabled then
			local cam = Workspace.CurrentCamera
			local weapon = getCurrentWeapon()
			if cam and weapon and weapon.Equipped and weapon.InputEnabled ~= false and getLocalAlive() then
				local aimingNow = weapon.IsAiming == true or UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
				if (cfg.aimOnlyAiming ~= true) or aimingNow then
					local origin = cam.CFrame.Position
					local okT, target, aimPoint = pcall(selectBestTarget, {
						fov = cfg.aimFov,
						maxDist = cfg.aimMaxDist,
						bone = cfg.aimBone,
						visibleOnly = cfg.aimVisibleOnly == true,
						origin = origin,
						look = cam.CFrame.LookVector,
					})
					if okT and target and aimPoint then
						local desired = CFrame.lookAt(origin, aimPoint)
						local smooth = math.clamp(tonumber(cfg.aimSmooth) or 0.22, 0.02, 1)
						local alpha = 1 - (1 - smooth) ^ (math.clamp(dt, 0.001, 0.1) * 60)
						cam.CFrame = cam.CFrame:Lerp(desired, alpha)
					end
				end
			end
		end
		updateTrigger()
	end

	pcall(function()
		RunService:UnbindFromRenderStep(AIM_BIND)
	end)
	RunService:BindToRenderStep(AIM_BIND, Enum.RenderPriority.Camera.Value + 20, function(dt)
		local ok, err = pcall(onRenderAim, dt)
		if not ok and not renderWarned then
			renderWarned = true
			log("Aim loop error:", err)
		end
	end)

	local espConn = RunService.RenderStepped:Connect(function()
		if not running then
			return
		end
		local ok, err = pcall(renderESP)
		if not ok and not renderWarned then
			renderWarned = true
			log("ESP error:", err)
		end
	end)

	task.spawn(function()
		while running do
			local ok, err = pcall(updateHud)
			if not ok and not hudWarned then
				hudWarned = true
				log("HUD error:", err)
			end
			task.wait(0.12)
		end
	end)

	
	
	

	runtime.getQuickStats = function()
		local cam = Workspace.CurrentCamera
		local origin = cam and cam.CFrame.Position or Vector3.new(0, 0, 0)
		local list = collectTargets(false, true, false)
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
		runtime.silentAimPoint = nil
		runtime.tracersRef = nil
		for char in pairs(espEntries) do
			destroyEntry(char)
		end
		removeDrawing(aimCircle)
		removeDrawing(silentCircle)
		aimCircle = nil
		silentCircle = nil
		local as = getAutoShoot()
		if as then
			pcall(function()
				as.AutoTriggerHeld = false
				as:syncWeaponTriggerHeld()
			end)
		end
		if mathUtilMod and origMathCone then
			pcall(function()
				mathUtilMod.randomUnitVectorInCone = origMathCone
			end)
		end
		origMathCone = nil
		if camCtrlMod and origShakeAttack then
			pcall(function()
				camCtrlMod.shakeAttack = origShakeAttack
			end)
		end
		origShakeAttack = nil
		if oldNamecall then
			local old = oldNamecall
			oldNamecall = nil
			pcall(function()
				hookmetamethod(game, "__namecall", old)
			end)
		end
		pcall(function()
			RunService:UnbindFromRenderStep(AIM_BIND)
		end)
		if espConn then
			pcall(function()
				espConn:Disconnect()
			end)
			espConn = nil
		end
		destroyHUD()
	end

	ensurePatches()
	installHook()
	createHUD()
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
		if not validBone(cfg.aimBone) then
			cfg.aimBone = DEFAULTS.aimBone
		end
		if not validBone(cfg.silentBone) then
			cfg.silentBone = DEFAULTS.silentBone
		end
		cfg.espMaxDist = math.clamp(tonumber(cfg.espMaxDist) or DEFAULTS.espMaxDist, 50, 2000)
		cfg.espTextSize = math.clamp(tonumber(cfg.espTextSize) or DEFAULTS.espTextSize, 10, 26)
		cfg.aimFov = math.clamp(tonumber(cfg.aimFov) or DEFAULTS.aimFov, 1, 90)
		cfg.aimMaxDist = math.clamp(tonumber(cfg.aimMaxDist) or DEFAULTS.aimMaxDist, 20, 600)
		cfg.aimSmooth = math.clamp(tonumber(cfg.aimSmooth) or DEFAULTS.aimSmooth, 0.05, 1.0)
		cfg.silentFov = math.clamp(tonumber(cfg.silentFov) or DEFAULTS.silentFov, 1, 180)
		cfg.silentMaxDist = math.clamp(tonumber(cfg.silentMaxDist) or DEFAULTS.silentMaxDist, 20, 600)
		cfg.triggerFov = math.clamp(tonumber(cfg.triggerFov) or DEFAULTS.triggerFov, 1, 180)
		cfg.triggerMaxDist = math.clamp(tonumber(cfg.triggerMaxDist) or DEFAULTS.triggerMaxDist, 20, 600)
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
		setParaDesc(heroPara, "ESP, aim assist, silent aim and rage tools.\nPress " .. name .. " to open or close this menu. Unload lives in Settings.")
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
		if cfg.aimEnabled then
			active[#active + 1] = "Aim assist"
		end
		if cfg.silentEnabled then
			active[#active + 1] = "Silent aim"
		end
		if cfg.triggerEnabled then
			active[#active + 1] = "Auto shoot"
		end
		if cfg.noSpread then
			active[#active + 1] = "No spread"
		end
		if cfg.noRecoil then
			active[#active + 1] = "No recoil"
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
		setParaDesc(
			aimStatusPara,
			cfg.aimEnabled and string.format("Aim assist: on  ·  FOV %d°  ·  %s  ·  smooth %.2f", math.floor(tonumber(cfg.aimFov) or 8), tostring(cfg.aimBone), tonumber(cfg.aimSmooth) or 0.22) or "Aim assist: off"
		)
		do
			local f = tonumber(cfg.silentFov) or 20
			setParaDesc(
				silentStatusPara,
				cfg.silentEnabled and string.format("Silent aim: on  ·  FOV %s  ·  %s  ·  %s", f >= 179.5 and "360°" or (math.floor(f) .. "°"), tostring(cfg.silentBone), cfg.silentWallCheck and "wall check on" or "through walls") or "Silent aim: off"
			)
		end
		setParaDesc(
			rageStatusPara,
			string.format(
				"Auto shoot: %s  |  No spread: %s  |  No recoil: %s",
				cfg.triggerEnabled and "on" or "off",
				cfg.noSpread and "on" or "off",
				cfg.noRecoil and "on" or "off"
			)
		)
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
			T("espShowBots", true)
			T("espShowTeammates", false)
			T("espUseVisibleColor", true)
			S("espMaxDist", 500)
			S("espTextSize", 15)
			T("aimEnabled", true)
			S("aimFov", 8)
			S("aimMaxDist", 250)
			S("aimSmooth", 0.22)
			D("aimBone", "Chest")
			T("aimOnlyAiming", true)
			T("aimVisibleOnly", true)
			T("aimShowFov", true)
			T("silentEnabled", false)
			T("silentShowFov", false)
			T("triggerEnabled", false)
			T("noSpread", false)
			T("noRecoil", false)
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
			T("espShowBots", true)
			T("espShowTeammates", false)
			T("espUseVisibleColor", true)
			S("espMaxDist", 800)
			S("espTextSize", 15)
			T("aimEnabled", false)
			T("aimOnlyAiming", false)
			T("aimShowFov", false)
			T("silentEnabled", true)
			S("silentFov", 20)
			S("silentMaxDist", 300)
			D("silentBone", "Chest")
			T("silentWallCheck", true)
			T("silentShowFov", true)
			T("triggerEnabled", false)
			T("noSpread", false)
			T("noRecoil", false)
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
			T("espShowBots", true)
			T("espShowTeammates", false)
			T("espUseVisibleColor", true)
			S("espMaxDist", 1500)
			S("espTextSize", 15)
			T("aimEnabled", false)
			T("aimOnlyAiming", false)
			T("aimShowFov", false)
			T("silentEnabled", true)
			S("silentFov", 180)
			S("silentMaxDist", 500)
			D("silentBone", "Head")
			T("silentWallCheck", false)
			T("silentShowFov", false)
			T("triggerEnabled", true)
			S("triggerFov", 180)
			S("triggerMaxDist", 500)
			T("noSpread", true)
			T("noRecoil", true)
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
		for _, flag in ipairs({ "aimEnabled", "silentEnabled", "triggerEnabled", "noSpread", "noRecoil", "espEnabled" }) do
			setToggleProgrammatic(flag, false)
		end
		activePreset = nil
		refreshStatusUI()
		scheduleSave()
		notify("Panic", "ESP, aim assist, silent aim, auto shoot and spread/recoil tools are off.", "circle-pause", 4, false)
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
		if loader then
			local ld = loader
			loader = nil
			pcall(function()
				ld:Destroy()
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

	
	if loader then
		loader:SetStage(0.97, "Ready")
		local waitStart = os.clock()
		while loader and loader.alive and loader:GetProgress() < 0.95 and os.clock() - waitStart < 0.9 do
			task.wait(0.03)
		end
		if loader then
			loader:SetStage(1.0, "Loaded  ·  enjoy!")
		end
		task.wait(0.25)
		local ld = loader
		loader = nil
		if ld then
			ld:FadeOut(0.45)
		end
	end

	log(string.format("Loaded v%s for Killstreak. Press %s to toggle the menu; Unload is in Settings.", VERSION, tostring(cfg.menuKey)))
end
