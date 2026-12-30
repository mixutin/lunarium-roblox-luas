local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pz3]", table.concat(parts, " "))
end
local lp = game.Players.LocalPlayer
local ws = workspace
local rs = game.ReplicatedStorage
local cs = game:GetService("CollectionService")

local function attrs(inst)
	local out = {}
	for k, v in pairs(inst:GetAttributes()) do
		out[#out + 1] = k .. "=" .. tostring(v)
	end
	table.sort(out)
	return table.concat(out, ",")
end

local tele = cs:GetTagged("Teleport")
log("Teleport-tagged count", #tele)
for _, c in ipairs(tele) do
	log("  tele", c:GetFullName(), "| attrs:", attrs(c))
end
log("labelLevelReq tagged", #cs:GetTagged("LabelLevelRequirement"))
for _, c in ipairs(cs:GetTagged("LabelLevelRequirement")) do
	log("  llr", c:GetFullName(), "| attrs:", attrs(c), "| text:", tostring(c:IsA("TextLabel") and c.Text or ""))
end

-- probe library keys
local lib = rs.shared.modules.library
local ok, res = pcall(require, lib)
log("library require ok=", ok, type(res))
if ok and type(res) == "table" then
	local keys = {}
	for k, v in pairs(res) do
		keys[#keys + 1] = tostring(k) .. ":" .. type(v)
	end
	table.sort(keys)
	log("library keys", table.concat(keys, ", "))
end

-- probe Worlds module
local wok, worlds = pcall(require, rs.shared.modules.Worlds)
log("Worlds ok=", wok, type(worlds))
if wok and type(worlds) == "table" then
	local keys = {}
	for k, v in pairs(worlds) do
		keys[#keys + 1] = tostring(k)
	end
	log("Worlds keys", table.concat(keys, ", "))
	if type(worlds.WorldStats) == "table" then
		for k, v in pairs(worlds.WorldStats) do
			if type(v) == "table" then
				local ks = {}
				for kk, vv in pairs(v) do
					if type(vv) ~= "table" then
						ks[#ks + 1] = tostring(kk) .. "=" .. tostring(vv)
					end
				end
				log("  world", tostring(k), table.concat(ks, ", "))
			end
		end
	end
end

-- any workspace children with 'teleport' in name?
local count = 0
for _, c in ipairs(ws:GetChildren()) do
	local n = c.Name:lower()
	if n:find("zone") or n:find("teleport") or n:find("travel") or n:find("fast") then
		count += 1
		log("ws child", c.Name, c.ClassName)
	end
end
-- look for prompt text patterns in world with "level" or "unlock"
local found = 0
for _, d in ipairs(ws:GetDescendants()) do
	if found >= 25 then
		break
	end
	if d:IsA("TextLabel") or d:IsA("ProximityPrompt") then
		local okT, txt = pcall(function()
			return d:IsA("TextLabel") and d.Text or d.ActionText
		end)
		if okT and type(txt) == "string" and (txt:lower():find("level") or txt:lower():find("unlock") or txt:lower():find("zone")) then
			found += 1
			log("worldtxt", d:GetFullName(), "|", txt, "| attrs:", attrs(d))
		end
	end
end
-- player's level + any zone-related attributes on player
log("level", tostring(lp:FindFirstChild("leaderstats") and lp.leaderstats:FindFirstChild("Level") and lp.leaderstats.Level.Value))
log("done3")
