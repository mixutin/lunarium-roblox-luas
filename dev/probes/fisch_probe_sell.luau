local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[slp]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local function getDC()
	local ok, dc = pcall(function()
		return require(RS.client.legacyControllers.DataController)
	end)
	if ok and type(dc) == "table" then return dc end
	return nil
end
local function getInv()
	local dc = getDC()
	if not dc then return nil end
	local ok, inv = pcall(function()
		return dc.InventoryReplicator and dc.InventoryReplicator.Data and dc.InventoryReplicator.Data.Inventory
	end)
	if ok then return inv end
	return nil
end
local api = getgenv().LunariumSpace
if api and api.MoneyFarm then
	local mf = api.MoneyFarm
	log(string.format("moneyFarm: running=%s method=%s status=%s earned=%s rate=%s sales=%s catches=%s", tostring(mf.running), tostring(mf.method), tostring(mf.status), tostring(mf.earned), tostring(mf.rateNow), tostring(mf.sales), tostring(mf.catches)))
end
local inv = getInv()
if not inv then log("inventory nil") return end
local count = 0
local first
local high = {}
local favCount = 0
for k, v in pairs(inv) do
	count += 1
	if not first then first = { k = k, v = v } end
	if type(v) == "table" then
		local val = tonumber(v.value or v.Value or v.price or v.Price or v.worth or v.sellValue or 0)
		local fav = v.favourite or v.favorite or v.Favorited or v.Favourite or v.favorited
		if fav == true then favCount += 1 end
		if val >= 20000 then
			high[#high + 1] = tostring(v.name or v.Name or k) .. "(" .. tostring(val) .. ",fav=" .. tostring(fav) .. ")"
		end
	end
end
log("inventory count", count, "favCount", favCount, "high>=20k", #high)
table.sort(high)
log("high:", table.concat(high, " | "):sub(1, 700))
if first then
	local keys = {}
	for kk, vv in pairs(first.v) do
		local sv = tostring(vv)
		keys[#keys + 1] = tostring(kk) .. "=" .. sv:sub(1, 20)
	end
	table.sort(keys)
	log("sample entry key=[" .. tostring(first.k) .. "]:", table.concat(keys, ", "):sub(1, 500))
end
local pack = RS:FindFirstChild("packages")
local net = pack and pack:FindFirstChild("Net")
if net then
	local names = {}
	for _, c in ipairs(net:GetChildren()) do
		if tostring(c.Name):lower():find("backpack") or tostring(c.Name):lower():find("sell") then names[#names + 1] = c.Name .. ":" .. c.ClassName:gsub("RemoteEvent", "RE"):gsub("RemoteFunction", "RF") end
	end
	log("backpack/sell remotes:", table.concat(names, ", "))
end
