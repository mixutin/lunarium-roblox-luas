local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgn]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
if getgenv().__fgnRunning then log("busy") return end
getgenv().__fgnRunning = true
task.spawn(function()
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then log("no char") getgenv().__fgnRunning = nil return end
	char:PivotTo(CFrame.new(-3158, -741, 1682))
	task.wait(1.5)
	local rc = workspace:FindFirstChild("RodCrafting")
	local prompt = rc and rc:FindFirstChild("InteractPart") and rc.InteractPart:FindFirstChild("prompt")
	log("prompt=", tostring(prompt))
	if prompt then pcall(fireproximityprompt, prompt) task.wait(1.2) end
	local pg = LP:FindFirstChild("PlayerGui")
	local craft = pg.hud and pg.hud.safezone and pg.hud.safezone.crafting
	log("crafting visible=", craft and tostring(craft.Visible))
	if not craft or not craft.Visible then log("crafting UI not visible") getgenv().__fgnRunning = nil return end
	local rods = craft.items.Rods
	local target
	for _, c in ipairs(rods:GetChildren()) do
		if c:IsA("ImageButton") and c.Name == "Rod Of The Forgotten Fang" then target = c break end
	end
	if not target then log("no target") getgenv().__fgnRunning = nil return end
	pcall(function() firesignal(target.MouseButton1Click) end)
	pcall(function() firesignal(target.Activated) end)
	task.wait(0.8)
	local prev = craft.preview
	local function state(tag)
		local mats = {}
		for _, c in ipairs(prev.list:GetChildren()) do
			if c:IsA("GuiObject") and c.Name ~= "ItemTemplate" then
				local a = c:FindFirstChild("amount")
				mats[#mats + 1] = c.Name .. ":" .. (a and tostring(a.Text) or "?")
			end
		end
		log(tag, "title=" .. tostring(prev.itempreview.rodtitle.Text), "mats=" .. table.concat(mats, ","), "cost=" .. tostring(prev.Cost.Text), "locked=" .. tostring(prev.Craft.locked.Visible), "crafted=" .. tostring(prev.Craft.crafted.Visible), "craftActive=" .. tostring(prev.Craft.Active), "craftVisible=" .. tostring(prev.Craft.Visible))
	end
	state("before")
	local craftBtn = prev.Craft
	pcall(function() firesignal(craftBtn.MouseButton1Click) end)
	pcall(function() firesignal(craftBtn.Activated) end)
	task.wait(1.0)
	state("after")
	-- check for any new visible prompt / confirmation
	local over = pg:FindFirstChild("over")
	log("over gui:", tostring(over))
	if over then
		local list = {}
		for _, d in ipairs(over:GetDescendants()) do
			if d:IsA("TextLabel") or d:IsA("TextButton") then
				local vis = d.Visible
				local p = d.Parent
				while p and p ~= over do if p:IsA("GuiObject") and not p.Visible then vis = false end p = p.Parent end
				if vis then list[#list + 1] = d:GetFullName():sub(7, 80) .. "=" .. tostring(d.Text):sub(1, 30) end
			end
		end
		log("over visible texts:", table.concat(list, " | "):sub(1, 500))
	end
	local RS = game:GetService("ReplicatedStorage")
	local ok, sdh = pcall(function() return require(RS.shared.modules.SharedDataHelper) end)
	if ok and sdh and sdh.indexNewFormat then
		local ok2, res = pcall(function() return sdh.indexNewFormat(LP, { "Rods", "Rod Of The Forgotten Fang" }) end)
		log("owns rod:", ok2, tostring(res))
	end
	getgenv().__fgnRunning = nil
end)
