local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[sc]", table.concat(parts, " "))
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
	for _, n in ipairs(names) do log("state", n, tostring(st(n))) end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	log("char", tostring(char), "hrp", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil", "hp", tostring(char and char:GetAttribute("Health")))
	local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
	local buttons = north and north.Puzzles and north.Puzzles.HardPuzzle and north.Puzzles.HardPuzzle.Buttons
	if buttons then
		local kids = {}
		for _, c in ipairs(buttons:GetChildren()) do kids[#kids + 1] = c.Name end
		log("buttons loaded:", table.concat(kids, ","))
		local b = buttons:FindFirstChild("SnowcapButton")
		if b then
			local button = b:FindFirstChild("Button")
			local prompt = button and button:FindFirstChild("Prompt")
			log("button", tostring(button), "pos", button and button:IsA("BasePart") and string.format("%.1f,%.1f,%.1f", button.Position.X, button.Position.Y, button.Position.Z) or "nil")
			log("prompt", tostring(prompt), "en=" .. tostring(prompt and prompt.Enabled), "hold=" .. tostring(prompt and prompt.HoldDuration), "max=" .. tostring(prompt and prompt.MaxActivationDistance), "style=" .. tostring(prompt and prompt.Style), "los=" .. tostring(prompt and prompt.RequiresLineOfSight))
			if prompt and prompt.Parent then
				local d = hrp and (hrp.Position - prompt.Parent.Position).Magnitude or -1
				log("dist to prompt parent:", string.format("%.2f", d))
				if not st("SnowcapButton") then
					local ok, err = pcall(fireproximityprompt, prompt)
					log("A fireprox", ok, tostring(err))
					task.wait(1.2)
					log("A state:", tostring(st("SnowcapButton")))
				end
				if not st("SnowcapButton") then
					local vim = game:GetService("VirtualInputManager")
					pcall(function() vim:SendKeyEvent(true, Enum.KeyCode.E, false, game) end)
					task.wait(1.3)
					pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.E, false, game) end)
					task.wait(1.0)
					log("B state (hold E):", tostring(st("SnowcapButton")))
				end
				if not st("SnowcapButton") then
					local re = net:FindFirstChild("RE/PuzzleButtonService/UpdateState")
					local ok, err = pcall(function() re:FireServer("SnowcapButton") end)
					log("C FireServer", ok, tostring(err))
					task.wait(1.0)
					log("C state:", tostring(st("SnowcapButton")))
				end
			end
		else
			log("SnowcapButton missing")
		end
	end
end)
log("done ok=", okAll, tostring(errAll))
