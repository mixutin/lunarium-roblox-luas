local rs = game:GetService("ReplicatedStorage")
local targets = {
	{ "ReplicatedStorage.client.legacyControllers.ZoneController", "zone_ZoneController" },
	{ "ReplicatedStorage.client.legacyControllers.TeleportController", "zone_TeleportController" },
	{ "ReplicatedStorage.client.legacy.zonesClient", "zone_zonesClient" },
	{ "ReplicatedStorage.client.legacyControllers.LevelUpController", "zone_LevelUpController" },
	{ "ReplicatedStorage.client.legacyControllers.ZoneEffectsController", "zone_ZoneEffectsController" },
	{ "ReplicatedStorage.client.ui.apps.region", "zone_ui_region" },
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
			print("[dz]", t[2], #src)
		else
			print("[dz]", t[2], "decompile fail", tostring(src))
		end
	else
		print("[dz]", t[2], "missing")
	end
end
print("[dz] done")
