local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fg8]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local pg = LP:FindFirstChild("PlayerGui")
local craft = pg.hud.safezone.crafting
local rods = craft.items.Rods
local target
for _, c in ipairs(rods:GetChildren()) do
	if c:IsA("ImageButton") and c.Name == "Rod Of The Forgotten Fang" then target = c break end
end
if not target then log("target not found") return end
log("target found; firing clicks")
pcall(function() firesignal(target.MouseButton1Click) end)
pcall(function() firesignal(target.Activated) end)
pcall(function() firesignal(target.MouseButton1Down) end)
pcall(function() firesignal(target.MouseButton1Up) end)
task.wait(1.0)
local prev = craft.preview
local list = prev.list
log("list children:", #list:GetChildren())
for _, c in ipairs(list:GetChildren()) do
	if c:IsA("GuiObject") then
		local amount = c:FindFirstChild("amount")
		local tip = c:FindFirstChild("tooltip")
		local img = c:FindFirstChild("ImageLabel")
		log(string.format("  mat %s vis=%s amount=%q tip=%q img=%s", c.Name, tostring(c.Visible), amount and tostring(amount.Text) or "?", tip and tostring(tip.Text):sub(1, 40) or "?", img and tostring(img.Image):sub(1, 50) or ""))
	end
end
local ip = prev.itempreview
log("rodtitle=", tostring(ip.rodtitle.Text), "| type=", tostring(ip.type.Text), "| desc=", tostring(ip.description.Text):sub(1, 120))
local stats = {}
for _, c in ipairs(prev.stats:GetChildren()) do
	if c:IsA("TextLabel") then stats[#stats + 1] = c.Name .. "=" .. tostring(c.Text):sub(1, 30) end
end
log("stats:", table.concat(stats, " | "))
log("Cost=", tostring(prev.Cost.Text), "Craft.locked.Visible=", tostring(prev.Craft.locked.Visible), "Craft.crafted.Visible=", tostring(prev.Craft.crafted.Visible), "Craft.Visible=", tostring(prev.Craft.Visible), "Craft.Active=", tostring(prev.Craft.Active))
log("rod.Visible=", tostring(ip.rod.Visible), "Preview.Visible=", tostring(ip.Preview.Visible))
local sel = {}
for _, c in ipairs(rods:GetChildren()) do
	if c:IsA("ImageButton") then
		local scales = {}
		for _, cc in ipairs(c:GetChildren()) do if cc:IsA("UIScale") then scales[#scales + 1] = tostring(cc.Scale) end end
		if #scales > 0 and (scales[1] ~= "1" or c.Name == "Rod Of The Forgotten Fang") then sel[#sel + 1] = c.Name .. ":" .. table.concat(scales, ",") end
	end
end
log("scale diffs:", table.concat(sel, " | "):sub(1, 300))
