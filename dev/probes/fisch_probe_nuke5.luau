local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[nk5]", table.concat(parts, " "))
end
local pg = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")
local kids = {}
for _, c in ipairs(pg:GetChildren()) do kids[#kids + 1] = c.Name .. "(" .. c.ClassName:sub(1, 4) .. ")" end
table.sort(kids)
log("PlayerGui:", table.concat(kids, ", "):sub(1, 900))
local ng = pg:FindFirstChild("NukeMinigame")
log("NukeMinigame:", tostring(ng), ng and tostring(ng.Enabled) or "", ng and tostring(ng.Visible) or "")
if ng then
	local function find(root, name)
		for _, d in ipairs(root:GetDescendants()) do if d.Name == name then return d end end
	end
	local center = ng:FindFirstChild("Center")
	local marker = center and center:FindFirstChild("Marker")
	local pointer = marker and marker:FindFirstChild("Pointer")
	local timer = ng:FindFirstChild("Timer")
	log("center=", tostring(center), "marker=", tostring(marker), "pointer=", tostring(pointer), "timer=", tostring(timer))
	if pointer then log("pointer.Rotation=", tostring(pointer.Rotation), "marker.Rotation=", tostring(marker and marker.Rotation), "timer.Visible=", tostring(timer and timer.Visible), "timer.Label=", tostring(timer and timer:FindFirstChild("Label") and timer.Label.Text)) end
end
