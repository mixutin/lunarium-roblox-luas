local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[er]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local mod = rs.shared.modules:FindFirstChild("EnvironmentResources")
if mod then
	local ok, src = pcall(decompile, mod)
	if ok and type(src) == "string" then
		writefile("fisch_ref/EnvironmentResources.lua", src)
		log("decompiled", #src)
	else
		log("fail", tostring(src))
	end
end
-- refill station notify title default text
local inter = workspace.world and workspace.world.interactables
if inter then
	for _, c in ipairs(inter:GetChildren()) do
		if c.Name == "Refill Station" then
			local n = c:FindFirstChild("notify")
			local t = n and n:FindFirstChild("title")
			log("notify title text:", tostring(t and t.Text))
			break
		end
	end
end
log("done")
