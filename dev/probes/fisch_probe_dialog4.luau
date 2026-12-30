local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[dg4]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local lp = game.Players.LocalPlayer
local needles = { "clientdialog", "dialogstart", "dialogprompt", "PromptTriggered" }
local hits = {}
for _, root in ipairs({ rs:FindFirstChild("client"), rs:FindFirstChild("shared"), lp:FindFirstChild("PlayerScripts"), workspace }) do
	if root then
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then
				local ok, bc = pcall(getscriptbytecode, d)
				if ok and type(bc) == "string" then
					for _, n in ipairs(needles) do
						if string.find(bc, n, 1, true) then
							hits[d] = (hits[d] or "") .. n .. ","
						end
					end
				end
			end
		end
	end
end
for d, n in pairs(hits) do
	log("HIT", d:GetFullName(), "->", n)
end
-- inspect ??? npc model contents
local npcs = workspace.world and workspace.world.npcs
local npc
if npcs then
	for _, c in ipairs(npcs:GetChildren()) do
		if c.Name == "???" then
			local ok, pv = pcall(function() return c:GetPivot().Position end)
			if ok and pv and (pv - Vector3.new(19870, 452, 5555)).Magnitude < 30 then
				npc = c
				break
			end
		end
	end
end
if npc then
	local list = {}
	for _, d in ipairs(npc:GetDescendants()) do
		if #list < 40 then
			list[#list + 1] = d:GetFullName():sub(#npc:GetFullName() + 2) .. "[" .. d.ClassName .. "]"
		end
	end
	log("npc ??? contents:", table.concat(list, " | "))
	local a = {}
	for k, v in pairs(npc:GetAttributes()) do a[#a + 1] = tostring(k) .. "=" .. tostring(v) end
	log("npc ??? attrs:", table.concat(a, ","))
end
-- events children
local events = rs:FindFirstChild("events")
if events then
	local list = {}
	for _, c in ipairs(events:GetChildren()) do
		local n = c.Name:lower()
		if n:find("dialog") then
			list[#list + 1] = c.Name .. ":" .. c.ClassName
		end
	end
	log("events dialog:", table.concat(list, ", "))
end
log("done")
