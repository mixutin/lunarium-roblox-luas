local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fdecomp2]", table.concat(parts, " "))
end

local OUT = "fisch_ref/"
pcall(makefolder, "fisch_ref")

local rs = game:GetService("ReplicatedStorage")
local client = rs:FindFirstChild("client")
local legacy = client and client:FindFirstChild("legacyControllers")
local init = client and client:FindFirstChild("initClient")
local shared = rs:FindFirstChild("shared")
local mods = shared and shared:FindFirstChild("modules")

local targets = {}
local function add(name, obj)
	if obj then
		targets[#targets + 1] = { name = name, obj = obj }
	end
end

local function addTree(prefix, root)
	if not root then
		return
	end
	add(prefix, root)
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("ModuleScript") or d:IsA("Script") or d:IsA("LocalScript") then
			local rel = d:GetFullName():sub(#root:GetFullName() + 2):gsub("[^%w_]+", "_")
			add(prefix .. "_" .. rel, d)
		end
	end
end

addTree("legacy_ReelController", legacy and legacy:FindFirstChild("ReelController"))
addTree("legacy_FishingRodController", legacy and legacy:FindFirstChild("FishingRodController"))
add("init_ReelController", init and init:FindFirstChild("ReelController"))
add("init_FishingRodController", init and init:FindFirstChild("FishingRodController"))
local fishing = mods and mods:FindFirstChild("fishing")
local rodres = fishing and fishing:FindFirstChild("rodresources")
add("rodClient", rodres and rodres:FindFirstChild("rodClient"))
add("fishing_module", fishing)

local packages = rs:FindFirstChild("packages")
local net = packages and packages:FindFirstChild("Net")
add("Net", net)

local okW = 0
local failW = 0
for _, t in ipairs(targets) do
	local ok, src = pcall(decompile, t.obj)
	if ok and type(src) == "string" then
		local path = OUT .. t.name .. ".lua"
		local okW2, errW = pcall(writefile, path, src)
		if okW2 then
			okW = okW + 1
		else
			failW = failW + 1
			log("write fail", t.name, tostring(errW))
		end
		log("ok", t.name, #src)
	else
		log("decompile fail", t.name, tostring(src))
	end
end
log("done ok=" .. okW .. " fail=" .. failW)

-- Also dump the PlayerScripts copy of rodClient if present
local lp = game.Players.LocalPlayer
local backpack = lp:FindFirstChild("Backpack")
if backpack then
	for _, t in ipairs(backpack:GetChildren()) do
		if t:IsA("Tool") then
			local rc = t:FindFirstChild("rodClient")
			if rc and not t:GetAttribute("DumpedRef") then
				t:SetAttribute("DumpedRef", true)
				local ok, src = pcall(decompile, rc)
				if ok and type(src) == "string" then
					local p = OUT .. "tool_" .. t.Name:gsub("[^%w_]", "_") .. "_rodClient.lua"
					local ok2, err2 = pcall(writefile, p, src)
					log("tool rodClient", t.Name, #src, tostring(ok2), tostring(err2))
				end
			end
		end
	end
end
