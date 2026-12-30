local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pz9]", table.concat(parts, " "))
end
local ws = workspace
local zs = ws.zones.player
local seen = {}
for _, z in ipairs(zs:GetChildren()) do
	local name = z.Name
	local zn = z:FindFirstChild("zonename")
	local dc = z:FindFirstChild("discover")
	local zns = zn and zn:IsA("StringValue") and zn.Value or "?"
	local dcs = dc and dc:IsA("StringValue") and dc.Value or "(none)"
	if name:match("Roslit") or name:match("Snowcap") or name:match("Terrapin") or name:match("Mushgrove") or name:match("Forsaken") or name:match("Ocean") or name:match("Desolate") then
		local key = name .. "|" .. zns .. "|" .. dcs
		if not seen[key] then
			seen[key] = true
			log(key)
		end
	end
end
log("done9")
