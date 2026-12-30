local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[inv2]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local ok, dc = pcall(function() return require(RS.client.legacyControllers.DataController) end)
if not ok or type(dc) ~= "table" then log("no dc") return end
local invRep = dc.InventoryReplicator
log("InventoryReplicator keys:", (function() local t = {} for k in pairs(invRep) do t[#t + 1] = tostring(k) end table.sort(t) return table.concat(t, ", ") end)():sub(1, 300))
if type(invRep.Data) == "table" then
	log("Inventory Data keys:", (function() local t = {} for k, v in pairs(invRep.Data) do t[#t + 1] = tostring(k) .. "(" .. type(v) .. ")" end table.sort(t) return table.concat(t, ", ") end)():sub(1, 400))
end
local inv = invRep.Data and invRep.Data.Inventory or {}
local okI, items = pcall(function() return require(RS.shared.modules.library.items) end)
local fishDefs = okI and items and items.fish or nil
log("items keys sample:", (function() local t = {} for k in pairs(items or {}) do t[#t + 1] = tostring(k) end table.sort(t) return table.concat(t, ", "):sub(1, 300) end)())
local function fishValue(name)
	local def = fishDefs and fishDefs[name]
	if type(def) ~= "table" then return nil end
	local v = def.Value or def.value or def.Price or def.price or def.SellValue or def.sellValue or def.Worth or def.worth or def.Cost or def.cost
	if v == nil then
		for k, vv in pairs(def) do
			if type(vv) == "number" and (tostring(k):lower():find("value") or tostring(k):lower():find("price") or tostring(k):lower():find("worth")) then v = vv break end
		end
	end
	return tonumber(v)
end
-- top fish in inventory by base value
local held = {}
local totalWorth = 0
for k, v in pairs(inv) do
	if type(v) == "table" and type(v.name) == "string" then
		local val = fishValue(v.name)
		if val then
			held[#held + 1] = { name = v.name, val = val, stack = tonumber(type(v.sub) == "table" and v.sub.Stack or 1) or 1, key = tostring(k) }
			totalWorth += val * (tonumber(type(v.sub) == "table" and v.sub.Stack or 1) or 1)
		end
	end
end
table.sort(held, function(a, b) return a.val > b.val end)
log("fish-typed entries:", #held, "base worth total ~", math.floor(totalWorth))
local top = {}
for i = 1, math.min(#held, 14) do
	top[#top + 1] = held[i].name .. " x" .. held[i].stack .. " = " .. held[i].val
end
log("top held:", table.concat(top, " | "))
-- sample def fields for first held fish
if held[1] and fishDefs and fishDefs[held[1].name] then
	local d = fishDefs[held[1].name]
	local t = {}
	for kk, vv in pairs(d) do
		if type(vv) ~= "table" then t[#t + 1] = tostring(kk) .. "=" .. tostring(vv):sub(1, 24) end
	end
	table.sort(t)
	log("def " .. held[1].name .. ":", table.concat(t, ", "):sub(1, 420))
end
