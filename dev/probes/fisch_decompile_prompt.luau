local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pr]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local legacy = rs.client:FindFirstChild("legacy")
local sps = legacy and legacy:FindFirstChild("StarterPlayerScripts")
if sps then
	local names = {}
	for _, c in ipairs(sps:GetChildren()) do
		if #names < 60 then names[#names + 1] = c.Name .. ":" .. c.ClassName end
	end
	log("legacy.StarterPlayerScripts:", #sps:GetChildren(), table.concat(names, ", "))
	local p = sps:FindFirstChild("prompt")
	if p then
		local ok, src = pcall(decompile, p)
		if ok and type(src) == "string" then
			writefile("fisch_ref/legacy_prompt.lua", src)
			log("decompiled prompt", #src)
		else
			log("fail", tostring(src))
		end
	end
end
-- also the items library for energy crystal entries
local lib = require(rs.shared.modules.library)
local items = lib.items
if type(items) == "table" then
	for k, v in pairs(items) do
		local nm = type(v) == "table" and tostring(v.Name or k) or tostring(k)
		if nm:lower():find("energy crystal") or nm:lower():find("shard") then
			log("item", tostring(k), type(v))
			if type(v) == "table" then
				local ks = {}
				for kk, vv in pairs(v) do
					if type(vv) ~= "table" then
						ks[#ks + 1] = tostring(kk) .. "=" .. tostring(vv)
					else
						ks[#ks + 1] = tostring(kk) .. "={table}"
					end
				end
				log("  " .. table.concat(ks, " | "))
			end
		end
	end
end
log("done")
