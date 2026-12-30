local ok, err = pcall(function()
	local src = game:HttpGet("https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/hub.lua?v=" .. os.time())
	local fn, cerr = loadstring(src)
	if not fn then
		error("compile: " .. tostring(cerr))
	end
	fn()
end)
print("[fl] hub run ok=", ok, "err=", tostring(err))
local api = getgenv().LunariumSpace
print("[fl] api=", tostring(api ~= nil), "version=", tostring(api and api.Version))
