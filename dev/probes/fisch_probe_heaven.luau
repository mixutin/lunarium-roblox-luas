local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[hv]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local lib = require(rs.shared.modules.library)
log("lib keys:", (function()
	local k = {}
	for key in pairs(lib) do
		if #k < 60 then
			k[#k + 1] = tostring(key)
		end
	end
	table.sort(k)
	return table.concat(k, ",")
end)())
local function dumpTable(tbl, label, depth, maxKeys)
	depth = depth or 0
	maxKeys = maxKeys or 40
	if type(tbl) ~= "table" then
		log(label, type(tbl), tostring(tbl))
		return
	end
	local keys = {}
	for k in pairs(tbl) do
		keys[#keys + 1] = k
	end
	table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
	local shown = 0
	for _, k in ipairs(keys) do
		shown += 1
		if shown > maxKeys then
			log(label, "... " .. #keys .. " keys total")
			break
		end
		local v = tbl[k]
		if type(v) == "table" then
			if depth < 2 then
				log(label, tostring(k), "table:")
				dumpTable(v, label .. "." .. tostring(k), depth + 1, 20)
			else
				log(label, tostring(k), "{table}")
			end
		elseif type(v) ~= "function" and type(v) ~= "userdata" then
			local s = tostring(v)
			if #s > 140 then s = s:sub(1, 140) .. "..." end
			log(label, tostring(k), "=", s)
		end
	end
end
local rods = lib.rods
log("rods type", type(rods), rods and #rods)
if type(rods) == "table" then
	for k, v in pairs(rods) do
		local name = type(v) == "table" and tostring(v.Name or v.DisplayName or k) or tostring(k)
		if name:lower():find("heaven") or name:lower():find("seraph") or name:lower():find("angel") or name:lower():find("divin") then
			log("ROD KEY", tostring(k))
			dumpTable(v, "rod." .. tostring(k), 0, 60)
		end
	end
	-- print one sample rod keys for reference
	local first = rods[1]
	if type(first) == "table" then
		local k = {}
		for key in pairs(first) do
			if #k < 40 then k[#k + 1] = tostring(key) end
		end
		log("sample rod keys:", table.concat(k, ","))
	end
end
-- quest modules
local q = rs.shared.modules:FindFirstChild("Quests")
if q then
	local names = {}
	for _, c in ipairs(q:GetChildren()) do
		if #names < 80 then names[#names + 1] = c.Name .. ":" .. c.ClassName end
	end
	log("Quests folder:", table.concat(names, ","))
end
-- anything in library with "quest"
for k, v in pairs(lib) do
	local ks = tostring(k):lower()
	if ks:find("quest") or ks:find("rod") then
		log("lib match", tostring(k), type(v))
	end
end
log("done")
