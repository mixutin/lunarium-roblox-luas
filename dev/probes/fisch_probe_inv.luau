local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[inv]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local ok, dc = pcall(function() return require(RS.client.legacyControllers.DataController) end)
if not ok or type(dc) ~= "table" then log("no dc") return end
local inv = dc.InventoryReplicator and dc.InventoryReplicator.Data and dc.InventoryReplicator.Data.Inventory
if not inv then log("no inv") return end
local n = 0
local names = {}
local shown = 0
for k, v in pairs(inv) do
	n += 1
	if type(v) == "table" and type(v.name) == "string" then
		names[v.name] = (names[v.name] or 0) + 1
		if shown < 3 and type(v.sub) == "table" then
			shown += 1
			local keys = {}
			for kk, vv in pairs(v.sub) do keys[#keys + 1] = tostring(kk) .. "=" .. tostring(vv):sub(1, 24) end
			table.sort(keys)
			log("entry", v.name, "sub keys:", table.concat(keys, ", "):sub(1, 420))
		end
	end
end
local list = {}
for name, c in pairs(names) do list[#list + 1] = name .. "x" .. c end
table.sort(list)
log("total entries", n, "distinct names", #list)
log("names:", table.concat(list, ", "):sub(1, 900))
-- bestiary / Apollo not relevant; show coins again
local ok2, coins = pcall(function()
	local folder = require(RS.client.modules.legacyLocalPlayerData).fetch()
	return folder:FindFirstChild("Stats"):FindFirstChild("coins").Value
end)
log("coins", tostring(coins))
