local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[sk]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local ok, dc = pcall(function() return require(RS.client.legacyControllers.DataController) end)
local inv = ok and dc.InventoryReplicator.Data.Inventory or {}
local keyCount = {}
local favLike = {}
for k, v in pairs(inv) do
	if type(v) == "table" then
		local sub = v.sub
		if type(sub) == "table" then
			for sk, sv in pairs(sub) do
				local name = tostring(sk)
				keyCount[name] = (keyCount[name] or 0) + 1
				if name:lower():find("fav") or name:lower():find("lock") or name:lower():find("keep") or name:lower():find("protect") or name:lower():find("sell") then
					favLike[#favLike + 1] = tostring(v.name) .. ":" .. name .. "=" .. tostring(sv)
				end
			end
		end
		for tk, tv in pairs(v) do
			if type(tk) == "string" and (tk:lower():find("fav") or tk:lower():find("lock")) then
				favLike[#favLike + 1] = tostring(v.name) .. " top:" .. tk .. "=" .. tostring(tv)
			end
		end
	end
end
local t = {}
for k, n in pairs(keyCount) do t[#t + 1] = k .. " x" .. n end
table.sort(t)
log("sub keys across inventory:", table.concat(t, ", "):sub(1, 600))
log("fav-like:", #favLike, table.concat(favLike, " | "):sub(1, 400))
-- the Garden Snail if present
for k, v in pairs(inv) do
	if tostring(k):find("Garden Snail") then
		local s = {}
		for kk, vv in pairs(v.sub or {}) do s[#s + 1] = tostring(kk) .. "=" .. tostring(vv) end
		log("snail", tostring(k), table.concat(s, ", "))
	end
end
