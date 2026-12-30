local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local StarterGui = game:GetService("StarterGui")
local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Workspace = workspace
local LocalPlayer = Players.LocalPlayer
local genv = (type(getgenv) == "function" and getgenv()) or _G





local SCRIPT_NAME = "GrandpaCrabESP"
local CONFIG_FILE = "grandpa_crab_esp.json"

local TARGET_NAME = "Grandpa Horseshoe Crab"
local REGULAR_NAME = "Horseshoe Crab"
local RARITY_FALLBACK = "Secret"
local HITBOX_TAG = "RoamingFishHitbox"

local COLOR_PRESETS = {
	{ name = "Gold", color = Color3.fromRGB(255, 200, 50) },
	{ name = "Crimson", color = Color3.fromRGB(255, 70, 80) },
	{ name = "Cyan", color = Color3.fromRGB(0, 230, 255) },
	{ name = "Magenta", color = Color3.fromRGB(255, 90, 220) },
	{ name = "Lime", color = Color3.fromRGB(110, 255, 110) },
	{ name = "White", color = Color3.fromRGB(255, 255, 255) },
}
local REGULAR_COLOR = Color3.fromRGB(200, 214, 230)
local RANGE_COLOR = Color3.fromRGB(90, 255, 130)

local DEFAULTS = {
	enabled = true,
	box = true,
	fill = true,
	name = true,
	distance = true,
	tracer = true,
	highlight = true,
	arrows = true,
	alert = true,
	includeRegular = false,
	nearestOnly = false,
	rangeTint = true,
	rangeAuto = true,
	maxDist = 2000,
	rangeDist = 120,
	textSize = 16,
	colorIndex = 1,
}


local C_PANEL = Color3.fromRGB(19, 22, 32)
local C_ROW = Color3.fromRGB(26, 30, 44)
local C_TEXT = Color3.fromRGB(232, 235, 244)
local C_MUTED = Color3.fromRGB(140, 148, 170)
local C_ACCENT = Color3.fromRGB(255, 198, 52)
local C_SWITCH_OFF = Color3.fromRGB(48, 53, 70)
local C_KNOB = Color3.fromRGB(245, 247, 252)





local cfg = {}
for k, v in pairs(DEFAULTS) do
	cfg[k] = v
end

local grandpaColor = COLOR_PRESETS[1].color

