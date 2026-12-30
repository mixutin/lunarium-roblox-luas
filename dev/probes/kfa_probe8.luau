local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf8]", table.concat(parts, " "))
end
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local kids = {}
for _, c in ipairs(LP:GetChildren()) do kids[#kids + 1] = c.Name .. "[" .. c.ClassName:sub(1, 7) .. "]" end
table.sort(kids)
log("LP children: " .. table.concat(kids, ", "):sub(1, 900))
local cc = require(RS.Shared.Game.ContentConfig)
for _, folderName in ipairs({ "PetInventory", "EggInventory" }) do
	local f = LP:FindFirstChild(folderName)
	if f then
		local n = 0
		local shown = 0
		for _, c in ipairs(f:GetChildren()) do
			n += 1
			if shown < 14 then
				shown += 1
				local attrs = {}
				for k, v in pairs(c:GetAttributes()) do attrs[#attrs + 1] = k .. "=" .. tostring(v):sub(1, 30) end
				table.sort(attrs)
				local val = c:IsA("StringValue") and c.Value or ""
				log(folderName .. "[" .. n .. "] " .. c.Name .. " val=" .. tostring(val) .. " attrs: " .. table.concat(attrs, ", "):sub(1, 320))
			end
		end
		log(folderName .. " total=" .. n)
	else
		log(folderName .. " missing")
	end
end
-- client data helpers
local okD, data = pcall(function() return require(RS.Shared.Game.Data) end)
log("Data module ok=", okD)
if okD and type(data) == "table" then
	for _, side in ipairs({ "client", "server" }) do
		local t = data[side]
		if type(t) == "table" then
			local keys = {}
			for k, v in pairs(t) do keys[#keys + 1] = tostring(k) .. ":" .. type(v) end
			table.sort(keys)
			log("Data." .. side .. " keys: " .. table.concat(keys, ", "):sub(1, 500))
		end
	end
	if type(data.client) == "table" and type(data.client.coins) == "function" then
		local okC, coins = pcall(data.client.coins)
		log("coins ok=", okC, "value=", tostring(coins), "type=", type(coins))
		if type(coins) == "table" or type(coins) == "userdata" then
			local okV, v = pcall(function() return coins.Value end)
			log("  coins.Value=", tostring(v))
		end
	end
end
-- bases
local map = workspace:FindFirstChild("Map")
local bases = map and map:FindFirstChild("Bases")
if bases then
	log("Bases count=" .. #bases:GetChildren())
	for _, b in ipairs(bases:GetChildren()) do
		if b:GetAttribute("OwnerUserId") == LP.UserId then
			local attrs = {}
			for k, v in pairs(b:GetAttributes()) do attrs[#attrs + 1] = k .. "=" .. tostring(v):sub(1, 30) end
			table.sort(attrs)
			log("My base " .. b.Name .. " attrs: " .. table.concat(attrs, ", "):sub(1, 500))
			local sub = {}
			for _, ch in ipairs(b:GetChildren()) do sub[#sub + 1] = ch.Name .. "[" .. ch.ClassName:sub(1, 6) .. "]" end
			log("  base children: " .. table.concat(sub, ", "):sub(1, 450))
		end
	end
end
-- nearby prompts
local prompts = {}
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("ProximityPrompt") and d.Enabled then
		local pos = ""
		local p = d.Parent
		if p and p:IsA("BasePart") then pos = string.format("(%.0f,%.0f,%.0f)", p.Position.X, p.Position.Y, p.Position.Z) end
		prompts[#prompts + 1] = string.format("%q/%q at %s parent=%s", tostring(d.ActionText), tostring(d.ObjectText), pos, tostring(p and p:GetFullName() or "?"):sub(1, 70))
	end
end
log("enabled prompts(" .. #prompts .. "): " .. table.concat(prompts, " || "):sub(1, 1100))
