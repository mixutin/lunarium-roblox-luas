local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[h12t]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local npcs = ws.world and ws.world.npcs
	local npc
	for _, c in ipairs(npcs:GetChildren()) do
		if c.Name == "Hiker #12" then
			local okp, pv = pcall(function() return c:GetPivot().Position end)
			if okp and pv and (pv - Vector3.new(19922, 1138, 5357)).Magnitude < 30 then npc = c; break end
		end
	end
	if not (npc and char and hrp) then log("missing npc/char"); return end
	local saved = hrp.CFrame
	local pv = npc:GetPivot().Position
	char:PivotTo(CFrame.new(pv + Vector3.new(0, 3, 3.5)))
	task.wait(1.2)
	local vim = game:GetService("VirtualInputManager")
	local pg = lp:FindFirstChild("PlayerGui")
	local function keyE()
		pcall(function() vim:SendKeyEvent(true, Enum.KeyCode.E, false, game) end)
		task.wait(0.08)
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
	keyE()
	task.wait(1.2)
	local closed = 0
	local lastText = ""
	for i = 1, 70 do
		local text = dialogText()
		local _, list = listOptions()
		if text ~= "" and text ~= lastText then
			log("line:", text:sub(1, 140))
			lastText = text
		end
		if #list > 0 then
			local desc = {}
			for _, o in ipairs(list) do desc[#desc + 1] = o.name .. "=[" .. o.text .. "]" end
			log("OPTIONS:", table.concat(desc, " | "))
			local pick = nil
			for _, o in ipairs(list) do
				local t = o.text:lower()
				if (t:find("buy") or t:find("purchase") or t:find("250")) and not t:find("steal") and not t:find("run") then
					pick = o
					break
				end
			end
			if pick then
				local okF = pcall(function() firesignal(pick.btn.MouseButton1Click) end)
				log("clicked BUY:", pick.name, pick.text:sub(1, 60), "ok=" .. tostring(okF))
				task.wait(1.0)
				closed = 0
			else
				log("no safe buy option; stopping")
				break
			end
		elseif text ~= "" then
			keyE()
			task.wait(0.45)
			closed = 0
		else
			local dlink = char:FindFirstChild("dialoglink")
			if not dlink then
				closed += 1
				if closed >= 3 then
					log("dialog closed at", i)
					break
				end
			end
			task.wait(0.5)
		end
	end
	local okDC, dc = pcall(require, rs.client.legacyControllers.DataController)
	if okDC and dc and type(dc.CountItem) == "function" then
		for _, nm in ipairs({ "Green Energy Crystal", "Blue Energy Crystal", "Yellow Energy Crystal", "Red Energy Crystal" }) do
			local okC, cnt = pcall(function() return dc.CountItem(nm, nil, 10) end)
			log("CountItem", nm, okC, tostring(cnt))
		end
	end
	local okL, lpd = pcall(require, rs.client.modules.legacyLocalPlayerData)
	if okL and lpd then
		local data = lpd.fetch()
		local stats = data and data:FindFirstChild("Stats")
		log("coins:", tostring(stats and stats:FindFirstChild("coins") and stats.coins.Value))
	end
	local gds = rs.packages.Net:FindFirstChild("RF/GetDoorState")
	if gds then
		local ok, res = pcall(function() return gds:InvokeServer("RedShardDoor") end)
		log("door open:", tostring(res))
	end
	char:PivotTo(saved)
end)
log("done ok=", okAll, tostring(errAll))
