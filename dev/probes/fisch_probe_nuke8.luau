local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[nk8]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local ok, mod = pcall(function() return require(RS.client.legacyControllers.Items.Nukes.NukeController) end)
if not (ok and type(mod) == "table") then log("no module") return end
local visited = {}
local function short(v)
	local s = tostring(v)
	if s:match("^function") or s:match("^table") then return s end
	return string.format("%q", s):sub(1, 70) .. "(" .. type(v) .. ")"
end
local function inspectFn(fn, label, depth)
	if type(fn) ~= "function" or depth > 2 or visited[fn] then return end
	visited[fn] = true
	log(string.rep(">", depth) .. label)
	local okI, info = pcall(debug.getinfo, fn)
	if okI and type(info) == "table" then
		log("  info line=" .. tostring(info.currentline) .. " nups=" .. tostring(info.nups) .. " params=" .. tostring(info.numparams))
	end
	local okC, cs = pcall(getconstants, fn)
	if okC and type(cs) == "table" then
		local out = {}
		for i, v in ipairs(cs) do out[#out + 1] = i .. ":" .. short(v) end
		log("  consts(" .. #cs .. "): " .. table.concat(out, ", "):sub(1, 700))
	end
	local okU, us = pcall(getupvalues, fn)
	if okU and type(us) == "table" then
		for i, v in ipairs(us) do
			if type(v) == "function" then
				log("  up[" .. i .. "] = " .. tostring(v))
				inspectFn(v, "up[" .. i .. "] of " .. label, depth + 1)
			elseif type(v) == "table" then
				local keys = {}
				for k, vv in pairs(v) do
					if #keys < 20 then keys[#keys + 1] = tostring(k) .. "=" .. short(vv):sub(1, 30) end
				end
				log("  up[" .. i .. "] table: " .. table.concat(keys, ", "):sub(1, 400))
			else
				log("  up[" .. i .. "] = " .. short(v))
			end
		end
	end
end
inspectFn(mod.Start, "Start", 0)
local head = mod.StartMinigame and mod.StartMinigame._handlerListHead
if head and head._fn then inspectFn(head._fn, "StartMinigame handler", 0) end
-- nuke-related remotes
local names = {}
for _, container in ipairs({ RS:FindFirstChild("events"), RS:FindFirstChild("packages") and RS.packages:FindFirstChild("Net") }) do
	if container then
		for _, c in ipairs(container:GetChildren()) do
			if c.Name:lower():find("nuke") then names[#names + 1] = (container == RS.events and "events." or "net.") .. c.Name .. ":" .. c.ClassName:sub(1, 6) end
		end
	end
end
table.sort(names)
log("nuke remotes: " .. table.concat(names, ", "):sub(1, 900))
