local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fclean2]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local rc = require(rs.client.legacyControllers.ReelController)
local sig = rc.OnReelCreated
local node = sig._handlerListHead
local i = 0
while node and i < 50 do
	i += 1
	local fn = node._fn
	local info = "?"
	local ups = {}
	if type(fn) == "function" then
		local ok, s = pcall(function()
			return string.format("s=%s l=%s n=%s a=%s", tostring(debug.info(fn, "s")), tostring(debug.info(fn, "l")), tostring(debug.info(fn, "n")), tostring(debug.info(fn, "a")))
		end)
		info = ok and s or "?"
		local okU, n = pcall(debug.info, fn, "u")
		if okU then
			for u = 1, n do
				local okN, name, val = pcall(debug.getupvalue, fn, u)
				if okN then
					ups[#ups + 1] = tostring(name) .. ":" .. type(val)
				end
			end
		end
	end
	log("handler", i, "connected", tostring(node.Connected), info, "ups", table.concat(ups, ","))
	node = node._next
end
log("total handlers", i)
