local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf5]", table.concat(parts, " "))
end
log("globals:", "hookfunction=" .. type(hookfunction), "hookmetamethod=" .. type(hookmetamethod), "getloadedmodules=" .. type(getloadedmodules), "getgc=" .. type(getgc), "getconnections=" .. type(getconnections), "firesignal=" .. type(firesignal), "getcallingscript=" .. type(getcallingscript), "getscriptbytecode=" .. type(getscriptbytecode), "dumpstring=" .. type(dumpstring), "string.dump=" .. type(string.dump), "clonefunction=" .. type(clonefunction), "getrawmetatable=" .. type(getrawmetatable), "setreadonly=" .. type(setreadonly), "writefile=" .. type(writefile), "base64=" .. type(base64), "crypt=" .. type(crypt), "syn=" .. type(syn), "request=" .. type(request))
if type(getloadedmodules) == "function" then
	local ok, mods = pcall(getloadedmodules)
	if ok and type(mods) == "table" then
		log("loaded modules count:", #mods)
		local names = {}
		for _, m in ipairs(mods) do
			if type(m) == "table" then
				for k, v in pairs(m) do
					if type(v) == "function" then
						local okI, info = pcall(debug.getinfo, v)
						if okI and type(info) == "table" and info.source then
							names[#names + 1] = tostring(info.source):sub(1, 80) .. " (" .. tostring(k) .. ")"
							break
						end
					end
				end
			end
		end
		table.sort(names)
		log("module sources sample:", table.concat(names, " | "):sub(1, 1200))
	else
		log("getloadedmodules err:", tostring(mods))
	end
end
-- shared class/core modules
local shared = game:GetService("ReplicatedStorage"):FindFirstChild("Shared")
for _, folderName in ipairs({ "Classes", "Core", "Math", "Treadmill" }) do
	local f = shared:FindFirstChild(folderName)
	if f then
		local t = {}
		for _, d in ipairs(f:GetDescendants()) do
			if d:IsA("ModuleScript") then t[#t + 1] = d:GetFullName():gsub("ReplicatedStorage.Shared.", "") end
		end
		table.sort(t)
		log(folderName .. " modules(" .. #t .. "): " .. table.concat(t, ", "):sub(1, 700))
	end
end
local knifeNames = {}
for _, d in ipairs(shared:GetDescendants()) do
	if d.Name:lower():find("knife") or d.Name:lower():find("throw") then
		if #knifeNames < 30 then knifeNames[#knifeNames + 1] = d:GetFullName():gsub("ReplicatedStorage.Shared.", "") end
	end
end
log("shared knife/throw names(" .. #knifeNames .. "): " .. table.concat(knifeNames, ", "):sub(1, 600))
