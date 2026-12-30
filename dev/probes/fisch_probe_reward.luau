local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[rw]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
	local function dumpNode(inst, depth, maxDepth)
		depth = depth or 0
		for _, c in ipairs(inst:GetChildren()) do
			local okp, piv = pcall(function() return c:GetPivot().Position end)
			local extra = ""
			if c:IsA("BasePart") then
				extra = string.format(" pos=%.1f,%.1f,%.1f trans=%.2f", c.Position.X, c.Position.Y, c.Position.Z, c.Transparency)
			elseif okp and piv then
				extra = string.format(" @%.1f,%.1f,%.1f", piv.X, piv.Y, piv.Z)
			end
			log(string.rep("  ", depth) .. c.Name .. " [" .. c.ClassName .. "]" .. extra)
			if depth < maxDepth then dumpNode(c, depth + 1, maxDepth) end
		end
	end
	if north then
		local fprr = north:FindFirstChild("Puzzles") and north.Puzzles:FindFirstChild("FinalPuzzleRewardRoom")
		if fprr then
			log("== FinalPuzzleRewardRoom ==")
			dumpNode(fprr, 0, 4)
		end
		local rope = north:FindFirstChild("RopeToFinalPuzzleRod")
		if rope then
			log("== RopeToFinalPuzzleRod ==", rope.ClassName, rope:IsA("BasePart") and string.format("%.1f,%.1f,%.1f", rope.Position.X, rope.Position.Y, rope.Position.Z) or "")
		end
	end
	local heaven = ws.world and ws.world.map and ws.world.map:FindFirstChild("Heaven")
	if heaven then
		log("== map.Heaven ==")
		dumpNode(heaven, 0, 3)
	end
	-- where is the NorthFinalPuzzleDoor part
	local northDoor
	for _, d in ipairs(ws:GetDescendants()) do
		if d:IsA("Model") and d.Name == "NorthFinalPuzzleDoor" then
			local okp, piv = pcall(function() return d:GetPivot().Position end)
			log("NorthFinalPuzzleDoor model", okp and string.format("%.1f,%.1f,%.1f", piv.X, piv.Y, piv.Z) or "")
			dumpNode(d, 0, 2)
			northDoor = d
		end
	end
	-- use DoorService? probe door tags
	local cs = game:GetService("CollectionService")
	if northDoor then
		log("north door tags:", table.concat(cs:GetTags(northDoor), ","))
	end
	-- scan nearby interactables/parts around the reward room for prompts when teleported?
	if hrp then
		log("current hrp", string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z))
	end
end)
log("done ok=", okAll, tostring(errAll))
