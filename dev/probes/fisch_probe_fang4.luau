local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fg4]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local net = RS.packages.Net
local names = {}
for _, c in ipairs(net:GetChildren()) do if c.Name:lower():find("craft") or c.Name:lower():find("recipe") then names[#names + 1] = c.Name .. ":" .. c.ClassName end end
table.sort(names)
log("craft/recipe remotes:", table.concat(names, ", "):sub(1, 700))
if getgenv().__fg4Running then log("busy") return end
getgenv().__fg4Running = true
task.spawn(function()
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then log("no char") getgenv().__fg4Running = nil return end
	hrp.CFrame = CFrame.new(-3158, -741, 1680)
	task.wait(1.5)
	local rc = workspace:FindFirstChild("RodCrafting")
	local prompt = rc and rc:FindFirstChild("InteractPart") and rc.InteractPart:FindFirstChild("prompt")
	if not prompt then
		for _, d in ipairs(rc:GetDescendants()) do if d:IsA("ProximityPrompt") then prompt = d break end end
	end
	log("prompt:", tostring(prompt))
	if prompt then
		pcall(fireproximityprompt, prompt)
		task.wait(1.2)
	end
	local pg = LP:FindFirstChild("PlayerGui")
	local guis = {}
	for _, c in ipairs(pg:GetChildren()) do
		if c:IsA("ScreenGui") and c.Enabled then
			local hasCraft = false
			for _, d in ipairs(c:GetDescendants()) do
				if (d.Name:lower():find("craft") or d.Name:lower():find("recipe") or (d:IsA("TextLabel") and tostring(d.Text):lower():find("forgotten"))) then hasCraft = true break end
			end
			if c.Name:lower():find("craft") or hasCraft then guis[#guis + 1] = c end
		end
	end
	log("enabled craft guis:", #guis)
	for _, g in ipairs(guis) do
		log("gui:", g.Name, g.ClassName)
		local count = 0
		for _, d in ipairs(g:GetDescendants()) do
			if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("ImageButton") then
				local txt = ""
				if d:IsA("TextLabel") or d:IsA("TextButton") then txt = tostring(d.Text):sub(1, 40) end
				if count < 40 and (txt ~= "" or d:IsA("TextButton") or d:IsA("ImageButton")) then
					count += 1
					log(string.format("  %s [%s] text=%q vis=%s pos=%s", d:GetFullName():sub(1, 70), d.ClassName, txt, tostring(d.Visible), tostring(d.AbsolutePosition)))
				end
			end
		end
		-- list first levels of children
		local top = {}
		for _, c in ipairs(g:GetChildren()) do top[#top + 1] = c.Name .. "[" .. c.ClassName:sub(1, 6) .. "]" end
		log("  top children:", table.concat(top, ", "):sub(1, 400))
	end
	getgenv().__fg4Running = nil
end)
