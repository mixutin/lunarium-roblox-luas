local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[d2]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local net = rs.packages.Net
	local gds = net:FindFirstChild("RF/GetDoorState")
	if gds then
		local ok, res = pcall(function() return gds:InvokeServer("RedShardDoor") end)
		log("GetDoorState RedShardDoor:", ok, tostring(res))
	end
	local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
	local hard = north and north.Puzzles and north.Puzzles.HardPuzzle
	local door = hard and hard:FindFirstChild("RedShardDoor")
	if not door then log("no door"); return end
	log("door class", door.ClassName, "pivot", string.format("%.1f,%.1f,%.1f", door:GetPivot().Position.X, door:GetPivot().Position.Y, door:GetPivot().Position.Z))
	local cs = game:GetService("CollectionService")
	log("door tags:", table.concat(cs:GetTags(door), ","))
	local attrs = {}
	for k, v in pairs(door:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
	log("door attrs:", table.concat(attrs, ","))
	for _, d in ipairs(door:GetDescendants()) do
		local a = {}
		for k, v in pairs(d:GetAttributes()) do a[#a + 1] = tostring(k) .. "=" .. tostring(v) end
		local extra = ""
		if d:IsA("BasePart") then
			extra = string.format(" trans=%.2f pos=%.1f,%.1f,%.1f size=%.1f,%.1f,%.1f collide=%s", d.Transparency, d.Position.X, d.Position.Y, d.Position.Z, d.Size.X, d.Size.Y, d.Size.Z, tostring(d.CanCollide))
		end
		log("  ", d:GetFullName():sub(#door:GetFullName() + 2), d.ClassName, table.concat(a, ","), extra)
	end
	local tags = cs:GetTags(door)
	-- buttons color state
	local buttons = hard.Buttons
	for _, b in ipairs(buttons:GetChildren()) do
		local btn = b:FindFirstChild("Button")
		local pr = btn and btn:FindFirstChild("Prompt")
		log("button", b.Name, "color", btn and tostring(btn.Color), "promptEn", pr and tostring(pr.Enabled))
	end
end)
log("done ok=", okAll, tostring(errAll))
