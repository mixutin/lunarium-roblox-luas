local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fh]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local needles = { "Heaven's Rod", "Heavens Rod", "NorthFinalPuzzleDoor", "Energy Crystal", "GatesOpened" }
local roots = { rs:FindFirstChild("client"), rs:FindFirstChild("shared"), game.Players.LocalPlayer:FindFirstChild("PlayerScripts"), workspace }
local hits = {}
local scanned = 0
for _, root in ipairs(roots) do
	if root then
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then
				scanned += 1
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
log("scanned", scanned, "hits", (function() local c = 0 for _ in pairs(hits) do c += 1 end return c end)())
for d, n in pairs(hits) do
	log("HIT", d:GetFullName(), "->", n)
end
log("done")
