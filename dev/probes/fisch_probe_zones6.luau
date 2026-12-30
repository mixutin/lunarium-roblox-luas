local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pz6]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local zmod = rs.shared.modules.library.fish:FindFirstChild("zones")
log("zones module", tostring(zmod), zmod and zmod.ClassName or "")
if zmod then
	local okS, src = pcall(decompile, zmod)
	if okS and type(src) == "string" then
		writefile("fisch_ref/zones_fish.lua", src)
		log("decompiled", #src)
	end
	local ok, z = pcall(require, zmod)
	log("require ok", ok, type(z))
	if ok and type(z) == "table" then
		local count = 0
		local special = {}
		for k, v in pairs(z) do
			count += 1
			if type(v) == "table" then
				local fields = {}
				for kk, vv in pairs(v) do
					if type(vv) ~= "table" then
						fields[#fields + 1] = tostring(kk) .. "=" .. tostring(vv)
					elseif kk ~= "Pool" and kk ~= "PoolNames" then
						local n = 0
						for _ in pairs(vv) do
							n += 1
						end
						fields[#fields + 1] = tostring(kk) .. "={" .. n .. "}"
					end
				end
				local s = table.concat(fields, ", ")
				if s:lower():find("unlock") or s:lower():find("door") or s:lower():find("gate") or s:lower():find("require") or s:lower():find("lock") or s:lower():find("level") then
					special[#special + 1] = k .. " => " .. s
				end
			end
		end
		log("zone pool count", count)
		table.sort(special)
		for _, s in ipairs(special) do
			log("  sp " .. s)
		end
		-- also print all key names (not full entries)
		local names = {}
		for k in pairs(z) do
			names[#names + 1] = tostring(k)
		end
		table.sort(names)
		log("zone names", table.concat(names, " | "))
	end
end
log("done6")
