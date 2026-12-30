local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[tbt]", table.concat(parts, " "))
end
local api = getgenv().LunariumSpace
local win = api and api.Window
if not win then log("no window") return end
local ui = win.UIElements
local topTabs = ui.Main.Main:FindFirstChild("TopTabs")
local function state(tag)
	local cur = win.CurrentTab
	local sel = {}
	if win.TabModule then
		for i, t in pairs(win.TabModule.Tabs) do
			if t.Selected then sel[#sel + 1] = i .. ":" .. tostring(t.Title) end
		end
	end
	local vis = {}
	if win.TabModule then
		for i, c in pairs(win.TabModule.Containers) do
			if c.Visible then vis[#vis + 1] = i end
		end
	end
	log(tag, "CurrentTab=", tostring(cur), "selected=", table.concat(sel, ","), "visibleContainers=", table.concat(vis, ","), "canvasX=", topTabs and tostring(topTabs.CanvasPosition.X) or "?")
end
state("initial")
win:SelectTab(1)
task.wait(0.4)
state("afterSelect1")
win:SelectTab(8)
task.wait(0.4)
state("afterSelect8")
win:SelectTab(9)
task.wait(0.4)
state("afterSelect9")
local arrows = ui.Main.Main:FindFirstChild("TabScrollArrows")
if arrows then
	local right = arrows:FindFirstChild("ScrollRight")
	local left = arrows:FindFirstChild("ScrollLeft")
	log("arrows found right=", tostring(right), "left=", tostring(left))
	if right and type(firesignal) == "function" then
		pcall(firesignal, right.Activated)
		task.wait(0.3)
		state("afterRightClick")
		pcall(firesignal, right.Activated)
		task.wait(0.3)
		state("afterRightClick2")
		if left then pcall(firesignal, left.Activated) task.wait(0.3) state("afterLeftClick") end
	end
end
-- inspect Rods section texts
local rods = win.TabModule.Tabs[8]
if rods then
	log("Rods tab UI elements keys:", (function() local t = {} for k in pairs(rods.Elements or {}) do t[#t + 1] = tostring(k) end table.sort(t) return table.concat(t, ","):sub(1, 300) end)())
end
local nuke = win.TabModule.Tabs[9]
if nuke then
	log("Nuke tab UI elements keys:", (function() local t = {} for k in pairs(nuke.Elements or {}) do t[#t + 1] = tostring(k) end table.sort(t) return table.concat(t, ","):sub(1, 200) end)())
end
