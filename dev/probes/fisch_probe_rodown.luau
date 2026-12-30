local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[ro]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local char = lp.Character
	local bp = lp:FindFirstChild("Backpack")
	local function listKids(c)
		local t = {}
		if c then for _, k in ipairs(c:GetChildren()) do t[#t + 1] = k.Name .. "(" .. k.ClassName .. ")" end end
		return table.concat(t, ", ")
	end
	log("backpack:", listKids(bp))
	log("char kids:", listKids(char))
	local lpd = require(rs.client.modules.legacyLocalPlayerData)
	local data = lpd.fetch()
	local function scan(inst, pfx, depth, hits)
		for _, c in ipairs(inst:GetChildren()) do
			if c.Name:lower():find("heaven") then
				hits[#hits + 1] = pfx .. c.Name .. "=" .. tostring(c:IsA("ValueBase") and c.Value or c.ClassName)
			end
			if depth < 4 and (c:IsA("Folder") or c:IsA("Configuration") or c:IsA("Model")) then
				scan(c, pfx .. c.Name .. ".", depth + 1, hits)
			end
		end
	end
	local hits = {}
	scan(data, "", 0, hits)
	log("data heaven hits:", #hits, table.concat(hits, " | "):sub(1, 500))
	-- look for Rods folder / Owned
	for _, nm in ipairs({ "Rods", "Equipped", "Owned", "Inventory", "Stats" }) do
		local node = data:FindFirstChild(nm)
		if node then
			local t = {}
			local n = 0
			for _, c in ipairs(node:GetChildren()) do
				n += 1
				if n <= 40 then
					if c:IsA("ValueBase") or c:IsA("StringValue") or c:IsA("BoolValue") or c:IsA("NumberValue") then
						t[#t + 1] = c.Name .. "=" .. tostring(c.Value)
					else
						t[#t + 1] = c.Name .. "(" .. c.ClassName .. ")"
					end
				end
			end
			log("data." .. nm, "count=" .. n, table.concat(t, ", "):sub(1, 600))
		else
			log("data." .. nm, "missing")
		end
	end
	-- library check
	local lib = require(rs.shared.modules.library)
	local rodEntry = lib.rods and lib.rods["Heaven's Rod"]
	log("library rod entry:", type(rodEntry), rodEntry and rodEntry.Price, rodEntry and rodEntry.From)
	-- click prompt again to see if it says already owned
	local inter = ws.world and ws.world:FindFirstChild("interactables")
	local disp = inter and inter:FindFirstChild("Heaven's Rod")
	-- current position
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	log("hrp", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil")
end)
log("done ok=", okAll, tostring(errAll))
