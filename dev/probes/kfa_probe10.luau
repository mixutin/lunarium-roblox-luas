local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf10]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local map = workspace:FindFirstChild("Map")
local bases = map and map:FindFirstChild("Bases")
local myBase = nil
if bases then
	for _, b in ipairs(bases:GetChildren()) do
		if b:GetAttribute("OwnerUserId") == LP.UserId then myBase = b end
	end
end
log("myBase=", myBase and myBase.Name or "nil")
if myBase then
	for _, d in ipairs(myBase:GetDescendants()) do
		local extra = ""
		if d:IsA("BasePart") then
			local pos = d.Position
			local attrs = {}
			for k, v in pairs(d:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 30) end
			extra = string.format(" pos=(%.0f,%.0f,%.0f) size=(%.0f,%.0f,%.0f) canTouch=%s trans=%.2f attrs=[%s]", pos.X, pos.Y, pos.Z, d.Size.X, d.Size.Y, d.Size.Z, tostring(d.CanTouch), d.Transparency, table.concat(attrs, ","))
		elseif d:IsA("ProximityPrompt") then
			extra = string.format(" action=%q object=%q enabled=%s hold=%.1f", tostring(d.ActionText), tostring(d.ObjectText), tostring(d.Enabled), d.HoldDuration or 0)
		elseif d:IsA("ClickDetector") then
			extra = " clickdetector"
		elseif d:IsA("Model") then
			local attrs = {}
			for k, v in pairs(d:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 30) end
			extra = " attrs=[" .. table.concat(attrs, ",") .. "]"
		end
		if d:IsA("BasePart") or d:IsA("ProximityPrompt") or d:IsA("ClickDetector") or d:IsA("Model") then
			local rel = d:GetFullName():gsub("Workspace.Map.Bases." .. myBase.Name .. ".", "")
			if rel:lower():find("tread") or rel:lower():find("dummy") or rel:lower():find("belt") or d:IsA("ProximityPrompt") or d:IsA("ClickDetector") then
				log("  " .. rel .. " [" .. d.ClassName .. "]" .. extra:sub(1, 300))
			end
		end
	end
end
local tp = workspace:FindFirstChild("TreadmillPreload")
if tp then
	local t = {}
	for _, d in ipairs(tp:GetDescendants()) do
		if #t < 20 and (d:IsA("ProximityPrompt") or d:IsA("ClickDetector") or d:IsA("Model") or d:IsA("BasePart")) then
			t[#t + 1] = d:GetFullName():gsub("Workspace.", "") .. "[" .. d.ClassName:sub(1, 6) .. "]"
		end
	end
	log("TreadmillPreload: " .. table.concat(t, ", "):sub(1, 500))
end
log("TreadmillExit attr type=", type(LP:GetAttribute("TreadmillExit")), "value=", tostring(LP:GetAttribute("TreadmillExit")))
log("OnTreadmill=", tostring(LP:GetAttribute("OnTreadmill")), "TreadmillHopAt=", tostring(LP:GetAttribute("TreadmillHopAt")))
local Texts = {}
local pg = LP:FindFirstChild("PlayerGui")
for _, d in ipairs(pg:GetDescendants()) do
	if d:IsA("TextLabel") and d.Visible and d.Text ~= "" and (d.Text:lower():find("tread") or d.Text:lower():find("tap") or d.Text:lower():find("train") or d.Text:lower():find("run")) then
		if #Texts < 12 then Texts[#Texts + 1] = d:GetFullName():sub(8, 90) .. "=" .. string.format("%q", tostring(d.Text):sub(1, 40)) end
	end
end
log("treadmill UI texts: " .. table.concat(Texts, " | "):sub(1, 700))
