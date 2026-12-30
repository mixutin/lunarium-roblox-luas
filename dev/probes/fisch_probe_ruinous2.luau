local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[ru2]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local ok, rods = pcall(function() return require(RS.shared.modules.library.rods) end)
log("rods lib ok=", ok, type(rods))
if ok and type(rods) == "table" then
	local keys = {}
	for k in pairs(rods) do if #keys < 10 then keys[#keys + 1] = tostring(k) end end
	log("rods keys:", table.concat(keys, ", "))
	local entry
	local function find(t, path, depth)
		if entry or depth > 4 or type(t) ~= "table" then return end
		if t.Name == "Ruinous Oath" or t.name == "Ruinous Oath" or t.DisplayName == "Ruinous Oath" then entry = t return end
		for k, v in pairs(t) do
			if type(k) == "string" and k == "Ruinous Oath" and type(v) == "table" then entry = v return end
			if type(v) == "table" and not entry then find(v, tostring(path) .. "." .. tostring(k), depth + 1) end
		end
	end
	find(rods, "rods", 0)
	if entry then
		local function dumpT(t, prefix, depth)
			if depth > 2 then return end
			for k, v in pairs(t) do
				if type(v) ~= "table" then
					local s = tostring(v):sub(1, 60)
					log(prefix .. tostring(k) .. " = " .. s)
				elseif depth < 2 then
					log(prefix .. tostring(k) .. " = {table}")
					dumpT(v, prefix .. "  ", depth + 1)
				end
			end
		end
		dumpT(entry, "  ", 0)
	else
		log("Ruinous Oath entry not found in rods")
	end
end
local inter = workspace.world and workspace.world:FindFirstChild("interactables")
if inter then
	local names = {}
	for _, c in ipairs(inter:GetChildren()) do
		local pos = ""
		if c:IsA("Model") and c.PrimaryPart then pos = string.format(" (%.0f,%.0f,%.0f)", c.PrimaryPart.Position.X, c.PrimaryPart.Position.Y, c.PrimaryPart.Position.Z)
		elseif c:IsA("BasePart") then pos = string.format(" (%.0f,%.0f,%.0f)", c.Position.X, c.Position.Y, c.Position.Z) end
		names[#names + 1] = c.Name .. pos
	end
	table.sort(names)
	log("interactables(" .. #names .. "):", table.concat(names, " | "):sub(1, 1200))
end
local found = {}
for _, d in ipairs(workspace:GetDescendants()) do
	local n = d.Name:lower()
	if n:find("craft") or n:find("altar") or n:find("colossal") or n:find("ancient dragon") then
		if #found < 25 then
			local pos = ""
			if d:IsA("BasePart") then pos = string.format(" (%.0f,%.0f,%.0f)", d.Position.X, d.Position.Y, d.Position.Z) end
			found[#found + 1] = d:GetFullName():sub(1, 100) .. " [" .. d.ClassName .. "]" .. pos
		end
	end
end
log("craft/altar/colossal matches:", #found)
for i = 1, #found do log("  " .. found[i]) end
