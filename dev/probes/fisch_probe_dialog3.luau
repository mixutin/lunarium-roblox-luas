local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[dg3]", table.concat(parts, " "))
end
local ok, err = pcall(function()
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local w = ws:FindFirstChild("world")
	local npcs = w and w:FindFirstChild("npcs")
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
	log("npc", tostring(npc), "char", tostring(char ~= nil), "hrp", tostring(hrp ~= nil))
	if npc and char and hrp then
		local saved = hrp.CFrame
		local pv = npc:GetPivot().Position
		char:PivotTo(CFrame.new(pv + Vector3.new(0, 3, 4)))
		task.wait(1.0)
		local prompt
		for _, d in ipairs(npc:GetDescendants()) do
			if d:IsA("ProximityPrompt") then prompt = d; break end
		end
		log("prompt", tostring(prompt), prompt and prompt:GetFullName() or "")
		if prompt then
			log("props: Hold=" .. tostring(prompt.HoldDuration), "MaxDist=" .. tostring(prompt.MaxActivationDistance), "Key=" .. tostring(prompt.KeyboardKeyCode), "enabled=" .. tostring(prompt.Enabled), "style=" .. tostring(prompt.Style), "LOS=" .. tostring(prompt.RequiresLineOfSight))
			local events = game.ReplicatedStorage:FindFirstChild("events")
			local ds = events and events:FindFirstChild("dialogstart")
			log("dialogstart:", tostring(ds))
			local fired = 0
			if ds then
				ds.OnClientEvent:Connect(function()
					fired += 1
					log("dialogstart event received!", fired)
				end)
			end
			local okf, errf = pcall(fireproximityprompt, prompt)
			log("fireproximityprompt", okf, tostring(errf))
			for i = 1, 5 do
				task.wait(0.8)
				local pg = lp:FindFirstChild("PlayerGui")
				local pieces = {}
				local dlink = char:FindFirstChild("dialoglink")
				pieces[#pieces + 1] = "dlink=" .. tostring(dlink ~= nil)
				local opts = pg:FindFirstChild("options")
				pieces[#pieces + 1] = "options=" .. tostring(opts ~= nil)
				for _, d in ipairs(char:GetDescendants()) do
					if d:IsA("BillboardGui") then
						local title = d:FindFirstChild("title")
						pieces[#pieces + 1] = "bb:" .. d.Name .. "=" .. tostring(title and title.Text or "")
					end
				end
				log("t" .. i, table.concat(pieces, " | "), "promptEn=" .. tostring(prompt.Enabled), "events=" .. fired)
			end
			-- inspect options
			local pg = lp:FindFirstChild("PlayerGui")
			local opts = pg:FindFirstChild("options")
			if opts then
				for _, d in ipairs(opts:GetDescendants()) do
					if d:IsA("TextButton") then
						log("option btn", d:GetFullName(), "text=" .. tostring(d.Text))
					end
				end
			end
		end
		char:PivotTo(saved)
	end
end)
log("done ok=", ok, tostring(err))
