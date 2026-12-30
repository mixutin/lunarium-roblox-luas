local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[n3]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local client = rs.client
local init = client:FindFirstChild("initClient")
if init then
	local names = {}
	for _, c in ipairs(init:GetChildren()) do
		names[#names + 1] = c.Name
	end
	table.sort(names)
	log("initClient(" .. #names .. "):", table.concat(names, ", "))
end
local function walk(inst, prefix, filter, out, limit)
	for _, c in ipairs(inst:GetChildren()) do
		local p = prefix .. "." .. c.Name
		if c:IsA("Folder") or c:IsA("Configuration") then
			if (not filter) or c.Name:lower():find(filter) then
				out[#out + 1] = p .. "/"
			end
			if #out < limit then
				walk(c, p, filter, out, limit)
			end
		elseif (not filter) or c.Name:lower():find(filter) then
			if #out < limit then
				out[#out + 1] = p
			end
		end
	end
end
local comps = client:FindFirstChild("components")
if comps then
	for _, filter in ipairs({ "north", "crystal", "exped", "energy", "shard" }) do
		local out = {}
		walk(comps, "components", filter, out, 30)
		log("components filter '" .. filter .. "':", table.concat(out, ", "))
	end
	local tops = {}
	for _, c in ipairs(comps:GetChildren()) do
		tops[#tops + 1] = c.Name .. (c:IsA("Folder") and "/" or "")
	end
	log("components top:", table.concat(tops, ", "))
end
-- search Studio-level (all descendants of client) for scripts with NorthExp in name (none likely); list Quests folder for North
local quests = rs.shared.modules:FindFirstChild("Quests")
if quests then
	for _, f in ipairs(quests:GetDescendants()) do
		if f:IsA("ModuleScript") and (f.Name:lower():find("north") or f.Name:lower():find("expedition")) then
			log("quest script", f:GetFullName())
		end
	end
end
-- inspect crystal model in Northern Summit
local map = workspace.world and workspace.world:FindFirstChild("map")
local north = map and map:FindFirstChild("Northern Summit")
if north then
	for _, c in ipairs(north:GetChildren()) do
		if c.Name:find("%x%x%x%x%x%x%x%x") or c.Name:lower():find("crystal") then
			log("crystal model", c.Name, c.ClassName)
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("ProximityPrompt") or d:IsA("StringValue") or d:IsA("NumberValue") or d:IsA("BoolValue") or d:IsA("ObjectValue") then
					local v = d:IsA("ValueBase") and ("=" .. tostring(d.Value)) or ""
					log("   ", d:GetFullName():sub(#north:GetFullName() + 2), d.ClassName, v, "enabled=" .. tostring(d:IsA("ProximityPrompt") and d.Enabled))
				end
			end
			local attrs = {}
			for k, v in pairs(c:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
			log("   attrs:", table.concat(attrs, ","))
			local root = c:FindFirstChild("Root")
			if root then
				local ra = {}
				for k, v in pairs(root:GetAttributes()) do ra[#ra + 1] = tostring(k) .. "=" .. tostring(v) end
				log("   root attrs:", table.concat(ra, ","), "tags:")
				for _, tag in ipairs(game:GetService("CollectionService"):GetTags(root)) do
					log("     tag", tag)
				end
			end
		end
	end
	-- list every child name with "crystal" in Northern Summit descendants
	local found = {}
	for _, d in ipairs(north:GetDescendants()) do
		if d.Name:lower():find("crystal") and #found < 30 then
			found[#found + 1] = d:GetFullName():sub(#north:GetFullName() + 2) .. " [" .. d.ClassName .. "]"
		end
	end
	log("crystal-named:", table.concat(found, " | "))
end
-- player data: Cache keys related to north
local okL, lpd = pcall(require, rs.client.modules.legacyLocalPlayerData)
if okL and lpd then
	local data = lpd.fetch()
	if data then
		local cache = data:FindFirstChild("Cache")
		if cache then
			local keys = {}
			for _, c in ipairs(cache:GetChildren()) do
				if c.Name:lower():find("north") or c.Name:lower():find("shard") or c.Name:lower():find("crystal") or c.Name:lower():find("heaven") then
					keys[#keys + 1] = c.Name .. "=" .. tostring(c:IsA("ValueBase") and c.Value or "?")
				end
			end
			log("Cache north keys:", table.concat(keys, ", "))
		end
	end
end
log("done")
