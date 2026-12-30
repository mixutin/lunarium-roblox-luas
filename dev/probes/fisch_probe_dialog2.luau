local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[dg2]", table.concat(parts, " "))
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
log("lp UseNewDialogueUI attr:", tostring(lp:GetAttribute("UseNewDialogueUI")))
if npc and char and hrp then
	local saved = hrp.CFrame
	local pv = npc:GetPivot().Position
	char:PivotTo(CFrame.new(pv + Vector3.new(0, 3, 4)))
	task.wait(1.0)
	local prompt
	for _, d in ipairs(npc:GetDescendants()) do
		if d:IsA("ProximityPrompt") then prompt = d; break end
	end
	if prompt then
		log("prompt props: HoldDuration=" .. tostring(prompt.HoldDuration), "MaxDist=" .. tostring(prompt.MaxActivationDistance), "Key=" .. tostring(prompt.KeyboardKeyCode), "enabled=" .. tostring(prompt.Enabled), "style=" .. tostring(prompt.Style), "LOS=" .. tostring(prompt.RequiresLineOfSight), "dist=" .. tostring((hrp.Position - prompt.Parent.Position).Magnitude))
		local events = game.ReplicatedStorage:FindFirstChild("events")
		local ds = events and events:FindFirstChild("dialogstart")
		log("events.dialogstart:", tostring(ds), ds and ds.ClassName or "")
		local ok, err = pcall(fireproximityprompt, prompt)
		log("fireproximityprompt", ok, tostring(err))
		for i = 1, 5 do
			task.wait(0.8)
			local pg = lp:FindFirstChild("PlayerGui")
			local texts = {}
			for _, gname in ipairs({ "Subtitles", "CutsceneDialog", "options" }) do
				local g = pg:FindFirstChild(gname)
				if g then
					local ts = {}
					for _, d in ipairs(g:GetDescendants()) do
						if d:IsA("TextLabel") or d:IsA("TextButton") then
							local t = d.Text
							if type(t) == "string" and #t > 0 and #ts < 6 then
								ts[#ts + 1] = d.Name .. "=" .. t:sub(1, 50)
							end
						end
					end
					texts[#texts + 1] = gname .. "(" .. tostring(g.Enabled) .. "):" .. table.concat(ts, ";")
				end
			end
			local dlink = char:FindFirstChild("dialoglink")
			log("t" .. i, "dialoglink=" .. tostring(dlink ~= nil), table.concat(texts, " || "))
		end
		-- if options exist, list buttons
		local pg = lp:FindFirstChild("PlayerGui")
		local opts = pg and pg:FindFirstChild("options")
		if opts then
			for _, d in ipairs(opts:GetDescendants()) do
				if d:IsA("TextButton") or d:IsA("ImageButton") then
					log("  option btn", d:GetFullName(), tostring(d.Text ~= nil and d.Text or ""))
				end
			end
		end
	end
	char:PivotTo(saved)
else
	log("npc not found")
end
log("done")
