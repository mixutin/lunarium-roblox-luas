local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[ox3]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local lp = game.Players.LocalPlayer
local needles = { "OxygenPeaks", "Refill Station", "RefillStation", "OxygenTank3Equipped", "Refill" }
local hits = {}
for _, root in ipairs({ rs:FindFirstChild("client"), rs:FindFirstChild("shared"), lp:FindFirstChild("PlayerScripts"), workspace }) do
	if root then
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then
				local ok, bc = pcall(getscriptbytecode, d)
				if ok and type(bc) == "string" then
					for _, n in ipairs(needles) do
						if string.find(bc, n, 1, true) then
							hits[d] = (hits[d] or "") .. n .. ","
						end
					end
				end
			end
		end
	end
end
for d, n in pairs(hits) do
	log("HIT", d:GetFullName(), "->", n)
end
-- look for resource values in attributes on workspace / character / player
local function scanAttrs(inst, label)
	local a = {}
	for k, v in pairs(inst:GetAttributes()) do
		local lk = tostring(k):lower()
		if lk:find("resource") or lk:find("oxygen") or lk:find("peak") or lk:find("cold") or lk:find("heat") then
			a[#a + 1] = tostring(k) .. "=" .. tostring(v)
		end
	end
	if #a > 0 then
		log(label, "attrs:", table.concat(a, ","))
	end
end
scanAttrs(workspace, "workspace")
if lp.Character then scanAttrs(lp.Character, "char") end
scanAttrs(lp, "lp")
-- search PlayerGui for oxygen UI (hud)
local pg = lp:FindFirstChild("PlayerGui")
for _, d in ipairs(pg:GetDescendants()) do
	local lname = d.Name:lower()
	if lname:find("oxygen") or lname:find("resource") and d:IsA("Frame") then
		if #tostring(d:GetFullName()) < 120 then
			log("gui node", d:GetFullName(), d.ClassName)
		end
	end
end
log("done")
