local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[gg4]", table.concat(parts, " "))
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
		task.wait(0.07)
		pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.E, false, game) end)
	end
	local function dialogText()
		local head = npc:FindFirstChild("Head")
		local dl = head and head:FindFirstChild("dialogline")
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
	-- open dialog if not already open
	if not pg:FindFirstChild("options") and dialogText() == "" then
		keyE()
		task.wait(1.2)
	end
	local closed = 0
	local clicked = 0
	for i = 1, 60 do
		local text = dialogText()
		local _, list = listOptions()
		if #list > 0 then
			local pick = nil
			for _, o in ipairs(list) do
				local t = o.text:lower()
				if t:find("crystal") or t:find("take") or t:find("yes") or t:find("sure") or t:find("thank") or t:find("right") or t:find("freez") or t:find("please") then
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
			local okF = pcall(function()
				firesignal(pick.btn.MouseButton1Click)
			end)
			clicked += 1
			log("i" .. i, "click", pick.name, pick.text:sub(1, 50), "ok=" .. tostring(okF), "line=" .. text:sub(1, 40))
			task.wait(0.9)
			closed = 0
		elseif text ~= "" then
			keyE()
			task.wait(0.45)
			closed = 0
		else
			local dlink = char:FindFirstChild("dialoglink")
			if not dlink then
				closed += 1
				if closed >= 2 then
					log("dialog closed at", i)
					break
				end
			end
			task.wait(0.5)
		end
	end
	log("total option clicks:", clicked)
	-- check ownership
	local okDC, dc = pcall(require, game.ReplicatedStorage.client.legacyControllers.DataController)
	if okDC and dc and type(dc.CountItem) == "function" then
		for _, nm in ipairs({ "Green Energy Crystal", "Blue Energy Crystal", "Yellow Energy Crystal", "Red Energy Crystal" }) do
			local okC, cnt = pcall(function() return dc.CountItem(nm, nil, 10) end)
			log("CountItem", nm, okC, tostring(cnt))
		end
	end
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
	char:PivotTo(saved)
end)
log("done ok=", okAll, tostring(errAll))
