local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgl]", table.concat(parts, " "))
end
local api = getgenv().LunariumSpace
if not api then log("no api") return end
if getgenv().__fglRunning then log("busy") return end
getgenv().__fglRunning = true
task.spawn(function()
	log("CurrentTab=", tostring(api.Window.CurrentTab), "nukeAuto=", tostring(api.Config.nukeAutoBalance), "fangAutoToggle=", tostring(api.Elements.fangAutoEnabled.el.Value))
	local fang = api.Fang
	local fish = api.Fish
	local fishStats = api.FishStats
	local caught0 = fishStats.caught
	api.StartForgottenFang()
	task.wait(2.0)
	log(string.format("t=2 running=%s phase=%s status=%s detail=%s fishRunning=%s toggle=%s cfgFang=%s", tostring(fang.running), tostring(fang.phase), tostring(fang.status), tostring(fang.detail), tostring(fish.running), tostring(api.Elements.fangAutoEnabled.el.Value), tostring(api.Config.fangAutoEnabled)))
	for i = 1, 4 do
		task.wait(6)
		local c = fang.counts or {}
		log(string.format("t=%d running=%s phase=%s catches=%d fang=%s spine=%s lunar=%s fishRunning=%s status=%s | detail=%s", 2 + i * 6, tostring(fang.running), tostring(fang.phase), fishStats.caught - caught0, tostring(c.fang), tostring(c.spine), tostring(c.lunar), tostring(fish.running), tostring(fang.status), tostring(fang.detail)))
	end
	api.StopForgottenFang()
	task.wait(1.5)
	log(string.format("after stop: running=%s phase=%s status=%s fishRunning=%s toggle=%s cfgFang=%s preset=%s delay=%s", tostring(fang.running), tostring(fang.phase), tostring(fang.status), tostring(fish.running), tostring(api.Elements.fangAutoEnabled.el.Value), tostring(api.Config.fangAutoEnabled), tostring(api.Config.fishPreset), tostring(api.Config.fishCastDelay)))
	getgenv().__fglRunning = nil
end)
