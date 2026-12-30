local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[dg6]", table.concat(parts, " "))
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
	pcall(function() vim:SendKeyEvent(true, Enum.KeyCode.E, false, game) end)
	task.wait(0.12)
	pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.E, false, game) end)
	task.wait(1.5)
	local pg = lp:FindFirstChild("PlayerGui")
	local dlink = char:FindFirstChild("dialoglink")
	log("dlink=", tostring(dlink ~= nil), dlink and tostring(dlink.Value and dlink.Value:GetFullName()) or "")
	-- enabled screens with text
	for _, g in ipairs(pg:GetChildren()) do
		if g:IsA("ScreenGui") and g.Enabled then
			local found = {}
			for _, d in ipairs(g:GetDescendants()) do
				if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Visible ~= false then
					local t = d.Text
					if type(t) == "string" and #t > 1 and (t:lower():find("crystal") or t:find("%?%?%?") or t:lower():find("energy") or t:lower():find("green") or t:lower():find("take") or t:lower():find("yes") or t:lower():find("no") and #t < 12) then
						found[#found + 1] = d:GetFullName():sub(#pg:GetFullName() + 2) .. "=" .. t:sub(1, 70)
					end
				end
			end
			if #found > 0 then
				log("GUI", g.Name, table.concat(found, " | "))
			end
		end
	end
	-- buttons in enabled screens
	local btns = {}
	for _, g in ipairs(pg:GetChildren()) do
		if g:IsA("ScreenGui") and g.Enabled then
			for _, d in ipairs(g:GetDescendants()) do
				if d:IsA("TextButton") and d.Visible ~= false and type(d.Text) == "string" and #d.Text > 0 then
					btns[#btns + 1] = g.Name .. "/" .. d.Name .. "=" .. d.Text:sub(1, 40)
					if #btns > 12 then break end
				end
			end
		end
	end
	log("visible textbuttons:", table.concat(btns, " | "))
	-- also check safezone
	local hud = pg:FindFirstChild("hud")
	if hud then
		local sz = hud:FindFirstChild("safezone")
		if sz then
			for _, c in ipairs(sz:GetChildren()) do
				if c.Name == "options" or c.Name == "dialogline" then
					log("safezone child", c.Name, c.ClassName)
				end
			end
		end
	end
	-- look for gui with name options anywhere
	for _, d in ipairs(pg:GetDescendants()) do
		if d.Name == "options" then
			log("options found at", d:GetFullName(), d.ClassName)
		end
	end
	-- check for dialogline billboards in npc/char
	for _, root in ipairs({ char, npc }) do
		for _, d in ipairs(root:GetDescendants()) do
			if d.Name == "dialogline" or d.Name == "responseline" then
				local title = d:FindFirstChild("title")
				log("dialog element", d:GetFullName(), d.ClassName, "text=" .. tostring(title and title.Text or ""):sub(1, 80))
			end
		end
	end
	char:PivotTo(saved)
end)
log("done ok=", okAll, tostring(errAll))
