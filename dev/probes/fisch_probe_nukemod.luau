local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[nkm]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
for _, nm in ipairs({ "NukeController", "NorthstarNukeController", "AtomicNukeController" }) do
	local ok, mod = pcall(function()
		return require(RS.client.legacyControllers.Items.Nukes[nm])
	end)
	log(nm, "ok=", ok, type(mod))
	if ok and type(mod) == "table" then
		local keys = {}
		for k, v in pairs(mod) do keys[#keys + 1] = tostring(k) .. ":" .. type(v) end
		table.sort(keys)
		log("  keys:", table.concat(keys, ", "):sub(1, 500))
		local mt = getmetatable(mod)
		if mt then
			local mk = {}
			for k, v in pairs(mt) do mk[#mk + 1] = tostring(k) .. ":" .. type(v) end
			log("  meta:", table.concat(mk, ", "):sub(1, 300))
		end
	end
end
local LP = game:GetService("Players").LocalPlayer
local bp = LP:FindFirstChild("Backpack")
for _, c in ipairs(bp:GetChildren()) do
	if c:IsA("Tool") and c.Name:lower():find("nuke") then
		local kids = {}
		for _, d in ipairs(c:GetChildren()) do kids[#kids + 1] = d.Name .. ":" .. d.ClassName:sub(1, 4) end
		log("tool", c.Name, "children:", table.concat(kids, ", "):sub(1, 200))
	end
end
