local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pz4]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local ws = workspace

local function deepString(v, depth)
	if type(v) ~= "table" then
		return tostring(v)
	end
	if depth <= 0 then
		local n = 0
		for _ in pairs(v) do
			n += 1
		end
		return "{...(" .. n .. ")}"
	end
	local parts = {}
	for k, vv in pairs(v) do
		if type(k) == "number" then
			parts[#parts + 1] = deepString(vv, depth - 1)
		else
			parts[#parts + 1] = tostring(k) .. "=" .. deepString(vv, depth - 1)
		end
		if #parts > 40 then
			break
		end
	end
	return "{" .. table.concat(parts, ", ") .. "}"
end

local lib = require(rs.shared.modules.library)
local zones = lib.zones
log("zones type", type(zones))
local n = 0
for k, v in pairs(zones) do
	n += 1
	if n <= 6 then
		log("zone entry key=" .. tostring(k) .. " => " .. deepString(v, 3))
	end
end
log("zone entry count", n)

local locs = lib.locations
log("locations type", type(locs), "count", (function()
	local c = 0
	for _ in pairs(locs) do
		c += 1
	end
	return c
end)())
local c = 0
for k, v in pairs(locs) do
	c += 1
	if c <= 4 then
		log("loc key=" .. tostring(k) .. " => " .. deepString(v, 2))
	end
end

local ft = ws:FindFirstChild("FastTravels")
if ft then
	log("FastTravels children", #ft:GetChildren())
	for _, ch in ipairs(ft:GetChildren()) do
		local a = {}
		for k, v in pairs(ch:GetAttributes()) do
			a[#a + 1] = k .. "=" .. tostring(v)
		end
		local desc = ""
		for _, d in ipairs(ch:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				desc ..= " prompt[" .. d.ActionText .. "|" .. d.ObjectText .. "]"
			elseif d:IsA("TextLabel") and d.Text ~= "" then
				desc ..= " label[" .. d.Text .. "]"
			end
		end
		log("  ft", ch.Name, ch.ClassName, "attrs:", table.concat(a, ","), desc)
	end
end
log("done4")
