local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fr]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local char = lp.Character
	local erc = require(rs.client.legacyControllers.EnvironmentResourceController)
	local function ox()
		local ok, res = pcall(function() return erc:GetResource("OxygenPeaks") end)
		if ok and type(res) == "table" then return string.format("%.1f", res.Value) end
		return "?"
	end
	local spots = {
		{ "door", Vector3.new(19990, 932, 5472) },
		{ "behind door", Vector3.new(19998, 905, 5500) },
		{ "reward room", Vector3.new(20003, 882, 5520) },
		{ "summit rod crate", Vector3.new(20209, 739, 5711) },
		{ "old vault", Vector3.new(19980, 919, 5384) },
	}
	for _, s in ipairs(spots) do
		if char then
			char:PivotTo(CFrame.new(s[2]))
			task.wait(2.2)
			local hrp = char:FindFirstChild("HumanoidRootPart")
			log("== spot", s[1], hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil", "ox=" .. ox())
			local nearby = {}
			for _, d in ipairs(ws:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					local okp, pos = pcall(function()
						local p = d.Parent
						if p and p:IsA("BasePart") then return p.Position end
						return nil
					end)
					if okp and pos and hrp and (pos - hrp.Position).Magnitude < 40 then
						nearby[#nearby + 1] = string.format("%s [%s/%s] en=%s @%.0f,%.0f,%.0f dist=%.0f", d:GetFullName(), tostring(d.ObjectText), tostring(d.ActionText), tostring(d.Enabled), pos.X, pos.Y, pos.Z, (pos - hrp.Position).Magnitude)
					end
				end
			end
			for i = 1, math.min(#nearby, 12) do log("   ", nearby[i]) end
			log("   prompts nearby:", #nearby)
			local hw = {}
			for _, d in ipairs(ws:GetDescendants()) do
				if d.Name:lower():find("heaven") then
					local okp, piv = pcall(function() return d:GetPivot().Position end)
					hw[#hw + 1] = d:GetFullName() .. (okp and piv and ("@" .. string.format("%.0f,%.0f,%.0f", piv.X, piv.Y, piv.Z)) or "")
				end
			end
			log("   heaven-named in ws:", #hw, table.concat(hw, " | "):sub(1, 400))
		end
	end
end)
log("done ok=", okAll, tostring(errAll))
