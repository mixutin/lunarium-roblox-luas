local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fstate]", table.concat(parts, " "))
end

local lp = game.Players.LocalPlayer
local rs = game:GetService("ReplicatedStorage")
log("place", game.PlaceId)
local char = lp.Character
log("char", char and char.Name)
if char then
	local tool = char:FindFirstChildOfClass("Tool")
	log("equipped", tool and tool.Name)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	log("pos", hrp and tostring(hrp.Position))
	local attrs = {}
	for k, v in pairs(char:GetAttributes()) do
		attrs[#attrs + 1] = k .. "=" .. tostring(v)
	end
	log("char attrs", table.concat(attrs, ", "))
end
local tools = {}
for _, c in ipairs(lp.Backpack:GetChildren()) do
	if c:IsA("Tool") then
		local isRod = c:FindFirstChild("values") ~= nil
		tools[#tools + 1] = c.Name .. (isRod and "[rod]" or "")
	end
end
log("backpack", table.concat(tools, ", "))

local okDC, DC = pcall(require, rs.client.legacyControllers.DataController)
if okDC and DC and DC.PlayerDataReplicator then
	local data = DC.PlayerDataReplicator.Data
	if data then
		local stats = data.NewStats
		if type(stats) == "table" then
			local sk = {}
			for k, v in pairs(stats) do
				if type(v) ~= "table" then sk[#sk + 1] = k .. "=" .. tostring(v) end
			end
			table.sort(sk)
			log("NewStats", table.concat(sk, ", "))
		end
		local lc = data.LifetimeCatches
		if type(lc) == "table" then
			local lk = {}
			for k, v in pairs(lc) do
				lk[#lk + 1] = tostring(k) .. "=" .. tostring(type(v) == "table" and "table" or v)
			end
			log("LifetimeCatches", table.concat(lk, ", "))
		end
		if type(data.Rods) == "table" then
			local rk = {}
			for k, v in pairs(data.Rods) do
				rk[#rk + 1] = tostring(k)
			end
			table.sort(rk)
			log("Rods count", #rk, "first", table.concat(rk, ", "):sub(1, 400))
		end
	end
end
local ok2, BiteTypes = pcall(require, rs.shared.modules.fishing.BiteTypes)
if ok2 then
	log("RodState", "Equipping=" .. tostring(BiteTypes.RodState.Equipping), "Equipped=" .. tostring(BiteTypes.RodState.Equipped), "Luring=" .. tostring(BiteTypes.RodState.Luring), "PreReel=" .. tostring(BiteTypes.RodState.PreReel), "Reeling=" .. tostring(BiteTypes.RodState.Reeling), "CatchFinished=" .. tostring(BiteTypes.RodState.CatchFinished))
end
