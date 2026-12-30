local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[tnt2]", table.concat(parts, " "))
end
local ws = workspace
local cs = game:GetService("CollectionService")

local function attrs(inst)
	local out = {}
	for k, v in pairs(inst:GetAttributes()) do
		out[#out + 1] = tostring(k) .. "=" .. tostring(v)
	end
	table.sort(out)
	return table.concat(out, ",")
end

local function describe(inst, maxDepth, depth, maxChildren)
	depth = depth or 0
	maxDepth = maxDepth or 2
	maxChildren = maxChildren or 12
	if not inst then
		return
	end
	local pad = string.rep("  ", depth)
	local tags = {}
	for _, t in ipairs(cs:GetTags(inst)) do
		tags[#tags + 1] = t
	end
	log(pad .. inst.Name .. " [" .. inst.ClassName .. "] attrs{" .. attrs(inst) .. "} tags{" .. table.concat(tags, ",") .. "} #ch=" .. #inst:GetChildren())
	if inst:IsA("BasePart") then
		log(pad .. "  pos=" .. tostring(inst.Position) .. " size=" .. tostring(inst.Size))
	end
	if depth >= maxDepth then
		return
	end
	for i, c in ipairs(inst:GetChildren()) do
		if i > maxChildren then
			log(pad .. "  ... (" .. (#inst:GetChildren() - maxChildren) .. " more)")
			break
		end
		describe(c, maxDepth, depth + 1, maxChildren)
	end
end

local fs = ws.world.map:FindFirstChild("Forsaken Shores")
log("Forsaken Shores", tostring(fs))
if fs then
	for _, c in ipairs(fs:GetChildren()) do
		log("FS child", c.Name, "[" .. c.ClassName .. "] #ch=" .. #c:GetChildren() .. " attrs{" .. attrs(c) .. "}")
	end
	local actives = fs:FindFirstChild("Actives")
	if actives then
		describe(actives, 3, 0, 14)
	end
	local levers = fs:FindFirstChild("Levers") or (actives and actives:FindFirstChild("Levers"))
	if levers then
		log("--- Levers full ---")
		for _, lv in ipairs(levers:GetChildren()) do
			describe(lv, 2, 0, 14)
		end
	end
end
-- scripts/components referencing levers? check tags on levers
log("done")
