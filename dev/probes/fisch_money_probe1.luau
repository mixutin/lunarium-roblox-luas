local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fmp]", table.concat(parts, " "))
end
local api = getgenv().LunariumSpace
if not api then log("no api") return end
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local okC, coins = pcall(function()
	local mod = require(RS.client.modules.legacyLocalPlayerData)
	local folder = mod.fetch()
	local c = folder:FindFirstChild("Stats"):FindFirstChild("coins")
	return c and c.Value
end)
log("coins", tostring(coins))
local char = LP.Character
local function listTools(container, tag)
	if not container then return end
	local names = {}
	for _, t in ipairs(container:GetChildren()) do
		if t:IsA("Tool") then local n = t.Name; if n:lower():find("totem") or n:lower():find("rod") then names[#names + 1] = n end end
	end
	table.sort(names)
	log(tag .. ":", table.concat(names, " | "))
end
listTools(LP:FindFirstChild("Backpack"), "backpack tools")
listTools(char, "char tools")
local pb = LP:FindFirstChild("PlayerGui") and LP.PlayerGui:FindFirstChild("Backpack") or LP:FindFirstChild("Backpack")
log("char pos", char and char:FindFirstChild("HumanoidRootPart") and string.format("%.0f,%.0f,%.0f", char.HumanoidRootPart.Position.X, char.HumanoidRootPart.Position.Y, char.HumanoidRootPart.Position.Z) or "?")
local wattr = {}
for k, v in pairs(workspace:GetAttributes()) do if type(v) ~= "table" then wattr[#wattr + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 30) end end
table.sort(wattr)
log("ws attrs:", table.concat(wattr, ", "):sub(1, 700))
log("api keys:", (function() local t = {} for k in pairs(api) do t[#t + 1] = tostring(k) end table.sort(t) return table.concat(t, ", ") end)():sub(1, 500))
-- start money farm living
local okS, errS = pcall(function() api.StartMoneyFarm("living") end)
log("StartMoneyFarm living ok=", okS, tostring(errS))
task.delay(14, function()
	local mf = api.MoneyFarm
	if mf then
		log(string.format("after 14s: running=%s method=%s status=%s earned=%s rate=%s sales=%s catches=%s", tostring(mf.running), tostring(mf.method), tostring(mf.status), tostring(mf.earned), tostring(mf.rateNow), tostring(mf.sales), tostring(mf.catches)))
	end
end)
