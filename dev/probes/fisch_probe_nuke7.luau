local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[nk7]", table.concat(parts, " "))
end
log("debug fns:", type(debug), type(getconstants), type(getupvalues), type(getprotos), type(getinfo), type(getconnections))
local RS = game:GetService("ReplicatedStorage")
local ok, mod = pcall(function() return require(RS.client.legacyControllers.Items.Nukes.NukeController) end)
log("module ok=", ok, type(mod))
if ok and type(mod) == "table" then
	local function dumpTable(name, t, depth)
		if type(t) ~= "table" or depth > 3 then log(name, "=", tostring(t):sub(1, 120)) return end
		local keys = {}
		for k, v in pairs(t) do keys[#keys + 1] = k end
		table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
		for _, k in ipairs(keys) do
			local v = t[k]
			if type(v) == "table" then
				log(string.rep(" ", depth) .. name .. "." .. tostring(k) .. " = {")
				dumpTable(name .. "." .. tostring(k), v, depth + 1)
			else
				log(string.rep(" ", depth) .. name .. "." .. tostring(k) .. " = " .. tostring(v):sub(1, 120))
			end
		end
	end
	dumpTable("StartMinigame", mod.StartMinigame, 0)
	for _, fnk in ipairs({ "Start", "StartMinigame" }) do
		local fn = mod[fnk]
		if type(fn) == "function" then
			log("== info " .. fnk .. " ==")
			if type(debug) == "table" and debug.getinfo then
				local okI, info = pcall(debug.getinfo, fn)
				if okI and type(info) == "table" then
					local ps = {}
					for k, v in pairs(info) do ps[#ps + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 50) end
					log("info:", table.concat(ps, ", "):sub(1, 500))
				else
					log("info err", tostring(info))
				end
			end
			if type(getconstants) == "function" then
				local okC, cs = pcall(getconstants, fn)
				if okC then
					local out = {}
					for i, v in ipairs(cs) do out[#out + 1] = i .. ":" .. tostring(v):sub(1, 60) end
					log("constants(" .. #cs .. "):", table.concat(out, ", "):sub(1, 1400))
				else
					log("getconstants err", tostring(cs))
				end
			end
			if type(getupvalues) == "function" then
				local okU, us = pcall(getupvalues, fn)
				if okU then
					local out = {}
					for i, v in ipairs(us) do out[#out + 1] = i .. ":" .. tostring(v):sub(1, 50) end
					log("upvalues(" .. #us .. "):", table.concat(out, ", "):sub(1, 900))
				else
					log("getupvalues err", tostring(us))
				end
			end
		end
	end
end
local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
local ng = pg and pg:FindFirstChild("NukeMinigame")
if ng then
	log("NukeMinigame enabled=", tostring(ng.Enabled))
	local function walk(inst, depth)
		if depth > 4 then return end
		for _, c in ipairs(inst:GetChildren()) do
			local extra = ""
			if c:IsA("GuiObject") then
				local rot = ""
				pcall(function() rot = " rot=" .. tostring(c.Rotation) end)
				extra = string.format(" vis=%s size=%s pos=%s%s", tostring(c.Visible), tostring(c.Size), tostring(c.Position), rot)
			end
			if c:IsA("TextLabel") then extra ..= " text=" .. string.format("%q", tostring(c.Text)) end
			if c:IsA("ImageLabel") or c:IsA("ImageButton") then extra ..= " img=" .. tostring(c.Image):sub(1, 60) end
			log(string.rep(" ", depth) .. c.Name .. " [" .. c.ClassName .. "]" .. extra)
			walk(c, depth + 1)
		end
	end
	walk(ng, 0)
end
