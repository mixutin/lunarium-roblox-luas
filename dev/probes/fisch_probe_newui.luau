local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[ui2]", table.concat(parts, " "))
end
local api = getgenv().LunariumSpace
log("api version=", api and api.Version)
if not api then return end
log("cfg nukeAutoBalance=", tostring(api.Config.nukeAutoBalance), "fangAutoEnabled=", tostring(api.Config.fangAutoEnabled), "fishEnabled=", tostring(api.Config.fishEnabled))
log("fish.running=", tostring(api.Fish.running), "fang.running=", tostring(api.Fang.running), "nuke.active=", tostring(api.Nuke.active), "nuke.status=", tostring(api.Nuke.status))
log("elements nuke:", tostring(api.Elements.nukeAutoBalance and api.Elements.nukeAutoBalance.el.Value), "fang:", tostring(api.Elements.fangAutoEnabled and api.Elements.fangAutoEnabled.el.Value))
local win = api.Window
local ui = win and win.UIElements
if not ui then log("no ui") return end
log("Main.Size=", tostring(ui.Main.Size), "MainBar.Size=", tostring(ui.MainBar.Size), "MainBar.Pos=", tostring(ui.MainBar.Position))
log("SideBarContainer.Visible=", tostring(ui.SideBarContainer.Visible))
local mainFrame = ui.Main.Main
local topTabs = mainFrame:FindFirstChild("TopTabs")
log("TopTabs:", tostring(topTabs), topTabs and topTabs.ClassName or "")
if topTabs then
	log("TopTabs Size=", tostring(topTabs.Size), "Pos=", tostring(topTabs.Position), "scrollDir=", tostring(topTabs.ScrollingDirection), "absWin=", tostring(topTabs.AbsoluteWindowSize), "absCanvas=", tostring(topTabs.AbsoluteCanvasSize), "canvasPos=", tostring(topTabs.CanvasPosition), "autoCanvas=", tostring(topTabs.AutomaticCanvasSize))
	local frame = topTabs:FindFirstChild("Frame")
	if frame then
		local list = frame:FindFirstChildOfClass("UIListLayout")
		log("frame Size=", tostring(frame.Size), "AbsSize=", tostring(frame.AbsoluteSize), "Auto=", tostring(frame.AutomaticSize), "list dir=", list and tostring(list.FillDirection) or "?")
		local n = 0
		for _, c in ipairs(frame:GetChildren()) do
			if c:IsA("GuiObject") then
				n += 1
				local lbl = c:FindFirstChild("Frame") and c.Frame:FindFirstChildOfClass("TextLabel")
				if n <= 14 then
					log(string.format("  tab %d %q posX=%.0f size=%.0fx%.0f layout=%s", n, lbl and lbl.Text or c.Name, c.AbsolutePosition.X, c.AbsoluteSize.X, c.AbsoluteSize.Y, tostring(c.LayoutOrder)))
				end
			end
		end
		log("tab buttons:", n)
	end
end
local arrows = mainFrame:FindFirstChild("TabScrollArrows")
log("arrows:", tostring(arrows), arrows and ("children=" .. #arrows:GetChildren()) or "")
local tabs = win.TabModule and win.TabModule.Tabs
if tabs then
	local cur = win.CurrentTab
	log("CurrentTab=", tostring(cur), "TotalTabs=", tostring(win.TabModule.TabCount))
	for i, t in pairs(tabs) do
		if i <= 12 then log("  tabmod", i, tostring(t.Title), "selected=" .. tostring(t.Selected)) end
	end
end
