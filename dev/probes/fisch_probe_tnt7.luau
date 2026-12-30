local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[tnt7]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local ws = workspace
local client = rs:FindFirstChild("client")

local function listNames(parent, label)
	if not parent then
		log(label, "missing")
		return
	end
	local names = {}
	for _, c in ipairs(parent:GetChildren()) do
		names[#names + 1] = c.Name .. ":" .. c.ClassName
	end
	log(label, #names, table.concat(names, ", "))
end
if client then
	listNames(client, "client children")
	local lc = client:FindFirstChild("legacyControllers")
	if lc then
		local names = {}
		for _, c in ipairs(lc:GetChildren()) do
			local n = c.Name:lower()
			if n:find("lever") or n:find("tnt") or n:find("door") or n:find("forsaken") or n:find("treasure") or n:find("prompt") or n:find("interact") then
				names[#names + 1] = c.Name .. ":" .. c.ClassName
			end
		end
		log("lc matches", table.concat(names, ", "))
	end
	local comps = client:FindFirstChild("components")
	if comps then
		local names = {}
		for _, c in ipairs(comps:GetChildren()) do
			local n = c.Name:lower()
			if n:find("lever") or n:find("tnt") or n:find("door") or n:find("forsaken") or n:find("prompt") or n:find("interact") or n:find("puzzle") or n:find("treasure") then
				names[#names + 1] = c.Name .. ":" .. c.ClassName
			end
		end
		log("components matches", table.concat(names, ", "))
	end
	local content = client:FindFirstChild("content")
	if content then
		listNames(content, "content children")
		local firstsea = content:FindFirstChild("firstsea")
		if firstsea then
			listNames(firstsea, "firstsea children")
			local leg = firstsea:FindFirstChild("legacyScripts")
			if leg then
				listNames(leg, "firstsea legacyScripts")
			end
		end
	end
end

-- Grand Reef TNT folder structure
local gr = ws.world.map:FindFirstChild("Grand Reef")
if gr then
	local act = gr:FindFirstChild("Actives")
	if act then
		for _, c in ipairs(act:GetChildren()) do
			log("GR Actives child", c.Name, c.ClassName)
			if c.Name == "TNT" then
				for _, cc in ipairs(c:GetChildren()) do
					log("   TNT child", cc.Name, cc.ClassName, "attrs", (function()
						local o = {}
						for k, v in pairs(cc:GetAttributes()) do
							o[#o + 1] = tostring(k) .. "=" .. tostring(v)
						end
						return table.concat(o, ",")
					end)())
				end
			end
		end
	end
end

-- Check client-side data for any new Forsaken / TNT quest flags (live)
local ok, lpd = pcall(require, rs.client.modules.legacyLocalPlayerData)
if ok and lpd then
	local data = lpd.fetch()
	if data then
		log("data top folders:")
		local names = {}
		for _, c in ipairs(data:GetChildren()) do
			names[#names + 1] = c.Name
		end
		log("  " .. table.concat(names, ", "))
		-- look for quest flags with tnt/forsaken/door/lever anywhere
		local hits = {}
		for _, d in ipairs(data:GetDescendants()) do
			local n = d:GetFullName():lower()
			if n:find("forsaken") or n:find("tnt") or n:find("lever") or n:find("detonator") then
				hits[#hits + 1] = d:GetFullName() .. "=" .. tostring(d:IsA("ValueBase") and d.Value or "?")
			end
		end
		log("data hits", #hits)
		for i = 1, math.min(#hits, 30) do
			log("  ", hits[i])
		end
	end
end
log("done")
