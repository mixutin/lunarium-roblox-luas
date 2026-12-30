local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fg7]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local pg = LP:FindFirstChild("PlayerGui")
local craft = pg.hud.safezone.crafting
local rods = craft.items.Rods
log("Rods class=", rods.ClassName, "children=", #rods:GetChildren())
for i, c in ipairs(rods:GetChildren()) do
	if not c:IsA("GuiObject") then continue end
	local cls = c.ClassName
	local txt = ""
	if c:IsA("TextLabel") or c:IsA("TextButton") then txt = " text=" .. string.format("%q", tostring(c.Text):sub(1, 38)) end
	local sub = {}
	for _, cc in ipairs(c:GetChildren()) do
		local t2 = ""
		if cc:IsA("TextLabel") or cc:IsA("TextButton") then t2 = "=" .. tostring(cc.Text):sub(1, 26):gsub("\n", " ") end
		sub[#sub + 1] = cc.Name .. "[" .. cc.ClassName:sub(1, 6) .. "]" .. t2
	end
	log(string.format("%d %s [%s] vis=%s%s | %s", i, c.Name, cls:sub(1, 12), tostring(c.Visible), txt, table.concat(sub, ", "):sub(1, 200)))
end
log("firesignal type:", type(firesignal), "firetouchinterest:", type(firetouchinterest), "fireclickdetector:", type(fireclickdetector), "fireproximityprompt:", type(fireproximityprompt))
