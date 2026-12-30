local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[n2]", table.concat(parts, " "))
end
local cs = game:GetService("CollectionService")
local ws = workspace
local rs = game.ReplicatedStorage
local function attrs(inst)
	local o = {}
	for k, v in pairs(inst:GetAttributes()) do
		o[#o + 1] = tostring(k) .. "=" .. tostring(v)
	end
	table.sort(o)
	return table.concat(o, ",")
end
-- 1) tagged NorthFinalPuzzle
local tagged = cs:GetTagged("NorthFinalPuzzle")
log("NorthFinalPuzzle tagged:", #tagged)
for _, inst in ipairs(tagged) do
	log("inst", inst:GetFullName(), inst.ClassName, "attrs{" .. attrs(inst) .. "}")
	for _, c in ipairs(inst:GetChildren()) do
		log("  child", c.Name, c.ClassName, "attrs{" .. attrs(c) .. "}")
	end
	local shards = inst:FindFirstChild("Shards")
	if shards then
		for _, s in ipairs(shards:GetChildren()) do
			local handle = s:FindFirstChild("handle")
			local prompt = handle and handle:FindFirstChild("Prompt")
			local pos = handle and handle:IsA("BasePart") and handle.Position or nil
			log("  shard", s.Name, "handle=" .. tostring(handle ~= nil), "prompt=" .. tostring(prompt ~= nil), "pos=" .. tostring(pos), "enabled=" .. tostring(prompt and prompt.Enabled), "obj=" .. tostring(prompt and prompt.ObjectText), "act=" .. tostring(prompt and prompt.ActionText), "promptPos=" .. tostring(prompt and prompt.Parent and prompt.Parent.Position))
		end
	end
	for _, folderName in ipairs({ "Beacons", "Braziers" }) do
		local f = inst:FindFirstChild(folderName)
		if f then
			local names = {}
			for _, c in ipairs(f:GetChildren()) do
				names[#names + 1] = c.Name
			end
			log("  " .. folderName .. ":", table.concat(names, ","))
		end
	end
end
-- 2) Net remotes for NorthFinalPuzzle
local net = rs.packages.Net
local names = {}
for _, c in ipairs(net:GetChildren()) do
	if c.Name:lower():find("north") then
		names[#names + 1] = c.Name
	end
end
log("net north remotes:", table.concat(names, ","))
-- 3) prompts in workspace related to crystal/shard
local hits = 0
for _, d in ipairs(ws:GetDescendants()) do
	if d:IsA("ProximityPrompt") then
		local obj = tostring(d.ObjectText)
		local act = tostring(d.ActionText)
		local full = d:GetFullName():lower()
		local s = (obj .. " " .. act .. " " .. full):lower()
		if s:find("crystal") or s:find("shard") or s:find("north") or s:find("peak") then
			hits += 1
			if hits <= 25 then
				local root = d.Parent and d.Parent:IsA("BasePart") and d.Parent or d.Parent and d.Parent:FindFirstAncestorWhichIsA("Model")
				log("  prompt", d:GetFullName(), "obj=" .. obj, "act=" .. act, "enabled=" .. tostring(d.Enabled), "pos=" .. tostring(d.Parent and d.Parent:IsA("BasePart") and d.Parent.Position))
			end
		end
	end
end
log("prompt hits", hits)
-- 4) map Northern Summit top children
local map = ws.world and ws.world:FindFirstChild("map")
local north = map and map:FindFirstChild("Northern Summit")
if north then
	local list = {}
	for _, c in ipairs(north:GetChildren()) do
		if #list < 60 then
			list[#list + 1] = c.Name .. ":" .. c.ClassName
		end
	end
	log("Northern Summit children:", table.concat(list, ", "))
end
-- 5) zone "Northern Summit" part info
local zp = ws:FindFirstChild("zones") and ws.zones:FindFirstChild("player")
if zp then
	for _, z in ipairs(zp:GetChildren()) do
		if z.Name == "Northern Summit" or z.Name == "Glacial Grotto" then
			local cframe, size = z.CFrame, z.Size
			log("zone", z.Name, "pos=" .. tostring(z.Position), "size=" .. tostring(z.Size))
		end
	end
end
log("done")
