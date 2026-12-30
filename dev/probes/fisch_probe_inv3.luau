local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[inv3]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local lib = RS.shared.modules.library
log("library children:", (function() local t = {} for _, c in ipairs(lib:GetChildren()) do t[#t + 1] = c.Name end table.sort(t) return table.concat(t, ", ") end)():sub(1, 400))
local ok, dc = pcall(function() return require(RS.client.legacyControllers.DataController) end)
local inv = dc and dc.InventoryReplicator and dc.InventoryReplicator.Data and dc.InventoryReplicator.Data.Inventory or {}
local shown = 0
for k, v in pairs(inv) do
	if type(v) == "table" and type(v.name) == "string" and shown < 2 then
		shown += 1
		local keys = {}
		for kk, vv in pairs(v) do keys[#keys + 1] = tostring(kk) .. "(" .. type(vv) .. ")" end
		log("entry " .. v.name .. " fields:", table.concat(keys, ", "))
	end
end
-- find fish library
for _, nm in ipairs({ "fish", "fishes", "Fish", "Fishes", "fishData", "bestiary" }) do
	local c = lib:FindFirstChild(nm)
	if c then
		local ok2, mod = pcall(require, c)
		log("lib." .. nm, "ok=", ok2, type(mod), type(mod) == "table" and (function() local t = {} for k in pairs(mod) do if #t < 8 then t[#t + 1] = tostring(k) end end return table.concat(t, ", ") end)() or "")
	end
end
local okI, items = pcall(require, lib.items)
if okI and items then
	local it = items.Items or items
	local sampleNames = {}
	for k, v in pairs(it) do
		if type(v) == "table" and type(k) == "string" and (k:find("Angler") or k:find("Petal Ray") or k:find("Sawfish") or k:find("Orchid")) then
			sampleNames[#sampleNames + 1] = k
		end
	end
	log("items matching:", table.concat(sampleNames, ", "):sub(1, 300))
	if sampleNames[1] then
		local d = it[sampleNames[1]]
		local t = {}
		for kk, vv in pairs(d) do if type(vv) ~= "table" then t[#t + 1] = tostring(kk) .. "=" .. tostring(vv):sub(1, 22) end end
		table.sort(t)
		log("def " .. sampleNames[1] .. ":", table.concat(t, ", "):sub(1, 500))
	end
end
