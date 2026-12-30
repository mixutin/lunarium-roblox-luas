local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pz5]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local lib = require(rs.shared.modules.library)

local function deepString(v, depth, maxItems)
	if type(v) ~= "table" then
		return tostring(v)
	end
	if depth <= 0 then
		return "{...}"
	end
	local parts = {}
	local n = 0
	for k, vv in pairs(v) do
		n += 1
		if n > (maxItems or 30) then
			parts[#parts + 1] = "..."
			break
		end
		if type(k) == "number" then
			parts[#parts + 1] = deepString(vv, depth - 1, maxItems)
		else
			parts[#parts + 1] = tostring(k) .. "=" .. deepString(vv, depth - 1, maxItems)
		end
	end
	return "{" .. table.concat(parts, ", ") .. "}"
end

local fz = lib.fish and lib.fish.zones
log("library.fish type", type(lib.fish), "zones type", type(fz))
if type(fz) == "table" then
	local count = 0
	for k, v in pairs(fz) do
		count += 1
		local s = deepString(v, 2, 12)
		if s:lower():find("unlock") or s:lower():find("door") or s:lower():find("gate") or s:lower():find("require") then
			log("fz[" .. tostring(k) .. "] => " .. s)
		end
	end
	log("fz count", count)
end

-- any other unlock-ish entries in library.fish
if type(lib.fish) == "table" then
	local ks = {}
	for k, v in pairs(lib.fish) do
		ks[#ks + 1] = tostring(k) .. ":" .. type(v)
	end
	log("library.fish keys", table.concat(ks, ", "))
end

-- Constants module
local lc = rs.shared.modules:FindFirstChild("LuminescentCavern")
log("LuminescentCavern module", tostring(lc))
if lc then
	local ok, c = pcall(require, lc)
	log("LC require", ok, type(c))
	if ok and type(c) == "table" then
		log("LC.Constants", type(c.Constants), deepString(c.Constants, 3, 40))
	end
end

-- player data unlock flags
local legacy = rs.client.modules
local lpd = require(legacy.legacyLocalPlayerData)
local data = lpd.fetch()
if data then
	local hits = {}
	for _, d in ipairs(data:GetDescendants()) do
		if d:IsA("ValueBase") then
			local okS, s = pcall(tostring, d.Value)
			local name = d.Name
			if name:lower():find("unlock") or name:lower():find("cavern") or name:lower():find("gate") or name:lower():find("door") or name:lower():find("abyss") or name:lower():find("depths") or name:lower():find("kraken") or (okS and s:lower():find("unlock")) then
				if #hits < 60 then
					hits[#hits + 1] = d:GetFullName() .. "=" .. (okS and s or "?")
				end
			end
		end
	end
	log("data unlock hits", #hits)
	for _, h in ipairs(hits) do
		log("  hit", h)
	end
end
-- character attributes unlock-ish
local char = game.Players.LocalPlayer.Character
if char then
	for k, v in pairs(char:GetAttributes()) do
		if tostring(k):lower():find("unlock") or tostring(k):lower():find("cavern") then
			log("charattr", k, v)
		end
	end
end
-- player attributes unlock-ish
for k, v in pairs(game.Players.LocalPlayer:GetAttributes()) do
	if tostring(k):lower():find("unlock") or tostring(k):lower():find("cavern") or tostring(k):lower():find("zone") then
		log("lpasset", k, v)
	end
end
log("done5")
