local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[p3]", table.concat(parts, " "))
end
local ws = workspace
local lp = game.Players.LocalPlayer
local char = lp.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if not (char and hrp) then
	log("no character")
	return
end
local saved = hrp.CFrame
local target = Vector3.new(19922, 1150, 5351)
char:PivotTo(CFrame.new(target))
task.wait(3.5)
local w = ws:FindFirstChild("world")
local inter = w and w:FindFirstChild("interactables")
if inter then
	local names = {}
	for _, c in ipairs(inter:GetChildren()) do
		names[#names + 1] = c.Name .. (c:IsA("Model") and ("@" .. tostring(c:GetPivot().Position)) or "")
	end
	log("interactables at peak:", table.concat(names, " | "))
	local rec = inter:FindFirstChild("Red Energy Crystal")
	if rec then
		log("Red Energy Crystal children:")
		for _, d in ipairs(rec:GetDescendants()) do
			if d:IsA("ProximityPrompt") or d:IsA("BasePart") or d:IsA("ValueBase") then
				local extra = d:IsA("ProximityPrompt") and ("obj=" .. tostring(d.ObjectText) .. " act=" .. tostring(d.ActionText) .. " enabled=" .. tostring(d.Enabled)) or (d:IsA("BasePart") and ("pos=" .. tostring(d.Position)) or (d.ClassName .. "=" .. tostring(d.Value)))
				log("  ", d:GetFullName():sub(#rec:GetFullName() + 2), d.ClassName, extra)
				if #rec:GetDescendants() > 40 then break end
			end
		end
		local attrs = {}
		for k, v in pairs(rec:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
		log("  attrs:", table.concat(attrs, ","))
	end
end
local north = w and w.map and w.map:FindFirstChild("Northern Summit")
if north then
	local hp = north:FindFirstChild("Puzzles") and north.Puzzles:FindFirstChild("HardPuzzle")
	if hp then
		local list = {}
		for _, d in ipairs(hp:GetDescendants()) do
			if #list < 40 then
				list[#list + 1] = d:GetFullName():sub(#hp:GetFullName() + 2) .. "[" .. d.ClassName .. "]"
			end
		end
		log("HardPuzzle:", #hp:GetDescendants(), table.concat(list, ", "))
		for _, d in ipairs(hp:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				log("  HP prompt", d:GetFullName():sub(#hp:GetFullName() + 2), "|", tostring(d.ObjectText), "|", tostring(d.ActionText), "| enabled=" .. tostring(d.Enabled), "| parentPos=" .. tostring(d.Parent and d.Parent:IsA("BasePart") and d.Parent.Position))
			end
		end
	end
	local rr = north:FindFirstChild("Puzzles") and north.Puzzles:FindFirstChild("FinalPuzzleRewardRoom")
	if rr then
		local count = 0
		for _, d in ipairs(rr:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				log("  RR prompt", d:GetFullName():sub(#rr:GetFullName() + 2), "|", tostring(d.ObjectText), "|", tostring(d.ActionText), "| enabled=" .. tostring(d.Enabled))
				count += 1
			elseif d:IsA("Model") and d:FindFirstChildOfClass("Humanoid") then
				log("  RR npc?", d:GetFullName():sub(#rr:GetFullName() + 2))
			end
			if count > 10 then break end
		end
		local door = rr:FindFirstChild("WinnersRoomEntrance") and rr.WinnersRoomEntrance:FindFirstChild("NorthFinalPuzzleDoor")
		if door then
			log("  door pos:", tostring(door:GetPivot().Position), "attrs:", (function()
				local a = {}
				for k, v in pairs(door:GetAttributes()) do a[#a + 1] = tostring(k) .. "=" .. tostring(v) end
				return table.concat(a, ",")
			end)())
		end
	end
	-- Npcs folder
	local npcs = north:FindFirstChild("Npcs")
	if npcs then
		local names = {}
		for _, c in ipairs(npcs:GetChildren()) do
			if #names < 30 then names[#names + 1] = c.Name .. (c:IsA("Model") and ("@" .. tostring(c:GetPivot().Position)) or "") end
		end
		log("north Npcs:", table.concat(names, " | "))
		for _, d in ipairs(npcs:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				log("  npc prompt", d:GetFullName():sub(#npcs:GetFullName() + 2), "|", tostring(d.ObjectText), "|", tostring(d.ActionText), "| enabled=" .. tostring(d.Enabled))
			end
		end
	end
end
-- any prompt in workspace with heaven/800
for _, d in ipairs(ws:GetDescendants()) do
	if d:IsA("ProximityPrompt") then
		local s = (tostring(d.ObjectText) .. " " .. tostring(d.ActionText) .. " " .. d:GetFullName()):lower()
		if s:find("heaven") or s:find("800,000") or s:find("800000") then
			log("HEAVEN prompt", d:GetFullName(), "|", tostring(d.ObjectText), "|", tostring(d.ActionText), "| enabled=" .. tostring(d.Enabled))
		end
	end
end
char:PivotTo(saved)
log("restored")
log("done")
