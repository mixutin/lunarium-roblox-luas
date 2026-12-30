local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[tnt3]", table.concat(parts, " "))
end
local ws = workspace
local actives = ws.world.map["Forsaken Shores"]:FindFirstChild("Actives")
local levers = actives:FindFirstChild("Levers")
for _, lv in ipairs(levers:GetChildren()) do
	local p = lv:FindFirstChildWhichIsA("ProximityPrompt", true)
	if p then
		log("lever", lv.Name, "prompt: ActionText=" .. tostring(p.ActionText), "ObjectText=" .. tostring(p.ObjectText), "HoldDuration=" .. tostring(p.HoldDuration), "MaxDist=" .. tostring(p.MaxActivationDistance), "Enabled=" .. tostring(p.Enabled), "Key=" .. tostring(p.KeyboardKeyCode), "ReqLOS=" .. tostring(p.RequiresLineOfSight), "Style=" .. tostring(p.Style), "Parent=" .. p.Parent:GetFullName())
		log("   prompt attrs", (function()
			local o = {}
			for k, v in pairs(p:GetAttributes()) do
				o[#o + 1] = tostring(k) .. "=" .. tostring(v)
			end
			return table.concat(o, ",")
		end)())
	end
	-- any BasePart nearest? log PrimaryPart / bounding center
	local parts = {}
	for _, d in ipairs(lv:GetDescendants()) do
		if d:IsA("BasePart") then
			parts[#parts + 1] = d
		end
	end
	local c = Vector3.zero
	for _, pt in ipairs(parts) do
		c += pt.Position
	end
	if #parts > 0 then
		c /= #parts
	end
	log("   center", tostring(c), "#parts", #parts)
end
local door = actives:FindFirstChild("DoorPart")
if door then
	log("door attrs", (function()
		local o = {}
		for k, v in pairs(door:GetAttributes()) do
			o[#o + 1] = tostring(k) .. "=" .. tostring(v)
		end
		return table.concat(o, ",")
	end)(), "Transparency=" .. tostring(door.Transparency), "CanCollide=" .. tostring(door.CanCollide))
end
-- what's behind the door? find any TNT tools/parts within radius of door
local doorPos = door and door.Position or Vector3.zero
local near = {}
for _, d in ipairs(ws.world.map["Forsaken Shores"]:GetDescendants()) do
	if d:IsA("BasePart") and (d.Position - doorPos).Magnitude < 40 then
		local ok, nm = pcall(function() return d:FindFirstAncestorOfClass("Tool") or d:FindFirstAncestorOfClass("Model") end)
		local label = d:GetFullName()
		if label:lower():find("tnt") or label:lower():find("crate") or label:lower():find("chest") or label:lower():find("reward") or d.Name == "TNT" or d:FindFirstAncestorOfClass("Tool") then
			near[#near + 1] = d:GetFullName() .. " [" .. d.ClassName .. "] pos=" .. tostring(d.Position)
		end
	end
end
log("near door interesting", #near)
for i = 1, math.min(#near, 25) do
	log("  ", near[i])
end
-- any player data flags for levers / forsaken?
local rs = game.ReplicatedStorage
local ok, lpd = pcall(require, rs.client.modules.legacyLocalPlayerData)
if ok and lpd then
	local data = lpd.fetch()
	if data then
		local found = {}
		for _, d in ipairs(data:GetDescendants()) do
			local n = d.Name:lower()
			if n:find("lever") or n:find("tnt") or n:find("forsaken") or n:find("door") then
				found[#found + 1] = d:GetFullName() .. "=" .. tostring(d:IsA("ValueBase") and d.Value or "?")
			end
		end
		log("data hits", #found)
		for i = 1, math.min(#found, 25) do
			log("  ", found[i])
		end
	end
end
log("done")
