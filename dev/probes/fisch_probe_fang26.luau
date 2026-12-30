local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgq]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local hits = {}
for _, d in ipairs(RS:GetDescendants()) do
	if d.Name:lower():find("craft") and (d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("BindableEvent") or d:IsA("BindableFunction")) then
		hits[#hits + 1] = d:GetFullName() .. ":" .. d.ClassName:sub(1, 12)
	end
end
table.sort(hits)
log("RS remotes w/ craft(" .. #hits .. "): " .. table.concat(hits, " | "):sub(1, 1500))
local kids = {}
for _, c in ipairs(RS:GetChildren()) do kids[#kids + 1] = c.Name .. "[" .. c.ClassName:sub(1, 6) .. "]" end
log("RS children:", table.concat(kids, ", "):sub(1, 600))
local ev = RS:FindFirstChild("events")
if ev then
	local names = {}
	for _, c in ipairs(ev:GetChildren()) do names[#names + 1] = c.Name .. "[" .. c.ClassName:sub(1, 4) .. "]" end
	log("events(" .. #names .. "): " .. table.concat(names, ", "):sub(1, 800))
end
