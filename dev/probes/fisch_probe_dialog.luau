local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[dg]", table.concat(parts, " "))
end
local ws = workspace
local lp = game.Players.LocalPlayer
local char = lp.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local w = ws:FindFirstChild("world")
local npcs = w and w:FindFirstChild("npcs")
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
if npc and char and hrp then
	local saved = hrp.CFrame
	local pv = npc:GetPivot().Position
	char:PivotTo(CFrame.new(pv + Vector3.new(0, 3, 5)))
	task.wait(1.0)
	local prompt
	for _, d in ipairs(npc:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			prompt = d
			break
		end
	end
	log("prompt", tostring(prompt), prompt and (tostring(prompt.ObjectText) .. "/" .. tostring(prompt.ActionText)) or "")
	local pg = lp:FindFirstChild("PlayerGui")
	if prompt then
		local ok, err = pcall(fireproximityprompt, prompt)
		log("fired", ok, tostring(err))
	end
	for i = 1, 8 do
		task.wait(0.6)
		local pieces = {}
		for _, c in ipairs(char:GetChildren()) do
			if c.Name == "dialogline" or c.Name == "responseline" or c.Name == "dialoglink" then
				local text = ""
				if c.Name == "dialogline" then
					local t = c:FindFirstChild("title")
					text = t and tostring(t.Text):sub(1, 80) or ""
				end
				pieces[#pieces + 1] = c.Name .. (text ~= "" and ("=" .. text) or "")
			end
		end
		local opts = pg:FindFirstChild("options")
		if opts then
			local btns = {}
			for _, d in ipairs(opts:GetDescendants()) do
				if d:IsA("TextButton") or d:IsA("GuiButton") then
					local lbl = ""
					for _, cc in ipairs(d:GetDescendants()) do
						if cc:IsA("TextLabel") and cc.Text ~= "" then
							lbl = cc.Text:sub(1, 40)
							break
						end
					end
					if d:IsA("TextButton") and d.Text ~= "" then lbl = d.Text:sub(1, 40) end
					btns[#btns + 1] = d.Name .. "(" .. lbl .. ")"
				end
			end
			pieces[#pieces + 1] = "OPTIONS[" .. #btns .. "]=" .. table.concat(btns, ",")
		end
		log("t" .. i, table.concat(pieces, " | "), "enabled=" .. tostring(prompt and prompt.Enabled))
	end
	-- list all gui names that might hold dialog
	local guis = {}
	for _, c in ipairs(pg:GetChildren()) do
		if c:IsA("ScreenGui") then
			guis[#guis + 1] = c.Name .. (c.Enabled and "" or "(off)")
		end
	end
	log("PlayerGui screens:", table.concat(guis, ", "))
	char:PivotTo(saved)
else
	log("npc not found")
end
-- distinct prompt texts in workspace
local counts = {}
for _, d in ipairs(ws:GetDescendants()) do
	if d:IsA("ProximityPrompt") then
		local key = tostring(d.ObjectText) .. " / " .. tostring(d.ActionText)
		counts[key] = (counts[key] or 0) + 1
	end
end
local list = {}
for k, v in pairs(counts) do
	list[#list + 1] = k .. " x" .. v
end
table.sort(list)
log("prompt kinds(" .. #list .. "):", table.concat(list, " || "))
log("done")
