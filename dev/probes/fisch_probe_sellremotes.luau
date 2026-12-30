local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[srm]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local lib = RS.shared.modules.library
local okF, fish = pcall(require, lib.fish)
if not okF then log("no fish lib") return end
local ok, dc = pcall(function() return require(RS.client.legacyControllers.DataController) end)
local inv = ok and dc and dc.InventoryReplicator and dc.InventoryReplicator.Data and dc.InventoryReplicator.Data.Inventory or {}
local held = {}
local totalWorth, fishEntries, stackTotal = 0, 0, 0
for k, v in pairs(inv) do
	if type(v) == "table" and type(v.name) == "string" then
		local def = fish[v.name]
		if type(def) == "table" and tonumber(def.Price) then
			local stack = tonumber(type(v.sub) == "table" and v.sub.Stack or 1) or 1
			fishEntries += 1
			stackTotal += stack
			totalWorth += def.Price * stack
			held[#held + 1] = { name = v.name, price = def.Price, stack = stack, key = tostring(k) }
		end
	end
end
table.sort(held, function(a, b) return a.price > b.price end)
log("inventory fish entries:", fishEntries, "stack total:", stackTotal, "base worth:", math.floor(totalWorth))
local top = {}
for i = 1, math.min(#held, 18) do top[#top + 1] = held[i].name .. " P=" .. held[i].price .. " x" .. held[i].stack end
log("top held fish:", table.concat(top, " | "):sub(1, 900))
local ev = RS:FindFirstChild("events")
for _, nm in ipairs({ "Sell", "selleverything", "SellAll", "PreviewSellAll", "SellAllStorage" }) do
	local r = ev and ev:FindFirstChild(nm)
	log("events." .. nm, r and r.ClassName or "nil")
end
local fav = RS.packages.Net:FindFirstChild("RE/Backpack/Favourite")
log("RE/Backpack/Favourite:", fav and fav.ClassName or "nil")
