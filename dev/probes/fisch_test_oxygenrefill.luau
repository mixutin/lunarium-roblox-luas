local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[orf]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local lp = game.Players.LocalPlayer
	local ws = workspace
	local erc = require(rs.client.legacyControllers.EnvironmentResourceController)
	local function ox()
		local ok, res = pcall(function() return erc:GetResource("OxygenPeaks") end)
		if ok and type(res) == "table" then
			return string.format("Value=%.1f Server=%.1f Max=%.0f En=%s Drain=%.3f", res.Value or -1, res.ServerValue or -1, res.Max or -1, tostring(res.Enabled), res.DrainRate or -1)
		end
		return "n/a " .. tostring(res)
	end
	log("start ox:", ox())
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then log("no char"); return end
	local saved = hrp.CFrame
	char:PivotTo(CFrame.new(Vector3.new(20000, 1050, 5620)))
	for i = 1, 7 do
		task.wait(5)
		log("t" .. (i * 5), ox())
	end
	-- find refill station nearest to summit
	local inter = ws.world and ws.world.interactables
	local stations = {}
	for _, c in ipairs(inter:GetChildren()) do
		if c.Name == "Refill Station" then
			stations[#stations + 1] = c
		end
	end
	log("stations:", #stations)
	local targetPos = Vector3.new(19957, 1140.7, 5525)
	local station, best = nil, math.huge
	for _, s in ipairs(stations) do
		local p = s:GetPivot().Position
		local d = (p - targetPos).Magnitude
		if d < best then best = d; station = s end
	end
	if not station then log("no station"); return end
	local sp = station:GetPivot().Position
	log("chosen station", string.format("%.1f,%.1f,%.1f", sp.X, sp.Y, sp.Z), "dist", string.format("%.0f", best))
	char:PivotTo(CFrame.new(sp + Vector3.new(0, 3, 3)))
	task.wait(1.0)
	local prompt = station:FindFirstChildWhichIsA("ProximityPrompt", true)
	log("prompt", tostring(prompt), "hidden?", tostring(prompt and prompt.Parent and prompt.Parent.Name))
	log("before fire:", ox())
	if prompt then
		local ok = pcall(fireproximityprompt, prompt)
		log("fired", ok)
	end
	task.wait(1.0)
	log("after fire:", ox())
	-- try pressing E
	local vim = game:GetService("VirtualInputManager")
	pcall(function()
		vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
		task.wait(0.08)
		vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
	end)
	task.wait(1.0)
	log("after E:", ox())
	-- try fire again after a moment
	if prompt then pcall(fireproximityprompt, prompt) end
	task.wait(1.0)
	log("after fire2:", ox())
	char:PivotTo(saved)
end)
log("done ok=", okAll, tostring(errAll))
