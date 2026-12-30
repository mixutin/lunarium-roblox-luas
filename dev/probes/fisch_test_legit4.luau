local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fl4]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local runService = game:GetService("RunService")
local tweenService = game:GetService("TweenService")
local ws = workspace
local lp = game.Players.LocalPlayer

local HORIZON = 0.6
local STEP = 1 / 60
local SWITCH_PENALTY = 0.02
local HARVEST_FILL = 0.86
local ZONE_FRAC = 0.58
local HARD_FRAC = 0.97
local SOFT_W = 30
local HARD_W = 300
local CENTER_W = 0.02

local function isRod(tool)
	return tool:IsA("Tool") and tool:FindFirstChild("values") ~= nil
end

local function equipCurrentRod()
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return nil
	end
	local tool = char:FindFirstChildOfClass("Tool")
	if tool and isRod(tool) then
		return tool
	end
	for _, c in ipairs(lp.Backpack:GetChildren()) do
		if isRod(c) then
			hum:EquipTool(c)
			task.wait(1.0)
			break
		end
	end
	tool = char:FindFirstChildOfClass("Tool")
	if tool and isRod(tool) then
		return tool
	end
	return nil
end

local tool = equipCurrentRod()
if not tool then
	log("no rod")
	return
end
local values = tool:FindFirstChild("values")
local state = values:FindFirstChild("state")
local rc = require(rs.client.legacyControllers.ReelController)
local castRF = rs.packages.Net:FindFirstChild("RF/FishingRod/Cast")
log("tool", tool.Name, "state", state.Value)

local reelRef = nil
local result = nil
local reelConn = rc.OnReelCreated:Connect(function(reel)
	log("OnReelCreated", reel.fish and reel.fish.Name, "rod", tostring(reel.rodName))
	result = nil
	reel.OnMinigameEnd:Connect(function(won, perfect)
		result = { won = won, perfect = perfect }
		log("OnMinigameEnd won=" .. tostring(won) .. " perfect=" .. tostring(perfect))
	end)
	reelRef = reel
end)

-- controller state
local held = false
local discovered = false
local fillRef, chargeBarRef
local harvestCount = 0
local lastHarvestAt = -10
local lastLog = 0
local ctrlTimeAccum, ctrlFrames = 0, 0
local startT = nil
local decisions = 0
local switches = 0
local lastWant = nil
local lastCostH, lastCostR = nil, nil
local predErrSum, predErrN = 0, 0
local prevPred = nil
local prevActual = nil

local function simulate(reel, rod, fish, dir, horizon)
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
	local fvel = fish.CurrentVelocity
	local ftgt = fish.CurrentTarget
	local ftm = fish.CurrentMoveTime
	local fmax = fish.CurrentMaxSpeed
	local fmode = fish.MovementBehavior and fish.MovementBehavior.Name
	local mfac = reel:GetValueNow("movementfactor") or 1
	local minFish, maxFish = reel.minFishPosition, reel.maxFishPosition
	local frozenRemain = math.max(0, reel.frozenUntil - tick())
	local fishPaused = fish.MovementPaused
	local freezeTicks = false
	if reel.core and reel.core.fish == fish and fish.MovementBehavior and fish.MovementBehavior.Name == "Follow" then
		freezeTicks = false
	end

	local steps = math.max(1, math.floor(horizon / STEP + 0.5))
	local cost = 0
	local half = barSize / 2
	local softHalf = half * ZONE_FRAC
	local hardHalf = half * HARD_FRAC
	local dbgBar, dbgFish = bar, fpos
	for _ = 1, steps do
		-- rod movement tick
		local tv = targetV
		if bar <= lo and tv < 0 then
			tv = 0
		elseif hi <= bar and tv > 0 then
			tv = 0
		end
		local nv, na = tweenService:SmoothDamp(bvel, tv, bacc, smoothTime, maxAcc, STEP)
		bvel = nv
		bacc = na
		bar += bvel * STEP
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
		-- fish tick
		if frozenRemain > 0 then
			frozenRemain -= STEP
		elseif not fishPaused then
			local dtf = STEP / mfac
			if fmode == "Follow" then
				ftgt = math.clamp(bar, minFish, maxFish)
				ftm = mfac / 1
			end
			local np, nfv = tweenService:SmoothDamp(fpos, ftgt, fvel, ftm, fmax, dtf)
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
		cost += CENTER_W * d * d
		if ad > softHalf then
			local e = ad - softHalf
			cost += e * e * SOFT_W
		end
		if ad > hardHalf then
			local e = ad - hardHalf
			cost += e * e * HARD_W
		end
		dbgBar, dbgFish = bar, fpos
	end
	return cost, dbgBar, dbgFish
end

