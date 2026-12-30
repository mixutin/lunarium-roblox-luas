local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[ec]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local lc = rs.client:FindFirstChild("legacyControllers")
local names = {}
if lc then
	for _, c in ipairs(lc:GetChildren()) do
		local n = c.Name:lower()
		if n:find("environment") or n:find("resource") or n:find("oxygen") or n:find("status") or n:find("effect") then
			names[#names + 1] = c.Name .. ":" .. c.ClassName
		end
	end
end
log("controllers:", table.concat(names, ", "))
local function dump(inst, file)
	if not inst then log("missing", file) return end
	local ok, src = pcall(decompile, inst)
	if ok and type(src) == "string" then
		writefile("fisch_ref/" .. file, src)
		log("ok", file, #src)
	else
		log("fail", file, tostring(src))
	end
end
local erc = lc and lc:FindFirstChild("EnvironmentResourceController")
if erc then
	dump(erc, "EnvironmentResourceController.lua")
	-- also dump children if folder
	if #erc:GetChildren() > 0 then
		for _, c in ipairs(erc:GetChildren()) do
			if c:IsA("LuaSourceContainer") then
				dump(c, "EnvironmentResourceController_" .. c.Name .. ".lua")
			end
		end
	end
end
log("done")
