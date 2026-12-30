local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[oxs]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local lp = game.Players.LocalPlayer
	local ws = workspace
	local char = lp.Character
	log("char", tostring(char), "hp", tostring(char and char:GetAttribute("Health")), "state", tostring(char and char:GetAttribute("CharacterState")))
	local erc = require(rs.client.legacyControllers.EnvironmentResourceController)
	local res = erc:GetResource("OxygenPeaks")
	log("ox", string.format("Value=%.1f Server=%.1f Max=%.0f Drain=%.3f Enabled=%s", res.Value, res.ServerValue, res.Max, res.DrainRate, tostring(res.Enabled)))
	-- death screen?
	local pg = lp:FindFirstChild("PlayerGui")
	for _, n in ipairs({ "DeathScreen", "LowOxygen", "hud" }) do
		local g = pg:FindFirstChild(n)
		if g then log("gui", n, "enabled=" .. tostring(g.Enabled)) end
	end
	-- stations
	local inter = ws.world and ws.world.interactables
	local stations = {}
	for _, c in ipairs(inter:GetChildren()) do
		if c.Name == "Refill Station" then
			local p = c:GetPivot().Position
			stations[#stations + 1] = { c = c, pos = p }
		end
	end
	log("stations", #stations)
	for i, s in ipairs(stations) do
		if i <= 10 then log("  st", string.format("%.1f,%.1f,%.1f", s.pos.X, s.pos.Y, s.pos.Z)) end
	end
	if char then
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then
			local target = Vector3.new(19960, 1140, 5350)
			local best, bd = nil, math.huge
			for _, s in ipairs(stations) do
				local d = (s.pos - target).Magnitude
				if d < bd then bd = d; best = s end
			end
			if best then
				log("chosen", string.format("%.1f,%.1f,%.1f", best.pos.X, best.pos.Y, best.pos.Z))
				char:PivotTo(CFrame.new(best.pos + Vector3.new(0, 3, 3)))
				task.wait(1.0)
				local prompt = best.c:FindFirstChildWhichIsA("ProximityPrompt", true)
				log("prompt", tostring(prompt))
				if prompt then
					pcall(fireproximityprompt, prompt)
					task.wait(1.2)
					res = erc:GetResource("OxygenPeaks")
					log("after fire ox", string.format("Value=%.1f Server=%.1f", res.Value, res.ServerValue))
				end
			end
		end
	end
end)
log("done ok=", okAll, tostring(errAll))
