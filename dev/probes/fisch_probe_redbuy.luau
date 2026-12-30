local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[red]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local dc = require(rs.client.legacyControllers.DataController)
	local lpd = require(rs.client.modules.legacyLocalPlayerData)
	local data = lpd.fetch()
	local stats = data and data:FindFirstChild("Stats")
	log("coins:", tostring(stats and stats:FindFirstChild("coins") and stats.coins.Value))
	for _, nm in ipairs({ "Green Energy Crystal", "Blue Energy Crystal", "Yellow Energy Crystal", "Red Energy Crystal" }) do
		local ok, cnt = pcall(function() return dc.CountItem(nm, nil, 10) end)
		log("CountItem", nm, ok, tostring(cnt))
	end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	log("hrp", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil")
	local inter = ws.world and ws.world:FindFirstChild("interactables")
	local disp = inter and inter:FindFirstChild("Red Energy Crystal")
	log("display:", tostring(disp), disp and string.format("%.1f,%.1f,%.1f", disp:GetPivot().Position.X, disp:GetPivot().Position.Y, disp:GetPivot().Position.Z) or "")
	local prompt
	if disp then
		for _, d in ipairs(disp:GetDescendants()) do
			if d:IsA("ProximityPrompt") then prompt = d; break end
		end
	end
	log("prompt:", tostring(prompt), prompt and (tostring(prompt.ObjectText) .. "/" .. tostring(prompt.ActionText) .. " en=" .. tostring(prompt.Enabled)) or "")
	-- if near, try again and watch the UI
	local pg = lp:FindFirstChild("PlayerGui")
	if prompt and hrp then
		local pos = disp:GetPivot().Position
		char:PivotTo(CFrame.new(pos + Vector3.new(0, 3, 3)))
		task.wait(1.0)
		pcall(fireproximityprompt, prompt)
		for i = 1, 12 do
			task.wait(0.2)
			local over = pg:FindFirstChild("over")
			local pui = over and over:FindFirstChild("prompt")
			if pui then
				local q = pui:FindFirstChild("question")
				local amt = pui:FindFirstChild("amount")
				log("t" .. i, "promptUI found", "q=" .. tostring(q and q.Text), "amount=" .. tostring(amt and amt.Text))
				local confirm = pui:FindFirstChild("confirm")
				log("confirm:", tostring(confirm), confirm and confirm.ClassName or "")
				if confirm then
					local ok = pcall(function() firesignal(confirm.Activated) end)
					log("confirm fired", ok)
				end
				break
			end
		end
		for i = 1, 8 do
			task.wait(0.5)
			local ok, cnt = pcall(function() return dc.CountItem("Red Energy Crystal", nil, 10) end)
			log("after", i * 0.5, "Red=" .. tostring(cnt), "coins=" .. tostring(stats and stats.coins.Value), "promptEn=" .. tostring(prompt.Enabled))
			if cnt and cnt >= 1 then break end
		end
	end
end)
log("done ok=", okAll, tostring(errAll))
