local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[n6]", table.concat(parts, " "))
end
local ws = workspace
local w = ws:FindFirstChild("world")
local inter = w and w:FindFirstChild("interactables")
if inter then
	local names = {}
	for _, c in ipairs(inter:GetChildren()) do
		names[#names + 1] = c.Name .. ":" .. c.ClassName
	end
	log("interactables(" .. #names .. "):", table.concat(names, ", "))
	for _, c in ipairs(inter:GetChildren()) do
		if c.Name:lower():find("crystal") or c.Name:lower():find("heaven") or c.Name:lower():find("shard") then
			log("ITEM", c.Name, c.ClassName)
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					log("   prompt", d:GetFullName(), "obj=" .. tostring(d.ObjectText), "act=" .. tostring(d.ActionText), "enabled=" .. tostring(d.Enabled), "parentPos=" .. tostring(d.Parent and d.Parent:IsA("BasePart") and d.Parent.Position))
				elseif d:IsA("BasePart") and d.Name:lower():find("handle") then
					log("   part", d:GetFullName(), "pos=" .. tostring(d.Position))
				elseif d:IsA("StringValue") or d:IsA("NumberValue") or d:IsA("BoolValue") or d:IsA("ObjectValue") then
					log("   value", d:GetFullName():sub(#c:GetFullName() + 2), d.ClassName, tostring(d.Value))
				end
			end
			local attrs = {}
			for k, v in pairs(c:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
			log("   attrs:", table.concat(attrs, ","))
		end
	end
end
-- world npcs
local npcs = w and w:FindFirstChild("npcs")
if npcs then
	local names = {}
	for _, c in ipairs(npcs:GetChildren()) do
		if #names < 60 then names[#names + 1] = c.Name end
	end
	log("world.npcs:", table.concat(names, ", "))
end
-- FrozenFurnace NPCs
local map = w and w:FindFirstChild("map")
local north = map and map:FindFirstChild("Northern Summit")
if north then
	local ff = north:FindFirstChild("FrozenFurnace")
	local npcFolder = ff and ff:FindFirstChild("NPCs")
	if npcFolder then
		local names = {}
		for _, c in ipairs(npcFolder:GetChildren()) do names[#names + 1] = c.Name end
		log("FrozenFurnace NPCs:", table.concat(names, ", "))
	end
	for _, d in ipairs(ff:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			log("FF prompt", d:GetFullName():sub(#ff:GetFullName() + 2), "|", tostring(d.ObjectText), "|", tostring(d.ActionText), "| enabled=" .. tostring(d.Enabled))
		end
	end
	-- Rod displays inside FrozenFurnace / near peak
	for _, d in ipairs(north:GetDescendants()) do
		if d:IsA("Model") and d.Name:lower():find("rod") and d.Name ~= "RodBodyModel" then
			local p = d:FindFirstChildWhichIsA("ProximityPrompt", true)
			if p then
				log("north rod model", d:GetFullName():sub(#north:GetFullName() + 2), "|", tostring(p.ObjectText), "|", tostring(p.ActionText), "| enabled=" .. tostring(p.Enabled))
			end
		end
	end
end
-- north final puzzle attrs
local nfp = north and north:FindFirstChild("NorthFinalPuzzle")
if nfp then
	local attrs = {}
	for k, v in pairs(nfp:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
	log("NFP attrs:", table.concat(attrs, ","), "children:", #nfp:GetChildren())
	for _, c in ipairs(nfp:GetChildren()) do
		log("  ", c.Name, c.ClassName)
	end
	for _, d in ipairs(nfp:GetDescendants()) do
		if d:IsA("ProximityPrompt") and d.Name ~= "Prompt" then
			log("  other prompt", d:GetFullName():sub(#nfp:GetFullName() + 2), "|", tostring(d.ObjectText), "|", tostring(d.ActionText), "| enabled=" .. tostring(d.Enabled))
		end
	end
end
-- player data search for Energy Crystal and North puzzle
local lpd = require(game.ReplicatedStorage.client.modules.legacyLocalPlayerData)
local _, data = lpd.fetch()
if data then
	local hits = {}
	for _, d in ipairs(data:GetDescendants()) do
		local n = d:GetFullName():lower()
		if n:find("energy crystal") or n:find("northfinal") or n:find("shard") or n:find("heaven") then
			hits[#hits + 1] = d:GetFullName():sub(#data:GetFullName() + 2) .. " [" .. d.ClassName .. "]=" .. tostring(d:IsA("ValueBase") and d.Value or "")
		end
	end
	log("data hits:", #hits, table.concat(hits, " | "))
	-- also check inventory folder names
	local inv = data:FindFirstChild("Inventory") or data:FindFirstChild("Items")
	if inv then
		local keys = {}
		for _, c in ipairs(inv:GetChildren()) do
			if c.Name:lower():find("crystal") or c.Name:lower():find("shard") then
				keys[#keys + 1] = c.Name
			end
		end
		log("inventory crystal keys:", table.concat(keys, ", "))
	else
		local names = {}
		for _, c in ipairs(data:GetChildren()) do
			if #names < 30 then names[#names + 1] = c.Name end
		end
		log("data children:", table.concat(names, ", "))
	end
end
log("done")
