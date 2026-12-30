local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pz2]", table.concat(parts, " "))
end
local lp = game.Players.LocalPlayer
local ws = workspace
local rs = game.ReplicatedStorage
local zones = ws:FindFirstChild("zones")
if zones then
	for _, c in ipairs(zones:GetChildren()) do
		log("zones child", c.Name, c.ClassName, #c:GetChildren())
	end
	if zones:FindFirstChild("player") then
		local keys = {}
		local vkeys = {}
		local groups = {}
		local count = 0
		for _, z in ipairs(zones.player:GetChildren()) do
			count += 1
			for k, v in pairs(z:GetAttributes()) do
				keys[k] = (keys[k] or 0) + 1
			end
			for _, v in ipairs(z:GetChildren()) do
				if v:IsA("ValueBase") then
					vkeys[v.Name] = (vkeys[v.Name] or 0) + 1
				end
			end
			local g = z:GetAttribute("ZoneGroup")
			if type(g) == "string" then
				groups[g] = (groups[g] or 0) + 1
			end
		end
		log("zone count", count)
		local ak = {}
		for k, n in pairs(keys) do
			ak[#ak + 1] = k .. ":" .. n
		end
		table.sort(ak)
		log("attr keys:", table.concat(ak, ", "))
		local vk = {}
		for k, n in pairs(vkeys) do
			vk[#vk + 1] = k .. ":" .. n
		end
		table.sort(vk)
		log("value keys:", table.concat(vk, ", "))
		local gk = {}
		for k, n in pairs(groups) do
			gk[#gk + 1] = k .. ":" .. n
		end
		table.sort(gk)
		log("groups:", table.concat(gk, ", "))
	end
end
-- ZonesExplored
local ze = lp:FindFirstChild("ZonesExplored")
if ze then
	log("ZE class", ze.ClassName, "children", #ze:GetChildren(), "attrs", #ze:GetAttributes())
	local parts = {}
	for k, v in pairs(ze:GetAttributes()) do
		parts[#parts + 1] = k .. "=" .. tostring(v)
	end
	log("ZE attrs", table.concat(parts, ", "))
	local cn = {}
	for _, c in ipairs(ze:GetChildren()) do
		cn[#cn + 1] = c.Name .. ":" .. c.ClassName
	end
	log("ZE children", table.concat(cn, ", "))
end
-- character attributes (maybe zone-level related)
local char = lp.Character
if char then
	local attrs = {}
	for k, v in pairs(char:GetAttributes()) do
		attrs[#attrs + 1] = k .. "=" .. tostring(v)
	end
	log("char attrs", table.concat(attrs, ", "))
end
-- search workspace for level gates / zone barriers
local found = 0
for _, d in ipairs(ws:GetDescendants()) do
	if found > 40 then
		break
	end
	if d:IsA("StringValue") or d:IsA("NumberValue") or d:IsA("IntValue") or d:IsA("BoolValue") then
		local n = d.Name:lower()
		if n:find("level") or n:find("unlock") or n:find("zone") or n:find("require") then
			found += 1
			log("val", d:GetFullName(), d.ClassName, "=", tostring(d.Value))
		end
	end
end
-- RemoteFunction info
local net = require(rs.packages.Net)
local okRF, rf = pcall(function()
	return net:RemoteFunction("RequestTeleportCFrame")
end)
log("RequestTeleportCFrame", tostring(okRF), tostring(rf), rf and rf.ClassName or "")
log("done2")
