local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fv]", table.concat(parts, " "))
end
local api = getgenv().LunariumSpace
log("api", type(api), api and api.Version)
if type(api) ~= "table" then
	return
end
local okL, targets = pcall(api.LeverTargets)
log("levers", okL, type(targets), targets and #targets)
if okL and type(targets) == "table" then
	for i, lv in ipairs(targets) do
		if i <= 6 then
			log("  lever", tostring(lv.index), "done=" .. tostring(lv.done), "prompt=" .. tostring(lv.prompt ~= nil), "center=" .. tostring(lv.center))
		end
	end
end
log("fish", "running=" .. tostring(api.Fish and api.Fish.running), "status=" .. tostring(api.Fish and api.Fish.status), "detail=" .. tostring(api.Fish and api.Fish.detail))
local hui = gethui()
local hud = hui and hui:FindFirstChild("LunariumStatusHUD")
log("hud", tostring(hud ~= nil))
if hud then
	for _, d in ipairs(hud:GetDescendants()) do
		if d:IsA("TextLabel") and d.Text ~= "" then
			log("  hud text", tostring(d.Text))
		end
	end
end
local holder = hui and hui:FindFirstChild("HiddenUI")
local names = {}
for _, c in ipairs(hui:GetChildren()) do
	names[#names + 1] = c.Name
end
log("HiddenUI children:", table.concat(names, ", "))
log("done")
