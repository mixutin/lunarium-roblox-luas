local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[tnt]", table.concat(parts, " "))
end
local ws = workspace
local rs = game.ReplicatedStorage
local cs = game:GetService("CollectionService")

local function attrs(inst)
	local out = {}
	for k, v in pairs(inst:GetAttributes()) do
		out[#out + 1] = tostring(k) .. "=" .. tostring(v)
	end
	table.sort(out)
	return table.concat(out, ",")
end

-- 1) workspace descendants name scan
local hits = {}
local n = 0
for _, d in ipairs(ws:GetDescendants()) do
	n += 1
	local nm = d.Name:lower()
	if nm:find("lever") or nm == "tnt" or nm:find("tnt") or nm:find("dynamite") or nm:find("detonat") then
		if #hits < 120 then
			hits[#hits + 1] = d:GetFullName() .. " [" .. d.ClassName .. "] attrs{" .. attrs(d) .. "}"
		end
	end
end
log("ws descendants", n, "hits", #hits)
for _, h in ipairs(hits) do
	log("  h", h)
end

-- 2) tagged
for _, tag in ipairs({ "Lever", "lever", "TNT", "Explosive", "Prompt", "Interactable", "Teleport" }) do
	local list = cs:GetTagged(tag)
	log("tag", tag, #list)
	for i, c in ipairs(list) do
		if i <= 12 then
			log("   ", c:GetFullName(), "[" .. c.ClassName .. "]")
		end
	end
end

-- 3) ReplicatedStorage.events children
local ev = rs:FindFirstChild("events")
if ev then
	local names = {}
	for _, c in ipairs(ev:GetChildren()) do
		names[#names + 1] = c.Name .. "(" .. c.ClassName .. ")"
	end
	log("events:", table.concat(names, ", "))
end

-- 4) workspace top-level + Forsaken-related containers
for _, c in ipairs(ws:GetChildren()) do
	local nm = c.Name:lower()
	if nm:find("forsaken") or nm:find("event") or nm:find("quest") or nm:find("puzzle") then
		log("ws child", c:GetFullName(), c.ClassName, "#children=" .. #c:GetChildren())
	end
end
-- ReplicatedStorage children matching
for _, c in ipairs(rs:GetChildren()) do
	local nm = c.Name:lower()
	if nm:find("tnt") or nm:find("lever") or nm:find("forsaken") or nm == "events" then
		log("rs child", c:GetFullName(), c.ClassName)
	end
end

-- 5) current zone + position
local lp = game.Players.LocalPlayer
local char = lp.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local z = char and char:FindFirstChild("zone")
log("player pos", hrp and tostring(hrp.Position) or "nil", "zone", z and z:IsA("ObjectValue") and tostring(z.Value) or "nil")
log("done")
