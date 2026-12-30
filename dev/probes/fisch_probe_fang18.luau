local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgi]", table.concat(parts, " "))
end
local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Exclude
local ex = {}
for _, n in ipairs({ "zones", "RoamingFishBlockers" }) do
	local o = workspace:FindFirstChild(n)
	if o then ex[#ex + 1] = o end
end
local w = workspace:FindFirstChild("world")
if w then
	local rfb = w:FindFirstChild("RoamingFishBlockers")
	if rfb then ex[#ex + 1] = rfb end
end
local lp = game:GetService("Players").LocalPlayer
if lp.Character then ex[#ex + 1] = lp.Character end
params.FilterDescendantsInstances = ex
local best = {}
local cx, cz = 5927, 311
for x = 5390, 6460, 25 do
	for z = -420, 1040, 25 do
		local res = workspace:Raycast(Vector3.new(x, 126, z), Vector3.new(0, -80, 0), params)
		if res and res.Position.Y >= 119 then
			best[#best + 1] = { x = x, z = z, y = res.Position.Y }
		end
	end
end
log("high ground hits inside zone box:", #best)
table.sort(best, function(a, b) return a.y > b.y end)
for i = 1, math.min(#best, 40) do
	local b = best[i]
	log(string.format("  x=%d z=%d y=%.1f", b.x, b.z, b.y))
end
