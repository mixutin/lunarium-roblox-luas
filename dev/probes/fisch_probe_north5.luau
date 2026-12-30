local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[n5]", table.concat(parts, " "))
end
local ws = workspace
local map = ws.world and ws.world:FindFirstChild("map")
local north = map and map:FindFirstChild("Northern Summit")
local function listKids(inst, label, limit)
	if not inst then
		log(label, "missing")
		return
	end
	local n = {}
	local count = 0
	for _, c in ipairs(inst:GetChildren()) do
		count += 1
		if count <= (limit or 40) then
			n[#n + 1] = c.Name .. ":" .. c.ClassName
		end
	end
	log(label, "count=" .. count, table.concat(n, ", "))
end
if north then
	listKids(north, "North children", 40)
	local puzzles = north:FindFirstChild("Puzzles")
	if puzzles then
		listKids(puzzles, "Puzzles", 20)
		for _, p in ipairs(puzzles:GetChildren()) do
			listKids(p, "Puzzle/" .. p.Name, 15)
		end
	end
	listKids(north:FindFirstChild("NorthernExit"), "NorthernExit", 20)
	listKids(north:FindFirstChild("NorthernEntrance"), "NorthernEntrance", 20)
	listKids(north:FindFirstChild("FrozenFurnace"), "FrozenFurnace", 20)
	local found = {}
	for _, d in ipairs(north:GetDescendants()) do
		local n = d.Name:lower()
		if (n:find("beacon") or n:find("brazier") or n:find("storm") or n:find("shard") or n:find("northfinal") or n:find("finalpuzzle")) and #found < 30 then
			found[#found + 1] = d:GetFullName():sub(#north:GetFullName() + 2) .. " [" .. d.ClassName .. "]"
		end
	end
	log("north matches:", #found, table.concat(found, " | "))
end
-- check other map folders for a model with tag or name similar
for _, name in ipairs({ "Heaven", "Glacial Grotto", "Northern Summit" }) do
	local m = map and map:FindFirstChild(name)
	if m then
		listKids(m, "map." .. name, 25)
	end
end
-- search Workspace for any ProximityPrompt with "Crystal" in ObjectText/ActionText and enabled status
local pr = {}
for _, d in ipairs(ws:GetDescendants()) do
	if d:IsA("ProximityPrompt") then
		local s = (tostring(d.ObjectText) .. " " .. tostring(d.ActionText)):lower()
		if s:find("crystal") or s:find("heaven") or s:find("shard") then
			pr[#pr + 1] = d:GetFullName() .. " | " .. tostring(d.ObjectText) .. " / " .. tostring(d.ActionText) .. " | enabled=" .. tostring(d.Enabled)
		end
	end
end
log("crystal prompts:", #pr, table.concat(pr, " || "))
-- server time / avalanche / weather
log("avalanche attr", tostring(ws:GetAttribute("Avalanche")))
local w = ws:FindFirstChild("world")
local weather = w and w:FindFirstChild("weather")
if weather then
	local a = {}
	for k, v in pairs(weather:GetAttributes()) do a[#a + 1] = tostring(k) .. "=" .. tostring(v) end
	log("weather attrs:", table.concat(a, ","))
	for _, c in ipairs(weather:GetChildren()) do
		if c:IsA("ValueBase") then
			log("  weather", c.Name, tostring(c.Value))
		end
	end
end
-- cache flags current
local okL, lpd = pcall(require, game.ReplicatedStorage.client.modules.legacyLocalPlayerData)
if okL and lpd then
	local _, v27 = lpd.fetch()
	local cache = v27 and v27:FindFirstChild("Cache")
	if cache then
		for _, c in ipairs(cache:GetChildren()) do
			local n = c.Name:lower()
			if n:find("north") or n:find("crystal") or n:find("shard") then
				log("cache", c.Name, c.ClassName, tostring(c:IsA("ValueBase") and c.Value or ""))
				for _, cc in ipairs(c:GetChildren()) do
					log("  cache sub", cc.Name, tostring(cc:IsA("ValueBase") and cc.Value or ""))
				end
			end
		end
		local ci = cache:FindFirstChild("CollectedItems")
		if ci then
			for _, c in ipairs(ci:GetChildren()) do
				if c.Name:lower():find("crystal") then
					log("collected", c.Name, "=", tostring(c.Value))
				end
			end
		end
	end
end
log("done")
