local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[nd]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local function dump(inst, file)
	if not inst then
		log("missing", file)
		return
	end
	local ok, src = pcall(decompile, inst)
	if ok and type(src) == "string" then
		writefile("fisch_ref/" .. file, src)
		log("ok", file, #src)
	else
		log("fail", file, tostring(src))
	end
end
local comps = rs.client:FindFirstChild("components")
if comps then
	local names = {}
	for _, c in ipairs(comps:GetChildren()) do
		local n = c.Name:lower()
		if n:find("north") or n:find("crystal") or n:find("frozen") or n:find("ice") or n:find("peak") or n:find("gate") or n:find("puzzle") then
			names[#names + 1] = c.Name
		end
	end
	log("component matches:", table.concat(names, ", "))
	dump(comps:FindFirstChild("NorthFinalPuzzle"), "NorthFinalPuzzle.lua")
end
local init = rs.client:FindFirstChild("initClient")
if init then
	dump(init:FindFirstChild("NorthFinalPuzzle"), "NorthFinalPuzzle_init.lua")
end
-- WrathOfOlympus folder quests?
local quests = rs.shared.modules:FindFirstChild("Quests")
if quests then
	for _, folderName in ipairs({ "Other", "Skycrest", "FrozenFurnace", "Drylands" }) do
		local f = quests:FindFirstChild(folderName)
		if f then
			local names = {}
			for _, c in ipairs(f:GetChildren()) do
				if #names < 40 then
					names[#names + 1] = c.Name
				end
			end
			log("Quests." .. folderName .. ":", table.concat(names, ", "))
		end
	end
end
-- look for "Crystal" prompts near north: scan workspace zones for zones named Northern*
local zones = workspace:FindFirstChild("zones")
local zp = zones and zones:FindFirstChild("player")
if zp then
	for _, z in ipairs(zp:GetChildren()) do
		local n = z.Name:lower()
		if n:find("north") or n:find("glacial") or n:find("grotto") or n:find("overgrowth") or n:find("frozen") or n:find("cryo") then
			log("ZONE", z.Name, z:GetFullName())
		end
	end
end
local map = workspace.world and workspace.world:FindFirstChild("map")
if map then
	local names = {}
	for _, c in ipairs(map:GetChildren()) do
		if #names < 120 then
			names[#names + 1] = c.Name
		end
	end
	log("map children:", table.concat(names, ", "))
end
log("done")
