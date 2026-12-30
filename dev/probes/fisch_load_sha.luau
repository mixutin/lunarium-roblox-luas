local url = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/4454fba8030bd13afb0f8065de2f5df7d760cb42/games/fisch.lua?x=" .. tostring(os.time())
local okH, src = pcall(function() return game:HttpGet(url) end)
print("[ld] http ok=", okH, "len=", okH and #src or 0, "hasBench=", okH and src:find("OpenForgottenFangBench", 1, true) ~= nil)
if not okH or type(src) ~= "string" then return end
local fn, err = loadstring(src)
if not fn then print("[ld] compile err", err) return end
local ok, e = pcall(fn)
print("[ld] run ok=", ok, "err=", tostring(e), "ver=", tostring(getgenv().LunariumSpace and getgenv().LunariumSpace.Version), "bench=", type(getgenv().LunariumSpace and getgenv().LunariumSpace.OpenForgottenFangBench))
