local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fg3]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local lib = require(RS.shared.modules.library)
for _, name in ipairs({ "Meg's Fang", "Meg's Spine", "Lunar Thread" }) do
	local e = lib.fish and lib.fish[name]
	log(name, "in fish lib:", type(e))
	if type(e) == "table" then
		local t = {}
		for kk, vv in pairs(e) do
			if type(vv) == "table" then
				local sub = {}
				for a, b in pairs(vv) do
					if type(b) ~= "table" and #sub < 8 then sub[#sub + 1] = tostring(a) .. "=" .. tostring(b):sub(1, 30) end
				end
				t[#t + 1] = tostring(kk) .. "={" .. table.concat(sub, ",") .. "}"
			else
				t[#t + 1] = tostring(kk) .. "=" .. tostring(vv):sub(1, 50)
			end
		end
		table.sort(t)
		log("  fields:", table.concat(t, ", "):sub(1, 700))
	end
end
-- also check other libs for these names
for _, sub in ipairs({ "items", "crabcages", "bait" }) do
	local c = RS.shared.modules.library:FindFirstChild(sub)
	if c then
		local ok, m = pcall(require, c)
		if ok and type(m) == "table" then
			local found = {}
			for _, name in ipairs({ "Meg's Fang", "Meg's Spine", "Lunar Thread" }) do
				local e = m[name] or (m.Items and m.Items[name])
				if e then found[#found + 1] = name .. ":" .. tostring(type(e) == "table" and (e.Hint or e.Description or e.Rarity) or e):sub(1, 80) end
			end
			if #found > 0 then log("lib." .. sub .. ":", table.concat(found, " | ")) end
		end
	end
end
local z = lib.zones
if type(z) == "table" then
	local hits = {}
	for k, v in pairs(z) do
		local ks = tostring(k):lower()
		if ks:find("meg") or ks:find("hunt") then hits[#hits + 1] = tostring(k) end
	end
	log("zones meg/hunt:", table.concat(hits, ", "):sub(1, 300))
end
