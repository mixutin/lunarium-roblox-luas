local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[tt]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local rs = game.ReplicatedStorage
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local lpd = require(rs.client.modules.legacyLocalPlayerData)
	local data = lpd.fetch()
	local stats = data and data:FindFirstChild("Stats")
	local coins = stats and stats:FindFirstChild("coins")
	log("coins:", tostring(coins and coins.Value))
	local inter = ws.world and ws.world.interactables
	local disp = inter and inter:FindFirstChild("Avalanche Totem")
	log("display:", tostring(disp))
	local prompt
	if disp then
		for _, d in ipairs(disp:GetDescendants()) do
			if d:IsA("ProximityPrompt") then prompt = d; break end
		end
	end
	log("prompt:", tostring(prompt), prompt and (tostring(prompt.ObjectText) .. "/" .. tostring(prompt.ActionText)) or "")
	if not prompt then return end
	local pos = prompt.Parent and prompt.Parent:IsA("BasePart") and prompt.Parent.Position or Vector3.new(19708, 465, 6057)
	-- find root part of display to stand near
	local okP, piv = pcall(function() return disp:GetPivot().Position end)
	if okP and piv then pos = piv end
	char:PivotTo(CFrame.new(pos + Vector3.new(0, 3, 4)))
	task.wait(1.2)
	local fired = pcall(fireproximityprompt, prompt)
	log("fired prompt", fired, "prompt en", tostring(prompt.Enabled))
	local pg = lp:FindFirstChild("PlayerGui")
	local found
	for i = 1, 25 do
		task.wait(0.1)
		local over = pg:FindFirstChild("over")
		local p = over and over:FindFirstChild("prompt")
		if p then found = p; break end
	end
	log("purchase ui:", tostring(found), found and found.ClassName or "")
	if found then
		for _, d in ipairs(found:GetDescendants()) do
			if d:IsA("TextLabel") and d.Text ~= "" then
				log("  ui text", d:GetFullName():sub(#found:GetFullName() + 2), "=", tostring(d.Text):sub(1, 80))
			end
		end
		local confirm = found:FindFirstChild("confirm")
		log("confirm:", tostring(confirm), confirm and confirm.ClassName or "")
		if confirm then
			local okC, errC = pcall(function() firesignal(confirm.Activated) end)
			log("confirm fired", okC, tostring(errC))
			task.wait(1.2)
			log("ui still there?", tostring(pg:FindFirstChild("over") and pg.over:FindFirstChild("prompt") ~= nil))
		end
	end
	local bp = lp:FindFirstChild("Backpack")
	local totem = bp and bp:FindFirstChild("Avalanche Totem")
	log("has totem in backpack:", tostring(totem ~= nil))
	if not totem then
		-- check character
		totem = char and char:FindFirstChild("Avalanche Totem")
		log("totem in char:", tostring(totem ~= nil))
	end
	if totem and hum then
		pcall(function() hum:EquipTool(totem) end)
		task.wait(0.8)
		log("equipped parent:", tostring(totem.Parent))
		local kids = {}
		for _, d in ipairs(totem:GetDescendants()) do
			if #kids < 15 then kids[#kids + 1] = d.Name .. "[" .. d.ClassName .. "]" end
		end
		log("totem contents:", table.concat(kids, " | "))
		local vim = game:GetService("VirtualInputManager")
		local cam = ws.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local okClick = pcall(function()
			vim:SendMouseMoveEvent(vp.X / 2, vp.Y / 2, game)
			task.wait(0.05)
			vim:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, true, game, 1)
			task.wait(0.1)
			vim:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, false, game, 1)
		end)
		log("clicked:", okClick)
		for i = 1, 6 do
			task.wait(0.5)
			log("t" .. i, "Avalanche=" .. tostring(ws:GetAttribute("Avalanche")), "totem parent=" .. tostring(totem.Parent))
		end
	end
end)
log("done ok=", okAll, tostring(errAll))
