local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[sp2]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local lc = rs.client:FindFirstChild("legacyControllers")
local shop = lc and lc:FindFirstChild("Shop")
if shop then
	log("Shop", shop.ClassName)
	local function list(inst, prefix, depth)
		for _, c in ipairs(inst:GetChildren()) do
			log("  " .. prefix .. c.Name .. ":" .. c.ClassName)
			if depth < 2 and (#c:GetChildren() > 0) then
				list(c, prefix .. "  ", depth + 1)
			end
		end
	end
	list(shop, "", 0)
end
-- bytecode search for View [ / CanPurchase / GetPrice / PromptTemplate
local needles = { "View [", "CanPurchase", "GetPrice", "NorthExp", "Red Energy Crystal", "Energy Crystal" }
local roots = { rs:FindFirstChild("client"), rs:FindFirstChild("shared"), game.Players.LocalPlayer:FindFirstChild("PlayerScripts"), workspace }
local hits = {}
for _, root in ipairs(roots) do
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
-- world events folder
local w = workspace:FindFirstChild("world")
local events = w and w:FindFirstChild("events")
if events then
	local names = {}
	for _, c in ipairs(events:GetChildren()) do
		if #names < 60 then names[#names + 1] = c.Name .. ":" .. c.ClassName end
	end
	log("world.events:", table.concat(names, ", "))
end
log("avalanche attr:", tostring(workspace:GetAttribute("Avalanche")))
log("done")
