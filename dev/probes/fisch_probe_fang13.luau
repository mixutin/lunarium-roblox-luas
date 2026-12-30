local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgd]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
if getgenv().__fgdRunning then log("busy") return end
getgenv().__fgdRunning = true
task.spawn(function()
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then log("no char") getgenv().__fgdRunning = nil return end
	hrp.CFrame = CFrame.new(5943, 345, 339)
	task.wait(5.0)
	char = LP.Character
	hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp then log("respawned") getgenv().__fgdRunning = nil return end
	log(string.format("at %.0f,%.0f,%.0f hp=%s", hrp.Position.X, hrp.Position.Y, hrp.Position.Z, tostring(hum and hum.Health)))
	local fishing = workspace:FindFirstChild("zones") and workspace.zones:FindFirstChild("fishing")
	if fishing then
		local arr = {}
		for _, c in ipairs(fishing:GetChildren()) do
			if c:IsA("BasePart") then
				arr[#arr + 1] = string.format("%s(%.0f,%.0f,%.0f size %.0f,%.0f,%.0f)", c.Name, c.Position.X, c.Position.Y, c.Position.Z, c.Size.X, c.Size.Y, c.Size.Z)
			end
		end
		log("zones.fishing:", table.concat(arr, " | "):sub(1, 800))
	end
	local isle = workspace.world and workspace.world:FindFirstChild("map") and workspace.world.map:FindFirstChild("Ancient Isle")
	log("Ancient Isle folder:", tostring(isle))
	if isle then
		for _, folderName in ipairs({ "Terrain", "Sand", "Props", "Greenery" }) do
			local f = isle:FindFirstChild(folderName)
			if f then
				local kids = {}
				for _, c in ipairs(f:GetChildren()) do kids[#kids + 1] = c.Name .. "[" .. c.ClassName:sub(1, 4) .. "]" end
				log(folderName .. "(" .. #kids .. "): " .. table.concat(kids, ", "):sub(1, 500))
			end
		end
		local hits = {}
		for _, d in ipairs(isle:GetDescendants()) do
			local n = d.Name:lower()
			if n:find("water") or n:find("ocean") or n:find("dock") or n:find("pier") or n:find("boat") or n:find("beach") or n:find("shore") or n:find("fish") then
				if #hits < 25 then
					local p = d:IsA("BasePart") and d.Position or nil
					hits[#hits + 1] = d:GetFullName():sub(19, 100) .. " [" .. d.ClassName:sub(1, 6) .. "]" .. (p and string.format(" (%.0f,%.0f,%.0f)", p.X, p.Y, p.Z) or "")
				end
			end
		end
		log("isle keyword hits:", #hits)
		for i = 1, #hits do log("  " .. hits[i]) end
	end
	-- find terrain/water geometry near
	local near = {}
	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and not d:IsDescendantOf(LP) then
			local dist = (d.Position - hrp.Position).Magnitude
			if dist < 450 and #near < 120 then
				local n = d.Name:lower()
				if n:find("water") or n:find("ocean") or n:find("sand") or n:find("dock") or n:find("shore") or n:find("beach") or n:find("boat") or n:find("fish") or n:find("isle") or d.Transparency < 0.5 and d.Size.Y < 5 then
					near[#near + 1] = string.format("%s [%s] (%.0f,%.0f,%.0f) size=(%.0f,%.0f,%.0f) d=%.0f mat=%s", d:GetFullName():sub(1, 70), d.ClassName:sub(1, 5), d.Position.X, d.Position.Y, d.Position.Z, d.Size.X, d.Size.Y, d.Size.Z, dist, tostring(d.Material))
				end
			end
		end
	end
	table.sort(near)
	log("nearby parts:", #near)
	for i = 1, math.min(#near, 30) do log("  " .. near[i]) end
	getgenv().__fgdRunning = nil
end)
