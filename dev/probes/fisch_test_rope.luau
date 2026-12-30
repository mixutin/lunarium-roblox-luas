local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[rp]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local char = lp.Character
	if not char then log("no char"); return end
	local rope = ws.world.map["Northern Summit"]:FindFirstChild("RopeToFinalPuzzleRod")
	local prompt = rope and rope:FindFirstChild("Prompt")
	log("rope", tostring(rope), "prompt", tostring(prompt), "en", tostring(prompt and prompt.Enabled), "hold", tostring(prompt and prompt.HoldDuration), "max", tostring(prompt and prompt.MaxActivationDistance))
	if not (rope and prompt) then return end
	char:PivotTo(CFrame.new(rope.Position + Vector3.new(1, 0.5, 3)))
	task.wait(1.2)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	log("near rope hrp", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil", "dist", hrp and string.format("%.2f", (hrp.Position - rope.Position).Magnitude) or "?")
	local okF, errF = pcall(fireproximityprompt, prompt)
	log("fired rope prompt", okF, tostring(errF))
	task.wait(2.0)
	hrp = char:FindFirstChild("HumanoidRootPart")
	log("after fire hrp", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil")
	if hrp then
		local nearby = {}
		for _, d in ipairs(ws:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				local okp, pos = pcall(function()
					local p = d.Parent
					if p and p:IsA("BasePart") then return p.Position end
					return nil
				end)
				if okp and pos and (pos - hrp.Position).Magnitude < 60 then
					nearby[#nearby + 1] = string.format("%s [%s/%s] en=%s @%.0f,%.0f,%.0f dist=%.0f", d:GetFullName(), tostring(d.ObjectText), tostring(d.ActionText), tostring(d.Enabled), pos.X, pos.Y, pos.Z, (pos - hrp.Position).Magnitude)
				end
			end
		end
		for i = 1, math.min(#nearby, 20) do log("   ", nearby[i]) end
		log("prompts nearby:", #nearby)
		local inter = ws.world and ws.world:FindFirstChild("interactables")
		if inter then
			for _, c in ipairs(inter:GetChildren()) do
				local okp, piv = pcall(function() return c:GetPivot().Position end)
				if okp and piv and (piv - hrp.Position).Magnitude < 80 then
					log("   inter", c.Name, string.format("%.0f,%.0f,%.0f", piv.X, piv.Y, piv.Z))
				end
			end
		end
	end
	local okV, vim = pcall(function() return game:GetService("VirtualInputManager") end)
	if okV and vim then
		pcall(function()
			vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
		end)
		task.wait(1.5)
		pcall(function()
			vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
		end)
		task.wait(1.0)
		hrp = char:FindFirstChild("HumanoidRootPart")
		log("after E hrp", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil")
	end
end)
log("done ok=", okAll, tostring(errAll))
