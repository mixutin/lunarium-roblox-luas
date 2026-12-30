local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[hr]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	log("start hrp", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil")
	local inter = ws.world and ws.world:FindFirstChild("interactables")
	local disp = inter and inter:FindFirstChild("Heaven's Rod")
	log("display", tostring(disp), disp and string.format("%.1f,%.1f,%.1f", disp:GetPivot().Position.X, disp:GetPivot().Position.Y, disp:GetPivot().Position.Z) or "")
	local prompt
	if disp then
		for _, d in ipairs(disp:GetDescendants()) do
			if d:IsA("ProximityPrompt") then prompt = d; break end
		end
	end
	log("prompt", tostring(prompt), prompt and (tostring(prompt.ObjectText) .. "/" .. tostring(prompt.ActionText)) or "")
	-- teleport right next to prompt parent
	local target = Vector3.new(20024, -468, 7145)
	if prompt and prompt.Parent and prompt.Parent:IsA("BasePart") then
		target = prompt.Parent.Position + Vector3.new(0, 3, 3)
	elseif disp then
		target = disp:GetPivot().Position + Vector3.new(0, 3, 3)
	end
	char:PivotTo(CFrame.new(target))
	task.wait(1.4)
	hrp = char:FindFirstChild("HumanoidRootPart")
	log("at shop hrp", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil")
	if not prompt then
		disp = inter and inter:FindFirstChild("Heaven's Rod")
		if disp then
			for _, d in ipairs(disp:GetDescendants()) do
				if d:IsA("ProximityPrompt") then prompt = d; break end
			end
		end
	end
	if not prompt then log("no prompt after tp"); return end
	local d = hrp and prompt.Parent and prompt.Parent:IsA("BasePart") and (hrp.Position - prompt.Parent.Position).Magnitude or -1
	log("dist", string.format("%.2f", d), "promptEn", tostring(prompt.Enabled), "max", tostring(prompt.MaxActivationDistance))
	local okF = pcall(fireproximityprompt, prompt)
	log("fired", okF)
	local pg = lp:FindFirstChild("PlayerGui")
	local pui
	for i = 1, 30 do
		local over = pg:FindFirstChild("over")
		pui = over and over:FindFirstChild("prompt")
		if pui then break end
		task.wait(0.1)
	end
	log("promptUI", tostring(pui))
	if pui then
		for _, x in ipairs(pui:GetDescendants()) do
			if (x:IsA("TextLabel") or x:IsA("TextButton")) and x.Text ~= "" then
				log("  ui", x.Name, "=", tostring(x.Text):sub(1, 100))
			end
		end
		-- check for deny/kick? if info says can't purchase, stop
		local confirm = pui:FindFirstChild("confirm")
		if confirm then
			pcall(function() firesignal(confirm.Activated) end)
			log("confirm fired")
		end
	end
	local dc = require(rs.client.legacyControllers.DataController)
	local lpd = require(rs.client.modules.legacyLocalPlayerData)
	for i = 1, 10 do
		task.wait(0.5)
		local found = false
		for _, cont in ipairs({ char, lp:FindFirstChild("Backpack") }) do
			if cont and cont:FindFirstChild("Heaven's Rod") then found = true end
		end
		local data = lpd.fetch()
		local stats = data and data:FindFirstChild("Stats")
		log("after", i * 0.5, "tool=" .. tostring(found), "coins=" .. tostring(stats and stats:FindFirstChild("coins") and stats.coins.Value), "promptEn=" .. tostring(prompt.Enabled))
		if found then break end
	end
end)
log("done ok=", okAll, tostring(errAll))
