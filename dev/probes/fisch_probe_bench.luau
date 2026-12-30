local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[bnc]", table.concat(parts, " "))
end
local api = getgenv().LunariumSpace
if not api then log("no api") return end
if getgenv().__bncRunning then log("busy") return end
getgenv().__bncRunning = true
task.spawn(function()
	log("CurrentTab=", tostring(api.Window.CurrentTab), "benchType=", type(api.OpenForgottenFangBench))
	api.RefreshForgottenFang()
	task.wait(0.3)
	local f = api.Fang
	local c = f.counts or {}
	log(string.format("before: owned=%s fang=%s spine=%s lunar=%s coins=%s", tostring(f.owned), tostring(c.fang), tostring(c.spine), tostring(c.lunar), tostring(f.coins)))
	local ok, err = pcall(api.OpenForgottenFangBench)
	task.wait(3.0)
	log("bench call ok=", ok, "err=", tostring(err), "status=", tostring(f.status), "detail=", tostring(f.detail))
	local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
	local craft = pg and pg.hud and pg.hud.safezone and pg.hud.safezone.crafting
	log("crafting visible=", craft and tostring(craft.Visible))
	if craft then
		local prev = craft.preview
		log("title=", tostring(prev.itempreview.rodtitle.Text), "cost=", tostring(prev.Cost.Text), "locked=", tostring(prev.Craft.locked.Visible), "crafted=", tostring(prev.Craft.crafted.Visible))
		local mats = {}
		for _, ch in ipairs(prev.list:GetChildren()) do
			if ch:IsA("GuiObject") and ch.Name ~= "ItemTemplate" then
				local a = ch:FindFirstChild("amount")
				mats[#mats + 1] = ch.Name .. ":" .. (a and tostring(a.Text) or "?")
			end
		end
		log("mats=", table.concat(mats, ", "))
	end
	getgenv().__bncRunning = nil
end)
