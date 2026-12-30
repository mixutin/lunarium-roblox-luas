local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[ru5]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
if getgenv().__ru5Running then log("busy") return end
getgenv().__ru5Running = true
task.spawn(function()
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then log("no char") getgenv().__ru5Running = nil return end
	log("teleporting to Crimson Cavern zone center -995,-281,-4940; from", string.format("%.0f,%.0f,%.0f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z))
	hrp.CFrame = CFrame.new(-995, -275, -4940)
	task.wait(3.0)
	if not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart") then log("died/respawned") getgenv().__ru5Running = nil return end
	hrp = LP.Character.HumanoidRootPart
	log("after tp pos", string.format("%.0f,%.0f,%.0f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z), "hp", LP.Character:FindFirstChildOfClass("Humanoid") and LP.Character:FindFirstChildOfClass("Humanoid").Health)
	local found = {}
	local prompts = {}
	local myPos = hrp.Position
	for _, d in ipairs(workspace:GetDescendants()) do
		local n = d.Name:lower()
		if n:find("ruinous") or n:find("oath") or n:find("crimson") then
			if #found < 30 then
				local pos, dist = "", nil
				if d:IsA("BasePart") then pos = d.Position dist = (pos - myPos).Magnitude
				elseif d:IsA("Model") and d.PrimaryPart then pos = d.PrimaryPart.Position dist = (pos - myPos).Magnitude end
				found[#found + 1] = d:GetFullName():sub(1, 90) .. " [" .. d.ClassName .. "]" .. (pos and string.format(" (%.0f,%.0f,%.0f) d=%.0f", pos.X, pos.Y, pos.Z, dist) or "")
			end
		end
		if d:IsA("ProximityPrompt") then
			local txt = (tostring(d.ActionText) .. " " .. tostring(d.ObjectText)):lower()
			if txt:find("oath") or txt:find("ruin") or txt:find("view") or txt:find("5,000,000") or txt:find("buy") or txt:find("purchase") then
				local pp = d.Parent
				local pos, dist
				if pp and pp:IsA("BasePart") then pos = pp.Position dist = (pos - myPos).Magnitude end
				if #prompts < 30 then
					prompts[#prompts + 1] = string.format("%s | %q / %q | %s | hold=%.2f dist=%.1f enabled=%s", d:GetFullName():sub(1, 80), tostring(d.ActionText), tostring(d.ObjectText), pos and string.format("%.0f,%.0f,%.0f d=%.0f", pos.X, pos.Y, pos.Z, dist) or "?", d.HoldDuration or 0, d.MaxActivationDistance or 0, tostring(d.Enabled))
				end
			end
		end
	end
	log("name matches:", #found)
	for i = 1, #found do log("  " .. found[i]) end
	log("prompt matches:", #prompts)
	for i = 1, #prompts do log("  P " .. prompts[i]) end
	getgenv().__ru5Running = nil
end)
