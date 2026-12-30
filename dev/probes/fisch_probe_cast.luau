local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fcast]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local lp = game.Players.LocalPlayer
local char = lp.Character
local tool = char and char:FindFirstChildOfClass("Tool")
if not tool then
	log("no tool equipped")
	return
end
log("tool", tool.Name)
local values = tool:FindFirstChild("values")
local state = values and values:FindFirstChild("state")
local casted = values and values:FindFirstChild("casted")
local bite = values and values:FindFirstChild("bite")
local lure = values and values:FindFirstChild("lure")
local timeV = values and values:FindFirstChild("time")
local bobberzone = values and values:FindFirstChild("bobberzone")
local powerV = values and values:FindFirstChild("power")

local function snap()
	return string.format("state=%s casted=%s bite=%s lure=%s time=%s zone=%s power=%s",
		tostring(state and state.Value), tostring(casted and casted.Value), tostring(bite and bite.Value),
		tostring(lure and lure.Value), tostring(timeV and timeV.Value), tostring(bobberzone and bobberzone.Value),
		tostring(powerV and powerV.Value))
end

log("before", snap())

local castRF = rs.packages.Net:FindFirstChild("RF/FishingRod/Cast")
log("castRF", castRF and castRF.ClassName)
if not castRF then
	return
end

local t0 = os.clock()
local ok, err = pcall(function()
	local res = castRF:InvokeServer(95, true)
	log("cast result", tostring(res), "t=" .. string.format("%.2f", os.clock() - t0))
end)
if not ok then
	log("cast error", tostring(err))
end

local last = snap()
local lastState = state and state.Value
local start = os.clock()
while os.clock() - start < 30 do
	local s = snap()
	if s ~= last then
		log(string.format("t=%.2f", os.clock() - start), s)
		last = s
	end
	if state and state.Value ~= lastState then
		lastState = state.Value
	end
	task.wait(0.05)
end
log("done", snap())

-- bobber presence
local bobber = tool:FindFirstChild("bobber")
log("bobber", bobber and bobber.ClassName, bobber and bobber.Parent and bobber.Parent.Name)
local wb = workspace:FindFirstChild("bobber")
log("ws bobber", wb and wb.ClassName)