local function onFrame()
	local reel = rc.ActiveReel
	if not reel or not reel.active or not reel.ready or reelRef ~= reel then
		prevPred = nil
		return
	end
	local rod = reel.core.rod
	local fish = reel.core.fish
	if reel.isPaused or reel.logicPaused or rod.Paused then
		return
	end

	if not discovered then
		discovered = true
		startT = os.clock()
		chargeBarRef = reel.reel_bar.playerbar:FindFirstChild("ChargeBar")
		if chargeBarRef then
			local bar = chargeBarRef:FindFirstChild("Bar")
			fillRef = bar and bar:FindFirstChild("Fill")
		end
		log("READY charge=" .. tostring(fillRef ~= nil) .. " barSize=" .. string.format("%.3f", reel.barSize) .. " bmv=" .. tostring(reel:GetValueNow("barMoveSpeed")) .. " accel=" .. tostring(reel:GetValueNow("accel")) .. " res=" .. tostring(reel:GetValueNow("resilience")))
	end

	local t0 = os.clock()
	-- prediction accuracy check (bar only, using current dir)
	if prevPred and prevActual then
		-- skip strict check; smoothed below
	end

	local now = ws:GetServerTimeNow()
	local locked = now < rod.InputLockedUntil
	local currentDir = rod.CurrentInputDirection

	local wantDir
	local dbgCH, dbgCR = 0, 0
	if locked then
		wantDir = currentDir
	else
		local cHold = simulate(reel, rod, fish, 1, HORIZON)
		local cRel = simulate(reel, rod, fish, -1, HORIZON)
		dbgCH, dbgCR = cHold, cRel
		if currentDir ~= 1 then
			cHold += SWITCH_PENALTY
		else
			cRel += SWITCH_PENALTY
		end
		wantDir = (cHold < cRel) and 1 or -1
	end
	lastCostH, lastCostR = dbgCH, dbgCR

	-- Maelstrom charge harvesting: quick 1-frame release to bank a full charge when fish is in bar
	local harvest = false
	if fillRef and not locked then
		local fill = fillRef.Size.X.Scale
		if currentDir == 1 and wantDir == 1 and fill >= HARVEST_FILL and reel.onbar == true then
			wantDir = -1
			harvest = true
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
		switches += 1
		if harvest then
			harvestCount += 1
			lastHarvestAt = os.clock()
			log(string.format("HARVEST #%d t=%.2f fill=%.2f progress=%.1f onbar=%s", harvestCount, os.clock() - startT, fillRef.Size.X.Scale, reel.progress, tostring(reel.onbar)))
		end
	end
	lastWant = wantDir
	decisions += 1
	ctrlTimeAccum += os.clock() - t0
	ctrlFrames += 1

	-- periodic telemetry
	local el = os.clock() - startT
	if el - lastLog >= 0.25 then
		lastLog = el
		local fill = fillRef and fillRef.Size.X.Scale or -1
		log(string.format("t=%.2f prog=%.1f bar=%.3f bvel=%.3f fish=%.3f fvel=%.3f dir=%d want=%d onbar=%s fill=%.2f cH=%.2f cR=%.2f", el, reel.progress, reel.barPosition, rod.CurrentVelocity, reel.fishPosition, fish.CurrentVelocity, rod.CurrentInputDirection, wantDir, tostring(reel.onbar), fill, lastCostH or -1, lastCostR or -1))
	end
end

local frameConn = runService.RenderStepped:Connect(function()
	local ok, err = pcall(onFrame)
	if not ok then
		log("controller error", err)
	end
end)

local castStart = os.clock()
local okC, resC = pcall(function()
	return castRF:InvokeServer(95, true)
end)
log("cast", tostring(okC), tostring(resC))

local prevState = state.Value
local sawReel = false
local endAt = nil
while os.clock() - castStart < 75 do
	if state.Value ~= prevState then
		prevState = state.Value
		log(string.format("t=%.2f state=%s", os.clock() - castStart, tostring(prevState)))
		if prevState == 9 then
			endAt = os.clock()
		end
	end
	if result ~= nil and endAt and os.clock() - endAt > 1.2 then
		break
	end
	if result == nil and endAt == nil and os.clock() - castStart > 60 then
		break
	end
	task.wait(0.03)
end

-- release if held
if reelRef and reelRef.core and reelRef.core.rod and reelRef.core.rod.CurrentInputDirection == 1 then
	pcall(function()
		reelRef.core.rod:InputEnded()
	end)
end
pcall(function()
	frameConn:Disconnect()
	reelConn:Disconnect()
end)
log(string.format("DONE result=%s harvests=%d switches=%d frames=%d avgCtrlMs=%.3f state=%s", result and tostring(result.won) .. "/" .. tostring(result.perfect) or "none", harvestCount, switches, ctrlFrames, ctrlFrames > 0 and (ctrlTimeAccum / ctrlFrames * 1000) or 0, tostring(state.Value)))
