local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[vt]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local net = rs.packages.Net
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	log("hrp", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil")
	local erc = require(rs.client.legacyControllers.EnvironmentResourceController)
	local okR, res = pcall(function() return erc:GetResource("OxygenPeaks") end)
	if okR and type(res) == "table" then log("oxygen", string.format("%.1f/%.0f", res.Value, res.Max)) end
	-- door state
	local gds = net:FindFirstChild("RF/GetDoorState")
	if gds then
		for _, dn in ipairs({ "NorthFinalPuzzleDoor", "RedShardDoor" }) do
			local ok, r = pcall(function() return gds:InvokeServer(dn) end)
			log("door", dn, ok, tostring(r))
		end
	end
	-- final puzzle state
	local nfps = net:FindFirstChild("RF/NorthFinalPuzzleService/RequestState")
	if nfps then
		local ok, r = pcall(function() return nfps:InvokeServer() end)
		log("NorthFinalPuzzle state:", ok, type(r) == "table" and (tostring(r.Blue) .. "/" .. tostring(r.Green) .. "/" .. tostring(r.Yellow) .. "/" .. tostring(r.Red)) or tostring(r))
	end
	-- cache flag
	local okL, lpd = pcall(require, rs.client.modules.legacyLocalPlayerData)
	if okL and lpd then
		local data = lpd.fetch()
		local cache = data and data:FindFirstChild("Cache")
		if cache then
			local hits = {}
			for _, d in ipairs(cache:GetDescendants()) do
				if d.Name:lower():find("north") or d.Name:lower():find("final") or d.Name:lower():find("heaven") or d.Name:lower():find("puzzle") then
					hits[#hits + 1] = d.Name .. "=" .. tostring(d:IsA("ValueBase") and d.Value or d.ClassName)
				end
			end
			log("cache:", table.concat(hits, " | "))
		end
		local stats = data and data:FindFirstChild("Stats")
		log("coins:", tostring(stats and stats:FindFirstChild("coins") and stats.coins.Value))
	end
	-- heaven / rod prompts in workspace
	local found = 0
	for _, d in ipairs(ws:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			local s = (tostring(d.ObjectText) .. " " .. tostring(d.ActionText) .. " " .. d:GetFullName()):lower()
			if s:find("heaven") then
				local parentPos = d.Parent and d.Parent:IsA("BasePart") and d.Parent.Position
				log("prompt", d:GetFullName(), "obj=" .. tostring(d.ObjectText), "act=" .. tostring(d.ActionText), "en=" .. tostring(d.Enabled), parentPos and string.format("%.1f,%.1f,%.1f", parentPos.X, parentPos.Y, parentPos.Z) or "")
				found += 1
			end
		end
	end
	log("heaven prompts found:", found)
	-- world.interactables names with heaven or rod
	local inter = ws.world and ws.world:FindFirstChild("interactables")
	if inter then
		local kids = {}
		for _, c in ipairs(inter:GetChildren()) do
			if c.Name:lower():find("heaven") or c.Name:lower():find("rod") then
				local okp, piv = pcall(function() return c:GetPivot().Position end)
				kids[#kids + 1] = c.Name .. (okp and piv and ("@" .. string.format("%.0f,%.0f,%.0f", piv.X, piv.Y, piv.Z)) or "")
			end
		end
		log("interactables:", table.concat(kids, " | "))
	end
	-- door model + surroundings
	local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
	if north then
		local function scan(inst, pfx, depth)
			for _, c in ipairs(inst:GetChildren()) do
				if c.Name:lower():find("final") or c.Name:lower():find("winner") or c.Name:lower():find("reward") or c.Name:lower():find("vault") or c.Name:lower():find("heaven") then
					local okp, piv = pcall(function() return c:GetPivot().Position end)
					log("map node", pfx .. c.Name, c.ClassName, okp and piv and string.format("%.1f,%.1f,%.1f", piv.X, piv.Y, piv.Z) or "")
				end
				if depth < 2 and c:IsA("Model") or c:IsA("Folder") then
					if depth < 2 then scan(c, pfx .. c.Name .. ".", depth + 1) end
				end
			end
		end
		scan(north, "North.", 0)
	end
	-- probe position of "Heaven's Rod" display parts in world? search names in all workspace
	local hits2 = 0
	for _, d in ipairs(ws:GetDescendants()) do
		local n = d.Name:lower()
		if n:find("heaven") then
			local okp, piv = pcall(function() return d:GetPivot().Position end)
			log("ws heaven node", d:GetFullName(), d.ClassName, okp and piv and string.format("%.1f,%.1f,%.1f", piv.X, piv.Y, piv.Z) or "")
			hits2 += 1
			if hits2 > 25 then break end
		end
	end
end)
log("done ok=", okAll, tostring(errAll))
