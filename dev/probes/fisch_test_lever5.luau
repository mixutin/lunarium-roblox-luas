local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[lv5]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local ws = workspace
local lp = game.Players.LocalPlayer
local lpd = require(rs.client.modules.legacyLocalPlayerData)

local function aqSnapshot()
	local data = lpd.fetch()
	local aq = data and data:FindFirstChild("AtlantisQuest")
	local out = {}
	if aq then
		for _, c in ipairs(aq:GetChildren()) do
			if c:IsA("ValueBase") then
				out[#out + 1] = c.Name .. "=" .. tostring(c.Value)
			end
		end
	end
	table.sort(out)
	return table.concat(out, ", ")
end

local function findTnt()
	for _, d in ipairs(ws:GetDescendants()) do
		if d:IsA("Model") and d.Name == "TNT" and d:FindFirstChild("ProximityPrompt") then
			return d
		end
	end
	return nil
end

local fs = ws.world.map:FindFirstChild("Forsaken Shores")
local actives = fs and fs:FindFirstChild("Actives")
log("before:", aqSnapshot())
log("door present:", tostring(actives and actives:FindFirstChild("DoorPart") ~= nil), "tnt:", tostring(findTnt()))

local levers = actives and actives:FindFirstChild("Levers")
local lv5 = levers and (levers:FindFirstChild("5") or levers:FindFirstChild("Lever 5"))
if not lv5 then
	-- fallback: list names
	local names = {}
	for _, c in ipairs(levers and levers:GetChildren() or {}) do
		names[#names + 1] = c.Name
	end
	log("lever 5 not found; names:", table.concat(names, ","))
	return
end
local prompt = lv5:FindFirstChildWhichIsA("ProximityPrompt", true)
log("lever5", lv5:GetFullName(), "prompt", tostring(prompt), "activated attr", tostring(lv5:GetAttribute("Activated")))

-- compute center of lever parts
local center, n = Vector3.zero, 0
for _, d in ipairs(lv5:GetDescendants()) do
	if d:IsA("BasePart") then
		center += d.Position
		n += 1
	end
end
center /= math.max(n, 1)
log("lever5 center", tostring(center))

local char = lp.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not (char and hrp and hum and hum.Health > 0) then
	log("no character")
	return
end
local targetPos = center + Vector3.new(0, 4.5, 4.5)
log("teleporting from", tostring(hrp.Position), "to", tostring(targetPos))
char:PivotTo(CFrame.new(targetPos))
task.wait(0.5)
hrp = char:FindFirstChild("HumanoidRootPart")
log("after tp pos", hrp and tostring(hrp.Position) or "nil", "dist to lever", hrp and string.format("%.1f", (hrp.Position - center).Magnitude) or "?")

local ok, err = pcall(fireproximityprompt, prompt)
log("fireproximityprompt ok=", ok, tostring(err))
task.wait(0.4)
log("after 0.4s: attr=", tostring(lv5:GetAttribute("Activated")), "aq:", aqSnapshot())
task.wait(1.2)
log("after 1.6s: attr=", tostring(lv5:GetAttribute("Activated")), "aq:", aqSnapshot())
log("door present:", tostring(actives and actives:FindFirstChild("DoorPart") ~= nil), "tnt:", tostring(findTnt()))
local tnt = findTnt()
if tnt then
	local tp = tnt:GetPivot()
	log("TNT at", tostring(tp.Position), "prompt enabled", tostring(tnt.ProximityPrompt.Enabled))
end
log("done")
