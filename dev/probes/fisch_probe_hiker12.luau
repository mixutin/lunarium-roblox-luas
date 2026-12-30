local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[h12]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local net = rs.packages.Net
	local gds = net:FindFirstChild("RF/GetDoorState")
	if gds then
		local ok, res = pcall(function() return gds:InvokeServer("RedShardDoor") end)
		log("GetDoorState RedShardDoor:", ok, tostring(res))
	end
	local npcs = ws.world and ws.world:FindFirstChild("npcs")
	local target = Vector3.new(19922, 1139, 5351)
	if npcs then
		for _, n in ipairs(npcs:GetChildren()) do
			local ok, piv = pcall(function() return n:GetPivot().Position end)
			if ok and piv and (piv - target).Magnitude < 60 then
				local attrs = {}
				for k, v in pairs(n:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
				log("npc", n.Name, string.format("%.1f,%.1f,%.1f", piv.X, piv.Y, piv.Z), table.concat(attrs, ","))
				for _, d in ipairs(n:GetDescendants()) do
					if d:IsA("ProximityPrompt") then
						log("   prompt", d:GetFullName():sub(#n:GetFullName() + 2), "obj=" .. tostring(d.ObjectText), "act=" .. tostring(d.ActionText), "en=" .. tostring(d.Enabled))
					end
				end
			end
		end
		log("npcs total", #npcs:GetChildren())
	end
	local inter = ws.world and ws.world:FindFirstChild("interactables")
	if inter then
		for _, c in ipairs(inter:GetChildren()) do
			local ok, piv = pcall(function() return c:GetPivot().Position end)
			if ok and piv and (piv - target).Magnitude < 60 then
				local attrs = {}
				for k, v in pairs(c:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
				log("inter", c.Name, c.ClassName, string.format("%.1f,%.1f,%.1f", piv.X, piv.Y, piv.Z), table.concat(attrs, ","))
			end
		end
	end
	-- current position
	local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
	log("hrp", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil")
end)
log("done ok=", okAll, tostring(errAll))
