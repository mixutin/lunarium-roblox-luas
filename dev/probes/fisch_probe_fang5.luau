local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fg5]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local pg = LP:FindFirstChild("PlayerGui")
local function shown(inst)
	local p = inst
	while p and p ~= pg do
		if p:IsA("GuiObject") and not p.Visible then return false end
		if p:IsA("ScreenGui") and not p.Enabled then return false end
		p = p.Parent
	end
	return true
end
local guis = {}
for _, c in ipairs(pg:GetChildren()) do
	if c:IsA("ScreenGui") and c.Enabled then guis[#guis + 1] = c.Name end
end
table.sort(guis)
log("enabled ScreenGuis:", table.concat(guis, ", "):sub(1, 1200))
local hits = {}
for _, d in ipairs(pg:GetDescendants()) do
	if d:IsA("TextLabel") or d:IsA("TextButton") then
		local t = tostring(d.Text)
		if t:lower():find("forgotten") or t:lower():find("meg's") or t:lower():find("megs") or t:lower():find("lunar thread") or t:lower():find("rod crafting") or t:lower():find("craft") then
			if #hits < 50 then
				local abs = ""
				if d:IsA("GuiObject") then abs = string.format(" pos=%.0f,%.0f size=%.0f,%.0f", d.AbsolutePosition.X, d.AbsolutePosition.Y, d.AbsoluteSize.X, d.AbsoluteSize.Y) end
				hits[#hits + 1] = string.format("%s [%s] vis=%s shown=%s text=%q%s", d:GetFullName():sub(1, 90), d.ClassName, tostring(d.Visible), tostring(shown(d)), t:sub(1, 60), abs)
			end
		end
	end
end
log("text hits:", #hits)
for i = 1, #hits do log("  " .. hits[i]) end
-- inspect craft-related GuiObjects near visible craft
for _, c in ipairs(pg:GetChildren()) do
	if c:IsA("ScreenGui") and c.Name:lower():find("craft") then
		log("craft gui:", c.Name, c.Enabled)
	end
	if c:IsA("ScreenGui") and c.Name:lower():find("rod") then
		log("rod gui:", c.Name, c.Enabled)
	end
end
