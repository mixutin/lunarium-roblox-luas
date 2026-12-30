-- lunarium.space -- Auto Fish preview build (standalone, inject to run)
-- Legit steering controller + Blatant instant finish + rod auto-equip +
-- auto cast loop + LureShake auto-shake + on-screen status HUD.
-- API: getgenv().LunariumAutoFish.Unload() / .SetPreset("Legit" | "Blatant (risky)")

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local RS = game:GetService("ReplicatedStorage")
local WS = workspace
local LP = Players.LocalPlayer
local genv = (type(getgenv) == "function" and getgenv()) or _G

local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[lunarium-fish]", table.concat(parts, " "))
end

local previous = genv.LunariumAutoFish
if type(previous) == "table" and type(previous.Unload) == "function" then
	pcall(previous.Unload)
end

local cfg = {
	preset = "Blatant (risky)",
	autoEquip = true,
	castPower = 95,
	castDelay = 1.0,
	autoShake = true,
	humanize = true,
}

local state = {
	running = true,
	status = "Starting...",
	statusTone = "normal",
	detail = "",
	phase = "START",
	steerRod = nil,
	steerReel = nil,
	blatantArmedAt = nil,
	blatantDone = nil,
	shakeActive = false,
	shakePresses = 0,
	resultUntil = 0,
	rodWaitSince = nil,
	lastError = 0,
}
local stats = {
	caught = 0,
	lost = 0,
	perfect = 0,
	casts = 0,
	castsFailed = 0,
	sessionStart = os.clock(),
	lastFish = nil,
}

--=============================================================================
-- HUD
--=============================================================================

local hud = {
	gui = nil,
	root = nil,
	main = nil,
	detail = nil,
	badge = nil,
	badgeBg = nil,
	shakePill = nil,
	shakeLabel = nil,
}

