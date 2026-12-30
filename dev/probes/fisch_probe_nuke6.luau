local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[nk6]", table.concat(parts, " "))
end
local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
local ng = pg and pg:FindFirstChild("NukeMinigame")
log("NukeMinigame:", tostring(ng))
if not ng then return end
local center = ng:FindFirstChild("Center")
local marker = center and center:FindFirstChild("Marker")
local pointer = marker and marker:FindFirstChild("Pointer")
local timer = ng:FindFirstChild("Timer")
local function st(tag)
	log(tag, "enabled=" .. tostring(ng.Enabled),
		"timerVis=" .. tostring(timer and timer.Visible),
		"label=" .. tostring(timer and timer:FindFirstChild("Label") and timer.Label.Text),
		"markerRot=" .. tostring(marker and marker.Rotation),
		"pointerRot=" .. tostring(pointer and pointer.Rotation),
		"secondVis=" .. tostring(center and center:FindFirstChild("SecondTimer") and center.SecondTimer.Visible),
		"second=" .. tostring(center and center:FindFirstChild("SecondTimer") and center.SecondTimer.Text),
		"finishedVis=" .. tostring(center and center:FindFirstChild("Finished") and center.Finished.Visible))
end
st("now")
local last = ""
local conns = {}
local function watch()
	local s = tostring(ng.Enabled) .. "|" .. tostring(timer.Visible) .. "|" .. tostring(marker.Rotation) .. "|" .. tostring(pointer.Rotation) .. "|" .. tostring(center.SecondTimer.Text) .. "|" .. tostring(center.Finished.Visible)
	if s ~= last then last = s st("chg") end
end
local watchList = { { ng, "Enabled" }, { timer, "Visible" }, { center.SecondTimer, "Visible" }, { center.SecondTimer, "Text" }, { center.Finished, "Visible" }, { center.Finished, "Text" }, { marker, "Rotation" }, { pointer, "Rotation" }, { timer:FindFirstChild("Label"), "Text" }, { center:FindFirstChild("Left"), "Visible" }, { center:FindFirstChild("Right"), "Visible" } }
for _, w in ipairs(watchList) do
	if w[1] then conns[#conns + 1] = w[1]:GetPropertyChangedSignal(w[2]):Connect(watch) end
end
getgenv().__nk6Stop = function()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	getgenv().__nk6Stop = nil
	log("watch stopped")
end
task.delay(40, function() if getgenv().__nk6Stop then getgenv().__nk6Stop() end end)
log("watching 40s")
