local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fmael]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local lp = game.Players.LocalPlayer

local function save(name, src)
	local ok, err = pcall(writefile, "fisch_ref/" .. name .. ".lua", src)
	log("save", name, #src, tostring(ok), tostring(err))
end

local shared = rs:FindFirstChild("shared")
local mods = shared and shared:FindFirstChild("modules")
local localPassive = mods and mods:FindFirstChild("LocalPassive")
if localPassive then
	local names = {}
	for _, c in ipairs(localPassive:GetChildren()) do
		names[#names + 1] = c.Name .. "(" .. c.ClassName .. ")"
	end
	log("LocalPassive children", #names, table.concat(names, ", "))
	for _, n in ipairs({ "Maelstrom", "LureShakeService" }) do
		local m = localPassive:FindFirstChild(n)
		if m then
			local ok, src = pcall(decompile, m)
			if ok and type(src) == "string" then
				save("LocalPassive_" .. n, src)
			else
				log("decompile fail", n, tostring(src))
			end
		end
	end
end

-- Also search ReplicatedStorage.client.modules for LureShakeService
local client = rs:FindFirstChild("client")
if client then
	for _, d in ipairs(client:GetDescendants()) do
		if (d:IsA("ModuleScript") or d:IsA("Script")) and (d.Name:match("Shake") or d.Name:match("Maelstrom") or d.Name:match("Lure")) then
			local ok, src = pcall(decompile, d)
			if ok and type(src) == "string" then
				save("client_" .. d.Name, src)
			else
				log("decompile fail", d:GetFullName(), tostring(src))
			end
		end
	end
end

-- List character/passives state
local char = lp.Character
local tool = char and char:FindFirstChildOfClass("Tool")
log("tool", tool and tool.Name)
if tool then
	local values = tool:FindFirstChild("values")
	if values then
		local parts = {}
		for _, v in ipairs(values:GetChildren()) do
			if v:IsA("ValueBase") then
				parts[#parts + 1] = v.Name .. "=" .. tostring(v.Value)
			end
		end
		log("values", table.concat(parts, ", "))
	end
end
if char then
	local ca = {}
	for k, v in pairs(char:GetAttributes()) do
		if type(v) ~= "table" then ca[#ca + 1] = k .. "=" .. tostring(v) end
	end
	log("char attrs", table.concat(ca, ", "))
end
local la = {}
for k, v in pairs(lp:GetAttributes()) do
	la[#la + 1] = k .. "=" .. tostring(v)
end
log("player attrs", table.concat(la, ", "))
