local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[tp2]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local bp = LP:FindFirstChild("Backpack")
local totems = {}
for _, c in ipairs(bp:GetChildren()) do
	if c:IsA("Tool") and c.Name:lower():find("totem") then totems[#totems + 1] = c end
end
local names = {}
for _, t in ipairs(totems) do names[#names + 1] = string.format("%q", t.Name) end
table.sort(names)
log("totem tools:", table.concat(names, ", "))
local tool
for _, t in ipairs(totems) do if t.Name == "Northstar Borealis Totem" then tool = t end end
if not tool then log("Northstar tool not found; trying Clearcast") for _, t in ipairs(totems) do if t.Name == "Clearcast Totem" then tool = t end end end
if not tool then log("no totem tool") return end
log("using:", tool.Name, "parent:", tostring(tool.Parent and tool.Parent.Name))
local link = tool:FindFirstChild("link")
log("link:", link and link.ClassName, link and tostring(link.Value))
local char = LP.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")
if not hum then log("no hum") return end
if getgenv().__tp2Running then log("busy") return end
getgenv().__tp2Running = true
task.spawn(function()
	pcall(function() hum:UnequipTools() end)
	task.wait(0.5)
	log("after unequip char tools:", (function() local t = {} for _, c in ipairs(char:GetChildren()) do if c:IsA("Tool") then t[#t + 1] = c.Name end end return table.concat(t, ",") end)())
	local okE, errE = pcall(function() hum:EquipTool(tool) end)
	log("EquipTool ok=", okE, tostring(errE), "parent now:", tostring(tool.Parent and tool.Parent.Name))
	for i = 1, 8 do
		task.wait(0.25)
		log(string.format("  +%dms parent=%s", i * 250, tostring(tool.Parent and tool.Parent.Name)))
	end
	if tool.Parent == char then
		log("EQUIPPED! calling Activate")
		pcall(function() tool:Activate() end)
		task.wait(0.5)
		log("after Activate: parent=", tostring(tool.Parent and tool.Parent.Name), "exists=", tostring(tool.Parent ~= nil))
		if tool.Parent ~= nil then
			local vim = game:GetService("VirtualInputManager")
			local vp = workspace.CurrentCamera.ViewportSize
			pcall(function()
				vim:SendMouseMoveEvent(vp.X / 2, vp.Y / 2, game)
				task.wait(0.08)
				vim:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, true, game, 1)
				task.wait(0.12)
				vim:SendMouseButtonEvent(vp.X / 2, vp.Y / 2, 0, false, game, 1)
			end)
			task.wait(1.2)
			log("after click: parent=", tostring(tool.Parent and tool.Parent.Name), "exists=", tostring(tool.Parent ~= nil))
		end
	end
	getgenv().__tp2Running = nil
	log("done")
end)
