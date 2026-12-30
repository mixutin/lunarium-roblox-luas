local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[bt2]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local net = rs.packages.Net
	local rf = net:FindFirstChild("RF/PuzzleButtonService/RequestState")
	local names = { "MoosewoodButton", "RoslitButton", "ForsakenButton", "SnowcapButton", "AncientIslesButton" }
	for _, n in ipairs(names) do
		local ok, res = pcall(function() return rf:InvokeServer(n) end)
		log("state", n, ok, tostring(res), typeof(res))
	end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	log("char", tostring(char), "hrp pos", hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil")
	local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
	local buttons = north and north.Puzzles and north.Puzzles.HardPuzzle and north.Puzzles.HardPuzzle.Buttons
	if buttons then
		for _, n in ipairs(names) do
			local b = buttons:FindFirstChild(n)
			if b then
				local button = b:FindFirstChild("Button")
				local prompt = button and button:FindFirstChild("Prompt")
				local pos = button and button:IsA("BasePart") and button.Position
				log("btn", n, "button=" .. tostring(button), "prompt=" .. tostring(prompt), "en=" .. tostring(prompt and prompt.Enabled), "pos=" .. tostring(pos), "maxDist=" .. tostring(prompt and prompt.MaxActivationDistance), "hold=" .. tostring(prompt and prompt.HoldDuration), "style=" .. tostring(prompt and prompt.Style), "btnColor=" .. tostring(button and button.Color))
				local cs = game:GetService("CollectionService")
				local tags = {}
				for _, t in ipairs(cs:GetTags(b)) do tags[#tags + 1] = t end
				log("   tags:", table.concat(tags, ","))
			else
				log("btn missing", n)
			end
		end
	end
	-- look at Roslit button surroundings & the puzzle hands? check the shared "HardPuzzle" behaviour hints: any attributes on folder
	if buttons then
		local a = {}
		for k, v in pairs(buttons:GetAttributes()) do a[#a + 1] = tostring(k) .. "=" .. tostring(v) end
		log("buttons folder attrs:", table.concat(a, ","), "#kids=" .. #buttons:GetChildren())
	end
end)
log("done ok=", okAll, tostring(errAll))
