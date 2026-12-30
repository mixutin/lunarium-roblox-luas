local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[ru3]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local ok, mod = pcall(function() return require(RS.shared.modules.library.rods) end)
log("rods module ok=", ok, type(mod))
local function search(t, depth, path, out)
	if depth > 5 or type(t) ~= "table" then return end
	for k, v in pairs(t) do
		if type(k) == "string" and k:lower():find("ruinous") then
			out[#out + 1] = { path = path .. "." .. k, entry = v }
		end
		if type(v) == "table" and depth < 5 and (v.Name == "Ruinous Oath" or v.name == "Ruinous Oath") then
			out[#out + 1] = { path = path .. "." .. tostring(k), entry = v }
		end
		if type(v) == "table" and depth < 3 then
			search(v, depth + 1, path .. "." .. tostring(k), out)
		end
	end
end
local out = {}
search(mod, 0, "rods", out)
log("found entries:", #out)
local entry = out[1] and out[1].entry
if entry then
	log("path:", out[1].path)
	local wanted = { "Name", "DisplayName", "Description", "Hint", "From", "LevelRequirement", "BestiaryRequirement", "Price", "Cost", "Currency", "Rarity", "Craftable", "Craft", "Crafting", "Requirement", "Requirements", "Obtain", "Obtained", "Source" }
	for _, k in ipairs(wanted) do
		if entry[k] ~= nil then
			if type(entry[k]) == "table" then
				local sub = {}
				local function flat(t, d)
					if d > 2 then return end
					for kk, vv in pairs(t) do
						if type(vv) == "table" then flat(vv, d + 1) else sub[#sub + 1] = tostring(kk) .. "=" .. tostring(vv):sub(1, 40) end
					end
				end
				flat(entry[k], 0)
				log(k .. " = {" .. table.concat(sub, ", "):sub(1, 300) .. "}")
			else
				log(k .. " = " .. tostring(entry[k]):sub(1, 160))
			end
		end
	end
	local other = {}
	for k, v in pairs(entry) do
		if type(v) ~= "table" and wanted[k] == nil and tostring(k):lower():find("craft") or tostring(k):lower():find("req") or tostring(k):lower():find("price") or tostring(k):lower():find("cost") or tostring(k):lower():find("obtain") then
			other[#other + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 80)
		end
	end
	log("other keys:", table.concat(other, ", "))
end
local inter = workspace.world and workspace.world:FindFirstChild("interactables")
if inter then
	local names = {}
	for _, c in ipairs(inter:GetChildren()) do names[#names + 1] = c.Name end
	table.sort(names)
	log("interactables(" .. #names .. "):", table.concat(names, " | "))
end
