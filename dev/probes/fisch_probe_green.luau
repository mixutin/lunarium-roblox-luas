local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[gr]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local ws = workspace
local lp = game.Players.LocalPlayer
local net = rs.packages.Net
local names = {}
for _, c in ipairs(net:GetChildren()) do
	local n = c.Name:lower()
	if n:find("mining") or n:find("ore") or n:find("pickaxe") or n:find("dialog") or n:find("north") or n:find("puzzle") then
		names[#names + 1] = c.Name .. ":" .. c.ClassName
	end
end
log("net matches:", #names, table.concat(names, ", "))
-- find Pickaxe tool in RS
local found = {}
for _, d in ipairs(rs:GetDescendants()) do
	if d:IsA("Tool") and d.Name:lower():find("pickaxe") then
		found[#found + 1] = d:GetFullName()
	end
end
log("RS Pickaxe tools:", #found, table.concat(found, " | "))
-- player tools
local tools = {}
for _, c in ipairs(lp:FindFirstChild("Backpack"):GetChildren()) do
	if c:IsA("Tool") and (c.Name:lower():find("pickaxe") or c.Name:lower():find("totem") or c.Name:lower():find("crystal") or c.Name:lower():find("heaven")) then
		tools[#tools + 1] = "bp:" .. c.Name
	end
end
local char = lp.Character
if char then
	for _, c in ipairs(char:GetChildren()) do
		if c:IsA("Tool") and (c.Name:lower():find("pickaxe") or c.Name:lower():find("totem") or c.Name:lower():find("crystal") or c.Name:lower():find("heaven")) then
			tools[#tools + 1] = "eq:" .. c.Name
		end
	end
end
log("player pickaxe/totem tools:", table.concat(tools, ","))
-- world.npcs near summit
local w = ws:FindFirstChild("world")
local npcs = w and w:FindFirstChild("npcs")
local nearSummit = {}
if npcs then
	for _, c in ipairs(npcs:GetChildren()) do
		local ok, pv = pcall(function() return c:GetPivot().Position end)
		if ok and pv and (pv - Vector3.new(19922, 1140, 5351)).Magnitude < 120 then
			nearSummit[#nearSummit + 1] = c.Name .. "@" .. tostring(pv)
		end
	end
end
log("npcs near summit:", table.concat(nearSummit, " | "))
-- try talking to NPC "???"
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local saved = hrp and hrp.CFrame
if npcs and char and hrp then
	local npc = nil
	for _, c in ipairs(npcs:GetChildren()) do
		if c.Name == "???" then
			local ok, pv = pcall(function() return c:GetPivot().Position end)
			if ok and pv and (pv - Vector3.new(19870, 452, 5555)).Magnitude < 30 then
				npc = c
				break
			end
		end
	end
	if npc then
		local pv = npc:GetPivot().Position
		log("teleporting to NPC ??? at", tostring(pv))
		char:PivotTo(CFrame.new(pv + Vector3.new(0, 3, 5)))
		task.wait(1.2)
		local prompt
		for _, d in ipairs(npc:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				prompt = d
				break
			end
		end
		if prompt then
			local pg = lp:FindFirstChild("PlayerGui")
			local before = {}
			for _, c in ipairs(pg:GetChildren()) do before[c.Name] = true end
			local okF, errF = pcall(fireproximityprompt, prompt)
			log("fired Talk prompt", okF, tostring(errF), "dist=" .. tostring((hrp.Position - pv).Magnitude))
			task.wait(1.5)
			local newOnes = {}
			for _, c in ipairs(pg:GetChildren()) do
				if not before[c.Name] then
					newOnes[#newOnes + 1] = c.Name .. ":" .. c.ClassName
				end
			end
			log("new PlayerGui after talk:", table.concat(newOnes, ", "))
			-- dump visible text labels in new guis
			for _, g in ipairs(pg:GetChildren()) do
				if g:IsA("ScreenGui") and g.Enabled and not before[g.Name] then
					local texts = {}
					for _, d in ipairs(g:GetDescendants()) do
						if d:IsA("TextLabel") or d:IsA("TextButton") then
							local t = d.Text
							if type(t) == "string" and #t > 0 and #texts < 20 then
								texts[#texts + 1] = d.Name .. "=" .. t:sub(1, 60)
							end
						end
					end
					log("GUI", g.Name, table.concat(texts, " | "))
				end
			end
			-- also check existing dialog guis for visibility changes
			for _, name in ipairs({ "Dialog", "dialog", "MESSAGEUI", "DialogueWindowUI", "Tutorial_Alt" }) do
				local g = pg:FindFirstChild(name)
				if g then
					log("existing gui", name, g.ClassName, "enabled=" .. tostring(g.Enabled), "visible=" .. tostring(g.Visible))
				end
			end
		else
			log("no prompt on NPC ???")
		end
		char:PivotTo(saved)
	else
		log("NPC ??? not found near cavern")
	end
end
log("done")
