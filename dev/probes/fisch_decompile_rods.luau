local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[rd]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local rods = rs.client.legacyControllers:FindFirstChild("Rods")
if rods then
	log("Rods children:", #rods:GetChildren())
	for _, c in ipairs(rods:GetChildren()) do
		log("  ", c.Name, c.ClassName, #c:GetChildren() .. " kids")
		if c:IsA("ModuleScript") or c:IsA("Script") then
			local ok, src = pcall(decompile, c)
			if ok and type(src) == "string" then
				writefile("fisch_ref/Rods_" .. c.Name .. ".lua", src)
				log("    decompiled", #src)
			end
		end
	end
	for i, c in ipairs(rods:GetDescendants()) do
		if i <= 20 and c:IsA("ModuleScript") and c.Parent ~= rods then
			log("  desc", c:GetFullName())
		end
	end
end
log("done")
