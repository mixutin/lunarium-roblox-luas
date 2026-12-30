local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fga]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local lib = require(RS.shared.modules.library)
local zones = lib.zones
log("lib keys:", (function() local t = {} for k in pairs(lib) do t[#t + 1] = tostring(k) end table.sort(t) return table.concat(t, ", ") end)())
local function containsName(t, target, depth)
	if depth > 4 or type(t) ~= "table" then return false end
	for k, v in pairs(t) do
		if v == target or k == target then return true end
		if type(v) == "table" and containsName(v, target, depth + 1) then return true end
	end
	return false
end
local hits = {}
for name, z in pairs(zones) do
	if type(z) == "table" and (containsName(z, "Meg's Fang", 0) or containsName(z, "Meg's Spine", 0)) then
		hits[#hits + 1] = name
	end
end
table.sort(hits)
log("zones containing Meg's Fang/Spine:", table.concat(hits, ", "))
for _, name in ipairs(hits) do
	local z = zones[name]
	local parts = {}
	for k, v in pairs(z) do
		if type(v) ~= "table" then parts[#parts + 1] = tostring(k) .. "=" .. tostring(v) else parts[#parts + 1] = tostring(k) .. "={tbl}" end
	end
	log("  zone " .. name .. ": " .. table.concat(parts, ", "):sub(1, 260))
end
-- which zones mention Ancient Isle or oceans?
local ocean = {}
for name, z in pairs(zones) do
	local ns = tostring(name):lower()
	if ns:find("ancient") or ns:find("ocean") then ocean[#ocean + 1] = name end
end
table.sort(ocean)
log("ancient/ocean zone names: " .. table.concat(ocean, ", "):sub(1, 900))
-- workspace zones with ancient names
local zp = workspace:FindFirstChild("zones") and workspace.zones:FindFirstChild("player")
if zp then
	for _, c in ipairs(zp:GetChildren()) do
		local n = c.Name:lower()
		if n:find("ancient") or n:find("ocean") then
			local pos = c:IsA("BasePart") and string.format(" (%.0f,%.0f,%.0f) size=(%.0f,%.0f,%.0f)", c.Position.X, c.Position.Y, c.Position.Z, c.Size.X, c.Size.Y, c.Size.Z) or ""
			log("  player zone " .. c.Name .. " [" .. c.ClassName .. "]" .. pos)
		end
	end
end
