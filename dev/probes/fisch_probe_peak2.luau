local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[p2]", table.concat(parts, " "))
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
-- go right next to the puzzle
local target = Vector3.new(19960, 1150, 5350)
char:PivotTo(CFrame.new(target))
task.wait(3.5)
local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
if north then
	local nfp = north:FindFirstChild("NorthFinalPuzzle")
	if nfp then
		local attrs = {}
		for k, v in pairs(nfp:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
		log("NFP attrs:", table.concat(attrs, ","), "children:")
		for _, c in ipairs(nfp:GetChildren()) do
			log("  ", c.Name, c.ClassName, "attrs{" .. (function()
				local a = {}
				for k, v in pairs(c:GetAttributes()) do a[#a + 1] = tostring(k) .. "=" .. tostring(v) end
				return table.concat(a, ",")
			end)() .. "}")
		end
		for _, d in ipairs(nfp:GetDescendants()) do
			if d:IsA("ProximityPrompt") and d.Name ~= "Prompt" then
				log("  NFP prompt", d:GetFullName():sub(#nfp:GetFullName() + 2), "|", tostring(d.ObjectText), "|", tostring(d.ActionText), "| enabled=" .. tostring(d.Enabled))
			end
		end
	end
	local puzzles = north:FindFirstChild("Puzzles")
	local reward = puzzles and puzzles:FindFirstChild("FinalPuzzleRewardRoom")
	if reward then
		log("RewardRoom children:")
		for _, d in ipairs(reward:GetDescendants()) do
			if d:IsA("ProximityPrompt") or (d:IsA("Model") and #d:GetChildren() > 0) or d:IsA("BasePart") and #d:GetChildren() == 0 and nil then
				if d:IsA("ProximityPrompt") then
					log("  prompt", d:GetFullName():sub(#reward:GetFullName() + 2), "|", tostring(d.ObjectText), "|", tostring(d.ActionText), "| enabled=" .. tostring(d.Enabled))
				else
					log("  model", d:GetFullName():sub(#reward:GetFullName() + 2), d.ClassName)
				end
			end
		end
	end
	-- find any models named with Heaven / Rod around the peak (within 150 studs)
	local near = {}
	for _, d in ipairs(ws:GetDescendants()) do
		if d:IsA("Model") then
			local pivot = d:GetPivot()
			if (pivot.Position - target).Magnitude < 220 then
				local n = d.Name:lower()
				if n:find("heaven") or n:find("rod") or n:find("crystal") or n:find("shard") or n:find("reward") then
					near[#near + 1] = d:GetFullName() .. " at " .. tostring(pivot.Position)
				end
			end
		end
	end
	log("near peak models:", #near, table.concat(near, " | "))
	-- all prompts within 220 studs
	local pr = {}
	for _, d in ipairs(ws:GetDescendants()) do
		if d:IsA("ProximityPrompt") and d.Parent and d.Parent:IsA("BasePart") then
			if (d.Parent.Position - target).Magnitude < 220 then
				pr[#pr + 1] = d:GetFullName() .. " | " .. tostring(d.ObjectText) .. " | " .. tostring(d.ActionText) .. " | enabled=" .. tostring(d.Enabled)
			end
		end
	end
	log("near prompts:", #pr, table.concat(pr, " || "))
end
-- north final puzzle request state via RF (read-only)
local net = game.ReplicatedStorage.packages.Net
local req = net:FindFirstChild("RF/NorthFinalPuzzleService/RequestState")
if req then
	local ok, state = pcall(function()
		return req:InvokeServer()
	end)
	if ok and type(state) == "table" then
		local s = {}
		for k, v in pairs(state) do s[#s + 1] = tostring(k) .. "=" .. tostring(v) end
		log("puzzle state:", table.concat(s, ","))
	else
		log("state invoke", ok, tostring(state))
	end
end
char:PivotTo(saved)
log("restored")
log("done")
