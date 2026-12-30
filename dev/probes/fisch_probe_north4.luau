local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[n4]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local ws = workspace
local function dump(inst, file)
	if not inst then
		log("missing", file)
		return
	end
	local ok, src = pcall(decompile, inst)
	if ok and type(src) == "string" then
		writefile("fisch_ref/" .. file, src)
		log("ok", file, #src)
	else
		log("fail", file, tostring(src))
	end
end
local comps = rs.client:FindFirstChild("components")
for _, n in ipairs({ "ItemSpawn", "ItemCollector", "ItemSubmit" }) do
	dump(comps:FindFirstChild(n), n .. ".lua")
end
local init = rs.client:FindFirstChild("initClient")
for _, n in ipairs({ "ItemSpawn", "ItemCollector", "ItemSubmit" }) do
	dump(init:FindFirstChild(n), n .. "_init.lua")
end
-- find Shards anywhere
local function findNamed(root, name, out, limit)
	for _, d in ipairs(root:GetDescendants()) do
		if d.Name == name then
			out[#out + 1] = d:GetFullName()
			if #out >= limit then return end
		end
	end
end
local out = {}
findNamed(ws, "Shards", out, 10)
log("workspace Shards:", table.concat(out, " | "))
out = {}
findNamed(rs, "Shards", out, 10)
log("RS Shards:", table.concat(out, " | "))
-- world attributes
local worldFolder = ws:FindFirstChild("world")
if worldFolder then
	local attrs = {}
	for k, v in pairs(worldFolder:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
	log("world attrs:", table.concat(attrs, ", "))
	local names = {}
	for _, c in ipairs(worldFolder:GetChildren()) do
		if #names < 50 then names[#names + 1] = c.Name .. ":" .. c.ClassName end
	end
	log("world children:", table.concat(names, ", "))
end
-- AvalancheSpots
local map = ws.world and ws.world:FindFirstChild("map")
local north = map and map:FindFirstChild("Northern Summit")
if north then
	local av = north:FindFirstChild("AvalancheSpots")
	if av then
		log("AvalancheSpots #", #av:GetChildren())
		for _, c in ipairs(av:GetChildren()) do
			local parts = {}
			for k, v in pairs(c:GetAttributes()) do parts[#parts + 1] = tostring(k) .. "=" .. tostring(v) end
			log("  spot", c.Name, c.ClassName, "attrs{" .. table.concat(parts, ",") .. "}")
		end
	end
	local ice = north:FindFirstChild("Ice")
	if ice then log("Ice children:", #ice:GetChildren(), (function() local n = {} for _, c in ipairs(ice:GetChildren()) do if #n < 15 then n[#n + 1] = c.Name .. ":" .. c.ClassName end end return table.concat(n, ", ") end)()) end
	-- search all children in Northern Summit with attributes RequiredEvent or ItemName
	local items = {}
	for _, d in ipairs(north:GetDescendants()) do
		local nm = d:IsA("Model") and d:GetAttribute("ItemName")
		if nm then
			items[#items + 1] = d.Name .. " (" .. tostring(nm) .. " req=" .. tostring(d:GetAttribute("RequiredEvent")) .. ")"
		end
	end
	log("ItemName models:", #items, table.concat(items, " | "))
end
-- docs: search ReplicatedStorage.shared for "Avalanche"? skip
-- check world state attributes for weather/event
log("done")
