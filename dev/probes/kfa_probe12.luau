local RS = game:GetService("ReplicatedStorage")
local data = require(RS.Shared.Game.Data).client
local ok, snap = pcall(data)
local lines = {}
local function ser(v, depth)
	if depth > 2 then return "..." end
	local tv = type(v)
	if tv == "table" then
		local parts = {}
		local n = 0
		for k, vv in pairs(v) do
			n += 1
			if n > 25 then parts[#parts + 1] = "..." break end
			parts[#parts + 1] = tostring(k) .. "=" .. ser(vv, depth + 1)
		end
		return "{" .. table.concat(parts, ", ") .. "}"
	end
	return tostring(v):sub(1, 80)
end
lines[#lines + 1] = "ok=" .. tostring(ok)
if ok and type(snap) == "table" then
	local keys = {}
	for k in pairs(snap) do keys[#keys + 1] = k end
	table.sort(keys)
	for _, k in ipairs(keys) do
		lines[#lines + 1] = tostring(k) .. " = " .. ser(snap[k], 0)
	end
end
writefile("kfa_snapshot.txt", table.concat(lines, "\n"))
print("[kf12] wrote snapshot lines=", #lines)
