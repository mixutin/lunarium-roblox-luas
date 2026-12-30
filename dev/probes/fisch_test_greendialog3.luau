local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[gg3]", table.concat(parts, " "))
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
	local function dialogText()
		local dl = npc.Head:FindFirstChild("dialogline")
		local title = dl and dl:FindFirstChild("title")
		return title and tostring(title.Text) or ""
	end
	local function listOptions()
		local opts = pg:FindFirstChild("options")
		if not opts or not opts.Parent then return nil, {} end
		local sz = opts:FindFirstChild("safezone")
		if not sz then return opts, {} end
		local out = {}
		for _, c in ipairs(sz:GetChildren()) do
			if c.Name:match("^%d+option$") and c.Visible then
				local textLbl = c:FindFirstChild("text")
				local btn = c:FindFirstChild("button")
				if btn then
					out[#out + 1] = { name = c.Name, text = textLbl and tostring(textLbl.Text) or "", btn = btn }
				end
			end
		end
		return opts, out
	end
	-- make sure a dialog is open
	if not pg:FindFirstChild("options") then
		keyE()
		task.wait(1.6)
	end
	local _, list = listOptions()
	log("options found:", #list)
	if #list == 0 then
		keyE()
		task.wait(1.6)
		_, list = listOptions()
		log("options after E:", #list)
	end
	if #list > 0 then
		local o = list[1]
		for _, x in ipairs(list) do
			if x.text:lower():find("freez") then o = x end
		end
		log("target option:", o.name, o.text, "btn", o.btn:GetFullName())
		local before = dialogText()
		-- method 1: firesignal
		local ok1, err1 = pcall(function()
			firesignal(o.btn.MouseButton1Click)
		end)
		task.wait(1.0)
		log("m1 firesignal", ok1, tostring(err1), "text changed=" .. tostring(dialogText() ~= before), "text=" .. dialogText():sub(1, 50), "optionsLeft=" .. tostring(pg:FindFirstChild("options") ~= nil))
		if dialogText() == before and pg:FindFirstChild("options") then
			-- method 2: getconnections
			local ok2, err2 = pcall(function()
				local conns = getconnections(o.btn.MouseButton1Click)
				log("  connections:", #conns)
				for _, c in ipairs(conns) do
					local fn = c.Function or c.func
					if type(fn) == "function" then
						fn()
						break
					end
				end
			end)
			task.wait(1.0)
			log("m2 getconnections", ok2, tostring(err2), "text changed=" .. tostring(dialogText() ~= before), "text=" .. dialogText():sub(1, 50), "optionsLeft=" .. tostring(pg:FindFirstChild("options") ~= nil))
		end
		if dialogText() == before and pg:FindFirstChild("options") then
			-- method 3: VIM mouse move + click
			local b = o.btn
			local ax, ay = b.AbsolutePosition.X + b.AbsoluteSize.X / 2, b.AbsolutePosition.Y + b.AbsoluteSize.Y / 2
			pcall(function()
				vim:SendMouseMoveEvent(ax, ay, game)
				task.wait(0.05)
				vim:SendMouseButtonEvent(ax, ay, 0, true, game, 1)
				task.wait(0.1)
				vim:SendMouseButtonEvent(ax, ay, 0, false, game, 1)
			end)
			task.wait(1.0)
			log("m3 vim", "text changed=" .. tostring(dialogText() ~= before), "text=" .. dialogText():sub(1, 50), "optionsLeft=" .. tostring(pg:FindFirstChild("options") ~= nil))
		end
	end
	char:PivotTo(saved)
end)
log("done ok=", okAll, tostring(errAll))
