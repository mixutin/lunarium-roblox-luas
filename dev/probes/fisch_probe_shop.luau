local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[sp]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local lc = rs.client:FindFirstChild("legacyControllers")
local shop = lc and lc:FindFirstChild("Shop")
if shop then
	log("Shop", shop.ClassName, #shop:GetChildren())
	local list = {}
	for _, c in ipairs(shop:GetChildren()) do
		if #list < 30 then
			list[#list + 1] = c.Name .. ":" .. c.ClassName
		end
	end
	log("Shop kids:", table.concat(list, ", "))
end
-- find rod shop prompts in ReplicatedStorage templates / client content
local hits = {}
for _, d in ipairs(rs:GetDescendants()) do
	if d:IsA("ProximityPrompt") then
		local s = (tostring(d.ActionText) .. " " .. tostring(d.ObjectText) .. " " .. d:GetFullName()):lower()
		if s:find("c$") or s:find("view") or s:find("buy") or s:find("heaven") then
			hits[#hits + 1] = d:GetFullName() .. " | " .. tostring(d.ObjectText) .. " | " .. tostring(d.ActionText)
			if #hits > 12 then break end
		end
	end
end
log("RS prompts:", #hits, table.concat(hits, " || "))
log("done")
