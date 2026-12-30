local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pb]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local ws = workspace
local function dump(inst, file)
	if not inst then
		log("missing", file)
		return
	end
	local ok, src = pcall(decompile, inst)
	if ok and type(src) == "string" then
		writefile("fisch_ref/" .. file, src)
		log("ok", file, #src)
	else
		log("fail", file, tostring(src))
	end
end
local comps = rs.client:FindFirstChild("components")
dump(comps:FindFirstChild("PuzzleButton"), "PuzzleButton.lua")
dump(comps:FindFirstChild("Ore"), "Ore.lua")
dump(comps:FindFirstChild("Mineable"), "Mineable.lua")
-- puzzle button state
local net = rs.packages.Net
local req = net:FindFirstChild("RF/PuzzleButtonService/RequestState")
if req then
	local ok, st = pcall(function() return req:InvokeServer() end)
	log("PuzzleButtonService state ok=", ok, type(st))
	if ok and type(st) == "table" then
		local out = {}
		for k, v in pairs(st) do
			if type(v) == "table" then
				local sub = {}
				for kk, vv in pairs(v) do sub[#sub + 1] = tostring(kk) .. "=" .. tostring(vv) end
				out[#out + 1] = tostring(k) .. "{" .. table.concat(sub, ",") .. "}"
			else
				out[#out + 1] = tostring(k) .. "=" .. tostring(v)
			end
		end
		log("state:", table.concat(out, " | "))
	end
end
local cs = game:GetService("CollectionService")
local tagged = cs:GetTagged("PuzzleButton")
log("tagged PuzzleButton:", #tagged)
for _, t in ipairs(tagged) do
	local ok, pv = pcall(function() return t:GetPivot().Position end)
	log("  btn", t:GetFullName(), tostring(ok and pv))
end
-- world.npcs "???" and Hikers
local w = ws:FindFirstChild("world")
local npcs = w and w:FindFirstChild("npcs")
if npcs then
	for _, c in ipairs(npcs:GetChildren()) do
		if c.Name == "???" or c.Name:lower():find("hiker") then
			local ok, pv = pcall(function() return c:GetPivot().Position end)
			local pr = {}
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					pr[#pr + 1] = tostring(d.ActionText) .. "/" .. tostring(d.ObjectText) .. " en=" .. tostring(d.Enabled)
				end
			end
			log("npc", c.Name, tostring(ok and pv), table.concat(pr, ";"))
		end
	end
end
log("done")
