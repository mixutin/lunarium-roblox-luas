local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf3]", table.concat(parts, " "))
end
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
local attrs = {}
for k, v in pairs(LP:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
table.sort(attrs)
log("LP attrs(" .. #attrs .. "): " .. table.concat(attrs, ", "):sub(1, 1500))
local pg = LP:FindFirstChild("PlayerGui")
local guis = {}
for _, c in ipairs(pg:GetChildren()) do
	local mark = ""
	if c:IsA("ScreenGui") then mark = c.Enabled and " [on]" or " [off]" end
	guis[#guis + 1] = c.Name .. "(" .. c.ClassName:sub(1, 6) .. ")" .. mark
end
table.sort(guis)
log("PlayerGui(" .. #guis .. "): " .. table.concat(guis, ", "):sub(1, 1400))
local rem = RS:FindFirstChild("Remotes")
if rem then
	local t = {}
	for _, c in ipairs(rem:GetChildren()) do
		local cls = c.ClassName == "RemoteEvent" and "RE" or (c.ClassName == "RemoteFunction" and "RF" or (c.ClassName == "UnreliableRemoteEvent" and "URE" or c.ClassName))
		t[#t + 1] = c.Name .. ":" .. cls
	end
	log("Remotes(" .. #t .. "): " .. table.concat(t, " | "):sub(1, 1700))
end
local lib = require(RS.Shared.Game.Data)
log("Data type=", type(lib))
if type(lib) == "table" then
	local keys = {}
	for k, v in pairs(lib) do
		keys[#keys + 1] = tostring(k) .. ":" .. type(v):sub(1, 5) .. (type(v) == "table" and ("(" .. #v .. ")") or "")
	end
	table.sort(keys)
	log("Data keys(" .. #keys .. "): " .. table.concat(keys, ", "):sub(1, 1200))
end
local cc = require(RS.Shared.Game.ContentConfig)
log("ContentConfig type=", type(cc))
if type(cc) == "table" then
	local keys = {}
	for k, v in pairs(cc) do keys[#keys + 1] = tostring(k) .. ":" .. type(v) end
	table.sort(keys)
	log("ContentConfig keys: " .. table.concat(keys, ", "):sub(1, 800))
end
