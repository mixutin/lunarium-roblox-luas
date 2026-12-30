local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgm]", table.concat(parts, " "))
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
for _, zn in ipairs({ "Livyatan Hunt", "Ancient Isle Ocean" }) do
	local z = lib.zones[zn]
	log("== zone " .. zn .. " ==")
	if z then
		for k, v in pairs(z) do
			if k ~= "Pool" then log("  " .. k .. " = " .. dumpVal(v, 0):sub(1, 300)) end
		end
		local sum = 0
		local items = {}
		for _, nm in ipairs(z.Pool or {}) do
			local f = lib.fish[nm]
			local ch = f and tonumber(f.Chance) or 0
			sum += ch
			items[#items + 1] = string.format("%s=%s(%s)", nm, tostring(ch), tostring(f and f.Rarity))
		end
		log("  Pool(" .. #items .. ", sum=" .. string.format("%.3f", sum) .. "): " .. table.concat(items, ", "):sub(1, 1400))
	end
end
-- zones related to meg / hunt
local names = {}
for k in pairs(lib.zones) do
	local ks = tostring(k):lower()
	if ks:find("meg") or ks:find("hunt") or ks:find("lvy") or ks:find("livy") then names[#names + 1] = k end
end
table.sort(names)
log("hunt/meg zones:", table.concat(names, ", "))
