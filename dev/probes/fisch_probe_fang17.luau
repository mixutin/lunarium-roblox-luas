local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgh]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
if getgenv().__fghRunning then log("busy") return end
getgenv().__fghRunning = true
task.spawn(function()
	local spots = {
		{ name = "A", pos = Vector3.new(5637, 121, -37) },
		{ name = "B", pos = Vector3.new(6307, 97.5, 311) },
		{ name = "C", pos = Vector3.new(5658, 121, -11) },
	}
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	for _, s in ipairs(spots) do
		local char = LP.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then log("no char") break end
		char:PivotTo(CFrame.new(s.pos + Vector3.new(0, 3, 0)))
		task.wait(2.0)
		char = LP.Character
		hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hrp and hum then
			local p = hrp.Position
			local floorMat = "?"
			if terrain then
				local ok, mats = pcall(function()
					return terrain:ReadVoxels(Region3.new(p - Vector3.new(4, 8, 4), p + Vector3.new(4, 0, 4)), 4)
				end)
				if ok and mats then
					local names = {}
					for _, row in ipairs(mats) do
						for _, col in ipairs(row) do
							for _, m in ipairs(col) do
								local nm = tostring(m):gsub("Enum.Material.", "")
								if nm ~= "Air" then names[nm] = true end
							end
						end
					end
					local t = {}
					for k in pairs(names) do t[#t + 1] = k end
					floorMat = table.concat(t, ",")
				end
			end
			log(string.format("%s at (%.0f,%.1f,%.0f) state=%s hp=%.0f floor=%s", s.name, p.X, p.Y, p.Z, tostring(hum:GetState()), hum.Health, floorMat))
		else
			log(s.name .. " no char after tp")
		end
	end
	getgenv().__fghRunning = nil
end)
