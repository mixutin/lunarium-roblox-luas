local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kaf]", table.concat(parts, " "))
end
local api = getgenv().LunariumSpace
if not api then log("no api") return end
if getgenv().__kafRunning then log("busy") return end
getgenv().__kafRunning = true
task.spawn(function()
	local LP = game:GetService("Players").LocalPlayer
	local function posStr()
		local char = LP.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		return hrp and string.format("%.0f,%.0f,%.0f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil"
	end
	api.Config.afkTrainSeconds = 10
	api.Config.afkCatchSeconds = 12
	api.StartAFK()
	local t0 = os.clock()
	for i = 1, 8 do
		task.wait(4)
		log(string.format("t=%.0f phase=%s cycles=%d on=%s lvl=%s catches=%d taps=%d pos=%s status=%s | %s", os.clock() - t0, tostring(api.AFK.phase), api.AFK.cycles or 0, tostring(LP:GetAttribute("OnTreadmill")), tostring(LP:GetAttribute("ThrowLevel")), api.FarmStats.catches, api.AFK.trainTaps or 0, posStr(), tostring(api.AFK.status), tostring(api.AFK.detail)))
	end
	api.StopAFK()
	task.wait(1.5)
	log("after stop: running=", tostring(api.AFK.running), "onTreadmill=", tostring(LP:GetAttribute("OnTreadmill")), "toggle=", tostring(api.Elements.afkLoopEnabled and api.Elements.afkLoopEnabled.el.Value), "pos=", posStr())
	getgenv().__kafRunning = nil
end)
