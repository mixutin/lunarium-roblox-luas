local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fav]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local ev = RS:FindFirstChild("events")
-- 1. PreviewSellAll
local ok, res = pcall(function() return ev.PreviewSellAll:InvokeServer() end)
log("PreviewSellAll ok=", ok, "res=", tostring(res), type(res))
if type(res) == "table" then
	local t = {}
	for k, v in pairs(res) do t[#t + 1] = tostring(k) .. "=" .. tostring(v) end
	log("  preview keys:", table.concat(t, ", "):sub(1, 300))
end
-- 2. (skipped selleverything to avoid accidental sale)
-- 3. where are favourites?
local okD, dc = pcall(function() return require(RS.client.legacyControllers.DataController) end)
if okD then
	local keys = {}
	for k, v in pairs(dc) do keys[#keys + 1] = tostring(k) .. "(" .. type(v) .. ")" end
	table.sort(keys)
	log("DataController keys:", table.concat(keys, ", "):sub(1, 500))
end
local okF, folder = pcall(function() return require(RS.client.modules.legacyLocalPlayerData).fetch() end)
if okF and folder then
	local kids = {}
	for _, c in ipairs(folder:GetChildren()) do kids[#kids + 1] = c.Name .. ":" .. c.ClassName end
	log("localPlayerData children:", table.concat(kids, ", "):sub(1, 500))
	local fk = folder:FindFirstChild("Favourites") or folder:FindFirstChild("Favorites")
	log("folder favourites:", tostring(fk))
	if fk then
		local sub = {}
		for _, c in ipairs(fk:GetChildren()) do if #sub < 20 then sub[#sub + 1] = c.Name end end
		log("  fav items:", table.concat(sub, ", "))
	end
end
-- 4. player attrs / character attrs mentioning fav
local LP = game:GetService("Players").LocalPlayer
for _, obj in ipairs({ LP, LP.Character }) do
	if obj then
		for k, v in pairs(obj:GetAttributes()) do
			if tostring(k):lower():find("fav") then log("attr", obj.Name, k, tostring(v)) end
		end
	end
end
-- 5. InventoryController module strings? try require and keys
local okI, ic = pcall(function() return require(RS.client.legacyControllers.InventoryController) end)
log("InventoryController require:" , okI, type(ic))
if okI and type(ic) == "table" then
	local keys = {}
	for k in pairs(ic) do keys[#keys + 1] = tostring(k) end
	table.sort(keys)
	log("  IC keys:", table.concat(keys, ", "):sub(1, 300))
end
