local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[dr]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local net = rs.packages.Net
	local names = { "MoosewoodButton", "RoslitButton", "ForsakenButton", "SnowcapButton", "AncientIslesButton" }
	local rf = net:FindFirstChild("RF/PuzzleButtonService/RequestState")
	for _, n in ipairs(names) do
		local ok, res = pcall(function() return rf:InvokeServer(n) end)
		log("state", n, tostring(res))
	end
	local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
	local hp = north and north:FindFirstChild("Puzzles")
	local hard = hp and hp:FindFirstChild("HardPuzzle")
	local door = hard and hard:FindFirstChild("RedShardDoor")
	if door then
		log("door", door.ClassName, "pivot", string.format("%.1f,%.1f,%.1f", door:GetPivot().Position.X, door:GetPivot().Position.Y, door:GetPivot().Position.Z))
		for _, d in ipairs(door:GetDescendants()) do
			local attrs = {}
			for k, v in pairs(d:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
			log("  desc", d:GetFullName():sub(#door:GetFullName() + 2), d.ClassName, table.concat(attrs, ","))
			if d:IsA("BasePart") then
				log("     trans=" .. tostring(d.Transparency) .. " pos=" .. string.format("%.1f,%.1f,%.1f", d.Position.X, d.Position.Y, d.Position.Z) .. " size=" .. string.format("%.1f,%.1f,%.1f", d.Size.X, d.Size.Y, d.Size.Z) .. " canCollide=" .. tostring(d.CanCollide))
			end
		end
	end
	-- check collection service tags on the door
	local cs = game:GetService("CollectionService")
	if door then
		local tags = cs:GetTags(door)
		log("door tags:", table.concat(tags, ","))
	end
	-- Find any DoorService remotes or Net listeners
	local netKids = {}
	for _, c in ipairs(rs.packages.Net:GetChildren()) do
		if c.Name:lower():find("door") or c.Name:lower():find("puzzle") or c.Name:lower():find("gate") then
			netKids[#netKids + 1] = c.Name .. " (" .. c.ClassName .. ")"
		end
	end
	log("net:", table.concat(netKids, " | "))
	-- shared modules containing Door
	local shared = rs.shared
	for _, c in ipairs(shared:GetDescendants()) do
		if c.Name:lower():find("door") or c.Name:lower():find("puzzle") then
			log("shared:", c:GetFullName(), c.ClassName)
		end
	end
	-- client modules/controllers
	local client = rs.client
	for _, c in ipairs(client:GetDescendants()) do
		if c.Name:lower():find("door") or c.Name:lower():find("puzzle") then
			log("client:", c:GetFullName(), c.ClassName)
		end
	end
end)
log("done ok=", okAll, tostring(errAll))
