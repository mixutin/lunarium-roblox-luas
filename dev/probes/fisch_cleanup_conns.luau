local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fclean]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local rc = require(rs.client.legacyControllers.ReelController)
local sig = rc.OnReelCreated
log("sig type", type(sig), typeof(sig))
local function describe(t, depth, prefix)
	if depth > 2 then return end
	for k, v in pairs(t) do
		local tv = type(v)
		if tv == "function" then
			local ok, s = pcall(function()
				local src, line = debug.info(v, "sl")
				return tostring(src) .. ":" .. tostring(line)
			end)
			log(prefix .. tostring(k), "function", ok and s or "?")
		elseif tv == "table" then
			log(prefix .. tostring(k), "table", #v)
			describe(v, depth + 1, prefix .. tostring(k) .. ".")
		else
			log(prefix .. tostring(k), tv, tostring(v))
		end
	end
end
describe(sig, 0, "sig.")

-- try getconnections
local ok, conns = pcall(getconnections, sig)
log("getconnections", ok, type(conns), ok and #conns or tostring(conns))
if ok and type(conns) == "table" then
	for i, c in ipairs(conns) do
		local fn = c.Function or c.func
		local info = "?"
		if type(fn) == "function" then
			local ok2, s = pcall(function()
				return tostring(debug.info(fn, "s")) .. ":" .. tostring(debug.info(fn, "l"))
			end)
			info = ok2 and s or "?"
		end
		log("conn", i, type(fn), info, "enabled", tostring(c.Enabled or c.enabled), "keys", table.concat((function() local ks = {} for k in pairs(c) do ks[#ks + 1] = tostring(k) end return ks end)(), ","))
	end
end
