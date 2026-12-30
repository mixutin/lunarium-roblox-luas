local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgj]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
if getgenv().__fgjRunning then log("busy") return end
getgenv().__fgjRunning = true
task.spawn(function()
	local spots = {
		{ name = "S1", pos = Vector3.new(5565, 128, -195) },
		{ name = "S2", pos = Vector3.new(6365, 127, 405) },
		{ name = "S3", pos = Vector3.new(5865, 127, -20) },
	}
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	for _, s in ipairs(spots) do
		local char = LP.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then log("no char") break end
		char:PivotTo(CFrame.new(s.pos))
		task.wait(2.0)
		char = LP.Character
		hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hrp and hum then
			local p = hrp.Position
			local names = {}
			if terrain then
				local ok, mats = pcall(function()
					return terrain:ReadVoxels(Region3.new(p - Vector3.new(4, 12, 4), p + Vector3.new(4, 0, 4)), 4)
				end)
				if ok and mats then
					for _, row in ipairs(mats) do
						for _, col in ipairs(row) do
							for _, m in ipairs(col) do
								local nm = tostring(m):gsub("Enum.Material.", "")
								if nm ~= "Air" then names[nm] = true end
							end
						end
					end
				end
			end
			local list = {}
			for k in pairs(names) do list[#list + 1] = k end
			log(string.format("%s at (%.1f,%.1f,%.1f) state=%s hp=%.0f mats=%s", s.name, p.X, p.Y, p.Z, tostring(hum:GetState()), hum.Health, table.concat(list, ",")))
		else
			log(s.name .. " no char after tp")
		end
	end
	getgenv().__fgjRunning = nil
end)
