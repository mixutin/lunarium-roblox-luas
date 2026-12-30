local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgf]", table.concat(parts, " "))
end
local isle = workspace.world and workspace.world.map and workspace.world.map:FindFirstChild("Ancient Isle")
if not isle then log("no isle") return end
local low = {}
for _, folderName in ipairs({ "Sand", "Terrain" }) do
	local f = isle:FindFirstChild(folderName)
	if f then
		for _, d in ipairs(f:GetDescendants()) do
			if d:IsA("BasePart") then
				local p = d.Position
				if p.Y > 60 and p.Y < 160 and p.X > 5370 and p.X < 6485 and p.Z > -445 and p.Z < 1065 then
					low[#low + 1] = d
				end
			end
		end
	end
end
log("low parts in ocean zone box:", #low)
table.sort(low, function(a, b) return a.Position.Y < b.Position.Y end)
for i = 1, math.min(#low, 25) do
	local d = low[i]
	log(string.format("  %s [%s] pos=(%.0f,%.0f,%.0f) size=(%.0f,%.0f,%.0f)", d:GetFullName():sub(18, 80), d.ClassName:sub(1, 8), d.Position.X, d.Position.Y, d.Position.Z, d.Size.X, d.Size.Y, d.Size.Z))
end
-- raycast down grid to find standable spots inside zone
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
params.FilterDescendantsInstances = { workspace:FindFirstChild("zones"), workspace:FindFirstChild("RoamingFishBlockers"), workspace.world:FindFirstChild("RoamingFishBlockers") }
local candidates = {}
local cx, cz = 5927, 311
for r = 380, 560, 30 do
	for _, ang in ipairs({ 0, 45, 90, 135, 180, 225, 270, 315 }) do
		local rad = math.rad(ang)
		local x = cx + math.cos(rad) * r
		local z = cz + math.sin(rad) * r * 1.2
		if x > 5390 and x < 6470 and z > -430 and z < 1050 then
			local res = workspace:Raycast(Vector3.new(x, 126, z), Vector3.new(0, -60, 0), params)
			if res then
				candidates[#candidates + 1] = { x = x, z = z, y = res.Position.Y, name = res.Instance:GetFullName():sub(1, 70) }
			end
		end
	end
end
log("raycast ground hits inside zone:", #candidates)
for i = 1, math.min(#candidates, 30) do
	local c = candidates[i]
	log(string.format("  x=%.0f z=%.0f groundY=%.1f mat/inst=%s", c.x, c.z, c.y, c.name))
end
