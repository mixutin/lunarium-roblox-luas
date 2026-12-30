local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[hm]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	log("hrp", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil", "hp", tostring(char and char:FindFirstChild("Humanoid") and char.Humanoid.Health))
	local heaven = ws.world and ws.world.map and ws.world.map:FindFirstChild("Heaven")
	if heaven then
		local okp, piv = pcall(function() return heaven:GetPivot().Position end)
		log("map.Heaven pivot", okp and string.format("%.1f,%.1f,%.1f", piv.X, piv.Y, piv.Z) or "err")
		for _, c in ipairs(heaven:GetChildren()) do
			local okp2, pv = pcall(function() return c:GetPivot().Position end)
			log("  child", c.Name, c.ClassName, #c:GetChildren(), okp2 and string.format("%.0f,%.0f,%.0f", pv.X, pv.Y, pv.Z) or "")
		end
		for _, d in ipairs(heaven:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				local okp3, pv = pcall(function() return d.Parent:GetPivot().Position end)
				log("  HEAVEN PROMPT", d:GetFullName(), "obj=" .. tostring(d.ObjectText), "act=" .. tostring(d.ActionText), "en=" .. tostring(d.Enabled), okp3 and string.format("%.0f,%.0f,%.0f", pv.X, pv.Y, pv.Z) or "")
			end
		end
		-- list objects children
		local objs = heaven:FindFirstChild("Objects")
		if objs then
			for _, c in ipairs(objs:GetChildren()) do
				local okp4, pv = pcall(function() return c:GetPivot().Position end)
				log("  Object", c.Name, c.ClassName, okp4 and string.format("%.0f,%.0f,%.0f", pv.X, pv.Y, pv.Z) or "")
			end
		end
	end
	-- also scan entire workspace for prompts whose parent is within map.Heaven or names rod
	local count = 0
	for _, d in ipairs(ws:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			local s = (tostring(d.ObjectText) .. " " .. tostring(d.ActionText) .. " " .. d:GetFullName()):lower()
			if s:find("rod") or s:find("heaven") then
				local okp5, pv = pcall(function() return d.Parent:GetPivot().Position end)
				log("  rod/heaven prompt", d:GetFullName(), "obj=" .. tostring(d.ObjectText), "act=" .. tostring(d.ActionText), "en=" .. tostring(d.Enabled), okp5 and string.format("%.0f,%.0f,%.0f", pv.X, pv.Y, pv.Z) or "")
				count += 1
				if count > 25 then break end
			end
		end
	end
	-- zones player.Heaven
	local zones = ws:FindFirstChild("zones")
	if zones then
		for _, z in ipairs(zones:GetChildren()) do
			if z.Name == "player" then
				for _, zz in ipairs(z:GetChildren()) do
					if zz.Name == "Heaven" then
						log("zone Heaven pos", string.format("%.0f,%.0f,%.0f", zz.Position.X, zz.Position.Y, zz.Position.Z))
					end
				end
			end
		end
	end
end)
log("done ok=", okAll, tostring(errAll))
