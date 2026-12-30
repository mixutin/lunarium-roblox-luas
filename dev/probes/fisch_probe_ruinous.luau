local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[rui]", table.concat(parts, " "))
end
local hits = {}
local prompts = {}
local count = 0
for _, d in ipairs(workspace:GetDescendants()) do
	count += 1
	local n = d.Name
	if n:lower():find("ruinous") or n:lower():find("oath") or n:lower():find("passage") or n:lower():find("chapel") then
		local extra = ""
		if d:IsA("BasePart") then extra = string.format(" pos=%.0f,%.0f,%.0f", d.Position.X, d.Position.Y, d.Position.Z)
		elseif d:IsA("Model") and d.PrimaryPart then extra = string.format(" pos=%.0f,%.0f,%.0f", d.PrimaryPart.Position.X, d.PrimaryPart.Position.Y, d.PrimaryPart.Position.Z) end
		if #hits < 40 then hits[#hits + 1] = d:GetFullName():sub(1, 110) .. " [" .. d.ClassName .. "]" .. extra end
	end
	if d:IsA("ProximityPrompt") then
		local txt = (tostring(d.ActionText) .. " " .. tostring(d.ObjectText)):lower()
		if txt:find("oath") or txt:find("ruin") or txt:find("chapel") or txt:find("offer") or txt:find("altar") then
			if #prompts < 25 then
				local pp = d.Parent
				local pos = ""
				if pp and pp:IsA("BasePart") then pos = string.format("%.0f,%.0f,%.0f", pp.Position.X, pp.Position.Y, pp.Position.Z) end
				prompts[#prompts + 1] = string.format("%s | action=%q object=%q | at %s | hold=%.2f dist=%.1f enabled=%s", d:GetFullName():sub(1, 90), tostring(d.ActionText), tostring(d.ObjectText), pos, d.HoldDuration or 0, d.MaxActivationDistance or 0, tostring(d.Enabled))
			end
		end
	end
end
log("scanned", count)
for i = 1, #hits do log("  " .. hits[i]) end
log("prompts matching:", #prompts)
for i = 1, #prompts do log("  P " .. prompts[i]) end
