local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[rd]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local lpd = require(rs.client.modules.legacyLocalPlayerData)
	local data = lpd.fetch()
	log("data:", data and data:GetFullName(), data and data.ClassName)
	local top = {}
	for _, c in ipairs(data:GetChildren()) do top[#top + 1] = c.Name .. "(" .. c.ClassName .. ")" end
	log("top:", table.concat(top, ", "))
	-- deep search for heaven strings in all value instances & attributes
	local hits = {}
	local count = 0
	local function scan(inst, depth)
		for _, c in ipairs(inst:GetChildren()) do
			count += 1
			if count > 20000 then return end
			local v
			if c:IsA("ValueBase") then
				local okv, val = pcall(function() return c.Value end)
				if okv then v = tostring(val) end
			end
			if c.Name:lower():find("heaven") or (v and v:lower():find("heaven")) then
				hits[#hits + 1] = c:GetFullName():sub(#data:GetFullName() + 2) .. "=" .. tostring(v):sub(1, 120)
			end
			for k, av in pairs(c:GetAttributes()) do
				if tostring(k):lower():find("heaven") or tostring(av):lower():find("heaven") then
					hits[#hits + 1] = c:GetFullName():sub(#data:GetFullName() + 2) .. "@" .. tostring(k) .. "=" .. tostring(av):sub(1, 120)
				end
			end
			if depth < 8 then scan(c, depth + 1) end
		end
	end
	scan(data, 0)
	log("heaven hits:", #hits)
	for i = 1, math.min(#hits, 20) do log("  ", hits[i]) end
	-- look at Rods-related folders anywhere in data by name
	local names = {}
	local function scan2(inst, depth)
		for _, c in ipairs(inst:GetChildren()) do
			local n = c.Name:lower()
			if n:find("rod") or n:find("equip") or n:find("inventory") or n:find("owned") then
				names[#names + 1] = c:GetFullName():sub(#data:GetFullName() + 2) .. "(" .. c.ClassName .. ")"
				if #names > 30 then return end
			end
			if depth < 4 then scan2(c, depth + 1) end
		end
	end
	scan2(data, 0)
	log("rod/equip-named nodes:", #names, table.concat(names, " | "):sub(1, 500))
	-- DataController keys
	local dc = require(rs.client.legacyControllers.DataController)
	local keys = {}
	for k, v in pairs(dc) do keys[#keys + 1] = tostring(k) .. ":" .. type(v) end
	log("DataController keys:", table.concat(keys, ", "):sub(1, 600))
	-- check library rod entry structure
	local lib = require(rs.shared.modules.library)
	local rod = lib.rods["Heaven's Rod"]
	local fields = {}
	for k, v in pairs(rod) do
		if type(v) ~= "table" and type(v) ~= "function" then fields[#fields + 1] = tostring(k) .. "=" .. tostring(v) elseif type(v) == "table" then fields[#fields + 1] = tostring(k) .. "={table}" end
	end
	log("rod fields:", table.concat(fields, " | "):sub(1, 700))
	-- check if notification/chat mentioned rod
	local pg = lp:FindFirstChild("PlayerGui")
	for _, g in ipairs(pg:GetChildren()) do
		if g.Name:lower():find("notif") or g.Name:lower():find("toast") then
			log("gui", g.Name)
		end
	end
	-- Backpack and Character tool names
	local function tools(c)
		local t = {}
		if c then for _, k in ipairs(c:GetChildren()) do if k:IsA("Tool") and (k.Name:lower():find("rod") or k.Name:lower():find("heaven")) then t[#t + 1] = k.Name end end end
		return table.concat(t, ",")
	end
	log("rods in backpack:", tools(lp:FindFirstChild("Backpack")), "| equipped:", tools(lp.Character))
	-- maybe a "Rod" folder inside Character? list first-level non-part objects in Backpack
	local bpMisc = {}
	local bp = lp:FindFirstChild("Backpack")
	if bp then
		for _, k in ipairs(bp:GetChildren()) do
			if not k:IsA("Tool") then bpMisc[#bpMisc + 1] = k.Name .. "(" .. k.ClassName .. ")" end
		end
	end
	log("backpack non-tools:", table.concat(bpMisc, ", "))
end)
log("done ok=", okAll, tostring(errAll))
