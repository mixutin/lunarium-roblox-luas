local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgc]", table.concat(parts, " "))
end
local function posOf(inst)
	if inst:IsA("BasePart") then return inst.Position end
	if inst:IsA("Model") then
		local ok, cf = pcall(function() return inst:GetBoundingBox() end)
		if ok then return cf.Position end
	end
end
local zones = workspace:FindFirstChild("zones")
local fishing = zones and zones:FindFirstChild("fishing")
if fishing then
	local names = {}
	for _, c in ipairs(fishing:GetChildren()) do names[#names + 1] = c.Name end
	local uniq = {}
	for _, n in ipairs(names) do uniq[n] = (uniq[n] or 0) + 1 end
	local list = {}
	for n, cnt in pairs(uniq) do list[#list + 1] = n .. "x" .. cnt end
	table.sort(list)
	log("zones.fishing names(" .. #list .. "): " .. table.concat(list, ", "):sub(1, 1000))
end
local center = Vector3.new(5943, 328, 339)
local spawns = workspace.world and workspace.world:FindFirstChild("spawns")
if spawns then
	local found = {}
	for _, d in ipairs(spawns:GetDescendants()) do
		local p = posOf(d)
		if p and (p - center).Magnitude < 2600 then
			found[#found + 1] = string.format("%s [%s] (%.0f,%.0f,%.0f) d=%.0f", d:GetFullName():sub(1, 90), d.ClassName, p.X, p.Y, p.Z, (p - center).Magnitude)
		end
	end
	log("spawns near ancient isle:", #found)
	for i = 1, math.min(#found, 24) do log("  " .. found[i]) end
end
local map = workspace.world and workspace.world:FindFirstChild("map")
local isle = map and map:FindFirstChild("Ancient Isle")
if isle then
	for _, folderName in ipairs({ "Terrain", "Sand", "Props", "Greenery" }) do
		local f = isle:FindFirstChild(folderName)
		if f then
			for _, d in ipairs(f:GetDescendants()) do
				local n = d.Name:lower()
				if n:find("water") or n:find("ocean") or n:find("sea") or n:find("dock") or n:find("pier") or n:find("boat") or n:find("beach") or n:find("shore") then
					local p = posOf(d)
					log(string.format("  isle %s [%s]%s", d:GetFullName():sub(18, 100), d.ClassName, p and string.format(" (%.0f,%.0f,%.0f)", p.X, p.Y, p.Z) or ""))
					if d:IsA("Folder") or d:IsA("Model") then
						local kids = {}
						for _, cc in ipairs(d:GetChildren()) do if #kids < 8 then kids[#kids + 1] = cc.Name .. "[" .. cc.ClassName:sub(1, 4) .. "]" end end
						log("    kids: " .. table.concat(kids, ", "):sub(1, 200))
					end
				end
			end
		end
	end
	-- dump list of child names of Terrain
	local terr = isle:FindFirstChild("Terrain")
	if terr then
		local names = {}
		for _, c in ipairs(terr:GetChildren()) do names[#names + 1] = c.Name .. "[" .. c.ClassName:sub(1, 4) .. "]" end
		log("Terrain children:", table.concat(names, ", "):sub(1, 600))
	end
end
