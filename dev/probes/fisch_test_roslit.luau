local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[rb]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local net = rs.packages.Net
	local rf = net:FindFirstChild("RF/PuzzleButtonService/RequestState")
	local re = net:FindFirstChild("RE/PuzzleButtonService/UpdateState")
	local function state()
		local ok, res = pcall(function() return rf:InvokeServer("RoslitButton") end)
		return ok and res == true
	end
	log("start state:", tostring(state()))
	local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
	local buttons = north and north.Puzzles and north.Puzzles.HardPuzzle and north.Puzzles.HardPuzzle.Buttons
	local btn = buttons and buttons:FindFirstChild("RoslitButton")
	local button = btn and btn:FindFirstChild("Button")
	local prompt = button and button:FindFirstChild("Prompt")
	log("btn", tostring(btn), "prompt", tostring(prompt), "en", tostring(prompt and prompt.Enabled))
	-- Test A: fireproximityprompt
	if prompt then
		local ok, err = pcall(fireproximityprompt, prompt)
		log("A fireproximityprompt", ok, tostring(err))
		task.wait(1.5)
		log("A state:", tostring(state()))
	end
	-- Test B: hold E for 1.3s
	if not state() then
		local vim = game:GetService("VirtualInputManager")
		pcall(function()
			vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
		end)
		task.wait(1.3)
		pcall(function()
			vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
		end)
		task.wait(1.0)
		log("B state (hold E):", tostring(state()))
	end
	-- Test C: direct FireServer
	if not state() then
		local ok, err = pcall(function()
			re:FireServer("RoslitButton")
		end)
		log("C FireServer", ok, tostring(err))
		task.wait(1.0)
		log("C state:", tostring(state()))
	end
	if not state() and prompt then
		-- Test D: check prompt props
		local p = {}
		for k, v in pairs(prompt:GetAttributes()) do p[#p + 1] = tostring(k) .. "=" .. tostring(v) end
		log("prompt attrs:", table.concat(p, ","))
		log("prompt props: Hold=" .. tostring(prompt.HoldDuration), "MaxDist=" .. tostring(prompt.MaxActivationDistance), "enabled=" .. tostring(prompt.Enabled), "clickable=" .. tostring(prompt.ClickablePrompt), "LOS=" .. tostring(prompt.RequiresLineOfSight), "style=" .. tostring(prompt.Style))
		local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		log("dist to prompt parent:", tostring(hrp and (hrp.Position - prompt.Parent.Position).Magnitude))
		-- Test E: explicit firesignal on Triggered
		local ok, err = pcall(function()
			firesignal(prompt.Triggered)
		end)
		log("E firesignal Triggered", ok, tostring(err))
		task.wait(1.0)
		log("E state:", tostring(state()))
	end
end)
log("done ok=", okAll, tostring(errAll))
