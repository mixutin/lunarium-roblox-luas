local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[uns]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local api = getgenv().LunariumSpace
local mf = api and api.MoneyFarm
if not mf then log("no mf") return end
local okDc, dc = pcall(function() return require(RS.client.legacyControllers.DataController) end)
local inv = okDc and dc.InventoryReplicator.Data.Inventory or {}
local okF, lib = pcall(function() return require(RS.shared.modules.library) end)
local fishLib = okF and lib and lib.fish or {}
local unsold = {}
for k, v in pairs(inv) do
	if not mf.knownInv[k] and type(v) == "table" and type(v.name) == "string" then
		local def = fishLib[v.name]
		if def and tonumber(def.Price) then
			local fav = type(v.sub) == "table" and v.sub.Favourited == true
			unsold[#unsold + 1] = string.format("%s(%d,fav=%s,key=%s)", v.name, tonumber(def.Price), tostring(fav), tostring(k)):sub(1, 60)
		end
	end
end
log("running=", tostring(mf.running), "sales=", tostring(mf.sales), "earned=", tostring(mf.earned), "catches=", tostring(mf.catches), "rateLabel=", tostring(mf.rateLabel), "rateNow=", tostring(math.floor(mf.rateNow or 0)))
log("unsold new fish:", #unsold, table.concat(unsold, " | "):sub(1, 500))
local okP, prev = pcall(function() return RS.events.PreviewSellAll:InvokeServer() end)
log("PreviewSellAll:", okP, tostring(prev))
local totalFish, favFish, baseWorth = 0, 0, 0
for k, v in pairs(inv) do
	if type(v) == "table" and type(v.name) == "string" and fishLib[v.name] then
		totalFish += 1
		baseWorth += (tonumber(fishLib[v.name].Price) or 0)
		if type(v.sub) == "table" and v.sub.Favourited then favFish += 1 end
	end
end
log("inventory fish total=", totalFish, "fav=", favFish, "baseWorth=", baseWorth)
