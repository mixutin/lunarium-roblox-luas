local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fg6]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local pg = LP:FindFirstChild("PlayerGui")
local craft = pg.hud.safezone.crafting
log("crafting visible=", tostring(craft.Visible))
local lines = {}
local function walk(inst, depth, path)
	if depth > 7 then return end
	for _, c in ipairs(inst:GetChildren()) do
		local cls = c.ClassName
		local extra = ""
		if c:IsA("TextLabel") or c:IsA("TextButton") then extra = " text=" .. string.format("%q", tostring(c.Text):sub(1, 40))
		elseif c:IsA("ImageLabel") or c:IsA("ImageButton") then extra = " img=" .. tostring(c.Image):sub(1, 50) end
		local vis = ""
		if c:IsA("GuiObject") then vis = " vis=" .. tostring(c.Visible) .. string.format(" pos=%.0f,%.0f size=%.0f,%.0f", c.AbsolutePosition.X, c.AbsolutePosition.Y, c.AbsoluteSize.X, c.AbsoluteSize.Y) end
		lines[#lines + 1] = string.rep(" ", depth) .. path .. "." .. c.Name .. " [" .. cls:sub(1, 8) .. "]" .. vis .. extra
		if c.Name ~= "items" or depth < 3 then
			walk(c, depth + 1, path .. "." .. c.Name)
		end
	end
end
-- carefully: dump everything except inside items (dump items children names only)
local function dump(inst, depth, path, maxDepth)
	if depth > maxDepth then return end
	for _, c in ipairs(inst:GetChildren()) do
		local cls = c.ClassName
		local extra = ""
		if c:IsA("TextLabel") or c:IsA("TextButton") then extra = " text=" .. string.format("%q", tostring(c.Text):sub(1, 44))
		elseif c:IsA("ImageLabel") or c:IsA("ImageButton") then extra = " img=" .. tostring(c.Image):sub(1, 44) end
		local vis = ""
		if c:IsA("GuiObject") then vis = " vis=" .. tostring(c.Visible) .. string.format(" pos=%.0f,%.0f size=%.0f,%.0f", c.AbsolutePosition.X, c.AbsolutePosition.Y, c.AbsoluteSize.X, c.AbsoluteSize.Y) end
		local line = string.rep(" ", depth) .. path .. "." .. c.Name .. " [" .. cls:sub(1, 8) .. "]" .. vis .. extra
		log(line)
		if c.Name == "items" and depth <= 2 then
			local sub = {}
			for _, cc in ipairs(c:GetChildren()) do
				local n = 0
				for _ in ipairs(cc:GetChildren()) do n += 1 end
				sub[#sub + 1] = cc.Name .. "(" .. cc.ClassName:sub(1, 4) .. ", kids=" .. n .. ")"
			end
			log("   items children: " .. table.concat(sub, ", "):sub(1, 700))
		else
			dump(c, depth + 1, path .. "." .. c.Name, maxDepth)
		end
	end
end
dump(craft, 0, "crafting", 5)
