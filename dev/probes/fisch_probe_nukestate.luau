local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[nks]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local pg = LP:FindFirstChild("PlayerGui")
local ng = pg and pg:FindFirstChild("NukeMinigame")
if not ng then log("no NukeMinigame") return end
local center = ng:FindFirstChild("Center")
local marker = center and center:FindFirstChild("Marker")
local pointer = marker and marker:FindFirstChild("Pointer")
local timer = ng:FindFirstChild("Timer")
local timerLabel = timer and timer:FindFirstChild("Label")
local function st(tag)
	log(tag,
		"gui.Enabled=" .. tostring(ng.Enabled), "gui.Visible=" .. tostring(ng.Visible),
		"timer.Visible=" .. tostring(timer and timer.Visible),
		"timerLabel=" .. tostring(timerLabel and timerLabel.Text),
		"marker.Rot=" .. tostring(marker and marker.Rotation),
		"pointer.Rot=" .. tostring(pointer and pointer.Rotation),
		"second=" .. tostring(center and center:FindFirstChild("SecondTimer") and center.SecondTimer.Text),
		"second.Vis=" .. tostring(center and center:FindFirstChild("SecondTimer") and center.SecondTimer.Visible),
		"finished.Vis=" .. tostring(center and center:FindFirstChild("Finished") and center.Finished.Visible)
	)
end
st("now")
log("NukeMinigame parent:", ng.Parent and ng.Parent:GetFullName(), "Enabled attr:", tostring(ng:GetAttribute("Enabled")))
log("center attrs:", (function() local t = {} for k, v in pairs(center:GetAttributes()) do t[#t + 1] = tostring(k) .. "=" .. tostring(v) end return table.concat(t, ",") end)())
-- watch for 20s if it changes
if getgenv().__nksConn then pcall(getgenv().__nksConn) end
local conns = {}
local last = ""
local function watch()
	local now = tostring(ng.Enabled) .. "|" .. tostring(timer and timer.Visible) .. "|" .. tostring(pointer and pointer.Rotation) .. "|" .. tostring(marker and marker.Rotation) .. "|" .. tostring(center and center.SecondTimer and center.SecondTimer.Text)
	if now ~= last then last = now st("chg") end
end
for _, d in ipairs({ ng, timer, center, center.SecondTimer, center.Finished, center.Marker, center.Marker.Pointer }) do
	if d then conns[#conns + 1] = d:GetPropertyChangedSignal("Visible"):Connect(watch) end
end
conns[#conns + 1] = ng:GetPropertyChangedSignal("Enabled"):Connect(watch)
conns[#conns + 1] = pointer:GetPropertyChangedSignal("Rotation"):Connect(function() watch() end)
conns[#conns + 1] = marker:GetPropertyChangedSignal("Rotation"):Connect(function() watch() end)
conns[#conns + 1] = center.SecondTimer:GetPropertyChangedSignal("Text"):Connect(watch)
getgenv().__nksConn = function()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	log("watch stopped")
end
task.delay(25, function() if getgenv().__nksConn then getgenv().__nksConn() end end)
log("watching 25s")
