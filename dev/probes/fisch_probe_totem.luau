local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[tpm]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local function findTool(name)
	for _, c in ipairs({ LP:FindFirstChild("Backpack"), LP.Character }) do
		if c then
			for _, t in ipairs(c:GetChildren()) do
				if t:IsA("Tool") and t.Name == name then return t end
			end
		end
	end
	return nil
end
local tool = findTool("Northstar Borealis Totem")
if not tool then log("no northstar tool") return end
local function snap()
	local t = {}
	for k, v in pairs(workspace:GetAttributes()) do
		if type(v) ~= "table" then t[tostring(k)] = tostring(v) end
	end
	return t
end
local function diff(a, b, tag)
	local out = {}
	for k, v in pairs(b) do if a[k] ~= v then out[#out + 1] = k .. ":" .. tostring(a[k]) .. "->" .. tostring(v) end end
	for k in pairs(a) do if b[k] == nil then out[#out + 1] = k .. ":removed" end end
	if #out > 0 then log(tag, table.concat(out, " | "):sub(1, 400)) else log(tag, "(no ws attr change)") end
end
local kids = {}
for _, c in ipairs(tool:GetChildren()) do kids[#kids + 1] = c.Name .. ":" .. c.ClassName end
log("tool children:", table.concat(kids, ", "):sub(1, 300))
local tat = {}
for k, v in pairs(tool:GetAttributes()) do tat[#tat + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 30) end
log("tool attrs:", table.concat(tat, ", "):sub(1, 300))
-- items library entry
local okI, items = pcall(function() return require(RS.shared.modules.library.items) end)
log("items lib loaded:", okI, type(items))
if okI and type(items) == "table" then
	local function findEntry(tbl, depth)
		depth = depth or 0
		if depth > 3 then return nil end
		for k, v in pairs(tbl) do
			if type(k) == "string" and k:lower():find("northstar") and type(v) == "table" and (v.Price or v.Description or v.Effect or v.Duration or v.Totem or v.Type) then return k, v end
			if type(v) == "table" then
				local rk, rv = findEntry(v, depth + 1)
				if rk then return rk, rv end
			end
		end
	end
	local k, v = findEntry(items)
	if k then
		local parts = {}
		for kk, vv in pairs(v) do
			if type(vv) ~= "table" then parts[#parts + 1] = tostring(kk) .. "=" .. tostring(vv):sub(1, 40) end
		end
		table.sort(parts)
		log("entry", k, table.concat(parts, ", "):sub(1, 400))
	else
		local top = {}
		for kk in pairs(items) do if #top < 14 then top[#top + 1] = tostring(kk) end end
		log("no northstar entry; items keys:", table.concat(top, ", "))
	end
end
task.spawn(function()
	local snapA = snap()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then log("no hum") return end
	pcall(function() hum:UnequipTools() end)
	task.wait(0.3)
	log("before equip tool parent:", tostring(tool.Parent and tool.Parent.Name))
	local okE, errE = pcall(function() hum:EquipTool(tool) end)
	task.wait(0.6)
	log("equip ok", okE, tostring(errE), "parent after equip:", tostring(tool.Parent and tool.Parent.Name))
	log("char tool children:", (function() local t = {} for _, c in ipairs(char:GetChildren()) do if c:IsA("Tool") then t[#t + 1] = c.Name end end return table.concat(t, ",") end)())
	log("activate...")
	pcall(function() tool:Activate() end)
	task.wait(0.8)
	log("after Activate: parent:", tostring(tool.Parent and tool.Parent.Name), "enabled:", tostring(tool.Enabled))
	diff(snapA, snap(), "attrs after activate:")
	local vim = nil
	pcall(function() vim = game:GetService("VirtualInputManager") end)
	if vim then
		local vp = Workspace.CurrentCamera.ViewportSize
		local cx, cy = vp.X / 2, vp.Y / 2
		pcall(function()
			vim:SendMouseMoveEvent(cx, cy, game)
			task.wait(0.08)
			vim:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
			task.wait(0.15)
			vim:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
		end)
		task.wait(1.2)
		log("after click: parent:", tostring(tool.Parent and tool.Parent.Name), "exists:", tostring(tool.Parent ~= nil))
		diff(snapA, snap(), "attrs after click:")
	end
	-- try tool:Activate with argument true?
	pcall(function() tool:Activate(true) end)
	task.wait(1.0)
	log("after Activate(true): parent:", tostring(tool.Parent and tool.Parent.Name))
	-- try firing common remotes? list tool remotes children names
	for _, c in ipairs(tool:GetDescendants()) do
		if c:IsA("RemoteEvent") or c:IsA("RemoteFunction") or c:IsA("Script") or c:IsA("LocalScript") then
			log("  desc", c:GetFullName(), c.ClassName)
		end
	end
	-- Lighting effects snapshot
	local lightKids = {}
	for _, c in ipairs(game:GetService("Lighting"):GetChildren()) do
		if c.Name:lower():find("aurora") or c.Name:lower():find("north") or c.Name:lower():find("weather") then lightKids[#lightKids + 1] = c.Name .. ":" .. c.ClassName end
	end
	log("lighting aurora-ish:", table.concat(lightKids, ", "))
	log("done")
end)
