local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[hs]", table.concat(parts, " "))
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
local cs = game:GetService("CollectionService")

local function scanSpot(label, pos, radius)
	local prompts = {}
	local models = {}
	local tagged = {}
	local seenTag = {}
	for _, d in ipairs(ws:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			local pp = d.Parent and d.Parent:IsA("BasePart") and d.Parent.Position
			if not pp and d.Parent then
				local m = d.Parent:FindFirstAncestorWhichIsA("Model")
				if m then
					local ok, pv = pcall(function() return m:GetPivot().Position end)
					pp = ok and pv or nil
				end
			end
			if pp and (pp - pos).Magnitude <= radius then
				prompts[#prompts + 1] = d:GetFullName() .. " | obj=" .. tostring(d.ObjectText) .. " | act=" .. tostring(d.ActionText) .. " | enabled=" .. tostring(d.Enabled) .. " | pos=" .. tostring(pp)
			end
		elseif d:IsA("Model") then
			local nm = d:GetAttribute("ItemName")
			local ok, pv = pcall(function() return d:GetPivot().Position end)
			if ok and (pv - pos).Magnitude <= radius and (nm or d.Name:lower():find("crystal") or d.Name:lower():find("ice") or d.Name:lower():find("button") or d.Name:lower():find("rod") or d.Name:lower():find("totem") or d.Name:lower():find("shard") or d.Name:lower():find("pickaxe")) then
				local attrs = {}
				for k, v in pairs(d:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
				models[#models + 1] = d:GetFullName() .. " @" .. tostring(pv) .. " attrs{" .. table.concat(attrs, ",") .. "}"
			end
			for _, tag in ipairs(cs:GetTags(d)) do
				if not seenTag[tag] then
					seenTag[tag] = true
					local ok2, pv2 = pcall(function() return d:GetPivot().Position end)
					if ok2 and (pv2 - pos).Magnitude <= radius then
						tagged[#tagged + 1] = tag .. " @ " .. d:GetFullName()
					end
				end
			end
		elseif d:IsA("BasePart") then
			for _, tag in ipairs(cs:GetTags(d)) do
				if not seenTag[tag] and (d.Position - pos).Magnitude <= radius then
					seenTag[tag] = true
					tagged[#tagged + 1] = tag .. " @ " .. d:GetFullName()
				end
			end
		end
	end
	log("=== " .. label .. " @ " .. tostring(pos))
	log(" prompts(" .. #prompts .. "): " .. table.concat(prompts, " || "))
	log(" models(" .. #models .. "): " .. table.concat(models, " || "))
	log(" tagged(" .. #tagged .. "): " .. table.concat(tagged, " || "))
end

local spots = {
	{ "blue crystal cave", Vector3.new(20125, 215, 5449), 45 },
	{ "green NPC cavern", Vector3.new(19870, 452, 5555), 45 },
	{ "heaven rod vault", Vector3.new(19980, 920, 5384), 80 },
	{ "hiker 12 / red crystal", Vector3.new(19922, 1142, 5351), 30 },
	{ "avalanche totem", Vector3.new(19708, 468, 6057), 30 },
}
for _, s in ipairs(spots) do
	char:PivotTo(CFrame.new(s[2] + Vector3.new(0, 4, 0)))
	task.wait(3.2)
	local ok, err = pcall(scanSpot, s[1], s[2], s[3])
	if not ok then
		log("scan error", s[1], tostring(err))
	end
end
char:PivotTo(saved)
log("restored; done")
