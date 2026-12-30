local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[ox2]", table.concat(parts, " "))
end
local function tree(inst, depth, maxDepth, prefix)
	if depth > maxDepth then return end
	for _, c in ipairs(inst:GetChildren()) do
		local extra = ""
		if c:IsA("TextLabel") then extra = " text=" .. tostring(c.Text):sub(1, 40) end
		if c:IsA("Frame") or c:IsA("ImageLabel") then
			if c.Name:lower():find("fill") or c.Name:lower():find("bar") or c.Name:lower():find("progress") then
				extra = " size=" .. tostring(c.Size)
			end
		end
		log(prefix .. c.Name .. "[" .. c.ClassName .. "]" .. extra)
		tree(c, depth + 1, maxDepth, prefix .. "  ")
	end
end
local okAll, errAll = pcall(function()
	local lp = game.Players.LocalPlayer
	local pg = lp:FindFirstChild("PlayerGui")
	local g = pg:FindFirstChild("LowOxygen")
	if g then
		log("LowOxygen tree:")
		tree(g, 0, 2, "  ")
	end
	-- refill station model contents
	local ws = workspace
	local inter = ws.world and ws.world.interactables
	if inter then
		for _, c in ipairs(inter:GetChildren()) do
			if c.Name == "Refill Station" then
				local list = {}
				for _, d in ipairs(c:GetDescendants()) do
					if #list < 30 then
						list[#list + 1] = d:GetFullName():sub(#c:GetFullName() + 2) .. "[" .. d.ClassName .. "]" .. (d:IsA("ProximityPrompt") and (" obj=" .. tostring(d.ObjectText) .. " act=" .. tostring(d.ActionText)) or "")
					end
				end
				log("Refill Station contents:", table.concat(list, " | "))
				local a = {}
				for k, v in pairs(c:GetAttributes()) do a[#a + 1] = tostring(k) .. "=" .. tostring(v) end
				log("Refill Station attrs:", table.concat(a, ","))
				break
			end
		end
	end
	-- search bytecode for Refill / Oxygen hints in client
	local rs = game.ReplicatedStorage
	local needles = { "Refill Station", "RefillStation", "Refill", "OxygenTank", "LowOxygen", "Oxygen" }
	local hits = {}
	for _, root in ipairs({ rs:FindFirstChild("client"), rs:FindFirstChild("shared"), lp:FindFirstChild("PlayerScripts") }) do
		if root then
			for _, d in ipairs(root:GetDescendants()) do
				if d:IsA("LuaSourceContainer") then
					local ok, bc = pcall(getscriptbytecode, d)
					if ok and type(bc) == "string" then
						for _, n in ipairs(needles) do
							if string.find(bc, n, 1, true) then
								hits[d] = (hits[d] or "") .. n .. ","
							end
						end
					end
				end
			end
		end
	end
	for d, n in pairs(hits) do
		log("HIT", d:GetFullName(), "->", n)
	end
	-- character attributes related to oxygen
	local char = lp.Character
	if char then
		local a = {}
		for k, v in pairs(char:GetAttributes()) do
			local lk = tostring(k):lower()
			if lk:find("oxy") or lk:find("tank") or lk:find("temp") or lk:find("cold") or lk:find("heat") or lk:find("frost") or lk:find("warm") then
				a[#a + 1] = tostring(k) .. "=" .. tostring(v)
			end
		end
		log("char oxygen/temp attrs:", table.concat(a, ","))
	end
end)
log("done ok=", okAll, tostring(errAll))
