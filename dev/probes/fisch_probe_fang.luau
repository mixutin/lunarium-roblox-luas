local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fng]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
-- 1) recipes library
local okR, recipes = pcall(function() return require(RS.shared.modules.library.recipes) end)
log("recipes ok=", okR, type(recipes))
if okR and type(recipes) == "table" then
	local keys = {}
	for k in pairs(recipes) do if #keys < 12 then keys[#keys + 1] = tostring(k) end end
	log("recipe top keys:", table.concat(keys, ", "))
	local found = {}
	local function scan(t, path, depth)
		if depth > 4 or type(t) ~= "table" or #found > 12 then return end
		for k, v in pairs(t) do
			local ks = tostring(k)
			if ks:lower():find("fang") or ks:lower():find("forgotten") then
				found[#found + 1] = { path = path .. "." .. ks, v = v }
			end
			if type(v) == "table" then scan(v, path .. "." .. ks, depth + 1) end
		end
	end
	scan(recipes, "recipes", 0)
	for i, f in ipairs(found) do
		if type(f.v) == "table" then
			local parts = {}
			for kk, vv in pairs(f.v) do
				if type(vv) ~= "table" then parts[#parts + 1] = tostring(kk) .. "=" .. tostring(vv):sub(1, 30) else parts[#parts + 1] = tostring(kk) .. "={tbl}" end
			end
			log("recipe", f.path, table.concat(parts, ", "):sub(1, 500))
			for kk, vv in pairs(f.v) do
				if type(vv) == "table" then
					local sub = {}
					local function flat(t, d)
						if d > 2 then return end
						for a, b in pairs(t) do
							if type(b) == "table" then flat(b, d + 1) else sub[#sub + 1] = tostring(a) .. "=" .. tostring(b):sub(1, 30) end
						end
					end
					flat(vv, 0)
					if #sub > 0 then log("   " .. tostring(kk) .. ":", table.concat(sub, ", "):sub(1, 400)) end
				end
			end
		end
	end
	if #found == 0 then log("no fang recipe found in recipes lib") end
end
-- 2) teleport to ancient archives & scan
if getgenv().__fngRunning then log("busy") return end
getgenv().__fngRunning = true
task.spawn(function()
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then log("no char") getgenv().__fngRunning = nil return end
	log("teleporting to Ancient Archives -3137,-781,1853")
	hrp.CFrame = CFrame.new(-3137, -775, 1853)
	task.wait(3.5)
	if not LP.Character or not LP.Character:FindFirstChild("HumanoidRootPart") then log("respawned") getgenv().__fngRunning = nil return end
	hrp = LP.Character.HumanoidRootPart
	local myPos = hrp.Position
	log("pos", string.format("%.0f,%.0f,%.0f", myPos.X, myPos.Y, myPos.Z), "hp", LP.Character:FindFirstChildOfClass("Humanoid") and LP.Character:FindFirstChildOfClass("Humanoid").Health)
	local prompts, found = {}, {}
	for _, d in ipairs(workspace:GetDescendants()) do
		local n = d.Name:lower()
		if n:find("craft") or n:find("archive") or n:find("fang") or n:find("forgotten") then
			if #found < 28 then
				local pos
				if d:IsA("BasePart") then pos = d.Position
				elseif d:IsA("Model") and d.PrimaryPart then pos = d.PrimaryPart.Position end
				found[#found + 1] = d:GetFullName():sub(1, 80) .. " [" .. d.ClassName .. "]" .. (pos and string.format(" (%.0f,%.0f,%.0f) d=%.0f", pos.X, pos.Y, pos.Z, (pos - myPos).Magnitude) or "")
			end
		end
		if d:IsA("ProximityPrompt") then
			local pp = d.Parent
			local pos
			if pp and pp:IsA("BasePart") then pos = pp.Position end
			local dist = pos and (pos - myPos).Magnitude or 9999
			if #prompts < 24 and dist < 220 then
				prompts[#prompts + 1] = string.format("%s | %q / %q | %s | hold=%.2f maxd=%.1f", tostring(pp and pp:GetFullName() or "?"):sub(1, 70), tostring(d.ActionText), tostring(d.ObjectText), pos and string.format("%.0f,%.0f,%.0f d=%.0f", pos.X, pos.Y, pos.Z, dist) or "?", d.HoldDuration or 0, d.MaxActivationDistance or 0)
			end
		end
	end
	log("name matches:", #found)
	for i = 1, math.min(#found, 20) do log("  " .. found[i]) end
	log("prompts within 220:", #prompts)
	for i = 1, #prompts do log("  P " .. prompts[i]) end
	getgenv().__fngRunning = nil
end)
