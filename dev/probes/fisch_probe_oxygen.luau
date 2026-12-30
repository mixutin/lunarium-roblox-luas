local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[ox]", table.concat(parts, " "))
end
local ws = workspace
local lp = game.Players.LocalPlayer
local rs = game.ReplicatedStorage
local char = lp.Character
log("char attrs:", (function()
	local a = {}
	for k, v in pairs(char:GetAttributes()) do a[#a + 1] = tostring(k) .. "=" .. tostring(v) end
	return table.concat(a, ",")
end)())
log("lp attrs:", (function()
	local a = {}
	for k, v in pairs(lp:GetAttributes()) do a[#a + 1] = tostring(k) .. "=" .. tostring(v) end
	return table.concat(a, ",")
end)())
local bp = lp:FindFirstChild("Backpack")
local tools = {}
for _, c in ipairs(bp:GetChildren()) do
	if c:IsA("Tool") and (c.Name:lower():find("oxygen") or c.Name:lower():find("tank") or c.Name:lower():find("survey") or c.Name:lower():find("cloak")) then
		tools[#tools + 1] = c.Name
	end
end
if char then
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("Tool") and (c.Name:lower():find("oxygen") or c.Name:lower():find("tank") or c.Name:lower():find("survey") or c.Name:lower():find("cloak")) then
			tools[#tools + 1] = "[eq]" .. c.Name
		end
	end
end
log("oxygen-ish tools:", table.concat(tools, ", "))
local inter = ws.world and ws.world.interactables
if inter then
	for _, c in ipairs(inter:GetChildren()) do
		if c.Name:lower():find("oxygen tank") or c.Name:lower():find("refill") then
			local p = c:FindFirstChildWhichIsA("ProximityPrompt", true)
			local pos = c:GetPivot().Position
			log("interactable", c.Name, "pos=" .. string.format("%.1f,%.1f,%.1f", pos.X, pos.Y, pos.Z), "prompt=" .. tostring(p and (tostring(p.ObjectText) .. "/" .. tostring(p.ActionText) .. " en=" .. tostring(p.Enabled))))
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("StringValue") or d:IsA("NumberValue") then
					log("   value", d.Name, "=", tostring(d.Value))
				end
			end
		end
	end
end
-- oxygen related values in data
local okL, lpd = pcall(require, rs.client.modules.legacyLocalPlayerData)
if okL then
	local data = lpd.fetch()
	if data then
		local hits = {}
		for _, d in ipairs(data:GetDescendants()) do
			if d:IsA("ValueBase") and (d.Name:lower():find("oxygen") or d.Name:lower():find("tank") or d.Name:lower():find("warm") or d.Name:lower():find("cloak") or d.Name:lower():find("cold") or d.Name:lower():find("heat")) then
				hits[#hits + 1] = d:GetFullName():sub(#data:GetFullName() + 2) .. "=" .. tostring(d.Value)
			end
		end
		log("data oxygen hits:", table.concat(hits, " | "))
	end
end
-- search player gui LowOxygen / HeatTemperature
local pg = lp:FindFirstChild("PlayerGui")
for _, n in ipairs({ "LowOxygen", "FrostTemperature", "HeatTemperature" }) do
	local g = pg:FindFirstChild(n)
	if g then
		local txts = {}
		for _, d in ipairs(g:GetDescendants()) do
			if d:IsA("TextLabel") and d.Text ~= "" and #txts < 5 then txts[#txts + 1] = d.Name .. "=" .. d.Text:sub(1, 40) end
			if d:IsA("Frame") and d.Name:lower():find("bar") then txts[#txts + 1] = d.Name .. " size=" .. tostring(d.Size.X.Scale) end
		end
		log("gui", n, "enabled=" .. tostring(g.Enabled), table.concat(txts, " | "))
	end
end
log("done")
