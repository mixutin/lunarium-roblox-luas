local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[an]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local net = rs.packages.Net
	local rf = net:FindFirstChild("RF/PuzzleButtonService/RequestState")
	local function st(n)
		local ok, res = pcall(function() return rf:InvokeServer(n) end)
		return ok and res == true
	end
	log("start AncientIsles:", tostring(st("AncientIslesButton")))
	local char = lp.Character
	local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
	local buttons = north and north.Puzzles and north.Puzzles.HardPuzzle and north.Puzzles.HardPuzzle.Buttons
	local b = buttons and buttons:FindFirstChild("AncientIslesButton")
	local button = b and b:FindFirstChild("Button")
	local prompt = button and button:FindFirstChild("Prompt")
	if not (char and button) then log("missing button/char"); return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	log("button pos", string.format("%.1f,%.1f,%.1f", button.Position.X, button.Position.Y, button.Position.Z), "cur hrp", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil")
	local vim = game:GetService("VirtualInputManager")
	-- try approach offsets around the button
	local offsets = {
		Vector3.new(0, 1.6, 2.0),
		Vector3.new(2.0, 1.6, 0),
		Vector3.new(-2.0, 1.6, 0),
		Vector3.new(0, 1.6, -2.0),
		Vector3.new(1.6, 1.6, 1.6),
		Vector3.new(-1.6, 1.6, 1.6),
		Vector3.new(1.6, 1.6, -1.6),
		Vector3.new(-1.6, 1.6, -1.6),
	}
	local placed = false
	for i, off in ipairs(offsets) do
		char:PivotTo(CFrame.new(button.Position + off))
		task.wait(0.8)
		hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then
			local d = (hrp.Position - button.Position).Magnitude
			log("offset", i, "hrp", string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z), "dist", string.format("%.2f", d))
			if d <= 3.2 then placed = true; break end
		end
	end
	if placed then
		log("placed close; E hold")
		pcall(function() vim:SendKeyEvent(true, Enum.KeyCode.E, false, game) end)
		task.wait(1.6)
		pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.E, false, game) end)
		task.wait(1.2)
		log("after E hold AncientIsles:", tostring(st("AncientIslesButton")))
		if not st("AncientIslesButton") and prompt then
			pcall(fireproximityprompt, prompt)
			task.wait(1.2)
			log("after fireprox:", tostring(st("AncientIslesButton")))
		end
	end
end)
log("done ok=", okAll, tostring(errAll))
