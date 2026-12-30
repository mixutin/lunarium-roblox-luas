local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fge]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
local my = hrp and hrp.Position or Vector3.new(5943, 201, 339)
log("my pos", string.format("%.0f,%.0f,%.0f", my.X, my.Y, my.Z))
local hits = {}
for _, d in ipairs(workspace:GetDescendants()) do
	if d:IsA("BasePart") then
		local n = d.Name:lower()
		if n == "ocean" or n:find("ocean") and not n:find("line") or d.Material == Enum.Material.Water or n:find("water") and not d:IsDescendantOf(LP) then
			local dist = (d.Position - my).Magnitude
			hits[#hits + 1] = { d = d, dist = dist }
		end
	end
end
table.sort(hits, function(a, b) return a.dist < b.dist end)
log("water/ocean parts:", #hits)
for i = 1, math.min(#hits, 30) do
	local d = hits[i].d
	log(string.format("  %s [%s] pos=(%.0f,%.0f,%.0f) size=(%.0f,%.0f,%.0f) d=%.0f mat=%s trans=%.2f", d:GetFullName():sub(1, 80), d.ClassName, d.Position.X, d.Position.Y, d.Position.Z, d.Size.X, d.Size.Y, d.Size.Z, hits[i].dist, tostring(d.Material), d.Transparency))
end
local fishZone = workspace:FindFirstChild("zones") and workspace.zones:FindFirstChild("fishing")
if fishZone then
	local arr = {}
	for _, c in ipairs(fishZone:GetChildren()) do
		if c:IsA("BasePart") then
			local n = c.Name:lower()
			if n:find("ancient") or n:find("ocean") or (c.Position - my).Magnitude < 3000 then
				arr[#arr + 1] = string.format("%s(%.0f,%.0f,%.0f size %.0f,%.0f,%.0f)", c.Name, c.Position.X, c.Position.Y, c.Position.Z, c.Size.X, c.Size.Y, c.Size.Z)
			end
		end
	end
	log("fishing zones relevant:", table.concat(arr, " | "):sub(1, 1200))
end
