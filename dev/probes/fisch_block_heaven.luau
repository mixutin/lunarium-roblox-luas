--=============================================================================
-- Heaven's Rod automation (Northern Summit crystal puzzle)
--=============================================================================

do
	local COLORS_ORDER = { "Blue", "Green", "Yellow", "Red" }
	local BUTTON_NAMES = { "MoosewoodButton", "RoslitButton", "ForsakenButton", "SnowcapButton", "AncientIslesButton" }
	local BUTTON_COORDS = {
		MoosewoodButton = Vector3.new(400, 137, 265),
		RoslitButton = Vector3.new(-1715, 150, 732),
		ForsakenButton = Vector3.new(-2566, 182, 1353),
		SnowcapButton = Vector3.new(2930, 282, 2594),
		AncientIslesButton = Vector3.new(5507, 149, -315),
	}
	local RED_PRICE = 250000
	local ROD_PRICE = 800000

	local netFolder = nil
	local function getNet(name)
		if not netFolder then
			local pk = ReplicatedStorage:FindFirstChild("packages")
			netFolder = pk and pk:FindFirstChild("Net")
		end
		return netFolder and netFolder:FindFirstChild(name) or nil
	end

	local dcMod = nil
	local dcTried = false
	local dcNextTry = 0
	local function getDataController()
		if dcMod then
			return dcMod
		end
		local now = os.clock()
		if dcTried and now < dcNextTry then
			return nil
		end
		dcTried = true
		dcNextTry = now + 3
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.client.legacyControllers.DataController)
		end)
		if ok and type(mod) == "table" then
			dcMod = mod
		end
		return dcMod
	end

	local function countItem(name)
		local dc = getDataController()
		if dc and type(dc.CountItem) == "function" then
			local ok, n = pcall(function()
				return dc.CountItem(name, nil, 10)
			end)
			if ok and type(n) == "number" then
				return n
			end
		end
		return 0
	end

	local function getLocalData()
		local ok, lpd = pcall(function()
			return require(ReplicatedStorage.client.modules.legacyLocalPlayerData)
		end)
		if ok and type(lpd) == "table" and type(lpd.fetch) == "function" then
			local ok2, data = pcall(function()
				return lpd.fetch()
			end)
			if ok2 then
				return data
			end
		end
		return nil
	end

	local function getCoins()
		local data = getLocalData()
		if data then
			local ok, stats = pcall(function()
				return data:FindFirstChild("Stats")
			end)
			if ok and stats then
				local c = stats:FindFirstChild("coins")
				if c and c:IsA("ValueBase") then
					return tonumber(c.Value)
				end
			end
		end
		return nil
	end

	local function readPuzzleFinished()
		local data = getLocalData()
		if data then
			local ok, cache = pcall(function()
				return data:FindFirstChild("Cache")
			end)
			local flag = ok and cache and cache:FindFirstChild("NorthFinalPuzzleFinished")
			if flag and flag:IsA("ValueBase") then
				return flag.Value == true
			end
		end
		return false
	end

	local function hasTool(toolName)
		local char = LocalPlayer.Character
		if char then
			for _, c in ipairs(char:GetChildren()) do
				if c:IsA("Tool") and c.Name == toolName then
					return true, c
				end
			end
		end
		local bp = LocalPlayer:FindFirstChild("Backpack")
		if bp then
			for _, c in ipairs(bp:GetChildren()) do
				if c:IsA("Tool") and c.Name == toolName then
					return true, c
				end
			end
		end
		return false, nil
	end

	local function getChar()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hum or hum.Health <= 0 or not hrp then
			return nil
		end
		return char, hum, hrp
	end

	local function teleportTo(pos, offset)
		local char = getChar()
		if not char then
			return false
		end
		local ok = pcall(function()
			char:PivotTo(CFrame.new(pos + (offset or Vector3.new(0, 3, 0))))
		end)
		return ok
	end

	local function sleep(sec)
		local t = os.clock() + (sec or 0.2)
		while running and heaven.running and os.clock() < t do
			task.wait(0.05)
		end
		return running and heaven.running
	end

	local function setHeavenStatus(status, detail, tone)
		heaven.status = status
		heaven.detail = detail or ""
		heaven.tone = tone or "normal"
	end

	local function getVim()
		local ok, vim = pcall(function()
			return game:GetService("VirtualInputManager")
		end)
		if ok and vim then
			return vim
		end
		return nil
	end

	local function clickAt(ax, ay)
		local vim = getVim()
		if not vim then
			return false
		end
		pcall(function()
			vim:SendMouseMoveEvent(ax, ay, game)
			task.wait(0.04)
			vim:SendMouseButtonEvent(ax, ay, 0, true, game, 1)
			task.wait(0.08)
			vim:SendMouseButtonEvent(ax, ay, 0, false, game, 1)
		end)
		return true
	end

	local function pressE()
		local vim = getVim()
		if not vim then
			return
		end
		pcall(function()
			vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
			task.wait(0.06)
			vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
		end)
	end

	--=========================================================================
	-- Oxygen (Northern Summit drains oxygen while you are up there)
	--=========================================================================

	local ercMod = nil
	local ercTried = false
	local ercNextTry = 0

	local function getResourceController()
		if ercMod then
			return ercMod
		end
		local now = os.clock()
		if ercTried and now < ercNextTry then
			return nil
		end
		ercTried = true
		ercNextTry = now + 3
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.client.legacyControllers.EnvironmentResourceController)
		end)
		if ok and type(mod) == "table" then
			ercMod = mod
		end
		return ercMod
	end

	-- Returns current oxygen value, max value
	local function getOxygen()
		local mod = getResourceController()
		if mod and type(mod.GetResource) == "function" then
			local ok, res = pcall(function()
				return mod:GetResource("OxygenPeaks")
			end)
			if ok and type(res) == "table" then
				return tonumber(res.Value), tonumber(res.Max) or 100
			end
		end
		return nil, nil
	end

	local function findNearestStation(pos)
		local world = Workspace:FindFirstChild("world")
		local inter = world and world:FindFirstChild("interactables")
		if not inter then
			return nil
		end
		local best, bestD = nil, math.huge
		for _, c in ipairs(inter:GetChildren()) do
			if c.Name == "Refill Station" then
				local ok, p = pcall(function()
					return c:GetPivot().Position
				end)
				if ok and p then
					local d = (p - pos).Magnitude
					if d < bestD then
						bestD = d
						best = c
					end
				end
			end
		end
		return best
	end

	local function refillOxygen()
		local _, _, hrp = getChar()
		local basePos = hrp and hrp.Position or Vector3.new(0, 0, 0)
		local station = findNearestStation(basePos)
		if not station then
			return false
		end
		local okP, sp = pcall(function()
			return station:GetPivot().Position
		end)
		if not okP or not sp then
			return false
		end
		local prompt = station:FindFirstChildWhichIsA("ProximityPrompt", true)
		if not prompt then
			return false
		end
		teleportTo(sp, Vector3.new(0, 3, 3))
		sleep(0.9)
		pcall(fireproximityprompt, prompt)
		sleep(1.0)
		local ox = getOxygen()
		if ox and ox < 80 then
			pressE()
			sleep(0.8)
			pcall(fireproximityprompt, prompt)
			sleep(0.8)
		end
		ox = getOxygen()
		return ox ~= nil and ox >= 60
	end

	-- Refills at the nearest Refill Station when oxygen drops below threshold.
	local function ensureOxygen(threshold)
		threshold = threshold or 35
		local ox = getOxygen()
		if ox == nil then
			return true
		end
		if ox >= threshold then
			return true
		end
		setHeavenStatus("Refilling oxygen", string.format("Oxygen %.0f%% - visiting a Refill Station", ox))
		refillOxygen()
		local ox2 = getOxygen()
		return ox2 == nil or ox2 >= threshold
	end

	local function confirmPurchase(timeout)
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		if not pg then
			return false
		end
		local t = os.clock() + (timeout or 2.5)
		while running and heaven.running and os.clock() < t do
			local over = pg:FindFirstChild("over")
			local promptUi = over and over:FindFirstChild("prompt")
			if promptUi then
				local confirm = promptUi:FindFirstChild("confirm")
				if confirm then
					local ok = pcall(function()
						firesignal(confirm.Activated)
					end)
					if not ok then
						local okPos, ap = pcall(function()
							return confirm.AbsolutePosition
						end)
						if okPos and ap then
							local sz = confirm.AbsoluteSize
							clickAt(ap.X + sz.X / 2, ap.Y + sz.Y / 2)
						end
					end
					return true
				end
			end
			task.wait(0.1)
		end
		return false
	end

	local function buyWithPrompt(prompt, timeout)
		if not prompt or not prompt.Parent then
			return false
		end
		local ok = pcall(fireproximityprompt, prompt)
		if not ok then
			return false
		end
		return confirmPurchase(timeout)
	end

	local function getNorthMap()
		local world = Workspace:FindFirstChild("world")
		local map = world and world:FindFirstChild("map")
		return map and map:FindFirstChild("Northern Summit")
	end

	local function findItemSpawn(itemName)
		local north = getNorthMap()
		if not north then
			return nil, nil
		end
		for _, d in ipairs(north:GetDescendants()) do
			if d:IsA("Model") and d:GetAttribute("ItemName") == itemName then
				local root = d:FindFirstChild("Root")
				local prompt = root and root:FindFirstChild("Prompt")
				if prompt and prompt:IsA("ProximityPrompt") then
					return d, prompt
				end
			end
		end
		return nil, nil
	end

	local function getShardState()
		local rf = getNet("RF/NorthFinalPuzzleService/RequestState")
		if not rf then
			return nil
		end
		local ok, state = pcall(function()
			return rf:InvokeServer()
		end)
		if ok and type(state) == "table" then
			local out = {}
			for k, v in pairs(state) do
				out[tostring(k)] = v == true
			end
			return out
		end
		return nil
	end

	local function getButtonState(name)
		local rf = getNet("RF/PuzzleButtonService/RequestState")
		if not rf then
			return nil
		end
		local ok, res = pcall(function()
			return rf:InvokeServer(name)
		end)
		if ok then
			return res == true
		end
		return nil
	end

	local function getButtonParts(name)
		local north = getNorthMap()
		local puzzles = north and north:FindFirstChild("Puzzles")
		local hard = puzzles and puzzles:FindFirstChild("HardPuzzle")
		local buttons = hard and hard:FindFirstChild("Buttons")
		local btn = buttons and buttons:FindFirstChild(name)
		if not btn then
			return nil, nil, nil
		end
		local button = btn:FindFirstChild("Button")
		local prompt = button and button:FindFirstChild("Prompt")
		if prompt and prompt:IsA("ProximityPrompt") then
			return btn, prompt, button
		end
		return btn, nil, button
	end

	--=========================================================================
	-- Crystal steps
	--=========================================================================

	local function ensurePickaxe()
		local owned = hasTool("Pickaxe")
		if owned then
			return true
		end
		local world = Workspace:FindFirstChild("world")
		local inter = world and world:FindFirstChild("interactables")
		local disp = inter and inter:FindFirstChild("Pickaxe")
		local prompt
		if disp then
			for _, d in ipairs(disp:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					prompt = d
					break
				end
			end
		end
		if not prompt then
			for _, d in ipairs(Workspace:GetDescendants()) do
				if d:IsA("ProximityPrompt") and tostring(d.ObjectText) == "Pickaxe" then
					prompt = d
					break
				end
			end
		end
		if not prompt then
			return false, "Pickaxe shop not found"
		end
		local pos = Vector3.new(19783, 415, 5392)
		if disp then
			local okP, piv = pcall(function()
				return disp:GetPivot().Position
			end)
			if okP and piv then
				pos = piv
			end
		end
		setHeavenStatus("Blue Crystal", "Buying a Pickaxe (5,000 C$)")
		teleportTo(pos, Vector3.new(0, 3, 4))
		sleep(1.0)
		if not buyWithPrompt(prompt) then
			return false, "Pickaxe purchase failed"
		end
		sleep(0.8)
		if hasTool("Pickaxe") then
			return true
		end
		return false, "Pickaxe missing after purchase"
	end

	local function acquireBlue()
		setHeavenStatus("Blue Crystal", "Checking the frozen cave")
		ensureOxygen(35)
		local okP, errP = ensurePickaxe()
		if not okP then
			return false, errP or "Pickaxe missing"
		end
		local north = getNorthMap()
		local ice = north and north:FindFirstChild("Ice")
		local ore = ice and ice:FindFirstChild("Blue Energy Crystal")
		local hitbox
		if ore then
			for _, d in ipairs(ore:GetDescendants()) do
				local isHit = false
				for _, tag in ipairs(CollectionService:GetTags(d)) do
					if tag == "OreHitBox" then
						isHit = true
						break
					end
				end
				if isHit then
					hitbox = d
					break
				end
			end
		end
		local spawnModel, spawnPrompt = findItemSpawn("Blue Energy Crystal")
		if ore and hitbox then
			local char, hum = getChar()
			if not char then
				return false, "No character"
			end
			teleportTo(hitbox.Position, Vector3.new(0, 2, 3))
			sleep(0.8)
			local _, pick = hasTool("Pickaxe")
			if pick and hum then
				pcall(function()
					hum:EquipTool(pick)
				end)
			end
			sleep(0.6)
			setHeavenStatus("Blue Crystal", "Mining the ice with the Pickaxe")
			local cam = Workspace.CurrentCamera
			for tick = 1, 70 do
				if not (running and heaven.running) then
					return false, "Stopped"
				end
				if tick % 8 == 0 then
					local ox = getOxygen()
					if ox and ox < 35 then
						refillOxygen()
						if hitbox and hitbox.Parent then
							teleportTo(hitbox.Position, Vector3.new(0, 2, 3))
							sleep(0.6)
							local _, pick2 = hasTool("Pickaxe")
							if pick2 and hum then
								pcall(function()
									hum:EquipTool(pick2)
								end)
							end
							sleep(0.5)
						end
						setHeavenStatus("Blue Crystal", "Mining the ice with the Pickaxe")
					end
				end
				north = getNorthMap()
				ice = north and north:FindFirstChild("Ice")
				ore = ice and ice:FindFirstChild("Blue Energy Crystal")
				if not ore or not ore.Parent then
					break
				end
				if spawnPrompt == nil then
					spawnModel, spawnPrompt = findItemSpawn("Blue Energy Crystal")
				end
				if spawnPrompt and spawnPrompt.Enabled then
					break
				end
				if not hitbox or not hitbox.Parent then
					for _, d in ipairs(ore:GetDescendants()) do
						for _, tag in ipairs(CollectionService:GetTags(d)) do
							if tag == "OreHitBox" then
								hitbox = d
								break
							end
						end
						if hitbox and hitbox.Parent then
							break
						end
					end
				end
				if hitbox and cam then
					pcall(function()
						cam.CFrame = CFrame.lookAt(cam.CFrame.Position, hitbox.Position)
					end)
				end
				local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
				clickAt(vp.X * 0.5, vp.Y * 0.5)
				sleep(0.3)
			end
			setHeavenStatus("Blue Crystal", "Collecting the crystal")
			spawnModel, spawnPrompt = findItemSpawn("Blue Energy Crystal")
			if spawnPrompt and spawnModel then
				local root = spawnModel:FindFirstChild("Root")
				local pos = hitbox and hitbox.Position or Vector3.new(20125, 211, 5449)
				if root and root:IsA("BasePart") then
					pos = root.Position
				end
				teleportTo(pos, Vector3.new(0, 3, 2))
				sleep(0.6)
				pcall(fireproximityprompt, spawnPrompt)
				sleep(0.9)
			end
			if countItem("Blue Energy Crystal") < 1 then
				local rf = getNet("RF/ItemSpawnCollect")
				if not spawnModel then
					spawnModel = findItemSpawn("Blue Energy Crystal")
				end
				if rf and spawnModel then
					pcall(function()
						rf:InvokeServer(spawnModel.Name)
					end)
					sleep(0.8)
				end
			end
		elseif spawnPrompt then
			local root = spawnModel:FindFirstChild("Root")
			local pos = root and root:IsA("BasePart") and root.Position or Vector3.new(20125, 211, 5449)
			teleportTo(pos, Vector3.new(0, 3, 2))
			sleep(0.6)
			pcall(fireproximityprompt, spawnPrompt)
			sleep(0.8)
		end
		if countItem("Blue Energy Crystal") >= 1 then
			return true
		end
		return false, "Blue crystal not collected (mine the ice first)"
	end

	local function findGreenNpc()
		local world = Workspace:FindFirstChild("world")
		local npcs = world and world:FindFirstChild("npcs")
		if not npcs then
			return nil
		end
		for _, c in ipairs(npcs:GetChildren()) do
			if c:GetAttribute("Nav/Tag") == "Green Energy Crystal Guy" then
				return c
			end
		end
		for _, c in ipairs(npcs:GetChildren()) do
			if c.Name == "???" then
				local ok, pv = pcall(function()
					return c:GetPivot().Position
				end)
				if ok and pv and (pv - Vector3.new(19870, 452, 5555)).Magnitude < 40 then
					return c
				end
			end
		end
		return nil
	end

	local function dialogTextFor(npc)
		local head = npc:FindFirstChild("Head")
		local dl = head and head:FindFirstChild("dialogline")
		local title = dl and dl:FindFirstChild("title")
		return title and tostring(title.Text) or ""
	end

	local function dialogOptions()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local opts = pg and pg:FindFirstChild("options")
		if not opts or not opts.Parent then
			return {}
		end
		local sz = opts:FindFirstChild("safezone")
		if not sz then
			return {}
		end
		local out = {}
		for _, c in ipairs(sz:GetChildren()) do
			if c.Name:match("^%d+option$") and c.Visible then
				local textLbl = c:FindFirstChild("text")
				local btn = c:FindFirstChild("button")
				if btn then
					out[#out + 1] = { name = c.Name, text = textLbl and tostring(textLbl.Text) or "", btn = btn }
				end
			end
		end
		return out
	end

	local function runDialog(npc, deadline)
		local closed = 0
		while running and heaven.running and os.clock() < deadline do
			local list = dialogOptions()
			local text = dialogTextFor(npc)
			if #list > 0 then
				local pick = nil
				for _, o in ipairs(list) do
					local t = o.text:lower()
					if t:find("crystal") or t:find("take") or t:find("yes") or t:find("sure") or t:find("thank") or t:find("right") or t:find("freez") or t:find("please") or t:find("great") then
						pick = o
						break
					end
				end
				if not pick then
					for _, o in ipairs(list) do
						local t = o.text:lower()
						if not (t:find("no") or t:find("leave") or t:find("goodbye") or t == '["..."]' or t:find("bye")) then
							pick = o
							break
						end
					end
				end
				pick = pick or list[1]
				pcall(function()
					firesignal(pick.btn.MouseButton1Click)
				end)
				closed = 0
				sleep(0.7)
			elseif text ~= "" then
				pressE()
				closed = 0
				sleep(0.4)
			else
				local char = LocalPlayer.Character
				local dlink = char and char:FindFirstChild("dialoglink")
				if not dlink then
					closed += 1
					if closed >= 2 then
						break
					end
				end
				sleep(0.4)
			end
		end
	end

	local function acquireGreen()
		setHeavenStatus("Green Crystal", "Talking to the stranger in the cavern")
		local npc = findGreenNpc()
		if not npc then
			return false, "Green crystal NPC not found"
		end
		local ok, pv = pcall(function()
			return npc:GetPivot().Position
		end)
		if not ok or not pv then
			return false, "NPC position unknown"
		end
		teleportTo(pv, Vector3.new(0, 3, 4))
		sleep(0.9)
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local char = LocalPlayer.Character
		local function isOpen()
			return (pg and pg:FindFirstChild("options")) or (char and char:FindFirstChild("dialoglink"))
		end
		if not isOpen() then
			pressE()
			sleep(1.2)
		end
		if not isOpen() then
			local prompt = npc:FindFirstChild("dialogprompt")
			if prompt and prompt:IsA("ProximityPrompt") then
				pcall(fireproximityprompt, prompt)
				sleep(0.8)
			end
			if not isOpen() then
				pressE()
				sleep(1.0)
			end
		end
		runDialog(npc, os.clock() + 45)
		sleep(0.5)
		if countItem("Green Energy Crystal") >= 1 then
			return true
		end
		return false, "Green crystal not received (dialogue unfinished)"
	end

	local function acquireYellow()
		local spawnModel, spawnPrompt = findItemSpawn("Yellow Energy Crystal")
		if not spawnModel then
			return false, "Yellow crystal spawn not found"
		end
		if not Workspace:GetAttribute("Avalanche") then
			setHeavenStatus("Yellow Crystal", "Waiting for an Avalanche (use an Avalanche Totem to force one)")
			while running and heaven.running and not Workspace:GetAttribute("Avalanche") do
				task.wait(0.75)
			end
		end
		if not (running and heaven.running) then
			return false, "Stopped"
		end
		setHeavenStatus("Yellow Crystal", "Avalanche! Collecting the crystal")
		local root = spawnModel:FindFirstChild("Root")
		local pos = root and root:IsA("BasePart") and root.Position or Vector3.new(19500, 333, 5549)
		teleportTo(pos, Vector3.new(0, 3, 2))
		local t0 = os.clock()
		while running and heaven.running and os.clock() - t0 < 6 do
			if spawnPrompt and spawnPrompt.Enabled then
				break
			end
			task.wait(0.2)
		end
		if spawnPrompt and spawnPrompt.Enabled then
			pcall(fireproximityprompt, spawnPrompt)
		end
		sleep(0.8)
		if countItem("Yellow Energy Crystal") < 1 then
			local rf = getNet("RF/ItemSpawnCollect")
			if rf and spawnModel then
				pcall(function()
					rf:InvokeServer(spawnModel.Name)
				end)
				sleep(0.8)
			end
		end
		if countItem("Yellow Energy Crystal") >= 1 then
			return true
		end
		return false, "Yellow crystal not collected (Avalanche ended?)"
	end

	local function acquireRed()
		for _, name in ipairs(BUTTON_NAMES) do
			if not (running and heaven.running) then
				return false, "Stopped"
			end
			if getButtonState(name) ~= true then
				setHeavenStatus("Red Crystal", "Pressing the " .. name:gsub("Button$", "") .. " button")
				local _, prompt, button = getButtonParts(name)
				local pos = BUTTON_COORDS[name] or Vector3.new(0, 0, 0)
				if button and button:IsA("BasePart") then
					pos = button.Position
				end
				teleportTo(pos, Vector3.new(0, 3, 3))
				sleep(1.0)
				local _, prompt2 = getButtonParts(name)
				local targetPrompt = prompt2 or prompt
				if targetPrompt and targetPrompt.Parent then
					pcall(fireproximityprompt, targetPrompt)
					sleep(0.5)
				end
				if getButtonState(name) ~= true then
					pressE()
					sleep(0.5)
				end
				if getButtonState(name) ~= true then
					local rf = getNet("RE/PuzzleButtonService/UpdateState")
					if rf then
						pcall(function()
							rf:FireServer(name)
						end)
						sleep(0.5)
					end
				end
				if getButtonState(name) ~= true then
					return false, "Could not press the " .. name
				end
				sleep(0.3)
			end
		end
		if not cfg.heavenAutoBuy then
			return false, "Red crystal needs buying (auto-buy is off)"
		end
		ensureOxygen(35)
		local coins = getCoins()
		if coins and coins < RED_PRICE then
			return false, string.format("Need %d C$ for the Red crystal (you have %d)", RED_PRICE, math.floor(coins))
		end
		setHeavenStatus("Red Crystal", "Buying from the crystal display (250,000 C$)")
		local world = Workspace:FindFirstChild("world")
		local inter = world and world:FindFirstChild("interactables")
		local disp = inter and inter:FindFirstChild("Red Energy Crystal")
		local prompt
		if disp then
			for _, d in ipairs(disp:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					prompt = d
					break
				end
			end
		end
		if not prompt then
			return false, "Red crystal display not found"
		end
		local pos = Vector3.new(19922, 1141, 5351)
		if disp then
			local okP, piv = pcall(function()
				return disp:GetPivot().Position
			end)
			if okP and piv then
				pos = piv
			end
		end
		teleportTo(pos, Vector3.new(0, 3, 3))
		sleep(1.0)
		if not buyWithPrompt(prompt) then
			return false, "Red crystal purchase failed (needs the 3 other crystals, the 5 buttons and 250,000 C$)"
		end
		sleep(1.0)
		if countItem("Red Energy Crystal") >= 1 then
			return true
		end
		return false, "Red crystal not received"
	end

	local function acquireCrystal(color)
		if color == "Blue" then
			return acquireBlue()
		elseif color == "Green" then
			return acquireGreen()
		elseif color == "Yellow" then
			return acquireYellow()
		elseif color == "Red" then
			return acquireRed()
		end
		return false, "Unknown crystal " .. tostring(color)
	end

	--=========================================================================
	-- Shard placement + rod purchase
	--=========================================================================

	local function placeAllShards()
		ensureOxygen(35)
		teleportTo(Vector3.new(19960, 1144, 5350))
		sleep(1.2)
		local north = getNorthMap()
		local nfp = north and north:FindFirstChild("NorthFinalPuzzle")
		if not nfp then
			return false, "North Final Puzzle not found at the peak"
		end
		local shards = nfp:FindFirstChild("Shards")
		if not shards then
			return false, "Shards folder missing"
		end
		local state = getShardState() or {}
		local placeRE = getNet("RE/NorthFinalPuzzleService/Place")
		local center = Vector3.new(19960, 1137.5, 5350)
		for _, color in ipairs(COLORS_ORDER) do
			if not (running and heaven.running) then
				return false, "Stopped"
			end
			if state[color] ~= true then
				setHeavenStatus("Placing " .. color .. " shard", "Peak shrine")
				local shard = shards:FindFirstChild(color)
				local handle = shard and shard:FindFirstChild("handle")
				local prompt = handle and handle:FindFirstChild("Prompt")
				if handle and handle:IsA("BasePart") then
					local dir = center - handle.Position
					dir = Vector3.new(dir.X, 0, dir.Z)
					if dir.Magnitude < 0.5 then
						dir = Vector3.new(0, 0, 1)
					end
					local stand = handle.Position + dir.Unit * 4.5
					teleportTo(stand, Vector3.new(0, 2.5, 0))
					sleep(0.6)
					if prompt and prompt.Parent then
						pcall(fireproximityprompt, prompt)
						sleep(0.7)
					end
					state = getShardState() or state
					if state[color] ~= true and placeRE then
						pcall(function()
							placeRE:FireServer(color)
						end)
						sleep(0.7)
						state = getShardState() or state
					end
					if state[color] ~= true then
						return false, "Could not place the " .. color .. " shard (do you own the crystal?)"
					end
				end
			end
		end
		return true
	end

	local function findHeavenPrompt()
		for _, d in ipairs(Workspace:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				local s = (tostring(d.ObjectText) .. " " .. tostring(d.ActionText) .. " " .. d:GetFullName()):lower()
				if s:find("heaven") then
					return d
				end
			end
		end
		return nil
	end

	local function buyHeavenRod()
		setHeavenStatus("Heaven's Rod", "Looking for the vault shop")
		ensureOxygen(35)
		teleportTo(Vector3.new(19980, 920, 5384))
		sleep(1.2)
		local prompt = findHeavenPrompt()
		if not prompt then
			local world = Workspace:FindFirstChild("world")
			local inter = world and world:FindFirstChild("interactables")
			if inter then
				for _, c in ipairs(inter:GetChildren()) do
					if c.Name:lower():find("heaven") then
						for _, d in ipairs(c:GetDescendants()) do
							if d:IsA("ProximityPrompt") then
								prompt = d
								break
							end
						end
						if prompt then
							break
						end
					end
				end
			end
		end
		if not prompt then
			return false, "Heaven's Rod prompt not found in the vault (gate still closed?)"
		end
		local coins = getCoins()
		if coins and coins < ROD_PRICE then
			return false, string.format("Need %d C$ for the Heaven's Rod (you have %d)", ROD_PRICE, math.floor(coins))
		end
		local parent = prompt.Parent
		local pos = Vector3.new(19980, 920, 5384)
		if parent and parent:IsA("BasePart") then
			pos = parent.Position
		elseif parent then
			local okP, piv = pcall(function()
				return parent:GetPivot().Position
			end)
			if okP and piv then
				pos = piv
			end
		end
		teleportTo(pos, Vector3.new(0, 3, 3))
		sleep(0.9)
		setHeavenStatus("Heaven's Rod", "Confirming purchase (800,000 C$)")
		if not buyWithPrompt(prompt, 3.0) then
			return false, "Purchase prompt did not open"
		end
		sleep(1.5)
		if hasTool("Heaven's Rod") then
			return true
		end
		return false, "Purchase not completed (check your C$ or vault status)"
	end

	--=========================================================================
	-- Progress + main loop
	--=========================================================================

	refreshHeavenProgress = function()
		if not running then
			return
		end
		task.spawn(function()
			local owned = hasTool("Heaven's Rod")
			local finished = readPuzzleFinished()
			local st = getShardState() or {}
			local crystalParts = {}
			for _, color in ipairs(COLORS_ORDER) do
				local got = countItem(color .. " Energy Crystal") >= 1
				local placed = st[color] == true
				local mark = placed and "placed" or (got and "owned" or "-")
				crystalParts[#crystalParts + 1] = color .. ":" .. mark
			end
			local on = 0
			for _, name in ipairs(BUTTON_NAMES) do
				if getButtonState(name) == true then
					on += 1
				end
			end
			heaven.progress = { owned = owned, finished = finished }
			heaven.progressText = string.format(
				"Rod: %s  |  Gate: %s  |  %s  |  Buttons %d/5",
				owned and "owned" or "no",
				finished and "open" or "closed",
				table.concat(crystalParts, "  "),
				on
			)
			if not heaven.running then
				heaven.status = "Idle"
				heaven.detail = heaven.progressText
				heaven.tone = "normal"
			end
		end)
	end

	local function finishHeaven(status, detail, tone)
		heaven.running = false
		cfg.heavenAutoEnabled = false
		setToggleProgrammatic("heavenAutoEnabled", false)
		heaven.status = status
		heaven.detail = detail or ""
		heaven.tone = tone or "normal"
		hudSetMessage(status, detail, tone, 5)
		notify("Heaven's Rod", status .. ((detail and detail ~= "") and (" - " .. detail) or ""), tone == "good" and "coins" or "triangle-alert", 5, false)
	end

	local function heavenLoop()
		heaven.progress.owned = hasTool("Heaven's Rod")
		if heaven.progress.owned then
			finishHeaven("Already owned", "Heaven's Rod is already in your inventory", "good")
			return
		end
		local finished = readPuzzleFinished()
		local shardState = getShardState() or {}
		if not finished then
			for _, color in ipairs(COLORS_ORDER) do
				if not (running and heaven.running) then
					return
				end
				if shardState[color] ~= true and countItem(color .. " Energy Crystal") < 1 then
					ensureOxygen(35)
					local okA, errA = acquireCrystal(color)
					if not (running and heaven.running) then
						return
					end
					if not okA then
						finishHeaven("Stopped", tostring(errA or ("Could not get the " .. color .. " crystal")), "bad")
						return
					end
				end
			end
			local okPlace, errPlace = placeAllShards()
			if not (running and heaven.running) then
				return
			end
			if not okPlace then
				finishHeaven("Stopped", tostring(errPlace or "Could not place the shards"), "bad")
				return
			end
			setHeavenStatus("Puzzle complete", "Gate opening - waiting for the vault")
			local t0 = os.clock()
			while running and heaven.running and os.clock() - t0 < 16 do
				if readPuzzleFinished() then
					break
				end
				sleep(0.4)
			end
			sleep(1.5)
		end
		if not (running and heaven.running) then
			return
		end
		if not cfg.heavenAutoBuy then
			finishHeaven("Puzzle done", "Auto-buy is off - buy the rod in the vault (800,000 C$)", "good")
			return
		end
		local okBuy, errBuy = buyHeavenRod()
		if not (running and heaven.running) then
			return
		end
		if okBuy then
			finishHeaven("Heaven's Rod bought!", "Check your inventory - enjoy!", "good")
		else
			finishHeaven("Rod not bought", tostring(errBuy or "unknown error"), "bad")
		end
	end

	startHeavenAuto = function()
		if not running or heaven.running then
			return
		end
		if fish.running then
			stopAutoFish("Auto Fish stopped for Heaven's Rod automation")
		end
		if leverState.running then
			stopLeverAuto()
		end
		heaven.running = true
		cfg.heavenAutoEnabled = true
		heaven.progressText = heaven.progressText or ""
		setToggleProgrammatic("heavenAutoEnabled", true)
		setHeavenStatus("Starting...", "Checking crystals and buttons")
		task.spawn(heavenLoop)
		notify("Heaven's Rod", "Automation started - watch the on-screen status.", "coins", 4, false)
	end

	stopHeavenAuto = function(silent)
		local was = heaven.running
		heaven.running = false
		cfg.heavenAutoEnabled = false
		setToggleProgrammatic("heavenAutoEnabled", false)
		if was then
			heaven.status = "Stopped"
			heaven.detail = "Heaven's Rod automation is off"
			heaven.tone = "normal"
			if not silent then
				notify("Heaven's Rod", "Automation stopped.", "circle-pause", 3, false)
			end
		end
	end

	-- UI status loop ----------------------------------------------------------
	task.spawn(function()
		local warned = false
		while running do
			local ok, err = pcall(function()
				if heavenStatusPara then
					local line = tostring(heaven.status or "Idle")
					if heaven.detail and heaven.detail ~= "" then
						line ..= "  -  " .. heaven.detail
					end
					if heaven.progressText and heaven.progressText ~= "" then
						line ..= "\n" .. heaven.progressText
					end
					heavenStatusPara:SetDesc(line)
				end
			end)
			if not ok and not warned then
				warned = true
				log("[heaven] status error:", err)
			end
			task.wait(0.4)
		end
	end)
end

