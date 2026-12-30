local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgg]", table.concat(parts, " "))
end
local water = {}
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("BasePart") and not d:IsDescendantOf(workspace:FindFirstChild("zones")) then
		if d.Name == "Ocean" or d.Material == Enum.Material.Water then
			water[#water + 1] = d
		end
	end
end
log("water parts count:", #water)
table.sort(water, function(a, b)
	local da = math.abs(a.Position.X - 5900) + math.abs(a.Position.Z - 300)
	local db = math.abs(b.Position.X - 5900) + math.abs(b.Position.Z - 300)
	return da < db
end)
for i = 1, math.min(#water, 12) do
	local d = water[i]
	log(string.format("  %s [%s] pos=(%.0f,%.0f,%.0f) size=(%.0f,%.0f,%.0f) mat=%s trans=%.2f", d:GetFullName():sub(1, 70), d.ClassName:sub(1, 6), d.Position.X, d.Position.Y, d.Position.Z, d.Size.X, d.Size.Y, d.Size.Z, tostring(d.Material), d.Transparency))
end
local isle = workspace.world.map:FindFirstChild("Ancient Isle")
if isle then
	local names = {}
	for _, d in ipairs(isle:GetDescendants()) do
		local n = d.Name:lower()
		if (n:find("dock") or n:find("pier") or n:find("boat") or n:find("beach") or n:find("shore") or n:find("landing")) and #names < 25 then
			local p = d:IsA("BasePart") and d.Position or nil
			names[#names + 1] = d:GetFullName():sub(19, 90) .. " [" .. d.ClassName:sub(1, 6) .. "]" .. (p and string.format(" (%.0f,%.0f,%.0f)", p.X, p.Y, p.Z) or "")
		end
	end
	log("isle dock/pier/boat/beach names:", #names)
	for i = 1, #names do log("  " .. names[i]) end
end
