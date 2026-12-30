local RS = game:GetService("ReplicatedStorage")
local G = RS.Shared.Game
local cc = require(G.ContentConfig)
local ThrowPower = require(G.ThrowPower)
local KnifeCatalog = require(G.KnifeCatalog)
local KnifeMultiplier = require(G.KnifeMultiplier)
local lines = {}
local function w(s) lines[#lines + 1] = s end
w("maxThrowLevel = " .. tostring(ThrowPower.maxLevel()))
local prog = cc.Progression
for k, v in pairs(prog) do
	if type(v) ~= "table" then w("Progression." .. k .. " = " .. tostring(v)) end
end
for _, key in ipairs({ "BaseLevels", "TreadmillLevels" }) do
	local t = prog[key]
	w("== " .. key .. " ==")
	local idx = {}
	for i in pairs(t) do if type(i) == "number" then idx[#idx + 1] = i end end
	table.sort(idx)
	for _, i in ipairs(idx) do
		if i <= 12 then
			local row = t[i]
			local parts = {}
			for k, v in pairs(row) do parts[#parts + 1] = tostring(k) .. "=" .. tostring(v) end
			table.sort(parts)
			w("  " .. i .. ": " .. table.concat(parts, ", "))
		end
	end
end
w("== Baits (1..50) ==")
local maxBait = 0
for i in pairs(cc.Baits) do if type(i) == "number" and i > maxBait then maxBait = i end end
for i = 1, maxBait do
	local b = cc.Baits[i]
	if b then
		local kn = KnifeCatalog.byBait(b.Id)
		w(string.format("  %d: %s id=%s price=%s rarity=%s tier=%s level=%s knife=%s mult=%s", i, tostring(b.DisplayName), tostring(b.Id), tostring(b.Price), tostring(b.Rarity), tostring(b.Tier), tostring(b.Level), kn and kn.DisplayName or "-", tostring(KnifeMultiplier.ofBait(b.Id))))
	end
end
w("== Top animals by IncomePerSecond ==")
local list = {}
for id, a in pairs(cc.Animals) do
	list[#list + 1] = { id = id, a = a }
end
table.sort(list, function(x, y)
	local ix = tonumber(x.a.IncomePerSecond) or 0
	local iy = tonumber(y.a.IncomePerSecond) or 0
	if ix ~= iy then return ix > iy end
	return x.id < y.id
end)
for i = 1, math.min(25, #list) do
	local a = list[i].a
	local fields = {}
	for k, v in pairs(a) do
		if type(v) ~= "table" and k ~= "Icon" then fields[#fields + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 30) end
	end
	table.sort(fields)
	w("  " .. list[i].id .. ": " .. table.concat(fields, ", "):sub(1, 320))
end
w("== Sample low/mid animals ==")
for _, id in ipairs({ "Chicken", "Badger", "BichonFrise", "Hamster", "Tiger", "Stegosaurus", "ShadowKraken", "VoodooOverlord", "GoldenRetriever" }) do
	local a = cc.Animals[id]
	if a then
		w(string.format("  %s: display=%s rarity=%s income=%s weight=%s", id, tostring(a.DisplayName), tostring(a.Rarity), tostring(a.IncomePerSecond), tostring(a.AverageWeightKg)))
	end
end
w("== Areas ==")
for k, a in pairs(cc.Areas) do
	local eggs = {}
	for _, e in ipairs(a.eggs or {}) do eggs[#eggs + 1] = tostring(e) end
	w(string.format("  %s order=%s name=%s eggs=%s", tostring(k), tostring(a.Order), tostring(a.DisplayName), table.concat(eggs, ","):sub(1, 150)))
end
w("== SeaLane ==")
for k, v in pairs(cc.SeaLane) do
	if type(v) ~= "table" then w("  " .. k .. "=" .. tostring(v)) else
		local p = {}
		for kk, vv in pairs(v) do if type(vv) ~= "table" then p[#p + 1] = tostring(kk) .. "=" .. tostring(vv) end end
		table.sort(p)
		w("  " .. k .. "={" .. table.concat(p, ","):sub(1, 200) .. "}")
	end
end
writefile("kfa_config_dump.txt", table.concat(lines, "\n"))
print("[kf16] wrote lines=", #lines)
