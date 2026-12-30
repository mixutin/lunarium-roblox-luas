local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[tp]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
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
for _, n in ipairs({ "ToolPrompt", "LabelLevelRequirement", "RodBodyModel", "ConditionalHide", "QuestPropController" }) do
	dump(comps:FindFirstChild(n), n .. ".lua")
end
local lc = rs.client:FindFirstChild("legacyControllers")
if lc then
	for _, c in ipairs(lc:GetChildren()) do
		local n = c.Name:lower()
		if n:find("rod") or n:find("shop") or n:find("prompt") or n:find("buy") then
			log("legacyController", c.Name)
		end
	end
end
-- search strings in rs.client for "PromptTemplate" / "700" etc. Search bytecode for "PromptTemplate"
local needles = { "PromptTemplate", "RodShop", "RodDisplay", "PurchaseRod", "BuyRod", "TryBuyRod" }
local hits = {}
for _, d in ipairs(rs.client:GetDescendants()) do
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
for d, n in pairs(hits) do
	log("HIT", d:GetFullName(), "->", n)
end
log("done")
