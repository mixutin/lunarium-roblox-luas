local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[tnt5]", table.concat(parts, " "))
end
local ws = workspace
local fs = ws.world.map["Forsaken Shores"]
local actives = fs:FindFirstChild("Actives")
local door = actives:FindFirstChild("DoorPart")
local dp = door.Position
log("door pos", tostring(dp), "size", tostring(door.Size))
-- list all parts/models within 60 studs of the door (grouped by top-level ancestor under FS)
local seen = {}
for _, d in ipairs(fs:GetDescendants()) do
	if d:IsA("BasePart") then
		local dist = (d.Position - dp).Magnitude
		if dist <= 70 then
			local top = d
			while top.Parent and top.Parent ~= fs do
				top = top.Parent
			end
			local key = top:GetFullName()
			if not seen[key] then
				seen[key] = { name = top.Name, cls = top.ClassName, minD = dist, pos = d.Position, count = 0 }
			end
			local e = seen[key]
			e.count += 1
			if dist < e.minD then
				e.minD = dist
			end
		end
	end
end
local list = {}
for k, e in pairs(seen) do
	list[#list + 1] = e
end
table.sort(list, function(a, b) return a.minD < b.minD end)
log("objects near door", #list)
for i = 1, math.min(#list, 40) do
	local e = list[i]
	log(string.format("  %.1f %s [%s] ch=%d pos=%s", e.minD, e.name, e.cls, e.count, tostring(e.pos)))
end
-- check workspace.events / tags for prompt-related
local cs = game:GetService("CollectionService")
-- count all prompts in FS
local prompts = {}
for _, d in ipairs(fs:GetDescendants()) do
	if d:IsA("ProximityPrompt") then
		prompts[#prompts + 1] = d.Parent:GetFullName() .. " action=" .. tostring(d.ActionText) .. " obj=" .. tostring(d.ObjectText)
	end
end
log("prompts in FS", #prompts)
for i = 1, math.min(#prompts, 20) do
	log("  p", prompts[i])
end
-- check where player is and distance to each lever prompt
local char = game.Players.LocalPlayer.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if hrp then
	local levers = actives:FindFirstChild("Levers")
	for _, lv in ipairs(levers:GetChildren()) do
		local p = lv:FindFirstChildWhichIsA("ProximityPrompt", true)
		if p then
			local c = Vector3.zero
			local n = 0
			for _, d in ipairs(lv:GetDescendants()) do
				if d:IsA("BasePart") then
					c += d.Position
					n += 1
				end
			end
			c /= n
			log("lever", lv.Name, "dist", string.format("%.1f", (c - hrp.Position).Magnitude), "activated", tostring(lv:GetAttribute("Activated")))
		end
	end
end
log("done")
