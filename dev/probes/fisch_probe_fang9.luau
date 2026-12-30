local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fg9]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local lib = require(RS.shared.modules.library)
local function dumpVal(v, depth)
	if depth > 2 then return "{...}" end
	if type(v) ~= "table" then return tostring(v) end
	local p = {}
	for k, vv in pairs(v) do p[#p + 1] = tostring(k) .. "=" .. dumpVal(vv, depth + 1) end
	return "{" .. table.concat(p, ", ") .. "}"
end
for _, name in ipairs({ "Meg's Fang", "Meg's Spine" }) do
	local e = lib.fish[name]
	log("== " .. name .. " ==")
	if e then
		local keys = {}
		for k in pairs(e) do keys[#keys + 1] = k end
		table.sort(keys)
		for _, k in ipairs(keys) do log("  " .. k .. " = " .. dumpVal(e[k], 0):sub(1, 260)) end
	end
end
log("fish lib type:", type(lib.fish), "zones type:", type(lib.fish and lib.fish.zones))
local z = lib.zones
if type(z) == "table" then
	local hits = { "Ancient", "Ocean", "Isle" }
	local names = {}
	for k, v in pairs(z) do
		local ks = tostring(k):lower()
		if ks:find("ancient") or ks:find("ocean") then names[#names + 1] = tostring(k) .. "=" .. dumpVal(v, 0):sub(1, 120) end
	end
	table.sort(names)
	log("zones ancient/ocean:", table.concat(names, " | "):sub(1, 900))
end
-- list fish whose From mentions Ancient
local fromHits = {}
for name, e in pairs(lib.fish) do
	if type(e) == "table" and type(e.From) == "string" and e.From:lower():find("ancient") then
		fromHits[#fromHits + 1] = name .. "(" .. tostring(e.Rarity) .. "," .. tostring(e.Chance) .. "," .. tostring(e.WeightPool and "wp" or "") .. ")"
	end
end
table.sort(fromHits)
log("fish From~Ancient (" .. #fromHits .. "):", table.concat(fromHits, ", "):sub(1, 1100))
