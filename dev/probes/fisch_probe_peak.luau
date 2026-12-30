local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pk]", table.concat(parts, " "))
end
local ws = workspace
local lp = game.Players.LocalPlayer
local char = lp.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if not (char and hrp) then
	log("no character")
	return
end
local saved = hrp.CFrame
local zp = ws:FindFirstChild("zones") and ws.zones:FindFirstChild("player")
local targetZone
if zp then
	for _, z in ipairs(zp:GetChildren()) do
		if z.Name == "Glacial Grotto" then
			targetZone = z
			break
		end
	end
end
if not targetZone then
	log("no Glacial Grotto zone part")
	return
end
log("teleporting to", tostring(targetZone.Position), "size", tostring(targetZone.Size))
char:PivotTo(CFrame.new(targetZone.Position + Vector3.new(0, 20, 0)))
task.wait(4)
local cs = game:GetService("CollectionService")
local tagged = cs:GetTagged("NorthFinalPuzzle")
log("tagged NorthFinalPuzzle:", #tagged)
for _, inst in ipairs(tagged) do
	log("inst", inst:GetFullName(), inst.ClassName)
	local shards = inst:FindFirstChild("Shards")
	if shards then
		for _, s in ipairs(shards:GetChildren()) do
			local handle = s:FindFirstChild("handle")
			local prompt = handle and handle:FindFirstChild("Prompt")
			log("  shard", s.Name, "pos=" .. tostring(handle and handle.Position), "prompt=" .. tostring(prompt ~= nil), "enabled=" .. tostring(prompt and prompt.Enabled))
		end
	end
end
local prompts = {}
for _, d in ipairs(ws:GetDescendants()) do
	if d:IsA("ProximityPrompt") then
		local s = (tostring(d.ObjectText) .. " " .. tostring(d.ActionText) .. " " .. d:GetFullName()):lower()
		if s:find("heaven") or s:find("crystal") or s:find("northfinal") or s:find("shard") then
			prompts[#prompts + 1] = d:GetFullName() .. " | " .. tostring(d.ObjectText) .. " | " .. tostring(d.ActionText) .. " | enabled=" .. tostring(d.Enabled) .. " | pos=" .. tostring(d.Parent and d.Parent:IsA("BasePart") and d.Parent.Position)
		end
	end
end
log("prompts:", #prompts, table.concat(prompts, " || "))
-- look for models with "Rod" in name near the zone
local rods = {}
for _, d in ipairs(ws:GetDescendants()) do
	if d:IsA("Model") and d.Name:lower():find("rod") and d:FindFirstChildWhichIsA("ProximityPrompt", true) then
		local p = d:FindFirstChildWhichIsA("ProximityPrompt", true)
		rods[#rods + 1] = d:GetFullName() .. " | " .. tostring(p.ObjectText) .. " | " .. tostring(p.ActionText) .. " | enabled=" .. tostring(p.Enabled)
		if #rods > 15 then break end
	end
end
log("rod displays:", #rods, table.concat(rods, " || "))
-- restore
char:PivotTo(saved)
log("restored to", tostring(saved.Position))
log("done")
