local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[flb]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local ok, fish = pcall(require, RS.shared.modules.library.fish)
if not ok then log("no fish lib") return end
local byFrom = {}
for name, def in pairs(fish) do
	if type(def) == "table" and tonumber(def.Price) then
		local p = tonumber(def.Price)
		if p >= 12000 then
			local from = tostring(def.From or "?")
			byFrom[from] = byFrom[from] or {}
			table.insert(byFrom[from], { name = name, price = p, rarity = tostring(def.Rarity or "?") })
		end
	end
end
local keys = {}
for k in pairs(byFrom) do keys[#keys + 1] = k end
table.sort(keys)
for _, k in ipairs(keys) do
	table.sort(byFrom[k], function(a, b) return a.price > b.price end)
	local t = {}
	for i = 1, math.min(#byFrom[k], 8) do t[#t + 1] = string.format("%s(%d,%s)", byFrom[k][i].name, byFrom[k][i].price, byFrom[k][i].rarity) end
	log("From=" .. k .. ":", table.concat(t, ", "):sub(1, 420))
end
-- living garden fish prices
local living = {}
for name, def in pairs(fish) do
	if type(def) == "table" and tostring(def.Hint or ""):lower():find("living garden") and tonumber(def.Price) then
		living[#living + 1] = string.format("%s=%d(%s)", name, tonumber(def.Price), tostring(def.Rarity))
	end
end
table.sort(living)
log("living garden fish:", #living, table.concat(living, ", "):sub(1, 700))
-- weather attrs
local w = {}
for k, v in pairs(workspace:GetAttributes()) do
	local ks = tostring(k)
	if ks:lower():find("weather") or ks:lower():find("season") or ks:lower():find("event") or ks:lower():find("time") then
		w[#w + 1] = ks .. "=" .. tostring(v):sub(1, 30)
	end
end
log("ws weather attrs:", table.concat(w, ", "):sub(1, 400))
local l = {}
for k, v in pairs(game:GetService("Lighting"):GetAttributes()) do l[#l + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 24) end
log("lighting attrs:", table.concat(l, ", "):sub(1, 300))