local function loadConfig()
	if type(isfile) ~= "function" or type(readfile) ~= "function" then
		return
	end
	local ok, data = pcall(function()
		if not isfile(CONFIG_FILE) then
			return nil
		end
		return HttpService:JSONDecode(readfile(CONFIG_FILE))
	end)
	if ok and type(data) == "table" then
		for k, v in pairs(DEFAULTS) do
			local val = data[k]
			if type(val) == type(v) then
				cfg[k] = val
			end
		end
		cfg.maxDist = math.clamp(cfg.maxDist, 100, 5000)
		cfg.rangeDist = math.clamp(cfg.rangeDist, 20, 500)
		cfg.textSize = math.clamp(cfg.textSize, 10, 28)
		cfg.colorIndex = math.clamp(math.floor(cfg.colorIndex), 1, #COLOR_PRESETS)
	end
end

local saveToken = 0
local function saveConfig()
	if type(writefile) ~= "function" then
		return
	end
	saveToken += 1
	local token = saveToken
	task.delay(0.6, function()
		if token ~= saveToken then
			return
		end
		pcall(function()
			writefile(CONFIG_FILE, HttpService:JSONEncode(cfg))
		end)
	end)
end





local running = true
local tracked = {} 
local connections = {}
local initialScanDone = false
local renderWarned = false
local ui = nil


local activeSlider = nil
local dragging = false
local dragStartInput = nil
local dragStartPanel = nil

local api = {}





local function formatDistance(d)
	if d >= 1000 then
		return string.format("%.2fkm", d / 1000)
	end
	return string.format("%dm", math.floor(d + 0.5))
end

local function parseFishNameFromModel(modelName)
	local parsed = string.match(modelName, "^(.-)_%x+$")
	return parsed or modelName
end

local function getFishName(hb)
	local attr = hb:GetAttribute("FishName")
	if type(attr) == "string" and #attr > 0 then
		return attr
	end
	local model = hb.Parent
	if model then
		return parseFishNameFromModel(model.Name)
	end
	return nil
end

local function getRarity(hb, fishName)
	local model = hb.Parent
	local folder = model and model.Parent
	if folder and folder ~= Workspace and folder.Name ~= "roamingFish" and (folder:IsA("Folder") or folder:IsA("Model")) then
		return folder.Name
	end
	if fishName == TARGET_NAME then
		return RARITY_FALLBACK
	end
	return "Common"
end

local function isWantedName(name)
	if name == TARGET_NAME then
		return true
	end
	if cfg.includeRegular and name == REGULAR_NAME then
		return true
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

local function newTextDrawing(size, zindex)
	return makeDrawing("Text", {
		Text = "",
		Size = size,
		Font = FONT_UI,
		ZIndex = zindex,
		Center = true,
		Centered = true,
		Outline = true,
		Outlined = true,
		OutlineColor = Color3.new(0, 0, 0),
		OutlineOpacity = 1,
		Transparency = 1,
		Visible = false,
	})
end

local function newDrawingSet()
	local d = {}
	d.fill = makeDrawing("Square", { Filled = true, Thickness = 0, Transparency = 0.16, Visible = false, ZIndex = 4 })
	d.box = makeDrawing("Square", { Filled = false, Thickness = 2, Transparency = 1, Visible = false, ZIndex = 5 })
	d.tracer = makeDrawing("Line", { Thickness = 1.5, Transparency = 1, Visible = false, ZIndex = 3 })
	d.name = newTextDrawing(16, 7)
	d.dist = newTextDrawing(13, 7)
	d.arrow = makeDrawing("Triangle", { Filled = true, Thickness = 1, Transparency = 1, Visible = false, ZIndex = 6 })
	d.arrowText = newTextDrawing(14, 7)
	return d
end





local detectedHarpoon = { range = nil, tool = nil }

local function detectHarpoonRange()
	local shared = ReplicatedStorage:FindFirstChild("shared")
	local modules = shared and shared:FindFirstChild("modules")
	local library = modules and modules:FindFirstChild("library")
	local module = library and library:FindFirstChild("harpoonGuns")
	if not module then
		return nil, nil
	end
	local ok, guns = pcall(require, module)
	if not ok or type(guns) ~= "table" then
		return nil, nil
	end

	local bestRange, bestName, bestEquipped = nil, nil, false
	local function scan(container, equipped)
		if not container then
			return
		end
		for _, tool in ipairs(container:GetChildren()) do
			if tool:IsA("Tool") then
				local data = guns[tool.Name]
				if type(data) == "table" and type(data.Range) == "number" then
					local better = false
					if not bestRange then
						better = true
					elseif equipped and not bestEquipped then
						better = true
					elseif equipped == bestEquipped and data.Range > bestRange then
						better = true
					end
					if better then
						bestRange, bestName, bestEquipped = data.Range, tool.Name, equipped
					end
				end
			end
		end
	end

	scan(LocalPlayer.Character, true)
	scan(LocalPlayer:FindFirstChildOfClass("Backpack"), false)
	return bestRange, bestName
end

local function syncHarpoonRange(force, quiet)
	local range, toolName = detectHarpoonRange()
	if not range then
		detectedHarpoon.range = nil
		detectedHarpoon.tool = nil
		if ui and ui.refreshHarpoonRow then
			ui.refreshHarpoonRow()
		end
		if force and not quiet then
			print(string.format("[%s] No owned harpoon gun found (keeping %.0fm).", SCRIPT_NAME, cfg.rangeDist))
		end
		return false
	end

	local detectedChanged = detectedHarpoon.range ~= range or detectedHarpoon.tool ~= toolName
	detectedHarpoon.range = range
	detectedHarpoon.tool = toolName
	if ui and ui.refreshHarpoonRow then
		ui.refreshHarpoonRow()
	end

	if force or cfg.rangeAuto then
		local clamped = math.clamp(range, 20, 500)
		if cfg.rangeDist ~= clamped then
			cfg.rangeDist = clamped
			if ui and ui.setRangeDist then
				ui.setRangeDist(clamped)
			end
			saveConfig()
			print(string.format("[%s] Harpoon range set to %dm (%s).", SCRIPT_NAME, clamped, toolName))
		elseif detectedChanged then
			print(string.format("[%s] Harpoon detected: %s (range %dm).", SCRIPT_NAME, toolName, clamped))
		end
	end
	return true
end





local function hideEntry(e)
	local d = e.drawings
	if d then
		for _, obj in pairs(d) do
			if obj then
				obj.Visible = false
			end
		end
	end
	if e.highlight and e.highlight.Enabled then
		e.highlight.Enabled = false
	end
end

local function removeEntry(hb)
	local e = tracked[hb]
	if not e then
		return
	end
	tracked[hb] = nil
	if e.highlight then
		pcall(function()
			e.highlight:Destroy()
		end)
		e.highlight = nil
	end
	if e.drawings then
		for _, obj in pairs(e.drawings) do
			removeDrawing(obj)
		end
	end
end

local function createEntry(hb)
	local model = hb.Parent
	if not model then
		return nil
	end
	local fishName = getFishName(hb) or "?"
	local rarity = getRarity(hb, fishName)
	local isGrandpa = fishName == TARGET_NAME
	local e = {
		hitbox = hb,
		model = model,
		fishName = fishName,
		rarity = rarity,
		isGrandpa = isGrandpa,
		displayName = string.format("%s [%s]", fishName, rarity),
		shortName = isGrandpa and "Grandpa Crab" or fishName,
		drawings = newDrawingSet(),
		highlight = nil,
		dist = math.huge,
		pos = hb.Position,
	}
	tracked[hb] = e
	return e
end

local function alertSpawn(e)
	if not cfg.alert then
		return
	end
	local dist = e.dist
	local cam = Workspace.CurrentCamera
	if cam and e.hitbox and e.hitbox.Parent then
		dist = (e.hitbox.Position - cam.CFrame.Position).Magnitude
	end
	if dist == math.huge then
		dist = 0
	end
	local distText = formatDistance(dist)
	local msg = string.format("Spawned nearby  -  %s away", distText)
	print(string.format("[%s] Grandpa Horseshoe Crab spawned! Distance: %s", SCRIPT_NAME, distText))
	if ui and ui.toast then
		ui.toast("GRANDPA HORSESHOE CRAB", msg, grandpaColor)
	end
	task.spawn(function()
		pcall(function()
			StarterGui:SetCore("SendNotification", {
				Title = "Grandpa Horseshoe Crab",
				Text = msg,
				Duration = 6,
			})
		end)
	end)
end

local function refresh()
	if not running then
		return
	end
	local seen = {}
	local newGrandpas = {}

	local function consider(hb)
		if not hb or seen[hb] then
			return
		end
		if not hb:IsA("BasePart") or not hb.Parent or not hb:IsDescendantOf(Workspace) then
			return
		end
		local name = getFishName(hb)
		if not isWantedName(name) then
			return
		end
		seen[hb] = true
		if not tracked[hb] then
			local e = createEntry(hb)
			if e and e.isGrandpa and initialScanDone then
				newGrandpas[#newGrandpas + 1] = e
			end
		end
	end

	
	for _, inst in ipairs(CollectionService:GetTagged(HITBOX_TAG)) do
		consider(inst)
	end

	
	local active = Workspace:FindFirstChild("active")
	local roaming = active and active:FindFirstChild("roamingFish")
	if roaming then
		for _, rarityFolder in ipairs(roaming:GetChildren()) do
			for _, model in ipairs(rarityFolder:GetChildren()) do
				local hb = model:FindFirstChild("Hitbox")
				if hb and hb:IsA("BasePart") then
					consider(hb)
				end
			end
		end
	end

	
	for hb in pairs(tracked) do
		if not seen[hb] then
			removeEntry(hb)
		end
	end

	for _, e in ipairs(newGrandpas) do
		task.spawn(function()
			pcall(alertSpawn, e)
		end)
	end
end





local function ensureHighlight(e)
	if e.highlight and e.highlight.Parent then
		return e.highlight
	end
	if e.highlight then
		pcall(function()
			e.highlight:Destroy()
		end)
		e.highlight = nil
	end
	local model = e.model
	if not model or not model.Parent then
		return nil
	end
	local ok, hl = pcall(Instance.new, "Highlight")
	if not ok or not hl then
		return nil
	end
	hl.Name = "GrandpaCrabESP_Highlight"
	pcall(function()
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	end)
	pcall(function()
		hl.Adornee = model
	end)
	hl.FillTransparency = 0.62
	hl.OutlineTransparency = 0
	hl.Enabled = false
	local ok2 = pcall(function()
		hl.Parent = model
	end)
	if not ok2 then
		pcall(function()
			hl:Destroy()
		end)
		return nil
	end
	e.highlight = hl
	return hl
end

local function updateHighlight(e, show, color)
	if show and cfg.highlight and cfg.enabled then
		local hl = ensureHighlight(e)
		if hl then
			hl.FillColor = color
			hl.OutlineColor = color
			hl.Enabled = true
		end
	elseif e.highlight and e.highlight.Enabled then
		e.highlight.Enabled = false
	end
end





local function projectBox(cam, cf, size, vpX, vpY)
	local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
	local minX, minY = math.huge, math.huge
	local maxX, maxY = -math.huge, -math.huge
	for ix = -1, 1, 2 do
		for iy = -1, 1, 2 do
			for iz = -1, 1, 2 do
				local wp = cf:PointToWorldSpace(Vector3.new(ix * hx, iy * hy, iz * hz))
				local sp = cam:WorldToViewportPoint(wp)
				if sp.Z <= 0.05 then
					return nil
				end
				if sp.X < minX then
					minX = sp.X
				end
				if sp.Y < minY then
					minY = sp.Y
				end
				if sp.X > maxX then
					maxX = sp.X
				end
				if sp.Y > maxY then
					maxY = sp.Y
				end
			end
		end
	end
	local pad = 240
	minX = math.max(minX, -pad)
	minY = math.max(minY, -pad)
	maxX = math.min(maxX, vpX + pad)
	maxY = math.min(maxY, vpY + pad)
	return minX, minY, maxX, maxY
end

local function screenDirection(camCF, targetPos)
	local to = targetPos - camCF.Position
	local dx = to:Dot(camCF.RightVector)
	local dy = to:Dot(camCF.UpVector)
	local len = math.sqrt(dx * dx + dy * dy)
	if len < 1e-3 then
		local dz = to:Dot(camCF.LookVector)
		if dz < 0 then
			return 0, 1
		end
		return 0, -1
	end
	return dx / len, -dy / len
end

local function onRender()
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local vp = cam.ViewportSize
	local vpX, vpY = vp.X, vp.Y
	local camCF = cam.CFrame
	local camPos = camCF.Position

	
	for hb in pairs(tracked) do
		if not hb.Parent or not hb:IsDescendantOf(Workspace) then
			removeEntry(hb)
		end
	end

	
	local list = {}
	if cfg.enabled then
		for _, e in pairs(tracked) do
			local hb = e.hitbox
			local pos = hb.Position
			local dist = (pos - camPos).Magnitude
			if dist <= cfg.maxDist then
				e.dist = dist
				e.pos = pos
				list[#list + 1] = e
			end
		end
	end

	if cfg.nearestOnly and #list > 1 then
		table.sort(list, function(a, b)
			return a.dist < b.dist
		end)
		for i = #list, 2, -1 do
			list[i] = nil
		end
	end

	local activeSet = {}
	for i = 1, #list do
		activeSet[list[i]] = true
	end

	
	for _, e in pairs(tracked) do
		local show = activeSet[e] == true
		if not show then
			hideEntry(e)
		end
		local baseColor = e.isGrandpa and grandpaColor or REGULAR_COLOR
		local hlColor = (show and cfg.rangeTint and e.dist <= cfg.rangeDist) and RANGE_COLOR or baseColor
		updateHighlight(e, show, hlColor)
	end

	local screenCenter = Vector2.new(vpX * 0.5, vpY * 0.5)
	local tracerOrigin = Vector2.new(vpX * 0.5, vpY)

	for i = 1, #list do
		local e = list[i]
		local d = e.drawings
		if d and d.box then
			local hb = e.hitbox
			local pos = e.pos
			local dist = e.dist
			local inRange = cfg.rangeTint and dist <= cfg.rangeDist
			local color = inRange and RANGE_COLOR or (e.isGrandpa and grandpaColor or REGULAR_COLOR)

			local sp = cam:WorldToViewportPoint(pos)
			local minX, minY, maxX, maxY
			if sp.Z > 0 then
				minX, minY, maxX, maxY = projectBox(cam, hb.CFrame, hb.Size, vpX, vpY)
				if not minX then
					
					local fov = math.rad(cam.FieldOfView)
					local depth = math.max(sp.Z, 0.1)
					local scale = vpY / (2 * math.tan(fov * 0.5) * depth)
					local w = math.max(10, math.max(hb.Size.X, hb.Size.Z) * scale)
					local h = math.max(10, hb.Size.Y * scale)
					minX, minY, maxX, maxY = sp.X - w * 0.5, sp.Y - h * 0.5, sp.X + w * 0.5, sp.Y + h * 0.5
				end
			end

			local boxOk = false
			if minX then
				if maxX > 0 and minX < vpX and maxY > 0 and minY < vpY then
					local w, h = maxX - minX, maxY - minY
					if w < 8 then
						local c = (minX + maxX) * 0.5
						minX, maxX = c - 4, c + 4
					end
					if h < 8 then
						local c = (minY + maxY) * 0.5
						minY, maxY = c - 4, c + 4
					end
					boxOk = true
				end
			end

			if boxOk then
				local pos2 = Vector2.new(minX, minY)
				local size2 = Vector2.new(maxX - minX, maxY - minY)
				local cx = (minX + maxX) * 0.5

				
				d.box.Position = pos2
				d.box.Size = size2
				d.box.Color = color
				d.box.Thickness = inRange and 2.5 or 2
				d.box.Visible = cfg.box

				
				if cfg.fill and cfg.box then
					d.fill.Position = pos2
					d.fill.Size = size2
					d.fill.Color = color
					d.fill.Visible = true
				else
					d.fill.Visible = false
				end

				
				if cfg.name then
					local ts = cfg.textSize
					d.name.Text = e.displayName
					d.name.Size = ts
					d.name.Position = Vector2.new(cx, minY - 6 - ts * 0.62)
					d.name.Color = color
					d.name.Visible = true
				else
					d.name.Visible = false
				end

				
				if cfg.distance then
					local ds = math.max(11, cfg.textSize - 3)
					d.dist.Text = inRange and (formatDistance(dist) .. "  [IN RANGE]") or formatDistance(dist)
					d.dist.Size = ds
					d.dist.Position = Vector2.new(cx, maxY + 5 + ds * 0.62)
					d.dist.Color = color
					d.dist.Visible = true
				else
					d.dist.Visible = false
				end

				
				if cfg.tracer then
					d.tracer.From = tracerOrigin
					d.tracer.To = Vector2.new(cx, maxY)
					d.tracer.Color = color
					d.tracer.Visible = true
				else
					d.tracer.Visible = false
				end

				d.arrow.Visible = false
				d.arrowText.Visible = false
			else
				d.box.Visible = false
				d.fill.Visible = false
				d.name.Visible = false
				d.dist.Visible = false
				d.tracer.Visible = false

				
				if cfg.arrows then
					local nx, ny = screenDirection(camCF, pos)
					local rx, ry = vpX * 0.36, vpY * 0.36
					local ax = screenCenter.X + nx * rx
					local ay = screenCenter.Y + ny * ry
					local dir = Vector2.new(nx, ny)
					local perp = Vector2.new(-ny, nx)
					local base = Vector2.new(ax, ay)
					d.arrow.PointA = base + dir * 17
					d.arrow.PointB = base - dir * 9 + perp * 9
					d.arrow.PointC = base - dir * 9 - perp * 9
					d.arrow.Color = color
					d.arrow.Visible = true

					local label = e.shortName
					if inRange then
						label ..= "  [IN RANGE]"
					end
					d.arrowText.Text = label .. "\n" .. formatDistance(dist)
					d.arrowText.Size = math.max(11, cfg.textSize - 2)
					d.arrowText.Position = Vector2.new(ax + nx * 34, ay + ny * 34)
					d.arrowText.Color = color
					d.arrowText.Visible = true
				else
					d.arrow.Visible = false
					d.arrowText.Visible = false
				end
			end
		end
	end
end





local function updateStatus()
	local total, grandpas = 0, 0
	local nearest = math.huge
	local cam = Workspace.CurrentCamera
	local camPos = cam and cam.CFrame.Position or Vector3.zero

	for _, e in pairs(tracked) do
		total += 1
		if e.isGrandpa then
			grandpas += 1
		end
		local hb = e.hitbox
		if hb and hb.Parent then
			local dist = (hb.Position - camPos).Magnitude
			e.dist = dist
			if dist < nearest then
				nearest = dist
			end
		end
	end

	if ui and ui.status then
		local nearestText = nearest < math.huge and formatDistance(nearest) or "-"
		local stateText = cfg.enabled and "ON" or "OFF"
		ui.status(string.format("%s  |  Grandpa %d  |  Tracked %d  |  Nearest %s", stateText, grandpas, total, nearestText))
	end
end





local function buildUi()
	local parentGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 10)
	if not parentGui then
		return nil
	end

	local old = parentGui:FindFirstChild("GrandpaCrabESP_UI")
	if old then
		old:Destroy()
	end

	local screen = Instance.new("ScreenGui")
	screen.Name = "GrandpaCrabESP_UI"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.DisplayOrder = 9999
	screen.Parent = parentGui

	local function corner(parent, radius)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, radius)
		c.Parent = parent
		return c
	end

	local function stroke(parent, color, thickness, transparency)
		local s = Instance.new("UIStroke")
		s.Color = color
		s.Thickness = thickness or 1
		s.Transparency = transparency or 0
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = parent
		return s
	end

	local function label(parent, text, size, color, bold, align)
		local l = Instance.new("TextLabel")
		l.BackgroundTransparency = 1
		l.Text = text
		l.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
		l.TextSize = size
		l.TextColor3 = color
		l.TextXAlignment = align or Enum.TextXAlignment.Left
		l.TextYAlignment = Enum.TextYAlignment.Center
		l.Parent = parent
		return l
	end

	local cam = Workspace.CurrentCamera
	local vpX = cam and cam.ViewportSize.X or 1920

	
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.BackgroundColor3 = C_PANEL
	panel.BorderSizePixel = 0
	panel.Size = UDim2.fromOffset(304, 0)
	panel.AutomaticSize = Enum.AutomaticSize.Y
	panel.Position = UDim2.fromOffset(math.max(16, vpX - 304 - 20), 24)
	panel.Parent = screen
	corner(panel, 12)
	stroke(panel, C_ACCENT, 1, 0.55)

	local panelLayout = Instance.new("UIListLayout")
	panelLayout.FillDirection = Enum.FillDirection.Vertical
	panelLayout.SortOrder = Enum.SortOrder.LayoutOrder
	panelLayout.Padding = UDim.new(0, 0)
	panelLayout.Parent = panel

	
	local header = Instance.new("Frame")
	header.Name = "Header"
	header.LayoutOrder = 1
	header.Size = UDim2.new(1, 0, 0, 46)
	header.BackgroundTransparency = 1
	header.Parent = panel

	local accentBar = Instance.new("Frame")
	accentBar.Size = UDim2.fromOffset(4, 24)
	accentBar.Position = UDim2.fromOffset(12, 11)
	accentBar.BackgroundColor3 = C_ACCENT
	accentBar.BorderSizePixel = 0
	accentBar.Parent = header
	corner(accentBar, 2)

	local title = label(header, "GRANDPA CRAB ESP", 15, C_TEXT, true)
	title.Position = UDim2.fromOffset(24, 5)
	title.Size = UDim2.new(1, -70, 0, 19)

	local subtitle = label(header, "Fisch  -  roaming fish radar for harpoon fishing", 10, C_MUTED, false)
	subtitle.Position = UDim2.fromOffset(24, 23)
	subtitle.Size = UDim2.new(1, -40, 0, 16)

	local dragArea = Instance.new("Frame")
	dragArea.Name = "DragArea"
	dragArea.BackgroundTransparency = 1
	dragArea.Active = true
	dragArea.Size = UDim2.new(1, -44, 1, 0)
	dragArea.Parent = header

	local minBtn = Instance.new("TextButton")
	minBtn.Name = "Minimize"
	minBtn.Size = UDim2.fromOffset(24, 24)
	minBtn.Position = UDim2.new(1, -34, 0.5, -12)
	minBtn.BackgroundColor3 = C_ROW
	minBtn.BorderSizePixel = 0
	minBtn.AutoButtonColor = false
	minBtn.Text = "-"
	minBtn.Font = Enum.Font.GothamBold
	minBtn.TextSize = 16
	minBtn.TextColor3 = C_TEXT
	minBtn.Parent = header
	corner(minBtn, 8)

	
	local statusFrame = Instance.new("Frame")
	statusFrame.Name = "Status"
	statusFrame.LayoutOrder = 2
	statusFrame.Size = UDim2.new(1, 0, 0, 24)
	statusFrame.BackgroundColor3 = Color3.fromRGB(15, 18, 27)
	statusFrame.BorderSizePixel = 0
	statusFrame.Parent = panel

	local statusLabel = label(statusFrame, "", 11, C_MUTED, false, Enum.TextXAlignment.Center)
	statusLabel.Size = UDim2.new(1, -16, 1, 0)
	statusLabel.Position = UDim2.fromOffset(8, 0)
	statusLabel.TextTruncate = Enum.TextTruncate.AtEnd

	
	local content = Instance.new("Frame")
	content.Name = "Content"
	content.LayoutOrder = 3
	content.Size = UDim2.new(1, 0, 0, 0)
	content.AutomaticSize = Enum.AutomaticSize.Y
	content.BackgroundTransparency = 1
	content.Parent = panel

	local contentLayout = Instance.new("UIListLayout")
	contentLayout.FillDirection = Enum.FillDirection.Vertical
	contentLayout.SortOrder = Enum.SortOrder.LayoutOrder
	contentLayout.Padding = UDim.new(0, 2)
	contentLayout.Parent = content

	local contentPad = Instance.new("UIPadding")
	contentPad.PaddingTop = UDim.new(0, 4)
	contentPad.PaddingBottom = UDim.new(0, 8)
	contentPad.PaddingLeft = UDim.new(0, 12)
	contentPad.PaddingRight = UDim.new(0, 12)
	contentPad.Parent = content

	local order = 0
	local function nextOrder()
		order += 1
		return order
	end

	local toggles = {}
	local sliders = {}

	local function sectionHeader(text)
		local f = Instance.new("Frame")
		f.Size = UDim2.new(1, 0, 0, 22)
		f.BackgroundTransparency = 1
		f.LayoutOrder = nextOrder()
		f.Parent = content
		local l = label(f, text, 10, C_ACCENT, true)
		l.Size = UDim2.new(1, 0, 1, -2)
		l.TextYAlignment = Enum.TextYAlignment.Bottom
		return f
	end

	local function refreshToggle(key)
		local t = toggles[key]
		if not t then
			return
		end
		local on = cfg[key] and true or false
		t.switch.BackgroundColor3 = on and C_ACCENT or C_SWITCH_OFF
		t.knob.Position = on and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
		t.label.TextColor3 = on and C_TEXT or C_MUTED
	end

	local function createToggle(key, text, onChange)
		local row = Instance.new("Frame")
		row.Name = "Toggle_" .. key
		row.LayoutOrder = nextOrder()
		row.Size = UDim2.new(1, 0, 0, 26)
		row.BackgroundColor3 = C_ROW
		row.BorderSizePixel = 0
		row.Parent = content
		corner(row, 7)

		local lbl = label(row, text, 13, C_TEXT, false)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.Size = UDim2.new(1, -60, 1, 0)

		local switch = Instance.new("Frame")
		switch.Size = UDim2.fromOffset(38, 20)
		switch.Position = UDim2.new(1, -46, 0.5, -10)
		switch.BackgroundColor3 = C_SWITCH_OFF
		switch.BorderSizePixel = 0
		switch.Parent = row
		corner(switch, 10)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.fromOffset(16, 16)
		knob.Position = UDim2.new(0, 2, 0.5, -8)
		knob.BackgroundColor3 = C_KNOB
		knob.BorderSizePixel = 0
		knob.Parent = switch
		corner(knob, 8)

		local btn = Instance.new("TextButton")
		btn.BackgroundTransparency = 1
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.Size = UDim2.new(1, 0, 1, 0)
		btn.ZIndex = 2
		btn.Parent = row

		toggles[key] = { row = row, switch = switch, knob = knob, label = lbl }

		btn.MouseButton1Click:Connect(function()
			cfg[key] = not cfg[key]
			refreshToggle(key)
			saveConfig()
			if onChange then
				onChange(cfg[key])
			end
			updateStatus()
		end)

		refreshToggle(key)
		return row
	end

	local function refreshSlider(key)
		local s = sliders[key]
		if not s then
			return
		end
		local frac = (cfg[key] - s.min) / (s.max - s.min)
		s.fill.Size = UDim2.new(frac, 0, 1, 0)
		s.knob.Position = UDim2.new(frac, 0, 0.5, 0)
		s.value.Text = tostring(cfg[key]) .. s.suffix
	end

	local function createSlider(key, text, min, max, step, suffix, onChange)
		local row = Instance.new("Frame")
		row.Name = "Slider_" .. key
		row.LayoutOrder = nextOrder()
		row.Size = UDim2.new(1, 0, 0, 42)
		row.BackgroundColor3 = C_ROW
		row.BorderSizePixel = 0
		row.Parent = content
		corner(row, 7)

		local lbl = label(row, text, 13, C_TEXT, false)
		lbl.Position = UDim2.fromOffset(10, 3)
		lbl.Size = UDim2.new(0.62, 0, 0, 18)

		local val = label(row, "", 12, C_ACCENT, true, Enum.TextXAlignment.Right)
		val.Position = UDim2.new(1, -96, 0, 3)
		val.Size = UDim2.fromOffset(86, 18)

		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -20, 0, 5)
		track.Position = UDim2.new(0, 10, 0, 28)
		track.BackgroundColor3 = Color3.fromRGB(44, 49, 66)
		track.BorderSizePixel = 0
		track.Parent = row
		corner(track, 3)

		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = C_ACCENT
		fill.BorderSizePixel = 0
		fill.Parent = track
		corner(fill, 3)

		local knob = Instance.new("Frame")
		knob.Size = UDim2.fromOffset(12, 12)
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Position = UDim2.new(0, 0, 0.5, 0)
		knob.BackgroundColor3 = C_KNOB
		knob.BorderSizePixel = 0
		knob.ZIndex = 3
		knob.Parent = track
		corner(knob, 6)

		local btn = Instance.new("TextButton")
		btn.BackgroundTransparency = 1
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.Size = UDim2.new(1, 0, 1, 0)
		btn.ZIndex = 2
		btn.Parent = row

		sliders[key] = {
			min = min,
			max = max,
			step = step,
			suffix = suffix or "",
			fill = fill,
			knob = knob,
			value = val,
			row = row,
		}

		local function setFromX(x)
			local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
			local raw = min + rel * (max - min)
			local snapped = math.clamp(math.floor(raw / step + 0.5) * step, min, max)
			if cfg[key] ~= snapped then
				cfg[key] = snapped
				refreshSlider(key)
				if onChange then
					onChange(snapped)
				end
				saveConfig()
			end
		end

		btn.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				activeSlider = setFromX
				setFromX(input.Position.X)
			end
		end)

		refreshSlider(key)
		return row
	end

	local function createButtonRow(text, getValueText, onClick)
		local row = Instance.new("Frame")
		row.LayoutOrder = nextOrder()
		row.Size = UDim2.new(1, 0, 0, 26)
		row.BackgroundColor3 = C_ROW
		row.BorderSizePixel = 0
		row.Parent = content
		corner(row, 7)

		local lbl = label(row, text, 13, C_TEXT, false)
		lbl.Position = UDim2.fromOffset(10, 0)
		lbl.Size = UDim2.new(1, -110, 1, 0)

		local val = label(row, "", 12, C_ACCENT, true, Enum.TextXAlignment.Right)
		val.Position = UDim2.new(1, -104, 0, 0)
		val.Size = UDim2.fromOffset(94, 26)

		local btn = Instance.new("TextButton")
		btn.BackgroundTransparency = 1
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.Size = UDim2.new(1, 0, 1, 0)
		btn.ZIndex = 2
		btn.Parent = row

		local function refresh()
			val.Text = getValueText()
		end

		btn.MouseButton1Click:Connect(function()
			onClick()
			refresh()
			saveConfig()
		end)

		refresh()
		return refresh
	end

	
	sectionHeader("VISUALS")
	createToggle("enabled", "ESP enabled")
	createToggle("box", "Box")
	createToggle("fill", "Box fill")
	createToggle("name", "Name tag + rarity")
	createToggle("distance", "Distance")
	createToggle("tracer", "Tracer line")
	createToggle("highlight", "3D highlight (chams)")
	createToggle("arrows", "Off-screen arrows")
	createButtonRow("ESP color", function()
		return COLOR_PRESETS[cfg.colorIndex].name
	end, function()
		cfg.colorIndex = (cfg.colorIndex % #COLOR_PRESETS) + 1
		grandpaColor = COLOR_PRESETS[cfg.colorIndex].color
	end)
	createSlider("textSize", "Text size", 10, 28, 1, "px")

	sectionHeader("HARPOON RANGE")
	createToggle("rangeTint", "Turn green when in range")
	createSlider("rangeDist", "Harpoon range", 20, 500, 10, "m", function()
		cfg.rangeAuto = false
	end)
	local harpoonRowRefresh = createButtonRow("Use owned harpoon range", function()
		return detectedHarpoon.range and (tostring(detectedHarpoon.range) .. "m") or "--"
	end, function()
		cfg.rangeAuto = true
		syncHarpoonRange(true, false)
	end)

	sectionHeader("FILTERS")
	createSlider("maxDist", "Max distance", 100, 5000, 50, "m")
	createToggle("nearestOnly", "Nearest only")

	sectionHeader("TRACKING")
	createToggle("includeRegular", "Also track regular Horseshoe Crab", function()
		refresh()
	end)
	createToggle("alert", "Alert when Grandpa spawns")

	local footer = label(content, "RightShift: show / hide  |  Drag header to move", 10, C_MUTED, false, Enum.TextXAlignment.Center)
	footer.LayoutOrder = nextOrder()
	footer.Size = UDim2.new(1, 0, 0, 20)
	footer.TextYAlignment = Enum.TextYAlignment.Bottom

	
	local pill = Instance.new("TextButton")
	pill.Name = "Pill"
	pill.Size = UDim2.fromOffset(146, 30)
	pill.Position = UDim2.fromOffset(20, 24)
	pill.BackgroundColor3 = C_PANEL
	pill.BorderSizePixel = 0
	pill.AutoButtonColor = false
	pill.Text = "CRAB ESP  ON"
	pill.Font = Enum.Font.GothamBold
	pill.TextSize = 12
	pill.TextColor3 = C_ACCENT
	pill.Visible = false
	pill.Parent = screen
	corner(pill, 15)
	stroke(pill, C_ACCENT, 1, 0.5)

	
	local toast = Instance.new("Frame")
	toast.Name = "Toast"
	toast.Size = UDim2.fromOffset(390, 62)
	toast.Position = UDim2.new(0.5, -195, 0, -80)
	toast.BackgroundColor3 = Color3.fromRGB(17, 20, 30)
	toast.BorderSizePixel = 0
	toast.Visible = false
	toast.Parent = screen
	corner(toast, 12)
	local toastStroke = stroke(toast, C_ACCENT, 1.5, 0.1)

	local toastTitle = label(toast, "", 14, C_ACCENT, true, Enum.TextXAlignment.Center)
	toastTitle.Position = UDim2.fromOffset(0, 8)
	toastTitle.Size = UDim2.new(1, 0, 0, 20)

	local toastText = label(toast, "", 13, C_TEXT, false, Enum.TextXAlignment.Center)
	toastText.Position = UDim2.fromOffset(0, 31)
	toastText.Size = UDim2.new(1, 0, 0, 20)

	local toastToken = 0
	local function showToast(titleText, bodyText, color)
		toastToken += 1
		local token = toastToken
		toastTitle.Text = titleText
		toastTitle.TextColor3 = color
		toastStroke.Color = color
		toastText.Text = bodyText
		toast.Visible = true
		toast.Position = UDim2.new(0.5, -195, 0, -80)
		TweenService:Create(toast, TweenInfo.new(0.35, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, -195, 0, 18),
		}):Play()
		task.delay(5.5, function()
			if toastToken ~= token or not toast.Parent then
				return
			end
			local tw = TweenService:Create(toast, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.new(0.5, -195, 0, -80),
			})
			tw:Play()
			tw.Completed:Connect(function()
				if toastToken == token then
					toast.Visible = false
				end
			end)
		end)
	end

	
	local panelVisible = true
	local function setPanelVisible(v)
		panelVisible = v
		panel.Visible = v
		pill.Visible = not v
	end
	local function togglePanel()
		setPanelVisible(not panelVisible)
	end

	minBtn.MouseButton1Click:Connect(function()
		setPanelVisible(false)
	end)
	pill.MouseButton1Click:Connect(function()
		setPanelVisible(true)
	end)

	
	dragArea.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStartInput = input.Position
			dragStartPanel = Vector2.new(panel.Position.X.Offset, panel.Position.Y.Offset)
		end
	end)

	return {
		screen = screen,
		panel = panel,
		pill = pill,
		toast = showToast,
		togglePanel = togglePanel,
		setPanelVisible = setPanelVisible,
		refreshHarpoonRow = harpoonRowRefresh,
		setRangeDist = function(v)
			cfg.rangeDist = v
			refreshSlider("rangeDist")
		end,
		status = function(text)
			statusLabel.Text = text
			local state = cfg.enabled and "ON" or "OFF"
			pill.Text = "CRAB ESP  " .. state
			pill.TextColor3 = cfg.enabled and C_ACCENT or C_MUTED
		end,
	}
