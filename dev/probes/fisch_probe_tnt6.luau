local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[tnt6]", table.concat(parts, " "))
end
local ws = workspace
local rs = game.ReplicatedStorage

-- Where are TNT Tools / Bundle of TNT in the live game?
local found = {}
for _, d in ipairs(ws:GetDescendants()) do
	local n = d.Name:lower()
	if n == "tnt" or n:find("bundle of tnt") or n:find("detonator") or n:find("tnt") then
		local anc = d:FindFirstAncestorOfClass("Tool")
		if #found < 60 then
			found[#found + 1] = d:GetFullName() .. " [" .. d.ClassName .. "]" .. (anc and (" TOOL=" .. anc:GetFullName()) or "")
		end
	end
end
log("live tnt-ish", #found)
for _, f in ipairs(found) do
	log("  ", f)
end

-- ReplicatedStorage resources models with TNT
for _, d in ipairs(rs:GetDescendants()) do
	local n = d.Name:lower()
	if n:find("tnt") or n:find("detonator") then
		log("  rs", d:GetFullName(), "[" .. d.ClassName .. "]")
	end
end

-- look around door further: 200 studs, only parts/models not terrain/grass
local fs = ws.world.map["Forsaken Shores"]
local door = fs.Actives.DoorPart
local dp = door.Position
local seen = {}
for _, d in ipairs(fs:GetDescendants()) do
	if d:IsA("BasePart") and (d.Position - dp).Magnitude <= 130 and d.Transparency < 1 then
		local top = d
		while top.Parent and top.Parent ~= fs do
			top = top.Parent
		end
		local key = top:GetFullName()
		if not seen[key] then
			seen[key] = { top = top, minD = (d.Position - dp).Magnitude, pos = d.Position, n = 0 }
		end
		seen[key].n += 1
	end
end
local list = {}
for _, e in pairs(seen) do
	list[#list + 1] = e
end
table.sort(list, function(a, b) return a.minD < b.minD end)
log("near door 130", #list)
for i = 1, math.min(#list, 45) do
	local e = list[i]
	log(string.format("  %.1f %s [%s] x%d pos=%s", e.minD, e.top.Name, e.top.ClassName, e.n, tostring(e.pos)))
end
-- is there anything inside the vault? raycast from behind door along +x and -x
local rp = RaycastParams.new()
rp.FilterType = Enum.RaycastFilterType.Exclude
rp.FilterDescendantsInstances = { game.Players.LocalPlayer.Character or Instance.new("Model") }
for _, dir in ipairs({ Vector3.new(1, 0, 0), Vector3.new(-1, 0, 0) }) do
	local res = ws:Raycast(dp, dir * 60, rp)
	log("ray", tostring(dir), "->", res and (res.Instance:GetFullName() .. " @" .. string.format("%.1f", res.Distance)) or "nil")
end
-- zone part Detonator's Rest
local zr = ws.zones.player:FindFirstChild("Detonator's Rest")
if zr then
	local pos, size = zr.Position, zr.Size
	local kids = {}
	for _, c in ipairs(zr:GetChildren()) do
		kids[#kids + 1] = c.Name .. "=" .. tostring(c:IsA("ValueBase") and c.Value or c.ClassName)
	end
	log("Detonator's Rest pos", tostring(pos), "size", tostring(size), "kids", table.concat(kids, ", "))
end
log("done")
