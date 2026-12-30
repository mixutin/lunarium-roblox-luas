local rs = game:GetService("ReplicatedStorage")
local m = rs.packages.Signal
local ok, src = pcall(decompile, m)
print("[fsig]", ok, type(src), ok and #src or tostring(src))
if ok and type(src) == "string" then
	local ok2, err = pcall(writefile, "fisch_ref/Signal.lua", src)
	print("[fsig] write", tostring(ok2), tostring(err))
end
