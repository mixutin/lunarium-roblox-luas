local rs = game:GetService("ReplicatedStorage")
local targets = {
	{ "ReplicatedStorage.client.components.LabelLevelRequirement", "zone_LabelLevelRequirement" },
	{ "ReplicatedStorage.client.legacyControllers.WorldController", "zone_WorldController" },
	{ "ReplicatedStorage.client.components.Teleport", "zone_comp_Teleport" },
	{ "ReplicatedStorage.client.components.DeepEntryZone", "zone_DeepEntryZone" },
	{ "ReplicatedStorage.client.legacyControllers.ZoneEffectsController", "zone_ZoneEffectsController2" },
}
for _, t in ipairs(targets) do
	local node = rs
	local okPath = true
	for part in string.gmatch(t[1], "[^%.]+") do
		if part ~= "ReplicatedStorage" then
			node = node and node:FindFirstChild(part)
			if not node then
				okPath = false
				break
			end
		end
	end
	if okPath and node then
		local ok, src = pcall(decompile, node)
		if ok and type(src) == "string" and #src > 0 then
			writefile("fisch_ref/" .. t[2] .. ".lua", src)
			print("[dm]", t[2], #src)
		else
			print("[dm]", t[2], "decompile fail", tostring(src))
		end
	else
		print("[dm]", t[2], "missing")
	end
end
-- probe world/regions modules index
local shared = rs:FindFirstChild("shared")
local modules = shared and shared:FindFirstChild("modules")
if modules then
	local names = {}
	for _, c in ipairs(modules:GetChildren()) do
		names[#names + 1] = c.Name .. ":" .. c.ClassName
	end
	print("[dm] shared.modules:", table.concat(names, ", "))
	local lib = modules:FindFirstChild("library")
	if lib then
		local ln = {}
		for _, c in ipairs(lib:GetChildren()) do
			if c.Name:lower():find("zone") or c.Name:lower():find("region") or c.Name:lower():find("level") or c.Name:lower():find("world") or c.Name:lower():find("data") then
				ln[#ln + 1] = c.Name
			end
		end
		print("[dm] library matches:", table.concat(ln, ", "))
	end
end
print("[dm] done")
