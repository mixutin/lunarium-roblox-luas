local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[b3]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local net = rs.packages.Net
	local rf = net:FindFirstChild("RF/PuzzleButtonService/RequestState")
	local names = { "MoosewoodButton", "RoslitButton", "ForsakenButton", "SnowcapButton", "AncientIslesButton" }
	local function st(n)
		local ok, res = pcall(function() return rf:InvokeServer(n) end)
		return ok and res == true
	end
	local function states()
		local t = {}
		for _, n in ipairs(names) do t[#t + 1] = n:gsub("Button$", "") .. "=" .. tostring(st(n)) end
		return table.concat(t, " ")
	end
	log("states:", states())
	local char = lp.Character
	local vim = game:GetService("VirtualInputManager")
	-- SNOWCAP: approach very close and try real E hold
	local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
	local buttons = north and north.Puzzles and north.Puzzles.HardPuzzle and north.Puzzles.HardPuzzle.Buttons
	local b = buttons and buttons:FindFirstChild("SnowcapButton")
	local button = b and b:FindFirstChild("Button")
	local prompt = button and button:FindFirstChild("Prompt")
	if char and button and prompt then
		char:PivotTo(CFrame.new(button.Position + Vector3.new(0, 1.8, 2.2)))
		task.wait(1.2)
		local hrp = char:FindFirstChild("HumanoidRootPart")
		log("snowcap dist:", hrp and string.format("%.2f", (hrp.Position - button.Position).Magnitude) or "nil", "promptEn=" .. tostring(prompt.Enabled))
		pcall(function() vim:SendKeyEvent(true, Enum.KeyCode.E, false, game) end)
		task.wait(1.5)
		pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.E, false, game) end)
		task.wait(1.2)
		log("after E hold:", states())
		if not st("SnowcapButton") then
			pcall(fireproximityprompt, prompt)
			task.wait(1.2)
			log("after fireprox:", states())
		end
	else
		log("snowcap button not loaded")
	end
	-- ANCIENT ISLES
	local aiPos = Vector3.new(5506.8, 145.0, -314.8)
	char:PivotTo(CFrame.new(aiPos + Vector3.new(0, 3, 3)))
	task.wait(2.5)
	local b2 = buttons and buttons:FindFirstChild("AncientIslesButton")
	local button2 = b2 and b2:FindFirstChild("Button")
	local prompt2 = button2 and button2:FindFirstChild("Prompt")
	log("ancient button loaded:", tostring(b2 ~= nil), "prompt", tostring(prompt2), "en=" .. tostring(prompt2 and prompt2.Enabled))
	if prompt2 then
		local hrp = char:FindFirstChild("HumanoidRootPart")
		log("ancient dist:", hrp and string.format("%.2f", (hrp.Position - button2.Position).Magnitude) or "nil")
		pcall(fireproximityprompt, prompt2)
		task.wait(1.2)
		log("after ancient fireprox:", states())
		if not st("AncientIslesButton") then
			log("ancient props: hold=" .. tostring(prompt2.HoldDuration), "max=" .. tostring(prompt2.MaxActivationDistance), "en=" .. tostring(prompt2.Enabled), "los=" .. tostring(prompt2.RequiresLineOfSight), "style=" .. tostring(prompt2.Style))
			pcall(function() vim:SendKeyEvent(true, Enum.KeyCode.E, false, game) end)
			task.wait(1.5)
			pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.E, false, game) end)
			task.wait(1.0)
			log("ancient after E:", states())
		end
	end
end)
log("done ok=", okAll, tostring(errAll))
