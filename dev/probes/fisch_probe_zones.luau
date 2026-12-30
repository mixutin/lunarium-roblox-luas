local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pz]", table.concat(parts, " "))
end
local lp = game.Players.LocalPlayer
local ws = workspace
local rs = game.ReplicatedStorage

local function dumpAttrs(inst)
	local out = {}
	for k, v in pairs(inst:GetAttributes()) do
		out[#out + 1] = k .. "=" .. tostring(v)
	end
	table.sort(out)
	return table.concat(out, ",")
end

local zones = ws:FindFirstChild("zones")
log("zones", tostring(zones and zones:GetChildren() and #zones:GetChildren()))
if zones then
	for _, c in ipairs(zones:GetChildren()) do
		log("  zones child", c.Name, c.ClassName)
	end
	if zones:FindFirstChild("player") then
		local n = 0
		for _, z in ipairs(zones.player:GetChildren()) do
			n += 1
			local vals = {}
			for _, v in ipairs(z:GetChildren()) do
				if v:IsA("ValueBase") then
					vals[#vals + 1] = v.Name .. "=" .. tostring(v.Value)
				end
			end
			log(string.format("  zone[%d] %s (%s) attrs={%s} vals={%s}", n, z.Name, z.ClassName, dumpAttrs(z), table.concat(vals, ",")))
		end
	end
end

log("RS top-level zone-ish:")
for _, c in ipairs(rs:GetChildren()) do
	if c.Name:find("Ocean") or c.Name:find("zone") or c.Name:find("Zone") then
		local vals = {}
		for _, v in ipairs(c:GetChildren()) do
			if v:IsA("ValueBase") then
				vals[#vals + 1] = v.Name .. "=" .. tostring(v.Value)
			end
		end
		log(string.format("  rz %s (%s) attrs={%s} vals={%s}", c.Name, c.ClassName, dumpAttrs(c), table.concat(vals, ",")))
	end
end

local ze = lp:FindFirstChild("ZonesExplored")
log("ZonesExplored", tostring(ze), ze and ze.ClassName or "")
if ze then
	for k, v in pairs(ze:GetAttributes()) do
		log("  ZE attr", k, tostring(v))
	end
	if ze:IsA("Folder") then
		local names = {}
		for _, c in ipairs(ze:GetChildren()) do
			names[#names + 1] = c.Name .. ":" .. c.ClassName .. "=" .. tostring(c:IsA("ValueBase") and c.Value or "?")
		end
		log("  ZE children", #names, table.concat(names, " "))
	elseif ze:IsA("ValueBase") then
		log("  ZE value", tostring(ze.Value))
	end
end
log("LP attrs:")
for k, v in pairs(lp:GetAttributes()) do
	local ok, s = pcall(tostring, v)
	log("  lpattr", k, ok and s or "?")
end
local char = lp.Character
if char then
	local z = char:FindFirstChild("zone")
	log("char.zone", tostring(z), z and z.ClassName or "")
	if z and z:IsA("ObjectValue") then
		log("char.zone.Value", tostring(z.Value), z.Value and z.Value:GetFullName() or "")
	end
	local names = {}
	for _, c in ipairs(char:GetChildren()) do
		names[#names + 1] = c.Name .. ":" .. c.ClassName
	end
	log("char children", table.concat(names, " "))
end
-- look for teleport zone list UI / zone data in RS
local function search(root, depth, pat)
	if depth > 4 then
		return
	end
	for _, c in ipairs(root:GetChildren()) do
		if c.Name:lower():find(pat) then
			log("match", c:GetFullName(), c.ClassName)
		end
		if c.ClassName ~= "ModuleScript" or c.Name:lower():find("zone") then
			search(c, depth + 1, pat)
		end
	end
end
for _, top in ipairs({ rs:FindFirstChild("shared"), rs:FindFirstChild("client"), rs:FindFirstChild("world") }) do
	if top then
		search(top, 0, "zone")
	end
end
log("done")
