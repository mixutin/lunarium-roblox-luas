local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[dt]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local okL, lpd = pcall(require, rs.client.modules.legacyLocalPlayerData)
if not okL or not lpd then
	log("lpd require failed", tostring(lpd))
	return
end
local okF, data = pcall(function()
	return lpd.fetch()
end)
log("fetch ok", okF, typeof(data))
if data == nil then
	return
end
-- cache
local cache = data:FindFirstChild("Cache")
if cache then
	for _, c in ipairs(cache:GetChildren()) do
		local n = c.Name:lower()
		if n:find("north") or n:find("crystal") or n:find("shard") or n:find("heaven") then
			log("cache", c.Name, c.ClassName, tostring(c:IsA("ValueBase") and c.Value or ""))
			for _, cc in ipairs(c:GetChildren()) do
				log("   sub", cc.Name, cc.ClassName, tostring(cc:IsA("ValueBase") and cc.Value or ""))
			end
		end
	end
	local ci = cache:FindFirstChild("CollectedItems")
	if ci then
		local hits = {}
		for _, c in ipairs(ci:GetChildren()) do
			if c.Name:lower():find("crystal") or c.Name:lower():find("energy") then
				hits[#hits + 1] = c.Name .. "=" .. tostring(c.Value)
			end
		end
		log("CollectedItems crystal entries:", table.concat(hits, ", "))
	end
end
-- inventory-ish folders in data
for _, c in ipairs(data:GetChildren()) do
	local n = c.Name:lower()
	if n:find("inventory") or n:find("item") or n:find("backpack") or n:find("rod") then
		log("data folder", c.Name, c.ClassName, #c:GetChildren())
	end
end
-- search all values for crystal
local hits = {}
for _, d in ipairs(data:GetDescendants()) do
	local n = d.Name:lower()
	if n:find("energy crystal") or n:find("northfinal") or n:find("heaven") then
		hits[#hits + 1] = d:GetFullName():sub(#data:GetFullName() + 2) .. " [" .. d.ClassName .. "]=" .. tostring(d:IsA("ValueBase") and d.Value or "")
	end
end
log("data hits:", #hits, table.concat(hits, " | "))
-- FischUtils GatesOpened example
local okFU, FischUtils = pcall(require, rs.shared.utils.FischUtils)
if okFU and type(FischUtils) == "table" then
	local keys = {}
	for k in pairs(FischUtils) do
		if #keys < 40 then keys[#keys + 1] = tostring(k) end
	end
	log("FischUtils keys:", table.concat(keys, ","))
end
-- library.rods Heaven's Rod extra fields: Requirements etc
local lib = require(rs.shared.modules.library)
local rod = lib.rods["Heaven's Rod"]
if type(rod) == "table" then
	log("rod Name=" .. tostring(rod.Name), "Price=" .. tostring(rod.Price), "LevelReq=" .. tostring(rod.LevelRequirement), "From=" .. tostring(rod.From), "Hint=" .. tostring(rod.Hint))
	local req = rod.Requirements
	if type(req) == "table" then
		local ks = {}
		for k, v in pairs(req) do
			if type(v) == "table" then
				local vv = {}
				for kk, vvv in pairs(v) do vv[#vv + 1] = tostring(kk) .. "=" .. tostring(vvv) end
				ks[#ks + 1] = tostring(k) .. "{" .. table.concat(vv, ",") .. "}"
			else
				ks[#ks + 1] = tostring(k) .. "=" .. tostring(v)
			end
		end
		log("rod Requirements:", table.concat(ks, " | "))
	end
end
log("done")

