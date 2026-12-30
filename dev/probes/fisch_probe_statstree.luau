local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[st]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local dc = require(rs.client.legacyControllers.DataController)
	-- explore InventoryReplicator / StorageReplicator
	for _, key in ipairs({ "InventoryReplicator", "StorageReplicator", "PlayerDataReplicator", "BestiaryReplicator" }) do
		local rep = dc[key]
		if type(rep) == "table" then
			local k = {}
			for kk, vv in pairs(rep) do k[#k + 1] = tostring(kk) .. ":" .. type(vv) end
			log(key, table.concat(k, ", "):sub(1, 400))
		else
			log(key, type(rep))
		end
	end
	-- PlayerStats tree
	local ps = ws:FindFirstChild("PlayerStats")
	if ps then
		log("PlayerStats children:")
		for _, c in ipairs(ps:GetChildren()) do log("  ", c.Name, c.ClassName) end
		local pl = ps:FindFirstChild(lp.Name)
		if pl then
			for _, c in ipairs(pl:GetChildren()) do
				log("  ", lp.Name .. "." .. c.Name, c.ClassName, #c:GetChildren())
				if c.Name == "T" then
					for _, cc in ipairs(c:GetChildren()) do
						log("    T.", cc.Name, cc.ClassName, #cc:GetChildren())
					end
				end
			end
		end
	end
	-- legacyLocalPlayerData module keys
	local lpd = require(rs.client.modules.legacyLocalPlayerData)
	local lk = {}
	for k, v in pairs(lpd) do lk[#lk + 1] = tostring(k) .. ":" .. type(v) end
	log("lpd keys:", table.concat(lk, ", "):sub(1, 500))
	local okS, src = pcall(decompile, rs.client.modules.legacyLocalPlayerData)
	if okS and type(src) == "string" then
		writefile("fisch_ref/legacyLocalPlayerData.lua", src)
		log("decompiled lpd", #src)
	end
	-- data with most children search under PlayerStats
	for _, c in ipairs(ps:GetDescendants()) do
		if c.Name:lower():find("heaven") then
			log("PlayerStats heaven:", c:GetFullName(), c.ClassName, c:IsA("ValueBase") and tostring(c.Value) or "")
		end
	end
	-- Search anywhere in Workspace for "Heaven's Rod" string values (bounded)
	local hits = 0
	for _, d in ipairs(ws:GetDescendants()) do
		if d:IsA("StringValue") and tostring(d.Value):lower():find("heaven") then
			log("ws string heaven:", d:GetFullName(), "=", tostring(d.Value):sub(1, 100))
			hits += 1
			if hits > 10 then break end
		end
	end
	log("ws string heaven hits", hits)
end)
log("done ok=", okAll, tostring(errAll))
