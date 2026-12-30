local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[gg]", table.concat(parts, " "))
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
	-- start dialog
	local okStart = pcall(fireproximityprompt, npc.dialogprompt)
	-- fireproximityprompt didn't work previously; use E
	keyE()
	task.wait(1.2)
	local closedCount = 0
	local pickedLog = {}
	for i = 1, 40 do
		local text = dialogText()
		local opts, list = listOptions()
		local preview = {}
		for _, o in ipairs(list) do
			if #preview < 4 then preview[#preview + 1] = o.name .. "=" .. o.text:sub(1, 40) end
		end
		log("i" .. i, "text=" .. text:sub(1, 60), "opts=" .. #list, table.concat(preview, " | "))
		if #list > 0 then
			local pick = nil
			-- prefer positive keywords
			for _, o in ipairs(list) do
				local t = o.text:lower()
				if t:find("crystal") or t:find("take") or t:find("yes") or t:find("sure") or t:find("thank") or t:find("right") or t:find("freez") then
					pick = o
					break
				end
			end
			if not pick then
				for _, o in ipairs(list) do
					local t = o.text:lower()
					if not (t:find("no") or t:find("leave") or t:find("goodbye") or t == '["..."]' or t:find("bye")) then
						pick = o
						break
					end
				end
			end
			pick = pick or list[1]
			local b = pick.btn
			local ax, ay = b.AbsolutePosition.X + b.AbsoluteSize.X / 2, b.AbsolutePosition.Y + b.AbsoluteSize.Y / 2
			log("pick", pick.name, pick.text:sub(1, 50), "click", string.format("%.0f,%.0f", ax, ay))
			pcall(function()
				vim:SendMouseButtonEvent(ax, ay, 0, true, game, 1)
				task.wait(0.06)
				vim:SendMouseButtonEvent(ax, ay, 0, false, game, 1)
			end)
			task.wait(0.8)
			closedCount = 0
		else
			local dlink = char:FindFirstChild("dialoglink")
			if text ~= "" then
				keyE()
				closedCount = 0
				task.wait(0.6)
			else
				if not dlink and not pg:FindFirstChild("options") then
					closedCount += 1
				end
				task.wait(0.6)
				if closedCount >= 2 then
					log("dialog closed at", i)
					break
				end
			end
		end
	end
	-- check data for green crystal
	local okL, lpd = pcall(require, game.ReplicatedStorage.client.modules.legacyLocalPlayerData)
	if okL and lpd then
		local data = lpd.fetch()
		if data then
			local hits = {}
			for _, d in ipairs(data:GetDescendants()) do
				if d.Name:lower():find("green energy") then
					hits[#hits + 1] = d:GetFullName():sub(#data:GetFullName() + 2) .. "=" .. tostring(d:IsA("ValueBase") and d.Value or d.ClassName)
				end
			end
			log("data green hits:", #hits, table.concat(hits, " | "))
		end
	end
	local okDC, dc = pcall(require, game.ReplicatedStorage.client.legacyControllers.DataController)
	if okDC and dc and type(dc.CountItem) == "function" then
		for _, nm in ipairs({ "Green Energy Crystal", "Blue Energy Crystal", "Yellow Energy Crystal", "Red Energy Crystal" }) do
			local okC, cnt = pcall(function() return dc.CountItem(nm, nil, 10) end)
			log("CountItem", nm, okC, tostring(cnt))
		end
	end
	char:PivotTo(saved)
end)
log("done ok=", okAll, tostring(errAll))
