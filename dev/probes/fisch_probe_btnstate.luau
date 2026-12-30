local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[bs]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local net = rs.packages.Net
	local rf = net:FindFirstChild("RF/PuzzleButtonService/RequestState")
	local names = { "MoosewoodButton", "RoslitButton", "ForsakenButton", "SnowcapButton", "AncientIslesButton" }
	for _, n in ipairs(names) do
		local ok, res = pcall(function() return rf:InvokeServer(n) end)
		log("state", n, ok, tostring(res))
	end
	local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
	local hp = north and north:FindFirstChild("Puzzles")
	local hard = hp and hp:FindFirstChild("HardPuzzle")
	if hard then
		log("HardPuzzle children:")
		for _, c in ipairs(hard:GetChildren()) do
			local attrs = {}
			for k, v in pairs(c:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
			log("  ", c.Name, c.ClassName, table.concat(attrs, ","))
			if c:IsA("Model") or c:IsA("Folder") then
				for _, cc in ipairs(c:GetChildren()) do
					log("      ", cc.Name, cc.ClassName)
				end
			end
		end
	end
	-- player attrs possibly related
	local attrs = {}
	for k, v in pairs(lp:GetAttributes()) do
		if tostring(k):lower():find("puzzle") or tostring(k):lower():find("button") or tostring(k):lower():find("shard") or tostring(k):lower():find("gate") or tostring(k):lower():find("door") then
			attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v)
		end
	end
	log("player attrs:", table.concat(attrs, ","))
	-- workspace attrs
	local wattrs = {}
	for k, v in pairs(ws:GetAttributes()) do wattrs[#wattrs + 1] = tostring(k) .. "=" .. tostring(v) end
	log("workspace attrs:", table.concat(wattrs, ","))
end)
log("done ok=", okAll, tostring(errAll))