local function makeHUD()
	local parent
	pcall(function()
		parent = (type(gethui) == "function" and gethui()) or nil
	end)
	if not parent then
		parent = LP:FindFirstChild("PlayerGui")
	end
	if not parent then
		return
	end

	local function new(className, props)
		local o = Instance.new(className)
		for k, v in pairs(props or {}) do
			o[k] = v
		end
		return o
	end
	local function corner(parent, radius)
		local c = Instance.new("UICorner")
		c.CornerRadius = radius or UDim.new(1, 0)
		c.Parent = parent
		return c
	end

	local gui = new("ScreenGui", {
		Name = "LunariumFishHUD",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 500,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local root = new("CanvasGroup", {
		Name = "Root",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, 14, 0, 48),
		Size = UDim2.fromOffset(384, 78),
		BackgroundColor3 = Color3.fromHex("#0c1e42"),
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		GroupTransparency = 0,
	})
	corner(root, UDim.new(0, 14))
	local stroke = new("UIStroke", { Color = Color3.fromHex("#1e3a8a"), Thickness = 1, Transparency = 0.35 })
	stroke.Parent = root
	root.Parent = gui

	local accent = new("Frame", {
		Size = UDim2.new(0, 3, 1, -16),
		Position = UDim2.new(0, 8, 0, 8),
		BackgroundColor3 = Color3.fromHex("#3b82f6"),
		BorderSizePixel = 0,
	})
	corner(accent)
	accent.Parent = root

	local moonDot = new("Frame", {
		Position = UDim2.fromOffset(20, 10),
		Size = UDim2.fromOffset(13, 13),
		BackgroundColor3 = Color3.fromHex("#f8fbff"),
		BorderSizePixel = 0,
		ZIndex = 2,
	})
	corner(moonDot)
	moonDot.Parent = root
	local cut = new("Frame", {
		Position = UDim2.fromOffset(4, -3),
		Size = UDim2.fromOffset(12, 12),
		BackgroundColor3 = Color3.fromHex("#0c1e42"),
		BorderSizePixel = 0,
		ZIndex = 3,
	})
	corner(cut)
	cut.Parent = moonDot

	local title = new("TextLabel", {
		Position = UDim2.fromOffset(40, 8),
		Size = UDim2.fromOffset(150, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = Color3.fromHex("#9ec5ff"),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "lunarium.space",
	})
	title.Parent = root

	local badgeBg = new("Frame", {
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(150, 8),
		Size = UDim2.fromOffset(88, 18),
		BackgroundColor3 = Color3.fromHex("#1d4ed8"),
		BorderSizePixel = 0,
	})
	corner(badgeBg)
	badgeBg.Parent = root
	local badge = new("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = Color3.fromHex("#ffffff"),
		Text = "LEGIT",
	})
	badge.Parent = badgeBg

	local main = new("TextLabel", {
		Position = UDim2.fromOffset(20, 29),
		Size = UDim2.fromOffset(286, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 16,
		TextColor3 = Color3.fromHex("#f2f7ff"),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "Starting...",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	main.Parent = root

	local detail = new("TextLabel", {
		Position = UDim2.fromOffset(20, 52),
		Size = UDim2.fromOffset(190, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = Color3.fromHex("#9db9e8"),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	detail.Parent = root

	local shakePill = new("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -78, 0, 50),
		Size = UDim2.fromOffset(88, 20),
		BackgroundColor3 = Color3.fromHex("#0a1733"),
		BackgroundTransparency = 0.25,
		BorderSizePixel = 0,
	})
	corner(shakePill)
	shakePill.Parent = root
	local shakeLabel = new("TextLabel", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 10,
		TextColor3 = Color3.fromHex("#5c82c4"),
		Text = "shake idle",
	})
	shakeLabel.Parent = shakePill

	local stopBtn = new("TextButton", {
		Name = "StopButton",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(56, 56),
		BackgroundColor3 = Color3.fromHex("#b91c1c"),
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		AutoButtonColor = true,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextColor3 = Color3.fromHex("#ffffff"),
		Text = "STOP",
		ZIndex = 5,
	})
	corner(stopBtn, UDim.new(0, 12))
	stopBtn.Parent = root
	stopBtn.Activated:Connect(function()
		local a = genv.LunariumAutoFish
		if type(a) == "table" and type(a.Unload) == "function" then
			pcall(a.Unload)
		end
	end)

	gui.Parent = parent
	hud.gui = gui
	hud.root = root
	hud.main = main
	hud.detail = detail
	hud.badge = badge
	hud.badgeBg = badgeBg
	hud.shakePill = shakePill
	hud.shakeLabel = shakeLabel
end

makeHUD()

--=============================================================================
-- Rod helpers
--=============================================================================

local function isRodTool(tool)
	if not tool or not tool:IsA("Tool") then
		return false
	end
	local values = tool:FindFirstChild("values")
	return values ~= nil and values:FindFirstChild("state") ~= nil
end

local function rodStateOf(tool)
	if not tool then
		return nil
	end
	local values = tool:FindFirstChild("values")
	local st = values and values:FindFirstChild("state")
	if st and st:IsA("ValueBase") then
		return tonumber(st.Value)
	end
	return nil
end

local function getEquippedRod()
	local char = LP.Character
	if not char then
		return nil
	end
	for _, c in ipairs(char:GetChildren()) do
		if isRodTool(c) then
			return c
		end
	end
	return nil
end

local function getBackpackRods()
	local out = {}
	local bp = LP:FindFirstChild("Backpack")
	if bp then
		for _, c in ipairs(bp:GetChildren()) do
			if isRodTool(c) then
				out[#out + 1] = c
			end
		end
	end
	return out
end

local function pickRodFromBackpack()
	local rods = getBackpackRods()
	if #rods == 0 then
		return nil
	end
	local current = LP:GetAttribute("CurrentRod")
	if type(current) == "string" then
		for _, rod in ipairs(rods) do
			if rod.Name == current then
				return rod
			end
		end
	end
	for _, rod in ipairs(rods) do
		if rod.Name == "Maelstrom" then
			return rod
		end
	end
	table.sort(rods, function(a, b)
		return a.Name < b.Name
	end)
	return rods[1]
end

local function equipRod(rod)
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (hum and rod) then
		return false
	end
	if rod.Parent == char then
		return true
	end
	local ok = pcall(function()
		hum:EquipTool(rod)
	end)
	return ok
end

--=============================================================================
-- Status helpers
--=============================================================================

local function setStatus(text, detail, tone, force)
	if not force and os.clock() < state.resultUntil then
		return
	end
	state.status = text
	state.detail = detail or ""
	state.statusTone = tone or "normal"
end

local function onReelEnd(reel, won, perfect)
	local now = os.clock()
	if won then
		stats.caught += 1
		if perfect then
			stats.perfect += 1
		end
		local fname = nil
		if reel and reel.fish then
			local okN, n = pcall(function()
				return reel.fish.Name
			end)
			if okN and n ~= nil then
				fname = tostring(n)
			end
		end
		stats.lastFish = fname
		state.status = "Caught" .. (fname and (": " .. fname) or "!")
		state.detail = perfect and "Perfect catch" or "Reeled in"
		state.statusTone = "good"
	else
		stats.lost += 1
		state.status = "Lost fish"
		state.detail = "Trying again"
		state.statusTone = "warn"
	end
	state.resultUntil = now + 1.6
	if state.steerReel == reel then
		local sr = state.steerRod
		state.steerReel = nil
		state.steerRod = nil
		if sr and sr.CurrentInputDirection == 1 then
			pcall(function()
				sr:InputEnded()
			end)
		end
	end
	log("reel end won=" .. tostring(won) .. " perfect=" .. tostring(perfect) .. " fish=" .. tostring(stats.lastFish))
end

--=============================================================================
-- Legit steering controller (validated receding-horizon control)
--=============================================================================

local LEG = {
	HORIZON = 0.6,
	STEP = 1 / 60,
	SWITCH_PENALTY = 0.02,
	HARVEST_FILL = 0.86,
	ZONE_FRAC = 0.58,
	HARD_FRAC = 0.97,
	SOFT_W = 30,
	HARD_W = 300,
	CENTER_W = 0.02,
}

local function simulate(reel, rod, fishObj, dir, horizon)
	local bar = reel.barPosition
	local bvel = rod.CurrentVelocity
	local bacc = rod.CurrentAcceleration
	if dir ~= rod.CurrentInputDirection then
		bacc = 0
	end
	local barSize = reel.barSize
	local minBar, maxBar = reel.minBarPosition, reel.maxBarPosition
	local lo = minBar + barSize / 2
	local hi = maxBar - barSize / 2
	local bmv = reel:GetValueNow("barMoveSpeed") or 1
	local accel = reel:GetValueNow("accel") or 1
	local clampAccel = math.clamp(accel, -1, 1)
	local smoothTime = math.clamp(0.85 / math.sqrt(math.abs(accel)), -1e6, 1e6)
	local elastic = rod.BarElasticity or 0.5
	local maxAcc = rod.MaxAcceleration or math.huge
	local targetV = dir * bmv * clampAccel * 1.5

	local fpos = reel.fishPosition
	local fvel = fishObj.CurrentVelocity
	local ftgt = fishObj.CurrentTarget
	local ftm = fishObj.CurrentMoveTime
	local fmax = fishObj.CurrentMaxSpeed
	local fmode = fishObj.MovementBehavior and fishObj.MovementBehavior.Name
	local mfac = reel:GetValueNow("movementfactor") or 1
	local minFish, maxFish = reel.minFishPosition, reel.maxFishPosition
	local frozenRemain = math.max(0, reel.frozenUntil - tick())
	local fishPaused = fishObj.MovementPaused

	local steps = math.max(1, math.floor(horizon / LEG.STEP + 0.5))
	local cost = 0
	local half = barSize / 2
	local softHalf = half * LEG.ZONE_FRAC
	local hardHalf = half * LEG.HARD_FRAC
	for _ = 1, steps do
		local tv = targetV
		if bar <= lo and tv < 0 then
			tv = 0
		elseif hi <= bar and tv > 0 then
			tv = 0
		end
		local nv, na = TweenService:SmoothDamp(bvel, tv, bacc, smoothTime, maxAcc, LEG.STEP)
		bvel = nv
		bacc = na
		bar += bvel * LEG.STEP
		if bar <= lo then
			bar = lo
			if bvel < 0 then
				bvel = -bvel * elastic
			end
		elseif hi <= bar then
			bar = hi
			if bvel > 0 then
				bvel = -bvel * elastic
			end
		end
		if frozenRemain > 0 then
			frozenRemain -= LEG.STEP
		elseif not fishPaused then
			local dtf = LEG.STEP / mfac
			if fmode == "Follow" then
				ftgt = math.clamp(bar, minFish, maxFish)
				ftm = mfac / 1
			end
			local np, nfv = TweenService:SmoothDamp(fpos, ftgt, fvel, ftm, fmax, dtf)
			fpos = np
			fvel = nfv
			if fpos <= 0 then
				fpos = 0
				if fvel < 0 then
					fvel = 0
				end
			elseif fpos >= 1 then
				fpos = 1
				if fvel > 0 then
					fvel = 0
				end
			end
		end
		local d = bar - fpos
		local ad = math.abs(d)
		cost += LEG.CENTER_W * d * d
		if ad > softHalf then
			local e = ad - softHalf
			cost += e * e * LEG.SOFT_W
		end
		if ad > hardHalf then
			local e = ad - hardHalf
			cost += e * e * LEG.HARD_W
		end
	end
	return cost
end

local function legitStep(reel)
	local rod = reel.core and reel.core.rod
	local fishObj = reel.core and reel.core.fish
	if not (rod and fishObj) then
		return
	end
	if reel.isPaused or reel.logicPaused or rod.Paused then
		return
	end

	local now = WS:GetServerTimeNow()
	local locked = now < (rod.InputLockedUntil or 0)
	local currentDir = rod.CurrentInputDirection
	local wantDir
	if locked then
		wantDir = currentDir
	else
		local cHold = simulate(reel, rod, fishObj, 1, LEG.HORIZON)
		local cRel = simulate(reel, rod, fishObj, -1, LEG.HORIZON)
		if currentDir ~= 1 then
			cHold += LEG.SWITCH_PENALTY
		else
			cRel += LEG.SWITCH_PENALTY
		end
		wantDir = (cHold < cRel) and 1 or -1
	end

	-- Maelstrom charge harvest: quick 1-frame release to bank a full charge when fish is in bar
	if not locked and currentDir == 1 and wantDir == 1 then
		local chargeBar = reel.reel_bar and reel.reel_bar.playerbar and reel.reel_bar.playerbar:FindFirstChild("ChargeBar")
		local fillRef = chargeBar and chargeBar:FindFirstChild("Bar") and chargeBar.Bar:FindFirstChild("Fill")
		if fillRef and fillRef.Size.X.Scale >= LEG.HARVEST_FILL and reel.onbar == true then
			wantDir = -1
		end
	end

	if wantDir ~= currentDir then
		if wantDir == 1 then
			pcall(function()
				rod:InputBegan()
			end)
		else
			pcall(function()
				rod:InputEnded()
			end)
		end
	end
end

--=============================================================================
-- Reel tracking + per-frame controller
--=============================================================================

local rc = nil
local rcNextTry = 0
local function getReelController()
	if rc then
		return rc
	end
	local now = os.clock()
	if now < rcNextTry then
		return nil
	end
	rcNextTry = now + 2
	local ok, mod = pcall(function()
		return require(RS.client.legacyControllers.ReelController)
	end)
	if ok and type(mod) == "table" then
		rc = mod
	end
	return rc
end

local trackedReel = nil

local function onFrame()
	if not state.running then
		return
	end
	local controller = getReelController()
	local reel = controller and controller.ActiveReel

	if state.steerRod and (not reel or state.steerReel ~= reel) then
		local sr = state.steerRod
		state.steerRod = nil
		state.steerReel = nil
		if sr.CurrentInputDirection == 1 then
			pcall(function()
				sr:InputEnded()
			end)
		end
	end
	if not reel then
		return
	end

	if reel ~= trackedReel then
		trackedReel = reel
		state.blatantArmedAt = nil
		state.blatantDone = nil
		pcall(function()
			reel.OnMinigameEnd:Connect(function(won, perfect)
				onReelEnd(reel, won, perfect)
			end)
		end)
	end

	if not (reel.active and reel.ready) then
		return
	end

	if cfg.preset == "Legit" then
		state.steerReel = reel
		state.steerRod = reel.core and reel.core.rod or state.steerRod
		legitStep(reel)
	else
		if state.blatantDone ~= reel then
			local now = os.clock()
			if not state.blatantArmedAt then
				state.blatantArmedAt = now
			end
			local waitFor = cfg.humanize and (0.12 + math.random() * 0.16) or 0.10
			if now - state.blatantArmedAt >= waitFor then
				state.blatantDone = reel
				state.blatantArmedAt = nil
				local okE, errE = pcall(function()
					reel:EndMinigame(true)
				end)
				log("blatant finish ok=" .. tostring(okE) .. " " .. tostring(errE))
			end
		end
	end
end

local frameConn = RunService.RenderStepped:Connect(function()
	local ok, err = pcall(onFrame)
	if not ok then
		local now = os.clock()
		if now - state.lastError > 2 then
			state.lastError = now
			log("frame error:", err)
		end
	end
end)

--=============================================================================
-- Auto shake (LureShake)
--=============================================================================

local function findShakeButton()
	local pg = LP:FindFirstChild("PlayerGui")
	local ui = pg and pg:FindFirstChild("shakeui")
	if not ui then
		return nil
	end
	if ui:IsA("ScreenGui") and ui.Enabled == false then
		return nil
	end
	local safe = ui:FindFirstChild("safezone")
	if not safe then
		return nil
	end
	for _, c in ipairs(safe:GetChildren()) do
		if c:IsA("GuiButton") then
			return c
		end
	end
	for _, c in ipairs(safe:GetDescendants()) do
		if c:IsA("GuiButton") then
			return c
		end
	end
	return nil
end

local function pressShakeButton(btn)
	if type(firesignal) == "function" then
		local ok = pcall(firesignal, btn.Activated)
		if ok then
			return true
		end
	end
	if type(getconnections) == "function" then
		local ok, conns = pcall(getconnections, btn.Activated)
		if ok and type(conns) == "table" then
			local fired = false
			for _, c in ipairs(conns) do
				local fn = c.Function or c.func
				if type(fn) == "function" then
					pcall(fn)
					fired = true
				end
			end
			return fired
		end
	end
	return false
end

task.spawn(function()
	while state.running do
		local btn = cfg.autoShake and findShakeButton() or nil
		if not btn then
			state.shakeActive = false
			task.wait(0.06)
		else
			local pressed = pressShakeButton(btn)
			if pressed then
				state.shakeActive = true
				state.shakePresses += 1
				-- The shake controller throttles itself (~0.25s), so press at a
				-- steady cadence that lands inside the window every time.
				local waitFor
				if cfg.preset == "Legit" then
					waitFor = cfg.humanize and (0.26 + math.random() * 0.06) or 0.27
				else
					waitFor = 0.26
				end
				task.wait(waitFor)
			else
				task.wait(0.06)
			end
		end
	end
	state.shakeActive = false
end)

--=============================================================================
-- Main fish loop
--=============================================================================

local function fishLoop()
	while state.running do
		local castRF = RS.packages.Net:FindFirstChild("RF/FishingRod/Cast")
		local resetRE = RS.packages.Net:FindFirstChild("RE/FishingRod/Reset")
		if not castRF then
			setStatus("Waiting for rod", "Fishing service not ready", "normal", true)
			task.wait(0.5)
			continue
		end

		local rod = getEquippedRod()
		if not rod then
			if cfg.autoEquip then
				setStatus("Equipping rod", "Picking your rod", "normal", true)
				local pick = pickRodFromBackpack()
				if pick then
					equipRod(pick)
				end
				local waitUntil = os.clock() + 2.5
				while state.running and os.clock() < waitUntil do
					rod = getEquippedRod()
					if rod then
						break
					end
					task.wait(0.08)
				end
				if not rod then
					setStatus("No rod found", "Keep a fishing rod in your inventory", "warn", true)
					task.wait(1.5)
					continue
				end
			else
				setStatus("No rod equipped", "Equip a rod to start fishing", "warn", true)
				task.wait(1.0)
				continue
			end
		end

		local st = rodStateOf(rod)
		if not st then
			task.wait(0.2)
			continue
		end
		if st ~= 3 then
			if st == 1 and cfg.autoEquip then
				equipRod(rod)
			end
			if st == 1 or st == 2 then
				setStatus("Equipping rod", rod.Name, "normal", true)
				state.rodWaitSince = state.rodWaitSince or os.clock()
				if os.clock() - state.rodWaitSince > 5 then
					state.rodWaitSince = nil
					local char = LP.Character
					local hum = char and char:FindFirstChildOfClass("Humanoid")
					if hum then
						pcall(function()
							hum:UnequipTools()
						end)
					end
					task.wait(0.25)
				end
			elseif st >= 4 and st <= 9 then
				if os.clock() >= state.resultUntil then
					if st == 8 then
						setStatus(cfg.preset == "Legit" and "Reeling (Legit)" or "Reeling (Blatant)", rod.Name, "normal", true)
					elseif st == 6 then
						setStatus(state.shakeActive and "Shaking" or "Waiting for bite", rod.Name, "normal", true)
					else
						setStatus("Waiting for rod", rod.Name, "normal", true)
					end
				end
			else
				setStatus("Waiting for rod", rod.Name, "normal", true)
			end
			task.wait(0.12)
			continue
		end
		state.rodWaitSince = nil

		-- Cast
		state.resultUntil = 0
		setStatus("Casting", rod.Name, "normal", true)
		local power = math.clamp(tonumber(cfg.castPower) or 95, 0, 100)
		local okCast, castRes = pcall(function()
			return castRF:InvokeServer(power, true)
		end)
		if not okCast or castRes == false then
			stats.castsFailed += 1
			setStatus("Cast rejected", "Retrying...", "warn", true)
			log("cast rejected:", castRes)
			task.wait(1.0)
			continue
		end
		stats.casts += 1
		local castStart = os.clock()
		-- The rod can take a moment to leave the Equipped state after the
		-- cast is accepted, so wait until the cast actually starts.
		local sawStart = false
		local startWaitUntil = os.clock() + 8
		while state.running and os.clock() < startWaitUntil do
			local s = rodStateOf(rod)
			if s and s ~= 3 then
				sawStart = true
				break
			end
			local controller = getReelController()
			if controller and controller.ActiveReel then
				sawStart = true
				break
			end
			task.wait(0.03)
		end
		if not sawStart then
			setStatus("Cast failed", "No response from the rod", "warn", true)
			log(string.format("cast not started after %.2fs state=%s", os.clock() - castStart, tostring(rodStateOf(rod))))
			task.wait(0.8)
			continue
		end
		log(string.format("cast started state=%s after %.2fs", tostring(rodStateOf(rod)), os.clock() - castStart))

		-- Track the cast until the rod is back to Equipped
		local timeoutAt = os.clock() + 75
		local resetTries = 0
		local sawActiveState = false
		local hadReel = false
		local lastStateLog = rodStateOf(rod)
		while state.running do
			local s = rodStateOf(rod)
			if s == nil then
				break
			end
			if s ~= 3 then
				sawActiveState = true
			end
			local controller = getReelController()
			local activeReel = controller and controller.ActiveReel
			if activeReel then
				hadReel = true
			end
			if s == 3 and (sawActiveState or (hadReel and not activeReel)) then
				break
			end
			if s ~= lastStateLog then
				lastStateLog = s
				log(string.format("state %s at %.2fs", tostring(s), os.clock() - castStart))
			end
			local now = os.clock()
			if now >= state.resultUntil then
				if s == 4 then
					setStatus("Casting", rod.Name, "normal", true)
				elseif s == 5 then
					setStatus("Waiting for bite", rod.Name, "normal", true)
				elseif s == 6 then
					setStatus(state.shakeActive and "Shaking" or "Waiting for bite", rod.Name, "normal", true)
				elseif s == 7 then
					setStatus("Fish hooked!", rod.Name, "good", true)
				elseif s == 8 then
					setStatus(cfg.preset == "Legit" and "Reeling (Legit)" or "Reeling (Blatant)", rod.Name, "normal", true)
				elseif s == 9 then
					setStatus("Landed!", rod.Name, "good", true)
				else
					setStatus("Busy", rod.Name, "normal", true)
				end
			end
			if now > timeoutAt then
				resetTries += 1
				if resetTries <= 2 and resetRE then
					setStatus("Resetting...", "Cast took too long", "warn", true)
					pcall(function()
						resetRE:FireServer()
					end)
					timeoutAt = now + 30
					task.wait(1.2)
				else
					setStatus("Stuck", "Waiting for the rod", "warn", true)
					timeoutAt = now + 30
					task.wait(0.5)
				end
			else
				task.wait(0.035)
			end
		end

		if not state.running then
			break
		end

		local delay = math.clamp(tonumber(cfg.castDelay) or 1.0, 0.1, 15)
		if cfg.humanize then
			delay = delay * (0.85 + math.random() * 0.35)
		end
		local resumeAt = os.clock() + delay
		while state.running and os.clock() < resumeAt do
			task.wait(0.05)
		end
	end
end

--=============================================================================
-- HUD refresh + start
--=============================================================================

task.spawn(function()
	while state.running do
		if cfg.preset == "Legit" then
			hud.badge.Text = "LEGIT"
			hud.badgeBg.BackgroundColor3 = Color3.fromHex("#1d4ed8")
		else
			hud.badge.Text = "BLATANT"
			hud.badgeBg.BackgroundColor3 = Color3.fromHex("#b91c1c")
		end
		hud.main.Text = state.status
		if state.statusTone == "good" then
			hud.main.TextColor3 = Color3.fromHex("#86efac")
		elseif state.statusTone == "warn" then
			hud.main.TextColor3 = Color3.fromHex("#fca5a5")
		else
			hud.main.TextColor3 = Color3.fromHex("#f2f7ff")
		end
		local d = state.detail
		if d == "" or d == nil then
			d = string.format("%d caught  ·  %d lost  ·  %d casts", stats.caught, stats.lost, stats.casts)
		else
			d = string.format("%s  ·  %d caught", tostring(d), stats.caught)
		end
		hud.detail.Text = d
		local shaking = state.shakeActive and cfg.autoShake
		if shaking then
			hud.shakePill.BackgroundColor3 = Color3.fromHex("#14532d")
			hud.shakePill.BackgroundTransparency = 0
			hud.shakeLabel.TextColor3 = Color3.fromHex("#86efac")
			hud.shakeLabel.Text = "● SHAKING"
		else
			hud.shakePill.BackgroundColor3 = Color3.fromHex("#0a1733")
			hud.shakePill.BackgroundTransparency = 0.25
			hud.shakeLabel.TextColor3 = Color3.fromHex("#5c82c4")
			hud.shakeLabel.Text = cfg.autoShake and "shake idle" or "shake off"
		end
		task.wait(0.1)
	end
end)

local api = {}
api.Config = cfg
api.State = state
api.Stats = stats
api.Unload = function()
	if not state.running then
		return
	end
	state.running = false
	if frameConn then
		pcall(function()
			frameConn:Disconnect()
		end)
	end
	local sr = state.steerRod
	state.steerRod = nil
	state.steerReel = nil
	if sr and sr.CurrentInputDirection == 1 then
		pcall(function()
			sr:InputEnded()
		end)
	end
	if hud.gui then
		pcall(function()
			hud.gui:Destroy()
		end)
		hud.gui = nil
	end
	if genv.LunariumAutoFish == api then
		genv.LunariumAutoFish = nil
	end
	log("unloaded")
end
api.Stop = api.Unload
api.SetPreset = function(p)
	if p == "Legit" then
		cfg.preset = "Legit"
	else
		cfg.preset = "Blatant (risky)"
	end
	return cfg.preset
end
genv.LunariumAutoFish = api

task.spawn(fishLoop)
log("Auto Fish preview started. Preset=Blatant (risky). Stop with getgenv().LunariumAutoFish.Unload()")
