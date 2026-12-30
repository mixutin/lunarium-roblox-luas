--[[
    Volt live diagnostic template.
    Usage:
      1. Copy to a temp file (outside the user's project).
      2. volt run --client <CLIENT_ID> <this file>
      3. Start-Sleep -Milliseconds 1200
      4. volt logs --client <CLIENT_ID> --tail 80 2>&1 | Select-String -Pattern '\[diag:TOKEN\]'
    Change TOKEN to a unique short string per run so old log lines do not match.
]]

local TOKEN = "TOKEN"
local PREFIX = "[diag:" .. TOKEN .. "]"
local genv = getgenv()

local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print(PREFIX, table.concat(parts, " "))
end

-- Clean any previous run of this diagnostic.
if genv.__voltDiagCleanup then
	pcall(genv.__voltDiagCleanup)
	genv.__voltDiagCleanup = nil
end

local drawings = {}
local instances = {}
local connections = {}

local function cleanup()
	for _, c in ipairs(connections) do
		pcall(function()
			c:Disconnect()
		end)
	end
	table.clear(connections)
	for _, obj in ipairs(drawings) do
		if not pcall(function()
			obj:Remove()
		end) then
			pcall(function()
				obj:Destroy()
			end)
		end
	end
	table.clear(drawings)
	for _, inst in ipairs(instances) do
		pcall(function()
			inst:Destroy()
		end)
	end
	table.clear(instances)
	log("cleaned up")
end
genv.__voltDiagCleanup = cleanup

-- Example: inspect a game module table safely.
local RS = game:GetService("ReplicatedStorage")
local module = RS:FindFirstChild("shared")
	and RS.shared:FindFirstChild("modules")
	and RS.shared.modules:FindFirstChild("library")
	and RS.shared.modules.library:FindFirstChild("harpoonGuns")
if module then
	local ok, data = pcall(require, module)
	log("require ok=", ok, "type=", typeof(data))
	if ok and type(data) == "table" then
		local names = {}
		for k in pairs(data) do
			names[#names + 1] = tostring(k)
		end
		table.sort(names)
		log("keys:", table.concat(names, ", "))
	end
else
	log("module not found")
end

-- Example: Drawing visibility/color test (Volt: Transparency 1 = opaque, 0 = invisible).
local function addDrawing(kind, props)
	local ok, obj = pcall(Drawing.new, kind)
	if not ok or not obj then
		log("Drawing.new failed:", kind)
		return nil
	end
	for k, v in pairs(props) do
		pcall(function()
			obj[k] = v
		end)
	end
	drawings[#drawings + 1] = obj
	return obj
end
addDrawing("Square", {
	Position = Vector2.new(80, 140),
	Size = Vector2.new(220, 60),
	Color = Color3.fromRGB(255, 60, 60),
	Filled = true,
	Thickness = 0,
	Transparency = 1,
	Visible = true,
	ZIndex = 999,
})
addDrawing("Text", {
	Text = "diag " .. TOKEN,
	Position = Vector2.new(310, 170),
	Size = 22,
	Color = Color3.fromRGB(255, 255, 0),
	Transparency = 1,
	Outline = true,
	Visible = true,
	ZIndex = 999,
})
log("drawings created:", #drawings)

-- Auto-clean after a few seconds.
task.delay(8, function()
	if genv.__voltDiagCleanup == cleanup then
		cleanup()
		genv.__voltDiagCleanup = nil
	end
end)
