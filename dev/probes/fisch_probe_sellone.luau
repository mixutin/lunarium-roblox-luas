local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[so]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local api = getgenv().LunariumSpace
local ev = RS:FindFirstChild("events")
local fishLib = require(RS.shared.modules.library.fish)
local okDc, dc = pcall(function() return require(RS.client.legacyControllers.DataController) end)
local function getInv()
	return okDc and dc.InventoryReplicator.Data.Inventory or {}
end
local function getCoins()
	local ok, v = pcall(function()
		local folder = require(RS.client.modules.legacyLocalPlayerData).fetch()
		return folder:FindFirstChild("Stats"):FindFirstChild("coins").Value
	end)
	return ok and v or -1
end
local function keyset()
	local s = {}
	for k in pairs(getInv()) do s[k] = true end
	return s
end
if getgenv().__soRunning then log("busy") return end
getgenv().__soRunning = true
task.spawn(function()
	if api and api.MoneyFarm and api.MoneyFarm.running then
		api.StopMoneyFarm("probe")
		task.wait(0.8)
	end
	local before = keyset()
	local coinsBefore = getCoins()
	log("coinsBefore", coinsBefore, "inv", (function() local n = 0 for _ in pairs(before) do n += 1 end return n end)())
	pcall(function() api.StartFish() end)
	local waited = 0
	local got
	while waited < 22 do
		task.wait(1)
		waited += 1
		for k in pairs(getInv()) do
			if not before[k] then got = k break end
		end
		if got then break end
	end
	pcall(function() api.StopFish() end)
	log("waited", waited, "s; new key=", tostring(got))
	if not got then getgenv().__soRunning = nil return end
	local entry = getInv()[got]
	if type(entry) == "table" then
		local t = {}
		for kk, vv in pairs(entry.sub or {}) do t[#t + 1] = tostring(kk) .. "=" .. tostring(vv) end
		local def = fishLib[entry.name]
		log("new fish:", entry.name, "price", def and def.Price or "?", "sub:", table.concat(t, ", "))
	end
	local okP, prev = pcall(function() return ev.PreviewSellAll:InvokeServer() end)
	log("PreviewSellAll after catch:", okP, tostring(prev))
	local c1 = getCoins()
	local okS, sres = pcall(function() return ev.Sell:InvokeServer(got) end)
	task.wait(0.8)
	log("events.Sell(key) -> ok=", okS, "res=", tostring(sres), "coins delta", getCoins() - c1, "still in inv:", tostring(getInv()[got] ~= nil))
	if getInv()[got] ~= nil then
		-- try other payload shapes
		local c2 = getCoins()
		local okS2, sres2 = pcall(function() return ev.Sell:InvokeServer(got, 1) end)
		task.wait(0.6)
		log("events.Sell(key,1) -> ok=", okS2, "res=", tostring(sres2), "coins delta", getCoins() - c2, "still:", tostring(getInv()[got] ~= nil))
	end
	if getInv()[got] ~= nil then
		-- try wrapping
		local c3 = getCoins()
		local okS3, sres3 = pcall(function() return ev.Sell:InvokeServer({ got }) end)
		task.wait(0.6)
		log("events.Sell({key}) -> ok=", okS3, "res=", tostring(sres3), "coins delta", getCoins() - c3, "still:", tostring(getInv()[got] ~= nil))
	end
	local okP2, prev2 = pcall(function() return ev.PreviewSellAll:InvokeServer() end)
	log("PreviewSellAll end:", okP2, tostring(prev2))
	getgenv().__soRunning = nil
end)
