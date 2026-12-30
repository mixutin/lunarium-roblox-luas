local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgl]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local lib = require(RS.shared.modules.library)
local z = lib.zones["Ancient Isle Ocean"]
local sum = 0
local parts = {}
for _, nm in ipairs(z.Pool) do
	local f = lib.fish[nm]
	local ch = f and tonumber(f.Chance) or 0
	sum += ch
	if #parts < 40 then parts[#parts + 1] = string.format("%s=%s(%s)", nm, tostring(f and f.Chance), tostring(f and f.Rarity)) end
end
log("pool chance sum:", string.format("%.4f", sum))
log("entries:", table.concat(parts, ", "):sub(1, 1400))
local function dumpT(name, t, depth)
	if type(t) ~= "table" then return end
	for k, v in pairs(t) do
		if type(v) ~= "table" then log(string.rep(" ", depth) .. name .. "." .. tostring(k) .. " = " .. tostring(v))
		elseif depth < 2 then log(string.rep(" ", depth) .. name .. "." .. tostring(k) .. " = {"); dumpT(name .. "." .. tostring(k), v, depth + 1) end
	end
end
dumpT("zone.RarityLuckFactorBoosts", z.RarityLuckFactorBoosts, 0)
if lib.chanceGroups then
	for _, g in ipairs({ "Mythical", "Exotic", "Secret" }) do
		local e = lib.chanceGroups[g]
		if e then log("chanceGroups." .. g .. " = " .. (type(e) == "table" and (tostring(e.Chance) .. " / " .. tostring(e.MaxChance) .. " / " .. tostring(e.MinChance)) or tostring(e))) end
	end
	local k = {}
	for kk in pairs(lib.chanceGroups) do k[#k + 1] = tostring(kk) end
	table.sort(k)
	log("chanceGroups keys:", table.concat(k, ", "):sub(1, 300))
end
-- check a few common chances
for _, nm in ipairs({ "Sea Bass", "Cod", "Sardine", "Mullet", "Piranha", "Anomalocaris", "Starfish", "Onychodus", "Acanthodii", "Xiphactinus", "Hyneria", "Cobia", "Ginsu Shark", "Dunkleosteus", "Colossal Squid", "Helicoprion", "Mosasaurus", "Banana", "Ancient Fragment", "Meg's Fang", "Meg's Spine" }) do
	local f = lib.fish[nm]
	if f then log(string.format("  %s: Chance=%s Rarity=%s Weight=%s", nm, tostring(f.Chance), tostring(f.Rarity), tostring(f.Weight))) end
end
