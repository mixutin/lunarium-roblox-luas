local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[dg5]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local npcs = ws.world and ws.world.npcs
	local npc
	if npcs then
		for _, c in ipairs(npcs:GetChildren()) do
			if c.Name == "???" then
				local okp, pv = pcall(function() return c:GetPivot().Position end)
				if okp and pv and (pv - Vector3.new(19870, 452, 5555)).Magnitude < 30 then
					npc = c
					break
				end
			end
		end
	end
	log("npc", tostring(npc))
	if not (npc and char and hrp) then
		return
	end
	local saved = hrp.CFrame
	local pv = npc:GetPivot().Position
	char:PivotTo(CFrame.new(pv + Vector3.new(0, 3, 4)))
	task.wait(1.2)
	local prompt
	for _, d in ipairs(npc:GetDescendants()) do
		if d:IsA("ProximityPrompt") then prompt = d; break end
	end
	local events = game.ReplicatedStorage:FindFirstChild("events")
	local ds = events and events:FindFirstChild("dialogstart")
	local fired = 0
	if ds then
		ds.OnClientEvent:Connect(function()
			fired += 1
			log("dialogstart event received", fired)
		end)
	end
	local vim = game:GetService("VirtualInputManager")
	log("prompt enabled", tostring(prompt and prompt.Enabled), "dist", tostring(hrp and (hrp.Position - npc:FindFirstChild("HumanoidRootPart").Position).Magnitude))
	-- try key press E
	pcall(function()
		vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
	end)
	task.wait(0.12)
	pcall(function()
		vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
	end)
	for i = 1, 4 do
		task.wait(0.6)
		log("t" .. i, "events=" .. fired, "dlink=" .. tostring(char:FindFirstChild("dialoglink") ~= nil), "promptEn=" .. tostring(prompt and prompt.Enabled))
	end
	if fired == 0 then
		log("trying fireproximityprompt with hold 0.1")
		pcall(fireproximityprompt, prompt, 0.1)
		task.wait(1.0)
		log("after fireproximityprompt events=" .. fired, "dlink=" .. tostring(char:FindFirstChild("dialoglink") ~= nil))
	end
	-- inspect the ProximityPrompts gui
	local pg = lp:FindFirstChild("PlayerGui")
	local ppgui = pg and pg:FindFirstChild("ProximityPrompts")
	if ppgui then
		for _, d in ipairs(ppgui:GetDescendants()) do
			if d:IsA("TextLabel") and d.Text ~= "" then
				log("pp label", d:GetFullName(), "|", tostring(d.Text):sub(1, 40))
			end
		end
	end
	-- wait for dialog and log texts
	for i = 1, 4 do
		task.wait(1.0)
		local dlink = char:FindFirstChild("dialoglink")
		local lines = {}
		for _, c in ipairs(char:GetChildren()) do
			if c.Name == "dialogline" or c.Name == "responseline" then
				local title = c:FindFirstChild("title")
				lines[#lines + 1] = c.Name .. "=" .. tostring(title and title.Text or ""):sub(1, 60)
			end
		end
		local opts = pg:FindFirstChild("options")
		local optNames = {}
		if opts then
			for _, d in ipairs(opts:GetDescendants()) do
				if d:IsA("TextButton") then
					local t = ""
					for _, cc in ipairs(d:GetDescendants()) do
						if cc:IsA("TextLabel") and cc.Text ~= "" then t = cc.Text; break end
					end
					if d.Text ~= "" then t = d.Text end
					optNames[#optNames + 1] = d.Name .. ":" .. tostring(t):sub(1, 40)
				end
			end
		end
		log("w" .. i, "dlink=" .. tostring(dlink ~= nil), "lines=" .. table.concat(lines, " | "), "opts=" .. table.concat(optNames, " | "))
	end
	char:PivotTo(saved)
end)
log("done ok=", okAll, tostring(errAll))
