local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[nkp]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local bp = LP:FindFirstChild("Backpack")
local nukes = {}
if bp then
	for _, c in ipairs(bp:GetChildren()) do
		if c:IsA("Tool") and c.Name:lower():find("nuke") then nukes[#nukes + 1] = c.Name end
	end
end
log("backpack nuke tools:", table.concat(nukes, ", "))
for _, c in ipairs(LP.Character and LP.Character:GetChildren() or {}) do
	if c:IsA("Tool") and c.Name:lower():find("nuke") then log("char nuke tool:", c.Name) end
end
local pg = LP:FindFirstChild("PlayerGui")
log("PlayerGui.NukeMinigame:", tostring(pg and pg:FindFirstChild("NukeMinigame")))
local ev = RS:FindFirstChild("events")
local evn = {}
for _, c in ipairs(ev:GetChildren()) do
	if c.Name:lower():find("nuke") then evn[#evn + 1] = c.Name .. ":" .. c.ClassName end
end
log("events nuke:", table.concat(evn, ", "))
local wa = {}
for k, v in pairs(workspace:GetAttributes()) do
	if tostring(k):lower():find("nuke") then wa[#wa + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 40) end
end
log("ws nuke attrs:", table.concat(wa, " | "))
local net = RS.packages.Net
local netn = {}
for _, c in ipairs(net:GetChildren()) do
	if c.Name:lower():find("nuke") then netn[#netn + 1] = c.Name .. ":" .. c.ClassName:gsub("RemoteEvent", "RE") end
end
log("net nuke remotes:", table.concat(netn, ", "):sub(1, 400))
local okI, items = pcall(function() return require(RS.shared.modules.library.items) end)
if okI and type(items) == "table" then
	local found = {}
	local function scan(t, depth, path)
		if depth > 2 or type(t) ~= "table" then return end
		for k, v in pairs(t) do
			local ks = tostring(k)
			if ks:lower():find("nuke") then
				found[#found + 1] = path .. "." .. ks
			elseif type(v) == "table" and depth < 1 then
				scan(v, depth + 1, path .. "." .. ks)
			end
		end
	end
	scan(items, 0, "items")
	log("items nuke entries:", table.concat(found, ", "):sub(1, 400))
end
-- resources/NukeMinigame template?
local res = RS:FindFirstChild("client")
if res then
	local ok, found = pcall(function()
		local t = {}
		for _, d in ipairs(res:GetDescendants()) do
			if d.Name == "NukeMinigame" then t[#t + 1] = d:GetFullName() .. ":" .. d.ClassName end
		end
		return t
	end)
	log("NukeMinigame templates:", tostring(ok and table.concat(found, " | "):sub(1, 300) or found))
end
