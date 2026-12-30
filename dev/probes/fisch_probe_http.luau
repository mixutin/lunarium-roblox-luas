local ok, err = pcall(function()
	local base = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/fisch.lua?x=" .. tostring(math.random(1000000000))
	local src = game:HttpGet(base)
	print("[http] len=", #src, "hasBench=", src:find("OpenForgottenFangBench", 1, true) ~= nil, "hasSelect=", src:find("Window:SelectTab(1)", 1, true) ~= nil)
	local hub = game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua?x=" .. tostring(math.random(1000000000)))
	print("[http] hubLen=", #hub, "hasFischPath=", hub:find("/games/fisch.lua", 1, true) ~= nil)
end)
if not ok then print("[http] error", err) end
