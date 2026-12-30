local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[ru4]", table.concat(parts, " "))
end
local zones = workspace:FindFirstChild("zones")
local player = zones and zones:FindFirstChild("player")
if player then
	local t = {}
	for _, c in ipairs(player:GetChildren()) do
		if c:IsA("BasePart") then
			t[#t + 1] = string.format("%s(%.0f,%.0f,%.0f)", c.Name, c.Position.X, c.Position.Y, c.Position.Z)
		else
			t[#t + 1] = c.Name
		end
	end
	table.sort(t)
	log("zones.player(" .. #t .. "):", table.concat(t, " | "):sub(1, 1400))
end
local world = workspace:FindFirstChild("world")
local inter = world and world:FindFirstChild("interactables")
if inter then
	local lines = {}
	for _, c in ipairs(inter:GetChildren()) do
		local prompts = {}
		for _, d in ipairs(c:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				prompts[#prompts + 1] = string.format("%q/%q", tostring(d.ActionText), tostring(d.ObjectText))
			end
		end
		if #prompts > 0 and (#prompts > 0) then
			lines[#lines + 1] = c.Name .. " => " .. table.concat(prompts, "; ")
		end
	end
	table.sort(lines)
	log("interactable prompts:", table.concat(lines, " || "):sub(1, 1200))
end
local map = world and world:FindFirstChild("map")
if map then
	local t = {}
	for _, c in ipairs(map:GetChildren()) do t[#t + 1] = c.Name .. "[" .. c.ClassName:sub(1, 4) .. "]" end
	table.sort(t)
	log("world.map:", table.concat(t, ", "):sub(1, 900))
end
local found = {}
for _, d in ipairs(workspace:GetDescendants()) do
	if d.Name:lower():find("crimson") then
		if #found < 12 then
			local pos = ""
			if d:IsA("BasePart") then pos = string.format(" (%.0f,%.0f,%.0f)", d.Position.X, d.Position.Y, d.Position.Z)
			elseif d:IsA("Model") and d.PrimaryPart then pos = string.format(" (%.0f,%.0f,%.0f)", d.PrimaryPart.Position.X, d.PrimaryPart.Position.Y, d.PrimaryPart.Position.Z) end
			found[#found + 1] = d:GetFullName():sub(1, 90) .. " [" .. d.ClassName .. "]" .. pos
		end
	end
end
log("crimson matches:", #found)
for i = 1, #found do log("  " .. found[i]) end
