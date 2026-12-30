local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[ox4]", table.concat(parts, " "))
end
local function dumpNode(inst, depth, maxD, prefix)
	if depth > maxD then return end
	for _, c in ipairs(inst:GetChildren()) do
		local extra = ""
		if c:IsA("TextLabel") then extra = " text=" .. tostring(c.Text):sub(1, 40) end
		if c:IsA("Frame") or c:IsA("ImageLabel") then extra = " size=" .. tostring(c.Size) .. " bg=" .. tostring(c.BackgroundTransparency) end
		log(prefix .. c.Name .. "[" .. c.ClassName .. "]" .. extra)
		dumpNode(c, depth + 1, maxD, prefix .. "  ")
	end
end
local okAll, errAll = pcall(function()
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local pg = lp:FindFirstChild("PlayerGui")
	local resFrame = pg.hud.deviceinset.resourcesLeft.OxygenPeaks
	log("OxygenPeaks frame tree:")
	dumpNode(resFrame, 0, 2, "  ")
	-- teleport to summit refill station
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then log("no char"); return end
	local saved = hrp.CFrame
	local inter = ws.world and ws.world.interactables
	local station, sp
	local refPos = Vector3.new(19957.17, 1140.7, 5524.8)
	for _, c in ipairs(inter:GetChildren()) do
		if c.Name == "Refill Station" then
			local p = c:GetPivot().Position
			if not station or (p - refPos).Magnitude < (station:GetPivot().Position - refPos).Magnitude then
				station = c
			end
		end
	end
	if not station then log("no station"); return end
	local stPos = station:GetPivot().Position
	log("station at", string.format("%.1f,%.1f,%.1f", stPos.X, stPos.Y, stPos.Z))
	sp = station:FindFirstChildWhichIsA("ProximityPrompt", true)
	log("prompt", tostring(sp), sp and (tostring(sp.ObjectText) .. "/" .. tostring(sp.ActionText)) or "")
	local notifyTitle = station:FindFirstChild("notify") and station.notify:FindFirstChild("title")
	log("notify before:", tostring(notifyTitle and notifyTitle.Text))
	char:PivotTo(CFrame.new(stPos + Vector3.new(0, 3, 3)))
	task.wait(1.2)
	local okF, errF = pcall(fireproximityprompt, sp)
	log("fired refill prompt", okF, tostring(errF))
	for i = 1, 5 do
		task.wait(0.6)
		local over = pg:FindFirstChild("over")
		local pui = over and over:FindFirstChild("prompt")
		local ptexts = {}
		if pui then
			for _, d in ipairs(pui:GetDescendants()) do
				if d:IsA("TextLabel") and d.Text ~= "" and #ptexts < 4 then ptexts[#ptexts + 1] = d.Name .. "=" .. tostring(d.Text):sub(1, 50) end
			end
		end
		log("t" .. i, "notify=" .. tostring(notifyTitle and notifyTitle.Text), "promptUI=" .. tostring(pui ~= nil), table.concat(ptexts, " | "))
		if pui then
			local confirm = pui:FindFirstChild("confirm")
			if confirm then
				local okC = pcall(function() firesignal(confirm.Activated) end)
				log("  clicked confirm", okC)
			end
		end
	end
	-- dump resource frame again
	log("OxygenPeaks frame after:")
	dumpNode(resFrame, 0, 2, "  ")
	char:PivotTo(saved)
end)
log("done ok=", okAll, tostring(errAll))
