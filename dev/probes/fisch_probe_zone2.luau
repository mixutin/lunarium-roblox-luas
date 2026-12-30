local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[zone2]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local ws = workspace
local lp = game.Players.LocalPlayer

local lpd = require(rs.client.modules.legacyLocalPlayerData)
local data = lpd.fetch()
local stats = data and data:FindFirstChild("Stats")
local tld = stats and stats:FindFirstChild("tracker_locationsdiscovered")
if tld then
	local names = {}
	for _, c in ipairs(tld:GetChildren()) do
		names[#names + 1] = c.Name .. "=" .. tostring(c.Value)
	end
	table.sort(names)
	log("tld count", #names)
	log("tld:", table.concat(names, ", "))
else
	log("no tld", tostring(stats))
end
if stats then
	local names = {}
	for _, c in ipairs(stats:GetChildren()) do
		names[#names + 1] = c.Name .. ":" .. c.ClassName
	end
	log("Stats children:", table.concat(names, ", "))
end
local lpl = data and data:FindFirstChild("LocalPlayer")
if lpl then
	local names = {}
	for _, c in ipairs(lpl:GetChildren()) do
		names[#names + 1] = c.Name .. ":" .. c.ClassName .. "=" .. tostring(c:IsA("ValueBase") and c.Value or "")
	end
	log("LocalPlayer children:", table.concat(names, ", "))
end

-- zones in workspace.zones.player
local zp = ws:FindFirstChild("zones")
local zplayer = zp and zp:FindFirstChild("player")
if zplayer then
	log("zones.player children", #zplayer:GetChildren())
	for _, z in ipairs(zplayer:GetChildren()) do
		local zn = z:FindFirstChild("zonename")
		local disc = z:FindFirstChild("discover")
		local pri = z:FindFirstChild("priority")
		log("ZONE", z.Name, z.ClassName, "zonename=" .. tostring(zn and zn.Value), "discover=" .. tostring(disc and disc.Value), "priority=" .. tostring(pri and pri.Value))
	end
end

local char = lp.Character
local z = char and char:FindFirstChild("zone")
log("char.zone:", tostring(z), z and z.ClassName or "", z and z:IsA("ObjectValue") and tostring(z.Value and z.Value.Name) or "")

local ze = lp:FindFirstChild("ZonesExplored")
if ze then
	local names = {}
	for _, c in ipairs(ze:GetChildren()) do
		names[#names + 1] = c.Name .. "=" .. tostring(c.Value)
	end
	log("ZonesExplored:", table.concat(names, ", "))
end

-- library.locations summary
local ok, lib = pcall(function()
	return require(rs.shared.modules.library)
end)
if ok and lib then
	local locs = lib.locations
	if locs then
		log("locations type", typeof(locs), #locs)
		local i = 0
		for k, v in pairs(locs) do
			i += 1
			if i <= 60 then
				if type(v) == "table" then
					local parts = {}
					for kk, vv in pairs(v) do
						if type(vv) ~= "table" then
							parts[#parts + 1] = tostring(kk) .. "=" .. tostring(vv)
						end
					end
					log("LOC", tostring(k), table.concat(parts, " | "))
				else
					log("LOC", tostring(k), tostring(v))
				end
			end
		end
	end
else
	log("library require failed", tostring(lib))
end
log("done")
