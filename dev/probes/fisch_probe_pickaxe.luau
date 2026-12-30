local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pkx]", table.concat(parts, " "))
end
local lp = game.Players.LocalPlayer
local bp = lp:FindFirstChild("Backpack")
local pk = bp and bp:FindFirstChild("Pickaxe")
local char = lp.Character
if not pk and char then
	pk = char:FindFirstChild("Pickaxe")
end
log("pickaxe", tostring(pk))
if pk then
	for _, d in ipairs(pk:GetDescendants()) do
		log("  child", d:GetFullName(), d.ClassName)
		if d:IsA("LuaSourceContainer") then
			local ok, src = pcall(decompile, d)
			if ok and type(src) == "string" then
				writefile("fisch_ref/PickaxeToolScript.lua", src)
				log("  decompiled ok", #src)
			else
				local okB, bc = pcall(getscriptbytecode, d)
				log("  decompile fail", tostring(src), "bytecode", okB, type(bc) == "string" and #bc or 0)
			end
		elseif d:IsA("ValueBase") then
			log("  value", d.Name, "=", tostring(d.Value))
		end
	end
	local attrs = {}
	for k, v in pairs(pk:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
	log("attrs:", table.concat(attrs, ","))
end
log("done")
