local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[inv4]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local lib = RS.shared.modules.library
local fish = require(lib.fish)
local okS, saw = pcall(function() return fish["Sawfish"] end)
log("fish['Sawfish'] type", type(saw))
if type(saw) == "table" then
	local t = {}
	for k, v in pairs(saw) do
		if type(v) ~= "table" then t[#t + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 30) else t[#t + 1] = tostring(k) .. "={tbl}" end
	end
	table.sort(t)
	log("Sawfish def:", table.concat(t, ", "):sub(1, 700))
end
local hits = {}
for name, def in pairs(fish) do
	if type(name) == "string" and (name:lower():find("orchid") or name:lower():find("petal") or name:lower():find("living")) then
		hits[#hits + 1] = name
	end
end
table.sort(hits)
log("orchid/petal fish:", table.concat(hits, ", "))
-- list all fish with their value-ish fields if we can find one
local sample = hits[1] and fish[hits[1]]
if sample then
	local t = {}
	for k, v in pairs(sample) do if type(v) ~= "table" then t[#t + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 26) end end
	table.sort(t)
	log("sample def " .. hits[1] .. ":", table.concat(t, ", "):sub(1, 600))
end
-- count fish by rarity and find fish located in "Living Garden" if any field mentions it
local living = {}
for name, def in pairs(fish) do
	if type(def) == "table" then
		for k, v in pairs(def) do
			if type(v) == "string" and v:lower():find("living garden") then
				living[#living + 1] = name .. "(" .. tostring(k) .. "=" .. v .. ")"
				break
			end
		end
	end
end
table.sort(living)
log("living garden fish count", #living, ":", table.concat(living, ", "):sub(1, 500))
