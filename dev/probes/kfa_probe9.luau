local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf9]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local cc = require(RS.Shared.Game.ContentConfig)
for _, folderName in ipairs({ "EquippedPets", "HatchingEggs", "PetInventory", "EggInventory" }) do
	local f = LP:FindFirstChild(folderName)
	if f then
		local t = {}
		for _, c in ipairs(f:GetChildren()) do
			local attrs = {}
			for k, v in pairs(c:GetAttributes()) do attrs[#attrs + 1] = k .. "=" .. tostring(v):sub(1, 28) end
			table.sort(attrs)
			local val = c:IsA("StringValue") and ("=" .. c.Value) or ""
			t[#t + 1] = c.Name .. "[" .. c.ClassName:sub(1, 6) .. "]" .. val .. "{" .. table.concat(attrs, ","):sub(1, 200) .. "}"
		end
		log(folderName .. "(" .. #t .. "): " .. table.concat(t, " | "):sub(1, 800))
	end
end
local ok, data = pcall(function() return require(RS.Shared.Game.Data) end)
if ok and type(data) == "table" and type(data.client) == "table" then
	local c = data.client
	local okC, res = pcall(function() return c.coins() end)
	log("coins() ok=", okC, "type=", type(res), "value=", tostring(res), "tostring=", okC and tostring(res) or "")
	for _, name in ipairs({ "coins", "cash", "petInventory", "eggInventory", "equippedPets", "isLoaded", "player" }) do
		local v = c[name]
		log("client." .. name .. " type=", type(v), type(v) == "table" and ("keys?") or tostring(v):sub(1, 60))
	end
end
local map = workspace:FindFirstChild("Map")
local bases = map and map:FindFirstChild("Bases")
local myBase = bases and bases:FindFirstChild("Base2")
if myBase then
	local tr = myBase:FindFirstChild("_Treadmill")
	if tr then
		log("_Treadmill class=", tr.ClassName)
		local t = {}
		for _, d in ipairs(tr:GetDescendants()) do
			if d:IsA("BasePart") or d:IsA("ProximityPrompt") or d:IsA("Model") or d:IsA("Attribute") then
				local extra = ""
				if d:IsA("BasePart") then extra = string.format(" (%.0f,%.0f,%.0f) size=(%.0f,%.0f,%.0f)", d.Position.X, d.Position.Y, d.Position.Z, d.Size.X, d.Size.Y, d.Size.Z)
				elseif d:IsA("ProximityPrompt") then extra = string.format(" action=%q object=%q enabled=%s", tostring(d.ActionText), tostring(d.ObjectText), tostring(d.Enabled)) end
				if #t < 40 then t[#t + 1] = d:GetFullName():gsub("Workspace.Map.Bases.Base2.", "") .. " [" .. d.ClassName:sub(1, 6) .. "]" .. extra end
			end
		end
		log("_Treadmill desc: " .. table.concat(t, " || "):sub(1, 1100))
	end
	local det = myBase:FindFirstChild("Details")
	if det then
		local t = {}
		for _, d in ipairs(det:GetDescendants()) do
			if #t < 30 then
				local p = ""
				if d:IsA("BasePart") then p = string.format(" (%.0f,%.0f,%.0f)", d.Position.X, d.Position.Y, d.Position.Z) end
				t[#t + 1] = d:GetFullName():gsub("Workspace.Map.Bases.Base2.Details.", "") .. " [" .. d.ClassName:sub(1, 6) .. "]" .. p
			end
		end
		log("Details: " .. table.concat(t, " | "):sub(1, 800))
	end
end
local prompt = myBase and myBase:FindFirstChild("TreadmillSign") and myBase.TreadmillSign:FindFirstChild("UpgradeButton", true)
if prompt then
	local p = prompt:FindFirstChild("ButtonTop") and prompt.ButtonTop:FindFirstChild("UpgradePrompt")
	log("treadmill upgrade prompt:", tostring(p), p and (tostring(p.ActionText) .. "/" .. tostring(p.ObjectText) .. " enabled=" .. tostring(p.Enabled) .. " attrs=" .. (function() local t = {} for k, v in pairs(p:GetAttributes()) do t[#t + 1] = k .. "=" .. tostring(v) end return table.concat(t, ",") end)()) or "")
end
local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
log("char pos=", hrp and string.format("%.0f,%.0f,%.0f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil", "OnTreadmill=", tostring(LP:GetAttribute("OnTreadmill")))
