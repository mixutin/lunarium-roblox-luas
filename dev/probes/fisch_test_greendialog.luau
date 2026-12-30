local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[gd]", table.concat(parts, " "))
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
	task.wait(1.0)
	local function getDialogText()
		local head = npc:FindFirstChild("Head")
		local dl = head and head:FindFirstChild("dialogline")
		local title = dl and dl:FindFirstChild("title")
		return title and tostring(title.Text) or ""
	end
	local function getOptions()
		local opts = pg:FindFirstChild("options")
		if not opts then return nil, {} end
		local list = {}
		for _, d in ipairs(opts:GetDescendants()) do
			if d:IsA("TextButton") or d:IsA("ImageButton") then
				local txt = ""
				local lbl = d:FindFirstChildWhichIsA("TextLabel", true)
				if lbl then txt = tostring(lbl.Text) end
				if d:IsA("TextButton") and type(d.Text) == "string" and d.Text ~= "" then txt = d.Text end
				list[#list + 1] = { btn = d, text = txt }
			end
		end
		return opts, list
	end
	local clickCount = 0
	for i = 1, 40 do
		local text = getDialogText()
		local opts, list = getOptions()
		local preview = {}
		for _, o in ipairs(list) do
			if #preview < 4 then preview[#preview + 1] = o.text:sub(1, 30) end
		end
		log("i" .. i, "text=" .. text:sub(1, 50), "opts=" .. #list, table.concat(preview, " | "))
		if opts and #list > 0 then
			-- choose preferred option
			local pick = list[1]
			for _, o in ipairs(list) do
				local t = o.text:lower()
				if t:find("green") or t:find("take") or t:find("yes") or t:find("sure") or t:find("thank") or t:find("accept") then
					pick = o
					break
				end
			end
			-- skip negative options
			local allBad = true
			for _, o in ipairs(list) do
				local t = o.text:lower()
				if not (t:find("no") or t:find("leave") or t:find("goodbye") or t:find("bye") or t:find("nothing")) then
					allBad = false
					pick = o
					break
				end
			end
			local okF, errF = pcall(function()
				firesignal(pick.btn.MouseButton1Click)
			end)
			clickCount += 1
			log("clicked", clickCount, "option:", pick.text:sub(1, 40), "ok=" .. tostring(okF), tostring(errF))
			task.wait(0.6)
		else
			-- no options: maybe advance/skip line with E
			keyE()
			task.wait(0.5)
		end
		if not npc.Head:FindFirstChild("dialogline") and not pg:FindFirstChild("options") and i > 4 then
			log("dialog closed at", i)
			break
		end
	end
	-- check for green crystal in data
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
