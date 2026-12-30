local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[rr]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local lib = require(rs.shared.modules.library)
	local entry = lib.fish["Red Energy Crystal"]
	log("entry type", type(entry), "req type", type(entry) and type(entry.Requirements))
	if type(entry) == "table" and type(entry.Requirements) == "table" then
		log("REQ KEYS:", (function() local k = {} for kk in pairs(entry.Requirements) do k[#k+1] = tostring(kk) end return table.concat(k, ",") end)())
		local function dump(t, prefix, depth)
			depth = depth or 0
			for k, v in pairs(t) do
				if type(v) == "table" then
					log(prefix .. tostring(k) .. " = {table}")
					if depth < 3 then dump(v, prefix .. "  ", depth + 1) end
				elseif type(v) == "function" then
					local info = "?"
					local okI, res = pcall(function() return debug.info(v, "s") end)
					log(prefix .. tostring(k) .. " = function src=" .. tostring(okI and res or info))
				else
					log(prefix .. tostring(k) .. " = " .. tostring(v))
				end
			end
		end
		dump(entry.Requirements, "  ")
	end
	-- also check other energy crystals requirements & the Heaven's Rod requirements for reference
	for _, nm in ipairs({ "Blue Energy Crystal", "Green Energy Crystal", "Yellow Energy Crystal" }) do
		local e = lib.fish[nm]
		log(nm, "req:", (function()
			if type(e) == "table" and type(e.Requirements) == "table" then
				local k = {}
				for kk, vv in pairs(e.Requirements) do k[#k + 1] = tostring(kk) .. "=" .. (type(vv) == "table" and "{table}" or tostring(vv)) end
				return table.concat(k, ",")
			end
			return "none"
		end)())
	end
	-- decompile FischUtils shared CanPurchase to see how requirements are evaluated
	local fu = rs.shared.utils:FindFirstChild("FischUtils")
	if fu then
		for _, c in ipairs(fu:GetChildren()) do log("FischUtils child", c.Name, c.ClassName) end
		local shared = fu:FindFirstChild("Shared")
		if shared then
			local ok, src = pcall(decompile, shared)
			if ok and type(src) == "string" then
				writefile("fisch_ref/FischUtils_Shared.lua", src)
				log("decompiled FischUtils.Shared", #src)
			end
		end
	end
end)
log("done ok=", okAll, tostring(errAll))
