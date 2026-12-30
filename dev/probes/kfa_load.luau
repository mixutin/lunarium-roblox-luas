local url = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/games/knifeforanimals.lua?v=" .. tostring(os.time())
local ok, err = pcall(function()
	local src = game:HttpGet(url)
	print("[kl] fetched", #src, "hasBenchish", src:find("pickBestTarget", 1, true) ~= nil)
	local fn, cerr = loadstring(src)
	if not fn then
		error("compile: " .. tostring(cerr))
	end
	fn()
end)
print("[kl] run ok=", ok, "err=", tostring(err))
local api = getgenv().LunariumSpace
print("[kl] api=", tostring(api ~= nil), "version=", tostring(api and api.Version))
