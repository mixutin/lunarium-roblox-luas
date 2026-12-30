local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[grab]", table.concat(parts, " "))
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

local tnt = findTnt()
log("before:", aqSnapshot())
if not tnt then
	log("no tnt in workspace")
	return
end
local prompt = tnt:FindFirstChild("ProximityPrompt")
local pos = tnt:GetPivot().Position
log("tnt pos", tostring(pos), "prompt enabled", tostring(prompt and prompt.Enabled))

local char = lp.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not (char and hrp and hum and hum.Health > 0) then
	log("no character")
	return
end
-- choose a spot inside the vault near the TNT (slightly toward door side)
local targetPos = Vector3.new(pos.X + 6, pos.Y + 4, pos.Z + 2)
char:PivotTo(CFrame.new(targetPos))
task.wait(0.5)
hrp = char:FindFirstChild("HumanoidRootPart")
log("after tp pos", hrp and tostring(hrp.Position) or "nil", "dist to tnt", hrp and string.format("%.1f", (hrp.Position - pos).Magnitude) or "?")
log("prompt parent still tnt?", tostring(prompt.Parent ~= nil))
local ok, err = pcall(fireproximityprompt, prompt)
log("fireproximityprompt ok=", ok, tostring(err))
task.wait(0.5)
log("after 0.5s: tnt still?", tostring(findTnt() ~= nil), "aq:", aqSnapshot())
task.wait(1.2)
log("after 1.7s: tnt still?", tostring(findTnt() ~= nil), "aq:", aqSnapshot())
-- check backpack / character tools
local names = {}
for _, c in ipairs(lp.Backpack:GetChildren()) do
	names[#names + 1] = c.Name .. "(" .. c.ClassName .. ")"
end
log("backpack:", #names, table.concat(names, ", "))
if char then
	local eq = {}
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("Tool") then
			eq[#eq + 1] = c.Name
		end
	end
	log("equipped:", table.concat(eq, ", "))
end
log("done")
