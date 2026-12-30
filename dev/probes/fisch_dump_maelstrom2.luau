local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fmael2]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")

local function save(name, obj)
	local ok, src = pcall(decompile, obj)
	if ok and type(src) == "string" then
		local ok2, err = pcall(writefile, "fisch_ref/" .. name .. ".lua", src)
		log("save", name, #src, tostring(ok2), tostring(err))
	else
		log("decompile fail", name, tostring(src))
	end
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
	local m = localPassive:FindFirstChild("Maelstrom")
	if m then save("LocalPassive_Maelstrom", m) end
end

local legacy = rs.client and rs.client:FindFirstChild("legacyControllers")
local lsc = legacy and legacy:FindFirstChild("LureShakeController")
if lsc then save("legacy_LureShakeController", lsc) end

-- check tool / player state now
local lp = game.Players.LocalPlayer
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
local la = {}
for k, v in pairs(lp:GetAttributes()) do
	la[#la + 1] = k .. "=" .. tostring(v)
end
log("player attrs", table.concat(la, ", "))
if char then
	local ca = {}
	for k, v in pairs(char:GetAttributes()) do
		if type(v) ~= "table" then ca[#ca + 1] = k .. "=" .. tostring(v) end
	end
	log("char attrs", table.concat(ca, ", "))
end
