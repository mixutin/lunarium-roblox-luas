local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf2]", table.concat(parts, " "))
end
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local rem = RS:FindFirstChild("Remotes")
if rem then
	local t = {}
	for _, c in ipairs(rem:GetChildren()) do
		local extra = ""
		if not (c:IsA("RemoteEvent") or c:IsA("RemoteFunction") or c:IsA("UnreliableRemoteEvent")) then extra = "[" .. c.ClassName .. "]" end
		t[#t + 1] = c.Name .. extra
	end
	log("Remotes(" .. #t .. "): " .. table.concat(t, ", "):sub(1, 1400))
end
local shared = RS:FindFirstChild("Shared")
if shared then
	local function walk(inst, depth, path)
		if depth > 2 then return end
		for _, c in ipairs(inst:GetChildren()) do
			if c:IsA("ModuleScript") then
				log("shared " .. path .. c.Name)
			elseif c:IsA("Folder") then
				walk(c, depth + 1, path .. c.Name .. ".")
			end
		end
	end
	walk(shared, 0, "")
end
local pk = RS:FindFirstChild("Packages")
if pk then
	local t = {}
	for _, c in ipairs(pk:GetChildren()) do t[#t + 1] = c.Name end
	log("Packages: " .. table.concat(t, ", "):sub(1, 600))
end
-- player values
local lps = LP:FindFirstChild("leaderstats")
if lps then
	local t = {}
	for _, c in ipairs(lps:GetChildren()) do t[#t + 1] = c.Name .. "=" .. tostring(c.Value) end
	log("leaderstats: " .. table.concat(t, ", "))
end
local attr = {}
for k, v in pairs(LP:GetAttributes()) do attr[#attr + 1] = tostring(k) .. "=" .. tostring(v) end
log("LP attrs: " .. table.concat(attr, ", "):sub(1, 600))
-- HUD
local pg = LP:FindFirstChild("PlayerGui")
local hud = pg and pg:FindFirstChild("KnifeHud")
if hud then
	local labels = {}
	for _, d in ipairs(hud:GetDescendants()) do
		if d:IsA("TextLabel") and d.Visible and d.Text ~= "" and #labels < 40 then
			labels[#labels + 1] = d.Name .. "=" .. string.format("%q", tostring(d.Text):sub(1, 40))
		end
	end
	log("HUD labels: " .. table.concat(labels, " | "):sub(1, 1000))
	local kids = {}
	for _, c in ipairs(hud:GetChildren()) do kids[#kids + 1] = c.Name .. "[" .. c.ClassName:sub(1, 6) .. "]" end
	log("HUD children: " .. table.concat(kids, ", "):sub(1, 600))
end
local at = pg and pg:FindFirstChild("AutoThrow")
if at then
	local kids = {}
	for _, c in ipairs(at:GetChildren()) do kids[#kids + 1] = c.Name .. "[" .. c.ClassName:sub(1, 6) .. "]" end
	log("AutoThrow children: " .. table.concat(kids, ", "):sub(1, 400))
end
-- animals
local field = workspace:FindFirstChild("KnifeFieldAnimals")
if field then
	local kids = {}
	local n = 0
	for _, c in ipairs(field:GetChildren()) do
		n += 1
		if #kids < 15 then kids[#kids + 1] = c.Name .. "[" .. c.ClassName:sub(1, 6) .. "]" end
	end
	log("KnifeFieldAnimals(" .. n .. "): " .. table.concat(kids, ", "))
end
-- workspace structures
for _, name in ipairs({ "PenMarkers", "TreadmillPreload", "KnifeViews", "_KnifeShopDisplay", "Events" }) do
	local o = workspace:FindFirstChild(name)
	if o then
		local kids = {}
		for _, c in ipairs(o:GetChildren()) do
			if #kids < 20 then kids[#kids + 1] = c.Name .. "[" .. c.ClassName:sub(1, 6) .. "]" end
		end
		log(name .. "(" .. #o:GetChildren() .. "): " .. table.concat(kids, ", "):sub(1, 450))
	end
end
-- char
local char = LP.Character
if char then
	local t = {}
	for k, v in pairs(char:GetAttributes()) do t[#t + 1] = tostring(k) .. "=" .. tostring(v) end
	log("char attrs: " .. table.concat(t, ", "):sub(1, 400))
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then log("humanoid hp=", hum.Health, "walk=", hum.WalkSpeed, "jump=", hum.JumpPower) end
end
