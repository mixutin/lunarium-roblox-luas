local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[yl]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local char = lp.Character
	local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
	local model, prompt
	if north then
		for _, d in ipairs(north:GetDescendants()) do
			if d:IsA("Model") and d:GetAttribute("ItemName") == "Yellow Energy Crystal" then
				local root = d:FindFirstChild("Root")
				prompt = root and root:FindFirstChild("Prompt")
				if prompt then model = d; break end
			end
		end
	end
	log("model", tostring(model), "prompt", tostring(prompt), "avalanche", tostring(ws:GetAttribute("Avalanche")))
	if not (model and prompt and char) then return end
	local root = model:FindFirstChild("Root")
	local pos = root and root:IsA("BasePart") and root.Position or Vector3.new(19500, 333, 5549)
	char:PivotTo(CFrame.new(pos + Vector3.new(0, 3, 2)))
	for i = 1, 10 do
		task.wait(0.4)
		log("t" .. i, "promptEn=" .. tostring(prompt.Enabled), "avalanche=" .. tostring(ws:GetAttribute("Avalanche")))
		if prompt.Enabled then break end
	end
	if prompt.Enabled then
		local ok, err = pcall(fireproximityprompt, prompt)
		log("fired", ok, tostring(err))
		task.wait(1.0)
		log("after promptEn=" .. tostring(prompt.Enabled), "model parent=" .. tostring(model.Parent))
	end
	local okDC, dc = pcall(require, game.ReplicatedStorage.client.legacyControllers.DataController)
	if okDC and dc and dc.CountItem then
		for _, nm in ipairs({ "Green Energy Crystal", "Blue Energy Crystal", "Yellow Energy Crystal", "Red Energy Crystal" }) do
			local okC, cnt = pcall(function() return dc.CountItem(nm, nil, 10) end)
			log("CountItem", nm, okC, tostring(cnt))
		end
	end
end)
log("done ok=", okAll, tostring(errAll))
