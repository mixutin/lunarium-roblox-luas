local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[tpb]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local lp = game.Players.LocalPlayer
	local ws = workspace
	local erc = require(rs.client.legacyControllers.EnvironmentResourceController)
	local function ox()
		local ok, res = pcall(function() return erc:GetResource("OxygenPeaks") end)
		if ok and type(res) == "table" then
			return string.format("Oxygen=%.1f/%.0f", res.Value or -1, res.Max or -1)
		end
		return "oxygen n/a"
	end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		local t0 = os.clock()
		while os.clock() - t0 < 8 do
			pcall(function()
				if lp.CharacterRequested or lp.Character then end
			end)
			task.wait(0.3)
			char = lp.Character
			hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp then break end
		end
	end
	if not hrp then
		-- try respawning via LoadCharacter if available
		log("no character/hrр; trying to wait longer")
		for _ = 1, 20 do
			task.wait(0.5)
			char = lp.Character
			hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp then break end
		end
	end
	log("char", tostring(char), "hrp", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil", ox())
	if not (char and hrp) then return end
	-- Refill at the summit station first
	local inter = ws.world and ws.world:FindFirstChild("interactables")
	local stations = {}
	if inter then
		for _, c in ipairs(inter:GetChildren()) do
			if c.Name == "Refill Station" then
				stations[#stations + 1] = c
			end
		end
	end
	local target = Vector3.new(19957, 1140.7, 5525)
	local station, bd = nil, math.huge
	for _, s in ipairs(stations) do
		local okp, piv = pcall(function() return s:GetPivot().Position end)
		if okp and piv then
			local d = (piv - target).Magnitude
			if d < bd then bd = d; station = s end
		end
	end
	if station then
		local sp = station:GetPivot().Position
		local prompt = station:FindFirstChildWhichIsA("ProximityPrompt", true)
		char:PivotTo(CFrame.new(sp + Vector3.new(0, 3, 3)))
		task.wait(1.0)
		if prompt then pcall(fireproximityprompt, prompt) end
		task.wait(1.2)
		log("after refill", ox())
	end
	-- Teleport back up to the peak puzzle
	char:PivotTo(CFrame.new(Vector3.new(19960, 1140, 5350)))
	task.wait(0.8)
	hrp = char:FindFirstChild("HumanoidRootPart")
	log("final pos", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil", ox())
end)
log("done ok=", okAll, tostring(errAll))