end





function api.Refresh()
	pcall(refresh)
end

function api.Unload()
	if not running then
		return
	end
	running = false
	for _, c in ipairs(connections) do
		pcall(function()
			c:Disconnect()
		end)
	end
	table.clear(connections)
	for hb in pairs(tracked) do
		removeEntry(hb)
	end
	table.clear(tracked)
	if ui and ui.screen then
		pcall(function()
			ui.screen:Destroy()
		end)
	end
	ui = nil
	if genv[SCRIPT_NAME] == api then
		genv[SCRIPT_NAME] = nil
	end
	print(string.format("[%s] Unloaded.", SCRIPT_NAME))
end

api.Config = cfg





if type(genv[SCRIPT_NAME]) == "table" and type(genv[SCRIPT_NAME].Unload) == "function" then
	pcall(genv[SCRIPT_NAME].Unload)
end
genv[SCRIPT_NAME] = api

loadConfig()
grandpaColor = COLOR_PRESETS[cfg.colorIndex].color

if not hasDrawing then
	warn(string.format("[%s] Drawing library not found - 2D overlays are skipped (3D highlight still works).", SCRIPT_NAME))
end

ui = buildUi()
updateStatus()
syncHarpoonRange(false, false)


connections[#connections + 1] = UserInputService.InputChanged:Connect(function(input)
	local isPointer = input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
	if not isPointer then
		return
	end
	if activeSlider then
		activeSlider(input.Position.X)
	end
	if dragging and ui and dragStartInput and dragStartPanel then
		local delta = input.Position - dragStartInput
		ui.panel.Position = UDim2.fromOffset(dragStartPanel.X + delta.X, dragStartPanel.Y + delta.Y)
	end
end)

