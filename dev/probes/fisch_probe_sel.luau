local api = getgenv().LunariumSpace
print("[sel] bench=", type(api.OpenForgottenFangBench), "cur=", tostring(api.Window.CurrentTab))
local ok, err = pcall(function() api.Window:SelectTab(1) end)
print("[sel] select ok=", ok, "err=", tostring(err), "cur=", tostring(api.Window.CurrentTab))
