local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fp2]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local lp = game.Players.LocalPlayer
local char = lp.Character

local ok, BiteTypes = pcall(function()
	return require(rs.shared.modules.fishing.BiteTypes)
end)
if ok and type(BiteTypes) == "table" then
	for k, v in pairs(BiteTypes) do
		if type(v) == "table" then
			local parts = {}
			for k2, v2 in pairs(v) do
				parts[#parts + 1] = tostring(k2) .. "=" .. tostring(v2)
			end
			log("BiteTypes." .. k, table.concat(parts, ", "))
		else
			log("BiteTypes." .. k, tostring(v))
		end
	end
else
	log("BiteTypes fail", tostring(BiteTypes))
end

local tool = char and char:FindFirstChildOfClass("Tool")
if tool then
	log("tool", tool.Name)
	local values = tool:FindFirstChild("values")
	if values then
		for _, v in ipairs(values:GetChildren()) do
			if v:IsA("ValueBase") then
				log("  value", v.Name, v.ClassName, tostring(v.Value))
			else
				log("  child", v.Name, v.ClassName)
			end
		end
	else
		local names = {}
		for _, c in ipairs(tool:GetChildren()) do
			names[#names + 1] = c.Name .. "(" .. c.ClassName .. ")"
		end
		log("tool children", table.concat(names, ", "))
	end
	local attrs = tool:GetAttributes()
	local ap = {}
	for k, v in pairs(attrs) do
		ap[#ap + 1] = k .. "=" .. tostring(v)
	end
	log("tool attrs", table.concat(ap, ", "))
end

local ReelController = require(rs.client.legacyControllers.ReelController)
local keys = {}
for k, v in pairs(ReelController) do
	keys[#keys + 1] = k .. ":" .. type(v)
end
table.sort(keys)
log("ReelController", table.concat(keys, ", "))
log("ActiveReel", tostring(ReelController.ActiveReel ~= nil))
if ReelController.ActiveReel then
	local r = ReelController.ActiveReel
	log("ActiveReel fish", tostring(r.fish and r.fish.Name), "progress", tostring(r.progress), "active", tostring(r.active), "ready", tostring(r.ready), "fishPos", tostring(r.fishPosition), "barPos", tostring(r.barPosition), "barSize", tostring(r.barSize))
end

-- PlayerGui: hud, reel, backpack
local pg = lp.PlayerGui
local names = {}
for _, c in ipairs(pg:GetChildren()) do
	names[#names + 1] = c.Name
end
log("PlayerGui", table.concat(names, ", "))
local hud = pg:FindFirstChild("hud")
if hud then
	local h = {}
	for _, c in ipairs(hud:GetChildren()) do
		h[#h + 1] = c.Name
	end
	log("hud children", table.concat(h, ", "))
end

-- character attrs
local ca = {}
for k, v in pairs(char:GetAttributes()) do
	ca[#ca + 1] = k .. "=" .. tostring(v)
end
log("char attrs", table.concat(ca, ", "))

-- rod events / remote info
local toolEvents = tool and tool:FindFirstChild("events")
if toolEvents then
	local e = {}
	for _, c in ipairs(toolEvents:GetChildren()) do
		e[#e + 1] = c.Name .. "(" .. c.ClassName .. ")"
	end
	log("tool events", table.concat(e, ", "))
end

-- net remote list probe
local Net = require(rs.packages.Net)
local nk = {}
for k, v in pairs(Net) do
	nk[#nk + 1] = k .. ":" .. type(v)
end
table.sort(nk)
log("Net", table.concat(nk, ", "))
