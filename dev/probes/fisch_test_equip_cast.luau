local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fec]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local lp = game.Players.LocalPlayer
local char = lp.Character
if not char then
	log("no char")
	return
end
local hum = char:FindFirstChildOfClass("Humanoid")

local function findRod()
	local tool = char:FindFirstChildOfClass("Tool")
	if tool and tool:FindFirstChild("values") then
		return tool
	end
	for _, c in ipairs(lp.Backpack:GetChildren()) do
		if c:IsA("Tool") and c:FindFirstChild("values") then
			return c
		end
	end
	return nil
end

local rod = findRod()
log("found rod", rod and rod.Name)
if rod and rod.Parent ~= char then
	hum:EquipTool(rod)
	task.wait(1.2)
end
local tool = char:FindFirstChildOfClass("Tool")
log("equipped now", tool and tool.Name, "is rod", tool and tool:FindFirstChild("values") ~= nil)
if not tool or not tool:FindFirstChild("values") then
	return
end
local values = tool:FindFirstChild("values")
local state = values:FindFirstChild("state")
log("state", state and state.Value, "lp BlockCast", tostring(lp:GetAttribute("BlockCast")), "char BlockCast", tostring(char:GetAttribute("BlockCast")))

local castRF = rs.packages.Net:FindFirstChild("RF/FishingRod/Cast")
local t0 = os.clock()
local ok, res = pcall(function()
	return castRF:InvokeServer(95, true)
end)
log("cast", tostring(ok), tostring(res), "t=" .. string.format("%.2f", os.clock() - t0))

local lastState = state.Value
local start = os.clock()
local doneAt = nil
while os.clock() - start < 32 do
	if state.Value ~= lastState then
		lastState = state.Value
		log(string.format("t=%.2f state=%s", os.clock() - start, tostring(lastState)))
		if lastState == 3 and doneAt == nil then
			doneAt = os.clock()
		end
	end
	if doneAt and os.clock() - doneAt > 1.5 then
		break
	end
	task.wait(0.04)
end
log("end state", state.Value, "char attrs ReelActive", tostring(char:GetAttribute("ReelActive")), "Reeling", tostring(char:GetAttribute("Reeling")))
