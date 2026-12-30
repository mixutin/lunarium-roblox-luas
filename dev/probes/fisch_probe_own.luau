local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[own]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local ok, sdh = pcall(require, RS.shared.modules.SharedDataHelper)
log("sdh ok=", ok, type(sdh), ok and type(sdh.indexNewFormat) or "")
if ok and type(sdh) == "table" and type(sdh.indexNewFormat) == "function" then
	for _, pair in ipairs({ { "Flimsy Rod", "Rods" }, { "Apollo's Sunshot", "Rods" }, { "Rod Of The Forgotten Fang", "Rods" }, { "Heaven's Rod", "Rods" }, { "Ruinous Oath", "Rods" } }) do
		local ok2, res = pcall(function() return sdh.indexNewFormat(LP, { pair[2], pair[1] }) end)
		local desc = type(res)
		if type(res) == "table" or type(res) == "userdata" then
			local bits = {}
			for k, v in pairs(res) do if #bits < 5 then bits[#bits + 1] = tostring(k) .. "=" .. tostring(v) end end
			desc ..= "{" .. table.concat(bits, ",") .. "}"
		elseif res ~= nil then
			desc ..= " value=" .. tostring(res)
		end
		log(pair[1], "ok=", ok2, "res=", desc)
	end
end
local okR, recipes = pcall(function() return require(RS.shared.modules.library.recipes) end)
local rec = okR and recipes["Rod Of The Forgotten Fang"]
log("recipe:", rec and ("Level=" .. tostring(rec.Level) .. " Cost=" .. tostring(rec.Cost) .. " CraftOnce=" .. tostring(rec.CraftOnce)) or "none")
local dc = require(RS.client.legacyControllers.DataController)
local okP, rodData = pcall(function() return dc.PlayerDataReplicator:Index({ "Rods" }) end)
log("PlayerData Rods:", okP, type(rodData))
if okP and type(rodData) == "table" then
	local cnt = 0
	local names = {}
	for k, v in pairs(rodData) do cnt += 1 if cnt <= 12 then names[#names + 1] = tostring(k) .. ":" .. type(v) end end
	log("Rods entries:", cnt, table.concat(names, ", "):sub(1, 400))
end
