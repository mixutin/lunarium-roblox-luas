local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fn2]", table.concat(parts, " "))
end
local needles = { "NorthExp", "PurchaseShard", "DialogHas3Shards", "NorthFinalPuzzleService", "Energy Crystal", "Shard" }
local hits = {}
local scanned = 0
local roots = { workspace, game.ReplicatedFirst, game.StarterGui, game.Players.LocalPlayer:FindFirstChild("PlayerGui") }
local function scan(root)
	if not root then return end
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("LuaSourceContainer") then
			scanned += 1
			local ok, bc = pcall(getscriptbytecode, d)
			if ok and type(bc) == "string" then
				for _, n in ipairs(needles) do
					if n ~= "Shard" and string.find(bc, n, 1, true) then
						hits[d] = (hits[d] or "") .. n .. ","
					end
				end
			end
		end
	end
end
for _, r in ipairs(roots) do
	pcall(scan, r)
end
log("scanned", scanned, "hits", (function() local c = 0 for _ in pairs(hits) do c += 1 end return c end)())
for d, n in pairs(hits) do
	log("HIT", d:GetFullName(), "->", n)
end
-- Also: search for the crystal models in ALL of workspace (any map) with ItemName attr
local items = {}
for _, d in ipairs(workspace:GetDescendants()) do
	local nm = d:IsA("Model") and d:GetAttribute("ItemName")
	if nm and tostring(nm):find("Crystal") then
		items[#items + 1] = d:GetFullName() .. " [" .. tostring(nm) .. "]"
	end
end
log("crystal item models:", #items, table.concat(items, " | "))
-- Avalanche attribute
log("Avalanche attr:", tostring(workspace:GetAttribute("Avalanche")))
-- search map folders for anything named like "Final" / "Peak" / "Shrine" / "Altar"
local map = workspace.world and workspace.world:FindFirstChild("map")
if map then
	for _, d in ipairs(map:GetDescendants()) do
		local n = d.Name:lower()
		if (n:find("final") or n:find("peak") or n:find("northfinal") or n == "shards" or n:find("puzzle")) and #d:GetChildren() > 0 then
			if d:GetFullName():lower():find("north") or d:GetFullName():lower():find("glacial") or n:find("final") or n:find("puzzle") then
				log("map node", d:GetFullName(), d.ClassName)
			end
		end
	end
end
log("done")
