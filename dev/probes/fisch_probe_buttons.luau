local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[bt]", table.concat(parts, " "))
end
local ws = workspace
local rs = game.ReplicatedStorage
local hits = {}
for _, d in ipairs(ws:GetDescendants()) do
	if d:IsA("BasePart") or d:IsA("Model") or d:IsA("Folder") then
		local btn = d:FindFirstChild("Button")
		if btn then
			local prompt = btn:FindFirstChild("Prompt")
			local ok, pv = pcall(function() return d:GetPivot().Position end)
			hits[#hits + 1] = d:GetFullName() .. " [" .. d.ClassName .. "] pos=" .. tostring(ok and pv) .. " prompt=" .. tostring(prompt ~= nil) .. " enabled=" .. tostring(prompt and prompt.Enabled) .. " color=" .. tostring(btn:IsA("BasePart") and btn.Color)
			if #hits > 30 then break end
		end
	end
end
log("Button-child objects:", #hits)
for _, h in ipairs(hits) do
	log("  " .. h)
end
-- npcs list all names+positions
local w = ws:FindFirstChild("world")
local npcs = w and w:FindFirstChild("npcs")
local all = {}
if npcs then
	for _, c in ipairs(npcs:GetChildren()) do
		local ok, pv = pcall(function() return c:GetPivot().Position end)
		all[#all + 1] = c.Name .. "@" .. (ok and pv and string.format("%.0f,%.0f,%.0f", pv.X, pv.Y, pv.Z) or "?")
	end
end
log("world.npcs total", #all, table.concat(all, " | "))
-- NPC ??? descendant prompts
if npcs then
	for _, c in ipairs(npcs:GetChildren()) do
		if c.Name == "???" then
			local ok, pv = pcall(function() return c:GetPivot().Position end)
			if ok and pv and (pv - Vector3.new(19870, 452, 5555)).Magnitude < 40 then
				local pr = {}
				for _, d in ipairs(c:GetDescendants()) do
					if d:IsA("ProximityPrompt") then
						pr[#pr + 1] = d:GetFullName() .. "|" .. tostring(d.ObjectText) .. "|" .. tostring(d.ActionText) .. "|en=" .. tostring(d.Enabled)
					elseif d:IsA("BoolValue") or d:IsA("StringValue") then
						pr[#pr + 1] = d.Name .. "=" .. tostring(d.Value)
					end
				end
				log("NPC ??? pieces:", table.concat(pr, " || "))
			end
		end
	end
end
log("done")
