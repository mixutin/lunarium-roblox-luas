local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pz8]", table.concat(parts, " "))
end
local lp = game.Players.LocalPlayer
local rs = game.ReplicatedStorage
local lib = require(rs.shared.modules.library)

-- lpd structure
local lpd = require(rs.client.modules.legacyLocalPlayerData)
local data = lpd.fetch()
local stats = data and data:FindFirstChild("Stats")
log("stats type", tostring(stats))
local tld = stats and stats:FindFirstChild("tracker_locationsdiscovered")
log("tracker_locationsdiscovered", tostring(tld), tld and tld.ClassName or "", tld and tld.Value or "")
if tld then
	local names = {}
	for _, c in ipairs(tld:GetChildren()) do
		names[#names + 1] = c.Name .. "=" .. tostring(c:IsA("ValueBase") and c.Value or "?")
	end
	log("discovered count", #names, table.concat(names, " | "))
end
local cache = data and data:FindFirstChild("Cache")
log("Cache", tostring(cache), cache and cache.ClassName or "")
if cache then
	local names = {}
	for _, c in ipairs(cache:GetChildren()) do
		names[#names + 1] = c.Name .. "(" .. c.ClassName .. ")"
	end
	log("Cache children", #names, table.concat(names, " | "))
	for _, c in ipairs(cache:GetChildren()) do
		if c:IsA("Folder") then
			local n2 = {}
			for _, cc in ipairs(c:GetChildren()) do
				n2[#n2 + 1] = cc.Name .. "=" .. tostring(cc:IsA("ValueBase") and cc.Value or "?")
			end
			log("  Cache." .. c.Name, table.concat(n2, ", "))
		end
	end
end
local nf = data and data:FindFirstChild("NewFormat")
log("NewFormat", tostring(nf))

-- ZoneController current zone
local okZ, zc = pcall(require, rs.client.legacyControllers.ZoneController)
log("ZoneController", okZ, okZ and tostring(zc.CurrentZoneName) or tostring(zc), okZ and zc.CurrentZone and zc.CurrentZone:GetFullName() or "")
if okZ and zc.CurrentZone then
	local z = zc.CurrentZone
	local parts = {}
	for _, c in ipairs(z:GetChildren()) do
		if c:IsA("ValueBase") then
			parts[#parts + 1] = c.Name .. "=" .. tostring(c.Value)
		end
	end
	log("current zone children", table.concat(parts, ", "))
end

-- how many locations have been discovered vs not (from tracker_locationsdiscovered)
local discovered = {}
if tld then
	for _, c in ipairs(tld:GetChildren()) do
		local base = c.Name:gsub("Discovered$", "")
		discovered[base] = true
	end
end
local locCount, discCount = 0, 0
local sampleDisc, sampleNot = {}, {}
for k, v in pairs(lib.locations) do
	if type(v) == "table" then
		locCount += 1
		if discovered[k] then
			discCount += 1
			if #sampleDisc < 12 then
				sampleDisc[#sampleDisc + 1] = k
			end
		else
			if #sampleNot < 12 then
				sampleNot[#sampleNot + 1] = k
			end
		end
	end
end
log("locations", locCount, "discovered via tracker", discCount)
log("sample discovered:", table.concat(sampleDisc, " | "))
log("sample not:", table.concat(sampleNot, " | "))

-- other player's zone discover key
for _, plr in ipairs(game.Players:GetPlayers()) do
	if plr ~= lp and plr.Character then
		local z = plr.Character:FindFirstChild("zone")
		local zv = z and z:IsA("ObjectValue") and z.Value
		if zv then
			local parts = {}
			for _, c in ipairs(zv:GetChildren()) do
				if c:IsA("ValueBase") then
					parts[#parts + 1] = c.Name .. "=" .. tostring(c.Value)
				end
			end
			log("target " .. plr.Name .. " zone " .. zv.Name .. " -> " .. table.concat(parts, ", "))
		end
	end
end
log("done8")
