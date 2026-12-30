local genv = (type(getgenv) == "function" and getgenv()) or _G
local api = genv.LunariumAutoFish
if type(api) == "table" and type(api.Unload) == "function" then
	pcall(api.Unload)
	print("[lunarium-fish] stopped")
else
	print("[lunarium-fish] not running")
end
pcall(function()
	local pg = game.Players.LocalPlayer:FindFirstChild("PlayerGui")
	local hud = pg and pg:FindFirstChild("LunariumFishHUD")
	if hud then
		hud:Destroy()
	end
end)
