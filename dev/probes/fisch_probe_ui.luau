local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[ui]", table.concat(parts, " "))
end
local api = getgenv().LunariumSpace
if not api then log("no api") return end
log("api keys:", (function() local t = {} for k in pairs(api) do t[#t + 1] = tostring(k) end table.sort(t) return table.concat(t, ", "):sub(1, 400) end)())
local win = api.Window or api.window
log("window:", tostring(win), type(win))
if type(win) ~= "table" then return end
local ui = win.UIElements
if type(ui) ~= "table" then log("no UIElements") return end
local keys = {}
for k, v in pairs(ui) do keys[#keys + 1] = tostring(k) .. ":" .. type(v) end
table.sort(keys)
log("UIElements:", table.concat(keys, ", "):sub(1, 700))
for _, k in ipairs({ "SideBarContainer", "SideBar", "MainBar", "Main", "Topbar", "SearchBar" }) do
	local o = ui[k]
	if o then
		local extra = ""
		if typeof(o) == "Instance" then
			extra = string.format(" class=%s size=%s pos=%s visible=%s children=%d", o.ClassName, tostring(o.Size), tostring(o.Position), tostring(o.Visible), #o:GetChildren())
		end
		log("UI." .. k .. ":", type(o), extra)
		if typeof(o) == "Instance" then
			local kids = {}
			for _, c in ipairs(o:GetChildren()) do kids[#kids + 1] = c.Name .. "[" .. c.ClassName:sub(1, 8) .. "]" end
			log("   kids:", table.concat(kids, ", "):sub(1, 300))
		end
	end
end
-- tabs
if win.TabModule then
	local tm = win.TabModule
	log("TabModule keys:", (function() local t = {} for k in pairs(tm) do t[#t + 1] = tostring(k) end table.sort(t) return table.concat(t, ", "):sub(1, 300) end)())
	if type(tm.Tabs) == "table" then
		local n = 0
		for idx, tab in pairs(tm.Tabs) do
			n += 1
			if n <= 3 then
				local m = tab.UIElements and tab.UIElements.Main
				log("tab", idx, tostring(tab.Title), "Main=", tostring(m and m.ClassName), m and ("size=" .. tostring(m.Size) .. " pos=" .. tostring(m.Position)) or "")
			end
		end
		log("tabs count:", n)
	end
end
