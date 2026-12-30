local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[wf]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local api = getgenv().LunariumSpace
if not api then log("no api") return end
if getgenv().__wfRunning then log("watcher busy") return end
getgenv().__wfRunning = true
local okF, fishLib = pcall(require, RS.shared.modules.library.fish)
local okDc, dc = pcall(function() return require(RS.client.legacyControllers.DataController) end)
local function getInv() return okDc and dc.InventoryReplicator.Data.Inventory or {} end
local function getCoins()
	local ok, v = pcall(function()
		local folder = require(RS.client.modules.legacyLocalPlayerData).fetch()
		return folder:FindFirstChild("Stats"):FindFirstChild("coins").Value
	end)
	return ok and v or -1
end
local function entryInfo(key)
	local e = getInv()[key]
	if type(e) ~= "table" then return nil end
	local def = okF and fishLib[e.name] or nil
	local fav = type(e.sub) == "table" and e.sub.Favourited == true
	return e.name, def and def.Price or 0, fav
end
task.spawn(function()
	local known = {}
	for k in pairs(getInv()) do known[k] = true end
	local pending = {}
	local lastSales, lastEarned = -1, -1
	if api.MoneyFarm and not api.MoneyFarm.running then
		pcall(function() api.StartMoneyFarm("living") end)
	end
	local t0 = os.clock()
	while os.clock() - t0 < 140 do
		local inv = getInv()
		for k in pairs(inv) do
			if not known[k] then
				known[k] = true
				local name, price, fav = entryInfo(k)
				pending[#pending + 1] = { key = k, name = name or "?", price = price, fav = fav, at = os.clock() }
				log(string.format("NEW %s P=%d fav=%s", tostring(name), price or 0, tostring(fav)))
			end
		end
		for i = #pending, 1, -1 do
			local p = pending[i]
			if os.clock() - p.at > 3.2 then
				local still = inv[p.key] ~= nil
				log(string.format("  %s (%d) %s", p.name, p.price, still and "STILL IN INVENTORY (not sold!)" or "sold"))
				table.remove(pending, i)
			end
		end
		local mf = api.MoneyFarm
		if mf and mf.sales ~= lastSales then
			if lastSales >= 0 then
				log(string.format("SALE #%d +%s (total %s, rate %s/hr, catches %s, coins %s)", mf.sales, tostring(mf.lastSale), tostring(mf.earned), tostring(math.floor(mf.rateNow or 0)), tostring(mf.catches), tostring(getCoins())))
			end
			lastSales = mf.sales
		end
		task.wait(0.4)
	end
	log(string.format("END earned=%s sales=%s catches=%s coins=%s", tostring(api.MoneyFarm.earned), tostring(api.MoneyFarm.sales), tostring(api.MoneyFarm.catches), tostring(getCoins())))
	getgenv().__wfRunning = nil
end)
log("watcher started")
