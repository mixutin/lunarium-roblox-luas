local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fnow]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
log("place", game.PlaceId, "job", game.JobId, "user", LP.Name, "ping", string.format("%.0fms", LP:GetNetworkPing() * 2000))
local ok, src = pcall(function() return game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua?v=" .. os.time()) end)
log("raw hub fetch", ok, type(src) == "string" and #src or tostring(src))
if ok and type(src) == "string" then
	log("hub version line:", (src:match('local HUB_VERSION = "([^"]+)"') or "?"))
end
local api = getgenv().LunariumSpace or getgenv().LunariumFisch
if api then log("fisch api loaded, version", tostring(api.Version)) else log("no fisch api in genv yet") end