connections[#connections + 1] = UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		activeSlider = nil
		dragging = false
	end
end)


connections[#connections + 1] = UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end
	if input.KeyCode == Enum.KeyCode.RightShift and ui then
		ui.togglePanel()
	end
end)


connections[#connections + 1] = CollectionService:GetInstanceAddedSignal(HITBOX_TAG):Connect(function()
	task.defer(function()
		if running then
			pcall(refresh)
		end
	end)
end)

connections[#connections + 1] = CollectionService:GetInstanceRemovedSignal(HITBOX_TAG):Connect(function()
	task.defer(function()
		if running then
			pcall(refresh)
		end
	end)
end)


connections[#connections + 1] = RunService.RenderStepped:Connect(function()
	if not running then
		return
	end
	local ok, err = pcall(onRender)
	if not ok and not renderWarned then
		renderWarned = true
		warn(string.format("[%s] render error: %s", SCRIPT_NAME, tostring(err)))
	end
end)


refresh()
initialScanDone = true

do
	local initialCount = 0
	for _, e in pairs(tracked) do
		if e.isGrandpa then
			initialCount += 1
		end
	end
	if initialCount > 0 and cfg.alert and ui and ui.toast then
		ui.toast(
			"GRANDPA HORSESHOE CRAB",
			string.format("%d already active nearby", initialCount),
			grandpaColor
		)
	end
end


task.spawn(function()
	while running do
		task.wait(0.75)
		if running then
			pcall(refresh)
		end
	end
end)

task.spawn(function()
	while running do
		task.wait(0.2)
		if running then
			pcall(updateStatus)
		end
	end
end)


task.spawn(function()
	while running do
		task.wait(1.5)
		if running then
			pcall(syncHarpoonRange, false, true)
		end
	end
end)

print(string.format("[%s] Loaded. RightShift toggles the menu. Tracking 'Grandpa Horseshoe Crab' roamers.", SCRIPT_NAME))
