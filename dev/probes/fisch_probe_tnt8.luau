local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[tnt8]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local ws = workspace

local function attrs(inst)
	local out = {}
	for k, v in pairs(inst:GetAttributes()) do
		out[#out + 1] = tostring(k) .. "=" .. tostring(v)
	end
	table.sort(out)
	return table.concat(out, ",")
end

-- decompile AtlantisClientSide
local acs = rs.client.content.firstsea.legacyScripts:FindFirstChild("AtlantisClientSide")
if acs then
	local ok, src = pcall(decompile, acs)
	if ok and type(src) == "string" then
		writefile("fisch_ref/AtlantisClientSide.lua", src)
		log("decompiled AtlantisClientSide", #src)
	end
end

-- Grand Reef Actives structure
local gr = ws.world.map:FindFirstChild("Grand Reef")
if gr then
	local act = gr:FindFirstChild("Actives")
	if act then
		for _, c in ipairs(act:GetChildren()) do
			log("GR Actives:", c.Name, c.ClassName, "#ch=" .. #c:GetChildren())
			if c.Name == "TNT" then
				for _, cc in ipairs(c:GetChildren()) do
					log("  TNT child", cc.Name, cc.ClassName, "attrs{" .. attrs(cc) .. "} #ch=" .. #cc:GetChildren())
					if cc:IsA("Model") or cc:IsA("Folder") then
						for i, ccc in ipairs(cc:GetChildren()) do
							if i <= 10 then
								log("     ", ccc.Name, ccc.ClassName, "attrs{" .. attrs(ccc) .. "}")
							end
						end
					end
				end
			end
		end
		-- other children of Grand Reef with TNT/lever in name
		for _, c in ipairs(gr:GetDescendants()) do
			if c:IsA("ProximityPrompt") then
				log("GR prompt", c.Parent:GetFullName(), "|", c.ActionText, "|", c.ObjectText, "| enabled=" .. tostring(c.Enabled))
			end
		end
	end
end

-- Forsaken Shores Actives: check for scripts inside, door state, etc.
local fs = ws.world.map:FindFirstChild("Forsaken Shores")
if fs then
	local act = fs:FindFirstChild("Actives")
	if act then
		for _, c in ipairs(act:GetChildren()) do
			log("FS Actives:", c.Name, c.ClassName, "attrs{" .. attrs(c) .. "}")
		end
		local door = act:FindFirstChild("DoorPart")
		if door then
			log("FS door: Transparency=" .. tostring(door.Transparency), "CanCollide=" .. tostring(door.CanCollide), "Anchored=" .. tostring(door.Anchored), "Material=" .. tostring(door.Material), "Color=" .. tostring(door.Color), "Parent=" .. door.Parent.Name)
		end
	end
	-- any scripts in FS?
	local scripts = {}
	for _, d in ipairs(fs:GetDescendants()) do
		if d:IsA("LuaSourceContainer") then
			scripts[#scripts + 1] = d:GetFullName() .. " [" .. d.ClassName .. "]"
		end
	end
	log("FS scripts", #scripts, table.concat(scripts, " | "))
end

-- check PlayerStats.AttlantisQuest values for levers/doors on live server (they may reflect current server state)
local lp = game.Players.LocalPlayer
local ps = ws:FindFirstChild("PlayerStats")
if ps then
	local folder = ps:FindFirstChild(lp.Name) or ps:FindFirstChild(lp.UserId)
	log("PlayerStats folder", tostring(folder))
end
-- Look for any object near the door that could be the TNT reward (scan ±60 in all FS, including invisible parts)
if fs and fs:FindFirstChild("Actives") then
	local door = fs.Actives:FindFirstChild("DoorPart")
	if door then
		local dp = door.Position
		local names = {}
		for _, d in ipairs(fs:GetDescendants()) do
			if d:IsA("BasePart") and (d.Position - dp).Magnitude < 25 and d ~= door and d:IsDescendantOf(fs.Actives) then
				names[#names + 1] = d:GetFullName()
			end
		end
		log("parts within 25 of door inside Actives:", #names, table.concat(names, " | "))
		-- what's on the other side (negative X): positions x < door.Position.X - 5 and within 60
		for _, d in ipairs(fs:GetDescendants()) do
			if d:IsA("BasePart") then
				local p = d.Position
				if p.X < dp.X - 4 and math.abs(p.Y - dp.Y) < 45 and math.abs(p.Z - dp.Z) < 30 then
					local top = d
					while top.Parent and top.Parent ~= fs do
						top = top.Parent
					end
					log("behind door:", d:GetFullName(), "pos=" .. tostring(p), "parentTop=" .. top.Name .. " trans=" .. string.format("%.2f", d.Transparency))
				end
			end
		end
	end
end
log("done")
