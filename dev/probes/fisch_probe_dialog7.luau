local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[dg7]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local npcs = ws.world and ws.world.npcs
	local npc
	for _, c in ipairs(npcs:GetChildren()) do
		if c.Name == "???" then
			local okp, pv = pcall(function() return c:GetPivot().Position end)
			if okp and pv and (pv - Vector3.new(19870, 452, 5555)).Magnitude < 30 then npc = c; break end
		end
	end
	if not (npc and char and hrp) then log("missing"); return end
	local saved = hrp.CFrame
	local pv = npc:GetPivot().Position
	char:PivotTo(CFrame.new(pv + Vector3.new(0, 3, 4)))
	task.wait(1.2)
	local vim = game:GetService("VirtualInputManager")
	local pg = lp:FindFirstChild("PlayerGui")
	local function keyE()
		pcall(function() vim:SendKeyEvent(true, Enum.KeyCode.E, false, game) end)
		task.wait(0.08)
		pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.E, false, game) end)
	end
	keyE()
	task.wait(1.5)
	local opts = pg:FindFirstChild("options")
	if not opts then
		log("no PlayerGui.options; pressing E again")
		keyE()
		task.wait(1.5)
		opts = pg:FindFirstChild("options")
	end
	log("options:", tostring(opts), opts and opts.ClassName or "")
	if opts then
		local function dump(inst, depth)
			for _, c in ipairs(inst:GetChildren()) do
				local extra = ""
				if c:IsA("TextLabel") or c:IsA("TextButton") then
					extra = " text=" .. tostring(c.Text):sub(1, 40) .. " vis=" .. tostring(c.Visible)
				end
				if c:IsA("GuiObject") then
					extra ..= " abs=" .. string.format("%.0f,%.0f", c.AbsolutePosition.X, c.AbsolutePosition.Y) .. " size=" .. string.format("%.0f,%.0f", c.AbsoluteSize.X, c.AbsoluteSize.Y)
				end
				log("  " .. string.rep(" ", depth) .. c.Name .. "[" .. c.ClassName .. "]" .. extra)
				if depth < 2 then
					dump(c, depth + 1)
				end
			end
		end
		dump(opts, 0)
		-- also check safezone options
		local hud = pg:FindFirstChild("hud")
		local sz = hud and hud:FindFirstChild("safezone")
		if sz then
			for _, c in ipairs(sz:GetChildren()) do
				if c.Name == "options" then
					log("safezone has options", c.ClassName)
				end
			end
		end
		-- try clicking each button in options via VIM
		local btn
		for _, d in ipairs(opts:GetDescendants()) do
			if d:IsA("TextButton") then
				btn = d
				break
			end
		end
		if not btn then
			for _, d in ipairs(opts:GetDescendants()) do
				if d:IsA("GuiButton") then
					btn = d
					break
				end
			end
		end
		log("click btn:", tostring(btn), btn and btn:GetFullName() or "")
		if btn then
			local ax, ay = btn.AbsolutePosition.X + btn.AbsoluteSize.X / 2, btn.AbsolutePosition.Y + btn.AbsoluteSize.Y / 2
			log("click at", string.format("%.0f,%.0f", ax, ay))
			pcall(function()
				vim:SendMouseButtonEvent(ax, ay, 0, true, game, 1)
				task.wait(0.06)
				vim:SendMouseButtonEvent(ax, ay, 0, false, game, 1)
			end)
			task.wait(1.2)
			local dl = npc.Head:FindFirstChild("dialogline")
			local title = dl and dl:FindFirstChild("title")
			log("after click: dialogline=" .. tostring(title and title.Text or ""):sub(1, 60), "optionsExists=" .. tostring(pg:FindFirstChild("options") ~= nil))
		end
	end
	-- close dialog if still open
	char:PivotTo(saved)
end)
log("done ok=", okAll, tostring(errAll))
