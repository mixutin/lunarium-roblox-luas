local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[tl]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local bp = LP:FindFirstChild("Backpack")
log("backpack:", tostring(bp), bp and bp.ClassName or "")
if bp then
	local t = {}
	for _, c in ipairs(bp:GetChildren()) do t[#t + 1] = c.Name .. ":" .. c.ClassName:sub(1, 4) end
	table.sort(t)
	log("backpack children(" .. #t .. "):", table.concat(t, ", "):sub(1, 700))
end
local char = LP.Character
if char then
	local t = {}
	for _, c in ipairs(char:GetChildren()) do if c:IsA("Tool") then t[#t + 1] = c.Name end end
	log("char tools:", table.concat(t, ", "))
end
local pg = LP:FindFirstChild("PlayerGui")
if pg then
	local t = {}
	for _, c in ipairs(pg:GetChildren()) do t[#t + 1] = c.Name end
	log("playergui:", table.concat(t, ", "):sub(1, 400))
end
-- search whole player for Northstar
local found = {}
for _, d in ipairs(LP:GetDescendants()) do
	if d.Name:lower():find("northstar") or d.Name:lower():find("clearcast") then found[#found + 1] = d:GetFullName() .. ":" .. d.ClassName end
end
log("northstar/clearcast in player:", table.concat(found, " | "):sub(1, 500))
