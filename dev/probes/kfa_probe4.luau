local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf4]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local shared = RS:FindFirstChild("Shared")
local kids = {}
for _, c in ipairs(shared:GetChildren()) do kids[#kids + 1] = c.Name .. "[" .. c.ClassName:sub(1, 6) .. "]" end
table.sort(kids)
log("Shared children: " .. table.concat(kids, ", "):sub(1, 1000))
local cc = require(shared.Game.ContentConfig)
local function keysOf(t, maxN)
	local keys = {}
	for k in pairs(t) do keys[#keys + 1] = k end
	table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
	local out = {}
	for i = 1, math.min(#keys, maxN or 30) do out[#out + 1] = tostring(keys[i]) end
	return table.concat(out, ", ")
end
local function brief(v)
	if type(v) == "table" then return "{tbl " .. #v .. "}" end
	return tostring(v):sub(1, 40)
end
for _, key in ipairs({ "Animals", "Rarities", "Areas", "Shop", "Baits", "Catch", "Progression", "Fusion", "Hatching", "Mutations" }) do
	local t = cc[key]
	if type(t) == "table" then
		log("CC." .. key .. " keys(" .. (function() local n = 0 for _ in pairs(t) do n += 1 end return n end)() .. "): " .. keysOf(t, 30):sub(1, 500))
		-- print first child table fields
		for k, v in pairs(t) do
			if type(v) == "table" then
				local fields = {}
				for kk, vv in pairs(v) do fields[#fields + 1] = tostring(kk) .. "=" .. brief(vv) end
				table.sort(fields)
				log("  sample " .. tostring(k) .. ": " .. table.concat(fields, ", "):sub(1, 380))
				break
			end
		end
	else
		log("CC." .. key .. " = " .. tostring(t))
	end
end
