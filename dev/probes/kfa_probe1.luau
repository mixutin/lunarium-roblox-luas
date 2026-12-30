local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kfa]", table.concat(parts, " "))
end
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LP = Players.LocalPlayer
log("placeId=", tostring(game.PlaceId), "jobId=", tostring(game.JobId), "player=", LP.Name, "userId=", tostring(LP.UserId))
local okName, pname = pcall(function()
	local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
	return info and info.Name or "?"
end)
log("gameName=", tostring(pname))
local char = LP.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
log("char=", tostring(char), "hrp=", hrp and string.format("%.0f,%.0f,%.0f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil")
local function listKids(inst, label, max)
	local t = {}
	for _, c in ipairs(inst:GetChildren()) do
		if #t < (max or 60) then
			local extra = ""
			if c:IsA("Tool") or c:IsA("Accessory") then extra = "[" .. c.ClassName .. "]" end
			t[#t + 1] = c.Name .. extra
		end
	end
	log(label .. "(" .. #inst:GetChildren() .. "): " .. table.concat(t, ", "):sub(1, 1100))
end
listKids(workspace, "Workspace", 80)
listKids(RS, "ReplicatedStorage", 80)
local pg = LP:FindFirstChild("PlayerGui")
if pg then
	local enabled = {}
	for _, c in ipairs(pg:GetChildren()) do
		if c:IsA("ScreenGui") and c.Enabled then enabled[#enabled + 1] = c.Name end
	end
	table.sort(enabled)
	log("enabled ScreenGuis(" .. #enabled .. "): " .. table.concat(enabled, ", "):sub(1, 800))
end
local bp = LP:FindFirstChild("Backpack")
if bp then
	local tools = {}
	for _, c in ipairs(bp:GetChildren()) do
		if c:IsA("Tool") then tools[#tools + 1] = c.Name end
	end
	log("backpack tools(" .. #tools .. "): " .. table.concat(tools, ", "):sub(1, 500))
end
if char then
	local tools = {}
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("Tool") then tools[#tools + 1] = c.Name end
	end
	log("equipped tools: " .. table.concat(tools, ", "))
end
local function countClasses(root)
	local counts = {}
	for _, d in ipairs(root:GetDescendants()) do
		local k = d.ClassName
		counts[k] = (counts[k] or 0) + 1
	end
	local t = {}
	for k, v in pairs(counts) do t[#t + 1] = k .. "=" .. v end
	table.sort(t)
	log("RS descendant classes: " .. table.concat(t, ", "):sub(1, 700))
end
countClasses(RS)
