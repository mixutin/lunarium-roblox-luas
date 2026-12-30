local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pz7]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local lib = require(rs.shared.modules.library)

-- locations: collect all field names
local fields = {}
local samples = {}
for k, v in pairs(lib.locations) do
	if type(v) == "table" then
		for kk, vv in pairs(v) do
			fields[kk] = (fields[kk] or 0) + 1
			if type(vv) == "number" and (kk:lower():find("level") or kk:lower():find("require") or kk:lower():find("unlock")) then
				samples[#samples + 1] = tostring(k) .. "." .. tostring(kk) .. "=" .. tostring(vv)
			end
		end
	end
end
local fk = {}
for k, n in pairs(fields) do
	fk[#fk + 1] = tostring(k) .. ":" .. n
end
table.sort(fk)
log("location fields:", table.concat(fk, ", "))
log("level-ish samples:", table.concat(samples, " | "))

local spr = rs.shared.modules:FindFirstChild("SharedPlayerRestrictions")
log("SharedPlayerRestrictions", tostring(spr))
if spr then
	local okS, src = pcall(decompile, spr)
	if okS then
		writefile("fisch_ref/SharedPlayerRestrictions.lua", src)
		log("decompiled SPR", #src)
	end
	local ok, m = pcall(require, spr)
	log("SPR require", ok, type(m))
	if ok and type(m) == "table" then
		local ks = {}
		for k, v in pairs(m) do
			ks[#ks + 1] = tostring(k) .. ":" .. type(v)
		end
		log("SPR keys", table.concat(ks, ", "))
	end
end

-- search shared modules for zone-unlock-related helpers
local function scan(mod, depth)
	if depth > 2 then
		return
	end
	for _, c in ipairs(mod:GetChildren()) do
		if c:IsA("ModuleScript") then
			local n = c.Name:lower()
			if n:find("zone") or n:find("restrict") or n:find("unlock") or n:find("region") or n:find("access") or n:find("level") then
				log("mod match", c:GetFullName())
			end
		end
		if c.Name == "modules" or c.Name == "shared" then
			scan(c, depth + 1)
		end
	end
end
scan(rs.shared, 0)

-- check the other player's zone ObjectValue
for _, plr in ipairs(game.Players:GetPlayers()) do
	if plr ~= game.Players.LocalPlayer and plr.Character then
		local z = plr.Character:FindFirstChild("zone")
		log("other", plr.Name, "zone", tostring(z), z and z:IsA("ObjectValue") and tostring(z.Value) or "", z and z:IsA("ObjectValue") and z.Value and z.Value:GetFullName() or "")
		local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
		log("other", plr.Name, "pos", hrp and tostring(hrp.Position) or "nil")
	end
end
log("done7")
