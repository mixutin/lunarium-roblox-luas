local api = getgenv().LunariumSpace
if api and api.Unload then
	local ok, err = pcall(api.Unload)
	print("[ul] unload ok=", ok, tostring(err))
else
	print("[ul] no api")
end
