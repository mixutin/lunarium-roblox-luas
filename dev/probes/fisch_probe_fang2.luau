local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fg2]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local okDc, dc = pcall(function() return require(RS.client.legacyControllers.DataController) end)
local inv = okDc and dc and dc.InventoryReplicator and dc.InventoryReplicator.Data and dc.InventoryReplicator.Data.Inventory or {}
local hits = {}
local counts = {}
for k, v in pairs(inv) do
	if type(v) == "table" and type(v.name) == "string" then
		local n = v.name
		if n:lower():find("meg") or n:lower():find("lunar") or n:lower():find("fang") or n:lower():find("thread") then
			counts[n] = (counts[n] or 0) + (tonumber(type(v.sub) == "table" and v.sub.Stack or 1) or 1)
		end
	end
end
for n, c in pairs(counts) do hits[#hits + 1] = n .. " x" .. c end
table.sort(hits)
log("inventory mat hits:", table.concat(hits, ", "))
-- items lib entries
local okI, items = pcall(function() return require(RS.shared.modules.library.items) end)
if okI and type(items) == "table" then
	local it = items.Items or items
	for _, name in ipairs({ "Meg's Fang", "Meg's Spine", "Lunar Thread", "Rod Of The Forgotten Fang" }) do
		local e = it[name] or items[name]
		if type(e) == "table" then
			local t = {}
			for kk, vv in pairs(e) do if type(vv) ~= "table" then t[#t + 1] = tostring(kk) .. "=" .. tostring(vv):sub(1, 40) end end
			table.sort(t)
			log("item " .. name .. ":", table.concat(t, ", "):sub(1, 420))
		else
			log("item " .. name .. ": not found in items.Items")
		end
	end
end
-- remotes with craft
local net = RS.packages.Net
local names = {}
for _, c in ipairs(net:GetChildren()) do if c.Name:lower():find("craft") then names[#names + 1] = c.Name .. ":" .. c.ClassName end end
local ev = RS.events
for _, c in ipairs(ev:GetChildren()) do if c.Name:lower():find("craft") then names[#names + 1] = "events." .. c.Name .. ":" .. c.ClassName end end
table.sort(names)
log("craft remotes:", table.concat(names, ", "))
-- RodCrafting model live
local rc = workspace:FindFirstChild("RodCrafting")
log("Workspace.RodCrafting:", tostring(rc), rc and rc.ClassName or "")
if rc then
	for _, d in ipairs(rc:GetDescendants()) do
		if d:IsA("ProximityPrompt") or d:IsA("BasePart") or d:IsA("Script") or d:IsA("RemoteEvent") or d:IsA("StringValue") then
			local extra = ""
			if d:IsA("BasePart") then extra = string.format(" pos=%.0f,%.0f,%.0f", d.Position.X, d.Position.Y, d.Position.Z) end
			if d:IsA("ProximityPrompt") then extra = string.format(" action=%q object=%q maxd=%.1f", d.ActionText, d.ObjectText, d.MaxActivationDistance) end
			log("  rc:", d:GetFullName():sub(1, 90), d.ClassName, extra)
		end
	end
end
