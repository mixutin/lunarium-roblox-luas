local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[nkg]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local pg = LP:FindFirstChild("PlayerGui")
local ng = pg and pg:FindFirstChild("NukeMinigame")
if not ng then log("no NukeMinigame") return end
log("NukeMinigame:", ng.ClassName, "Enabled=", tostring(ng.Enabled), "Parent=", tostring(ng.Parent and ng.Parent.Name), "ResetOnSpawn=", tostring(ng.ResetOnSpawn))
local function dump(obj, indent, depth)
	if depth > 3 then return end
	for _, c in ipairs(obj:GetChildren()) do
		local extra = ""
		if c:IsA("ImageLabel") or c:IsA("ImageButton") or c:IsA("Frame") or c:IsA("TextLabel") then
			extra = string.format(" visible=%s size=%s pos=%s rot=%.1f", tostring(c.Visible), tostring(c.Size), tostring(c.Position), c:IsA("GuiObject") and (c.Rotation or 0) or 0)
			if c:IsA("TextLabel") then extra ..= " text=" .. tostring(c.Text):sub(1, 20) end
		elseif c:IsA("Sound") then
			extra = " soundid=" .. tostring(c.SoundId):sub(1, 40)
		end
		log(string.rep("  ", indent) .. c.Name .. " [" .. c.ClassName .. "]" .. extra)
		dump(c, indent + 1, depth + 1)
	end
end
dump(ng, 1, 0)
-- attributes on the gui & descendants
for _, d in ipairs(ng:GetDescendants()) do
	local at = d:GetAttributes()
	if next(at) then
		local t = {}
		for k, v in pairs(at) do t[#t + 1] = tostring(k) .. "=" .. tostring(v) end
		log("attrs " .. d.Name .. ":", table.concat(t, ", "))
	end
end
