local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgb]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local lib = require(RS.shared.modules.library)
local z = lib.zones["Ancient Isle Ocean"]
local pool = z and z.Pool
if pool then
	local names = {}
	for i, e in ipairs(pool) do
		if type(e) == "table" then
			local nm = tostring(e[1] or e.Name or e.Fish or "?")
			local wt = tostring(e[2] or e.Chance or e.Weight or "?")
			names[#names + 1] = i .. ":" .. nm .. "=" .. wt
		else
			names[#names + 1] = i .. ":" .. tostring(e)
		end
	end
	log("Ancient Isle Ocean Pool(" .. #pool .. "): " .. table.concat(names, ", "):sub(1, 1200))
	local sample = pool[1]
	if type(sample) == "table" then
		local ks = {}
		for k, v in pairs(sample) do ks[#ks + 1] = tostring(k) .. "=" .. (type(v) == "table" and "{tbl}" or tostring(v)) end
		log("pool entry shape:", table.concat(ks, ", "):sub(1, 300))
	end
end
local zonesFolder = workspace:FindFirstChild("zones")
if zonesFolder then
	local kids = {}
	for _, c in ipairs(zonesFolder:GetChildren()) do kids[#kids + 1] = c.Name .. "[" .. c.ClassName:sub(1, 6) .. "]" end
	log("workspace.zones children:", table.concat(kids, ", "):sub(1, 500))
	-- search descendants named like zones
	local hits = {}
	for _, d in ipairs(zonesFolder:GetDescendants()) do
		if d.Name:lower():find("ocean") or d.Name:lower():find("ancient isle") then
			if #hits < 20 then
				local pos = ""
				if d:IsA("BasePart") then pos = string.format(" (%.0f,%.0f,%.0f) size=(%.0f,%.0f,%.0f)", d.Position.X, d.Position.Y, d.Position.Z, d.Size.X, d.Size.Y, d.Size.Z) end
				hits[#hits + 1] = d:GetFullName():sub(1, 90) .. " [" .. d.ClassName .. "]" .. pos
			end
		end
	end
	log("zone ocean/ancient parts:", #hits)
	for _, h in ipairs(hits) do log("  " .. h) end
end
-- map Ancient Isle structure
local map = workspace.world and workspace.world:FindFirstChild("map")
if map then
	for _, c in ipairs(map:GetChildren()) do
		if c.Name:lower():find("ancient") then
			log("map child:", c.Name, c.ClassName)
			local pos = ""
			if c:IsA("Model") then local ok, cf = pcall(function() return c:GetBoundingBox() end) if ok then pos = string.format(" bbox center=(%.0f,%.0f,%.0f) size=(%.0f,%.0f,%.0f)", cf.Position.X, cf.Position.Y, cf.Position.Z, cf.Size.X, cf.Size.Y, cf.Size.Z) end end
			log("  " .. pos)
			local sub = {}
			for _, cc in ipairs(c:GetChildren()) do if #sub < 30 then sub[#sub + 1] = cc.Name .. "[" .. cc.ClassName:sub(1, 5) .. "]" end end
			log("  kids:", table.concat(sub, ", "):sub(1, 600))
		end
	end
end
