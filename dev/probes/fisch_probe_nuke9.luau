local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[nk9]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local ok, mod = pcall(function() return require(RS.client.legacyControllers.Items.Nukes.NukeController) end)
if not (ok and type(mod) == "table") then log("no module") return end
local head = mod.StartMinigame and mod.StartMinigame._handlerListHead
local handler = head and head._fn
if type(handler) ~= "function" then log("no handler") return end
local ups = getupvalues(handler)
local function dumpConsts(fn, label)
	if type(fn) ~= "function" then log(label .. " not fn: " .. tostring(fn)) return end
	local cs = getconstants(fn)
	log("== " .. label .. " consts(" .. #cs .. ") ==")
	local line = ""
	for i, v in ipairs(cs) do
		local piece = i .. ":" .. tostring(v) .. " | "
		if #line + #piece > 200 then log("  " .. line) line = "" end
		line ..= piece
	end
	if #line > 0 then log("  " .. line) end
end
dumpConsts(handler, "handler")
if ups[3] then dumpConsts(ups[3], "up3 fn") end
log("up[5] contents:")
if type(ups[5]) == "table" then for k, v in pairs(ups[5]) do log("  " .. tostring(k) .. " = " .. tostring(v):sub(1, 80)) end end
for _, ui in ipairs({ 8, 9, 10, 11, 13 }) do
	local t = ups[ui]
	if type(t) == "table" then
		local ks = {}
		for k, v in pairs(t) do ks[#ks + 1] = tostring(k) .. ":" .. type(v) end
		log("up[" .. ui .. "] keys: " .. table.concat(ks, ", "):sub(1, 600))
	end
end
for i, v in ipairs(ups) do
	if type(v) ~= "table" and type(v) ~= "function" then log("up[" .. i .. "] = " .. tostring(v)) end
end
