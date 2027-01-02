local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Workspace = workspace
local LocalPlayer = Players.LocalPlayer
local genv = (type(getgenv) == "function" and getgenv()) or _G

local SCRIPT_NAME = "lunarium.space"
local SCRIPT_KEY = "LunariumSpace"
local WINDUI_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/main.lua"
local CONFIG_NAME = "counterduels"
local GAME_NAME = "Counter Duels"

local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print(string.format("[%s] %s", SCRIPT_NAME, table.concat(parts, " ")))
end

local function safeRequire(inst)
	if not inst then
		return nil
	end
	local ok, res = pcall(require, inst)
	if ok then
		return res
	end
	return nil
end





local GameLib = {
	weapon = nil,
	matchState = nil,
	playerMode = nil,
	bodies = nil,
	movement = nil,
	motionInput = nil,
}

local function ensureGameLib()
	if not GameLib.weapon or not GameLib.movement then
		local scripts = LocalPlayer:FindFirstChild("PlayerScripts")
		local client = scripts and scripts:FindFirstChild("CounterstrafeClient")
		if client then
			if not GameLib.weapon then
				local w = safeRequire(client:FindFirstChild("Weapon"))
				if type(w) == "table" then
					GameLib.weapon = w
				end
			end
			if not GameLib.movement then
				local m = safeRequire(client:FindFirstChild("Movement"))
				if type(m) == "table" then
					GameLib.movement = m
				end
			end
		end
	end
	if not GameLib.bodies or not GameLib.motionInput then
		local cs = ReplicatedStorage:FindFirstChild("Counterstrafe")
		if cs then
			if not GameLib.bodies then
				local b = safeRequire(cs:FindFirstChild("Bodies"))
				if type(b) == "table" then
					GameLib.bodies = b
				end
			end
			if not GameLib.motionInput then
				local mi = safeRequire(cs:FindFirstChild("MotionInput"))
				if type(mi) == "table" then
					GameLib.motionInput = mi
				end
			end
		end
	end
	if not GameLib.matchState or not GameLib.playerMode then
		local cd = ReplicatedStorage:FindFirstChild("CounterDuels")
		if cd then
			if not GameLib.matchState then
				local domains = cd:FindFirstChild("Domains")
				local match = domains and domains:FindFirstChild("Match")
				local shared = match and match:FindFirstChild("Shared")
				local ms = shared and safeRequire(shared:FindFirstChild("MatchState"))
				if type(ms) == "table" then
					GameLib.matchState = ms
				end
			end
			if not GameLib.playerMode then
				local platform = cd:FindFirstChild("Platform")
				local pm = platform and platform:FindFirstChild("PlayerMode")
				local shared = pm and pm:FindFirstChild("Shared")
				local mode = shared and safeRequire(shared:FindFirstChild("PlayerMode"))
				if type(mode) == "table" then
					GameLib.playerMode = mode
				end
			end
		end
	end
	return GameLib.weapon ~= nil
end

local function rawPhase()
	if type(GameLib.matchState) == "table" and type(GameLib.matchState.rawPhase) == "function" then
		local ok, phase = pcall(GameLib.matchState.rawPhase)
		if ok and type(phase) == "string" then
			return phase
		end
	end
	return "Lobby"
end

local function inCombat()
	if type(GameLib.playerMode) == "table" and type(GameLib.playerMode.isCombat) == "function" then
		local ok, res = pcall(GameLib.playerMode.isCombat, LocalPlayer)
		if ok then
			return res == true
		end
	end
	return LocalPlayer:GetAttribute("InMatch") == true
end

local function isEnemyPlayer(player)
	if player == LocalPlayer then
		return false
	end
	if type(GameLib.matchState) == "table" and type(GameLib.matchState.isEnemy) == "function" then
		local ok, res = pcall(GameLib.matchState.isEnemy, player)
		if ok then
			return res == true
		end
	end
	local myTeam = LocalPlayer:GetAttribute("Team") or ""
	local theirTeam = player:GetAttribute("Team") or ""
	if myTeam ~= "" and theirTeam ~= "" then
		return myTeam ~= theirTeam
	end
	return true
end





local DEFAULTS = {
	
	farmNotify = true,

	
	espEnabled = false,
	espBox = true,
	espFill = false,
	espName = true,
	espDistance = true,
	espHealth = true,
	espHeadDot = true,
	espTracer = false,
	espHighlight = false,
	espMaxDist = 400,
	espTextSize = 15,

	
	espColor = Color3.fromRGB(255, 82, 92),
	espNameColor = Color3.fromRGB(255, 255, 255),
	espNameBg = true,
	espChamColor = Color3.fromRGB(255, 82, 92),
	espChamFill = 0.6,
	espChamOutline = 0,
	espParticles = false,
	espParticleColor = Color3.fromRGB(186, 120, 255),
	espParticleCount = 14,

	
	nightMode = false,

	
	killEffects = true,
	killEffectColor = Color3.fromRGB(255, 200, 80),
	killEffectStyle = "All",

	
	aimFov = 140,
	aimMaxDist = 350,
	aimBone = "Head",
	aimVisibleCheck = true,
	aimShowFov = true,

	
	autoShootFov = 120,
	autoShootMaxDist = 400,
	autoShootShowFov = true,

	
	noRecoil = true,
	recoilComp = true,

	
	noFlash = false,
	thirdPerson = false,
	thirdPersonDist = 8,
	spinbot = false,
	spinSpeed = 720,
	pitchDown = false,

	
	aimEnabled = false,
	autoShoot = false,
}

local cfg = {}
for key, value in pairs(DEFAULTS) do
	cfg[key] = value
end

local running = true
local Window = nil
local WindUI = nil
local api = {}
local elements = {}
local suppress = 0
local configLoading = false
local configObj = nil
local configInfo = nil

local overviewStatusPara, overviewStatsPara
local espInfo
local aimStatusPara, aimStatsPara, autoShootStatusPara
local applyHvHPreset, applyLegitPreset, applySemiLegitPreset

local scheduleSave, saveConfigNow, reloadConfigFromDisk, resetConfigDefaults
local startAimbot, stopAimbot, panicStop
local setToggleProgrammatic, setSliderProgrammatic, setDropdownProgrammatic, setColorProgrammatic
local renderEsp, renderFov, clearEsp
local spawnKillEffect, clearKillFx, restoreNightMode

local runtime = {
	hookInstalled = false,
	origStepFire = nil,
	aimActive = false,
	aimName = nil,
	aimDist = 0,
	aimPoint = nil,
	aimAt = 0,
	lastHookTry = 0,
	shots = 0,
	redirected = 0,
	espCount = 0,
	autoShootHeld = false,
	autoShootTarget = nil,
	lastAutoShootPulse = 0,
	autoShootPulses = 0,
	recoilHooked = false,
	origGetRecoil = nil,
	origContactRoll = nil,
	lastRecoil = Vector2.new(0, 0),
	movementHooked = false,
	origStep = nil,
	spinAngle = 0,
	spinLastAt = 0,
	moveDelta = 0,
	motionInputHooked = false,
	origConsume = nil,
	yawQueue = {},
	nightActive = false,
	nightSaved = {},
	nightCC = nil,
	killHooked = false,
	killConn = nil,
	killFx = nil,
	killTotal = 0,
	lastEnemyPos = {},
}





local function notify(title, content, icon, duration)
	if not running or not cfg.farmNotify then
		return
	end
	pcall(function()
		WindUI:Notify({
			Title = title,
			Content = content,
			Icon = icon or "info",
			Duration = duration or 4,
		})
	end)
end

local function fmt(n)
	n = tonumber(n) or 0
	if n == math.floor(n) then
		return tostring(math.floor(n))
	end
	return string.format("%.1f", n)
end

local function formatDistance(d)
	if d >= 1000 then
		return string.format("%.1fkm", d / 1000)
	end
	return tostring(math.floor(d + 0.5)) .. "m"
end

local function getLocalChar()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if hum and root and hum.Health > 0 then
		return char, hum, root
	end
	return nil
end





local function characterParts(char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return nil
	end
	local head = char:FindFirstChild("Head")
	local body = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
	local root = char:FindFirstChild("HumanoidRootPart") or body
	if not (head and body and root) then
		return nil
	end
	if not (head:IsA("BasePart") and body:IsA("BasePart") and root:IsA("BasePart")) then
		return nil
	end
	return hum, head, body, root
end




local function visualTransform(char, root)
	if not (char and root) then
		return nil
	end
	if char ~= LocalPlayer.Character and char:GetAttribute("Parked") then
		local bodies = GameLib.bodies
		if not (bodies and type(bodies.where) == "function") then
			return nil
		end
		local ok, whereCF = pcall(bodies.where, char)
		if not ok or typeof(whereCF) ~= "CFrame" then
			return nil
		end
		return whereCF * root.CFrame:Inverse()
	end
	return CFrame.identity
end

local function getEnemyList()
	local list = {}
	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local char = player.Character
			if char and char.Parent == Workspace then
				local hum, head, body, root = characterParts(char)
				if hum and head and body and root and hum.Health > 0 then
					if isEnemyPlayer(player) then
						local transform = visualTransform(char, root)
						if transform then
							local name = player.DisplayName
							if type(name) ~= "string" or name == "" then
								name = player.Name
							end
							local rootPos = transform * root.Position
							local headPos = transform * head.Position
							local bodyPos = transform * body.Position
							if char:GetAttribute("Parked") and char ~= LocalPlayer.Character and rootPos.Y < -10 then
								
								transform = nil
							end
							if transform then
								list[#list + 1] = {
									player = player,
									userId = player.UserId,
									char = char,
									hum = hum,
									head = head,
									body = body,
									root = root,
									transform = transform,
									rootPos = rootPos,
									headPos = headPos,
									bodyPos = bodyPos,
									name = name,
									health = hum.Health,
									maxHealth = math.max(hum.MaxHealth or 100, 1),
								}
							end
						end
					end
				end
			end
		end
	end
	
	local myTeam = tostring(LocalPlayer:GetAttribute("Team") or "")
	local matchId = LocalPlayer:GetAttribute("MatchId")
	local arenas = Workspace:FindFirstChild("Arenas")
	local arena = arenas and type(matchId) == "string" and matchId ~= "" and arenas:FindFirstChild(matchId)
	if arena then
		local botNames = {}
		local botFaces = {}
		local cs = ReplicatedStorage:FindFirstChild("Counterstrafe")
		local matches = cs and cs:FindFirstChild("Matches")
		local matchInst = matches and matches:FindFirstChild(matchId)
		local namesAttr = (matchInst and matchInst:GetAttribute("BotNames")) or arena:GetAttribute("BotNames")
		local facesAttr = (matchInst and matchInst:GetAttribute("BotFaces")) or arena:GetAttribute("BotFaces")
		if type(namesAttr) == "string" then
			for part in string.gmatch(namesAttr, "[^,]+") do
				botNames[#botNames + 1] = part
			end
		end
		if type(facesAttr) == "string" then
			for part in string.gmatch(facesAttr, "[^,]+") do
				botFaces[#botFaces + 1] = tonumber(part) or 0
			end
		end
		for _, bot in ipairs(arena:GetChildren()) do
			if bot.Name == "TrainingBot" and bot:IsA("Model") then
				local botTeam = bot:GetAttribute("BotTeam")
				
				if botTeam == nil or tostring(botTeam) ~= myTeam then
					local hum, head, body, root = characterParts(bot)
					if hum and head and body and root and hum.Health > 0 then
						local transform = visualTransform(bot, root)
						if transform then
							local rootPos = transform * root.Position
							local headPos = transform * head.Position
							local bodyPos = transform * body.Position
							if bot:GetAttribute("Parked") and rootPos.Y < -10 then
								
								transform = nil
							end
							if transform then
								local lookId = tonumber(bot:GetAttribute("LookUserId"))
								local displayName = nil
								if lookId then
									for i, faceId in ipairs(botFaces) do
										if faceId == lookId and botNames[i] and botNames[i] ~= "" then
											displayName = botNames[i]
											break
										end
									end
								end
								if type(displayName) ~= "string" or displayName == "" then
									displayName = "Bot"
								end
								list[#list + 1] = {
									bot = true,
									userId = lookId,
									char = bot,
									hum = hum,
									head = head,
									body = body,
									root = root,
									transform = transform,
									rootPos = rootPos,
									headPos = headPos,
									bodyPos = bodyPos,
									name = displayName,
									health = hum.Health,
									maxHealth = math.max(hum.MaxHealth or 100, 1),
								}
							end
						end
					end
				end
			end
		end
	end
	return list
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local function pointVisible(fromPos, toPos, targetChar)
	local filter = {}
	local cam = Workspace.CurrentCamera
	if cam then
		filter[#filter + 1] = cam
	end
	local localChar = LocalPlayer.Character
	if localChar then
		filter[#filter + 1] = localChar
	end
	if targetChar then
		filter[#filter + 1] = targetChar
	end
	rayParams.FilterDescendantsInstances = filter
	local dir = toPos - fromPos
	local dist = dir.Magnitude
	if dist < 0.5 then
		return true
	end
	local hit = Workspace:Raycast(fromPos, dir, rayParams)
	return hit == nil or hit.Distance >= dist - 0.5
end


local function findAimTarget(fovPx, maxDist, bone, visCheck)
	local cam = Workspace.CurrentCamera
	local _, _, localRoot = getLocalChar()
	if not (cam and localRoot) then
		return nil
	end
	local vp = cam.ViewportSize
	local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	local eye = cam.CFrame.Position
	local best, bestScore, bestPoint, bestDist, bestName
	for _, info in ipairs(getEnemyList()) do
		local rootPos = info.rootPos
		local dist = (rootPos - localRoot.Position).Magnitude
		if dist <= maxDist then
			local candidates
			if bone == "Head" then
				candidates = { info.headPos }
			elseif bone == "Torso" then
				candidates = { info.bodyPos }
			else
				candidates = { info.headPos, info.bodyPos, info.rootPos }
			end
			for _, worldPoint in ipairs(candidates) do
				local sp, onScreen = cam:WorldToViewportPoint(worldPoint)
				if onScreen and sp.Z > 0 then
					local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
					if d <= fovPx and (not bestScore or d < bestScore) then
						if (not visCheck) or pointVisible(eye, worldPoint, info.char) then
							best = info
							bestScore = d
							bestPoint = worldPoint
							bestDist = dist
							bestName = info.name
						end
					end
				end
			end
		end
	end
	if best then
		return best, bestPoint, bestDist, bestName
	end
	return nil
end





local function installAimHook()
	if runtime.hookInstalled then
		return true
	end
	local weapon = GameLib.weapon
	if not (weapon and type(weapon.stepFire) == "function") then
		return false
	end
	runtime.origStepFire = weapon.stepFire
	weapon.stepFire = function(focus, lookVector)
		local aimed = false
		if running and cfg.aimEnabled and focus and typeof(lookVector) == "Vector3" then
			local target, point, dist, name = findAimTarget(
				tonumber(cfg.aimFov) or 140,
				tonumber(cfg.aimMaxDist) or 350,
				tostring(cfg.aimBone or "Head"),
				cfg.aimVisibleCheck ~= false
			)
			if target and point then
				local dir = point - focus.Position
				if dir.Magnitude > 0.5 then
					lookVector = dir.Unit
					if cfg.recoilComp then
						local rx, ry = runtime.lastRecoil.X or 0, runtime.lastRecoil.Y or 0
						if math.abs(rx) > 0.001 or math.abs(ry) > 0.001 then
							local pitch = math.asin(math.clamp(lookVector.Y, -1, 1)) - math.rad(rx * 2)
							local yaw = math.atan2(-lookVector.X, -lookVector.Z) - math.rad(ry * 2)
							lookVector = CFrame.fromOrientation(pitch, yaw, 0).LookVector
						end
					end
					aimed = true
					runtime.aimActive = true
					runtime.aimName = name
					runtime.aimDist = dist
					runtime.aimPoint = point
					runtime.aimAt = os.clock()
				end
			end
		end
		if not aimed then
			runtime.aimActive = false
		end
		local beforeAmmo = tonumber(weapon.ammo)
		local result = runtime.origStepFire(focus, lookVector)
		local afterAmmo = tonumber(weapon.ammo)
		if beforeAmmo and afterAmmo and afterAmmo < beforeAmmo then
			runtime.shots += 1
			if aimed then
				runtime.redirected += 1
			end
		end
		return result
	end
	runtime.hookInstalled = true
	runtime.lastHookTry = os.clock()
	return true
end

local function uninstallAimHook()
	local weapon = GameLib.weapon
	if runtime.hookInstalled and weapon and runtime.origStepFire then
		pcall(function()
			if weapon.stepFire ~= runtime.origStepFire then
				weapon.stepFire = runtime.origStepFire
			end
		end)
	end
	runtime.hookInstalled = false
	runtime.origStepFire = nil
	runtime.aimActive = false
	runtime.aimName = nil
	runtime.aimPoint = nil
end





local function installRecoilHook()
	if runtime.recoilHooked then
		return true
	end
	local weapon = GameLib.weapon
	if not (weapon and type(weapon.getRecoil) == "function") then
		return false
	end
	runtime.origGetRecoil = weapon.getRecoil
	weapon.getRecoil = function()
		local rx, ry = 0, 0
		if runtime.origGetRecoil then
			local ok, a, b = pcall(runtime.origGetRecoil)
			if ok then
				rx = tonumber(a) or 0
				ry = tonumber(b) or 0
			end
		end
		runtime.lastRecoil = Vector2.new(rx, ry)
		if running and cfg.noRecoil then
			return 0, 0
		end
		return rx, ry
	end
	if type(weapon.contactRoll) == "function" then
		runtime.origContactRoll = weapon.contactRoll
		weapon.contactRoll = function(...)
			if running and cfg.noRecoil then
				return 0
			end
			return runtime.origContactRoll(...)
		end
	end
	runtime.recoilHooked = true
	return true
end

local function uninstallRecoilHook()
	local weapon = GameLib.weapon
	if runtime.recoilHooked and weapon then
		if runtime.origGetRecoil then
			pcall(function()
				weapon.getRecoil = runtime.origGetRecoil
			end)
		end
		if runtime.origContactRoll then
			pcall(function()
				weapon.contactRoll = runtime.origContactRoll
			end)
		end
	end
	runtime.recoilHooked = false
	runtime.origGetRecoil = nil
	runtime.origContactRoll = nil
end





local function installMovementHook()
	if runtime.movementHooked then
		return true
	end
	local movement = GameLib.movement
	if not (movement and type(movement.step) == "function") then
		return false
	end
	runtime.origStep = movement.step
	movement.step = function(dt, yaw, frozen)
		if running then
			local now = os.clock()
			local delta = math.clamp(now - (runtime.spinLastAt or now), 0, 0.1)
			runtime.spinLastAt = now
			local clientYaw = tonumber(yaw) or 0
			if cfg.spinbot then
				runtime.spinAngle = ((runtime.spinAngle or 0) + (tonumber(cfg.spinSpeed) or 720) * delta) % 360
				local spinYaw = math.rad(runtime.spinAngle)
				local q = runtime.yawQueue
				q[#q + 1] = { spin = spinYaw, client = clientYaw }
				if #q > 24 then
					table.remove(q, 1)
				end
				runtime.moveDelta = spinYaw - clientYaw
				yaw = spinYaw
			else
				runtime.moveDelta = 0
				if #runtime.yawQueue > 0 then
					runtime.yawQueue = {}
				end
			end
			if cfg.pitchDown then
				movement.pitch = -89
			end
		end
		return runtime.origStep(dt, yaw, frozen)
	end
	runtime.movementHooked = true
	return true
end



local function installMotionInputHook()
	if runtime.motionInputHooked then
		return true
	end
	local mi = GameLib.motionInput
	if not (mi and type(mi.consume) == "function") then
		return false
	end
	runtime.origConsume = mi.consume
	mi.consume = function(self, t)
		local data = runtime.origConsume(self, t)
		if running and cfg.spinbot and data then
			local delta = nil
			local q = runtime.yawQueue
			local usedYaw = tonumber(data.yaw) or 0
			local matchIndex = nil
			for i = #q, 1, -1 do
				if q[i].spin == usedYaw then
					delta = q[i].spin - q[i].client
					matchIndex = i
					break
				end
			end
			if matchIndex then
				for _ = 1, matchIndex do
					table.remove(q, 1)
				end
			end
			if delta == nil then
				delta = runtime.moveDelta
			end
			if type(delta) == "number" and math.abs(delta) > 1e-6 then
				local x, z = tonumber(data.x) or 0, tonumber(data.z) or 0
				if math.abs(x) > 1e-6 or math.abs(z) > 1e-6 then
					local c, s = math.cos(delta), math.sin(delta)
					data.x = x * c - z * s
					data.z = x * s + z * c
				end
			end
		end
		return data
	end
	runtime.motionInputHooked = true
	return true
end

local function uninstallMotionInputHook()
	local mi = GameLib.motionInput
	if runtime.motionInputHooked and mi and runtime.origConsume then
		pcall(function()
			mi.consume = runtime.origConsume
		end)
	end
	runtime.motionInputHooked = false
	runtime.origConsume = nil
	runtime.moveDelta = 0
	runtime.yawQueue = {}
end

local function uninstallMovementHook()
	local movement = GameLib.movement
	if runtime.movementHooked and movement and runtime.origStep then
		pcall(function()
			movement.step = runtime.origStep
		end)
	end
	runtime.movementHooked = false
	runtime.origStep = nil
end





local function releaseAutoShoot()
	if runtime.autoShootHeld then
		runtime.autoShootHeld = false
		local weapon = GameLib.weapon
		if weapon and type(weapon.setTrigger) == "function" then
			pcall(weapon.setTrigger, false)
		end
	end
	runtime.autoShootTarget = nil
end

local function autoShootTick(now)
	if not cfg.autoShoot or not running then
		if runtime.autoShootHeld then
			releaseAutoShoot()
		end
		return
	end
	local weapon = GameLib.weapon
	if not (weapon and type(weapon.setTrigger) == "function") then
		return
	end
	local stats = nil
	pcall(function()
		stats = weapon.stats()
	end)
	local melee = type(stats) == "table" and stats.Melee == true
	local ammo = tonumber(weapon.ammo) or 0
	local canFire = false
	if not melee and not weapon.reloading and ammo > 0 then
		local phase = rawPhase()
		local allowedPhase = phase == "Live" or phase == "Practice" or phase == "FFAWait"
		local frozen = LocalPlayer:GetAttribute("Frozen") == true
		local menuOpen = LocalPlayer:GetAttribute("MenuOpen") == true
		if inCombat() and allowedPhase and not frozen and not menuOpen then
			local target, _, _, name = findAimTarget(
				tonumber(cfg.autoShootFov) or 120,
				tonumber(cfg.autoShootMaxDist) or 400,
				tostring(cfg.aimBone or "Head"),
				true
			)
			if target then
				canFire = true
				runtime.autoShootTarget = name
			end
		end
	end
	if canFire then
		local interval = tonumber(stats and stats.FireInterval) or 0.1
		local automatic = type(stats) == "table" and stats.Automatic == true
		if automatic then
			if not runtime.autoShootHeld then
				runtime.autoShootHeld = true
				runtime.lastAutoShootPulse = now
				pcall(function()
					weapon.setTrigger(false)
					weapon.setTrigger(true)
				end)
				runtime.autoShootPulses += 1
			end
		else
			if now - (runtime.lastAutoShootPulse or 0) >= math.max(interval, 0.06) then
				runtime.lastAutoShootPulse = now
				runtime.autoShootHeld = true
				pcall(function()
					weapon.setTrigger(false)
					weapon.setTrigger(true)
				end)
				runtime.autoShootPulses += 1
			end
		end
	else
		runtime.autoShootTarget = nil
		if runtime.autoShootHeld then
			releaseAutoShoot()
		end
	end
end

local function noFlashTick()
	if not cfg.noFlash then
		return
	end
	local gui = LocalPlayer:FindFirstChild("PlayerGui")
	local fx = gui and gui:FindFirstChild("FlashbangExposure")
	if not fx then
		return
	end
	pcall(function()
		if fx:IsA("ScreenGui") or fx:IsA("LayerCollector") then
			if fx.Enabled then
				fx.Enabled = false
			end
		end
		for _, d in ipairs(fx:GetDescendants()) do
			if d:IsA("GuiObject") and d.Name == "Whiteout" and d.Visible then
				d.Visible = false
			end
		end
	end)
end





local NIGHT_PROPS = {
	Ambient = Color3.fromRGB(22, 24, 40),
	OutdoorAmbient = Color3.fromRGB(30, 34, 58),
	Brightness = 0.45,
	ClockTime = 0,
	ExposureCompensation = -0.6,
	EnvironmentDiffuseScale = 0.25,
	EnvironmentSpecularScale = 0.15,
	GlobalShadows = true,
}
local NIGHT_ORDER = { "Ambient", "OutdoorAmbient", "Brightness", "ClockTime", "ExposureCompensation", "EnvironmentDiffuseScale", "EnvironmentSpecularScale", "GlobalShadows" }

local function applyNightMode()
	if runtime.nightActive then
		return
	end
	local saved = {}
	for _, prop in ipairs(NIGHT_ORDER) do
		local ok, value = pcall(function()
			return Lighting[prop]
		end)
		if ok then
			saved[prop] = value
		end
	end
	runtime.nightSaved = saved
	local ok, cc = pcall(function()
		local c = Instance.new("ColorCorrectionEffect")
		c.Name = "LunariumNight"
		c.Brightness = -0.12
		c.Contrast = 0.12
		c.Saturation = -0.25
		c.TintColor = Color3.fromRGB(150, 170, 255)
		c.Parent = Lighting
		return c
	end)
	runtime.nightCC = ok and cc or nil
	runtime.nightActive = true
end

restoreNightMode = function()
	if not runtime.nightActive then
		return
	end
	runtime.nightActive = false
	for prop, value in pairs(runtime.nightSaved or {}) do
		pcall(function()
			Lighting[prop] = value
		end)
	end
	runtime.nightSaved = {}
	if runtime.nightCC then
		pcall(function()
			runtime.nightCC:Destroy()
		end)
		runtime.nightCC = nil
	end
end

local function nightModeTick()
	if cfg.nightMode then
		if not runtime.nightActive then
			applyNightMode()
		end
		pcall(function()
			for prop, value in pairs(NIGHT_PROPS) do
				if Lighting[prop] ~= value then
					Lighting[prop] = value
				end
			end
		end)
	elseif runtime.nightActive then
		restoreNightMode()
	end
end





local hasDrawing = Drawing ~= nil and type(Drawing.new) == "function"
local FONT_UI = 0
if hasDrawing and Drawing.Fonts then
	FONT_UI = Drawing.Fonts.UI or Drawing.Fonts.System or 0
end

local function makeDrawing(kind, props)
	if not hasDrawing then
		return nil
	end
	local ok, obj = pcall(Drawing.new, kind)
	if not ok or not obj then
		return nil
	end
	if props then
		for k, v in pairs(props) do
			pcall(function()
				obj[k] = v
			end)
		end
	end
	return obj
end

local function removeDrawing(obj)
	if not obj then
		return
	end
	local ok = pcall(function()
		obj:Remove()
	end)
	if not ok then
		pcall(function()
			obj:Destroy()
		end)
	end
end

local function newText(size)
	return makeDrawing("Text", {
		Text = "",
		Size = size or 14,
		Font = FONT_UI,
		ZIndex = 8,
		Center = true,
		Centered = true,
		Outline = true,
		Outlined = true,
		OutlineColor = Color3.new(0, 0, 0),
		OutlineOpacity = 1,
		Transparency = 1,
		Color = Color3.new(1, 1, 1),
		Visible = false,
	})
end

local espEntries = {}
local ESP_KEYS = { "fill", "box", "tracer", "healthBg", "healthBar", "headDot", "nameBg", "name", "dist" }
local MAX_PARTICLES = 24

local function toColor3(value, fallback)
	if typeof(value) == "Color3" then
		return value
	end
	return fallback
end

local function createParticle(e, index)
	local pc = makeDrawing("Circle", { Filled = true, Thickness = 1, Transparency = 1, NumSides = 12, Visible = false, ZIndex = 3 })
	if pc then
		e.particles[index] = pc
	end
	return pc
end

local function createEntry()
	local e = { particles = {} }
	e.fill = makeDrawing("Square", { Filled = true, Thickness = 0, Transparency = 0.25, Visible = false, ZIndex = 4 })
	e.box = makeDrawing("Square", { Filled = false, Thickness = 2, Transparency = 1, Visible = false, ZIndex = 5 })
	e.tracer = makeDrawing("Line", { Thickness = 1.5, Transparency = 1, Visible = false, ZIndex = 3 })
	e.healthBg = makeDrawing("Square", { Filled = true, Thickness = 0, Color = Color3.new(0, 0, 0), Transparency = 0.45, Visible = false, ZIndex = 5 })
	e.healthBar = makeDrawing("Square", { Filled = true, Thickness = 0, Transparency = 1, Visible = false, ZIndex = 6 })
	e.headDot = makeDrawing("Circle", { Filled = true, Thickness = 1, Transparency = 1, NumSides = 16, Visible = false, ZIndex = 6 })
	e.nameBg = makeDrawing("Square", { Filled = true, Thickness = 0, Color = Color3.new(0, 0, 0), Transparency = 0.5, Visible = false, ZIndex = 7 })
	e.name = newText(15)
	e.dist = newText(12)
	return e
end

local function hideEntry(e)
	if not e then
		return
	end
	for _, key in ipairs(ESP_KEYS) do
		local obj = e[key]
		if obj then
			pcall(function()
				obj.Visible = false
			end)
		end
	end
	if e.particles then
		for _, pc in pairs(e.particles) do
			pcall(function()
				pc.Visible = false
			end)
		end
	end
	if e.highlight and e.highlight.Enabled then
		pcall(function()
			e.highlight.Enabled = false
		end)
	end
end

local function destroyEntry(char)
	local e = espEntries[char]
	if not e then
		return
	end
	espEntries[char] = nil
	for _, key in ipairs(ESP_KEYS) do
		removeDrawing(e[key])
	end
	if e.particles then
		for _, pc in pairs(e.particles) do
			removeDrawing(pc)
		end
		e.particles = {}
	end
	if e.highlight then
		pcall(function()
			e.highlight:Destroy()
		end)
		e.highlight = nil
	end
end

clearEsp = function()
	for char in pairs(espEntries) do
		destroyEntry(char)
	end
	runtime.espCount = 0
end

local function ensureHighlight(e, adornee, color, fillTransparency, outlineTransparency)
	local hl = e.highlight
	if hl and (hl.Adornee ~= adornee or hl.Parent ~= adornee) then
		pcall(function()
			hl:Destroy()
		end)
		hl = nil
		e.highlight = nil
	end
	if not hl then
		local ok, created = pcall(function()
			local h = Instance.new("Highlight")
			h.Name = "LunariumHighlight"
			h.Adornee = adornee
			h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			h.FillTransparency = 0.6
			h.OutlineTransparency = 0
			h.Parent = adornee
			return h
		end)
		if ok then
			hl = created
			e.highlight = hl
		end
	end
	if hl then
		hl.FillColor = color
		hl.OutlineColor = color
		hl.FillTransparency = math.clamp(tonumber(fillTransparency) or 0.6, 0, 1)
		hl.OutlineTransparency = math.clamp(tonumber(outlineTransparency) or 0, 0, 1)
		hl.Enabled = true
	end
end

local function addPartCorners(part, cf, pts, cam)
	if not (part and part:IsA("BasePart")) then
		return
	end
	local size = part.Size
	for _, sx in ipairs({ -0.5, 0.5 }) do
		for _, sy in ipairs({ -0.5, 0.5 }) do
			for _, sz in ipairs({ -0.5, 0.5 }) do
				local world = cf * Vector3.new(sx * size.X, sy * size.Y, sz * size.Z)
				local sp, onScreen = cam:WorldToViewportPoint(world)
				if onScreen and sp.Z > 0 then
					pts[#pts + 1] = sp
				end
			end
		end
	end
end

renderEsp = function()
	if not hasDrawing then
		return
	end
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local vp = cam.ViewportSize
	local vpX, vpY = vp.X, vp.Y
	local camCF = cam.CFrame
	local camPos = camCF.Position
	local camLook = camCF.LookVector
	local activeSet = {}
	if cfg.espEnabled then
		local list = getEnemyList()
		local maxDist = tonumber(cfg.espMaxDist) or 400
		local textSize = math.clamp(tonumber(cfg.espTextSize) or 15, 8, 32)
		local color = toColor3(cfg.espColor, Color3.fromRGB(255, 82, 92))
		local nameColor = toColor3(cfg.espNameColor, Color3.fromRGB(255, 255, 255))
		local chamColor = toColor3(cfg.espChamColor, color)
		local particleColor = toColor3(cfg.espParticleColor, Color3.fromRGB(186, 120, 255))
		local chamFill = math.clamp(tonumber(cfg.espChamFill) or 0.6, 0, 1)
		local chamOutline = math.clamp(tonumber(cfg.espChamOutline) or 0, 0, 1)
		local particleCount = math.clamp(math.floor(tonumber(cfg.espParticleCount) or 14), 4, MAX_PARTICLES)
		local nowClock = os.clock()
		local tracerOrigin = Vector2.new(vpX * 0.5, vpY)
		for _, info in ipairs(list) do
			local char = info.char
			local rootPos = info.rootPos
			local toRoot = rootPos - camPos
			local dist = toRoot.Magnitude
			local draw = false
			if dist <= maxDist and toRoot:Dot(camLook) > -2 then
				local csp, con = cam:WorldToViewportPoint(rootPos)
				draw = con
					or (csp.X > -vpX * 0.5 and csp.X < vpX * 1.5 and csp.Y > -vpY * 0.5 and csp.Y < vpY * 1.5)
			end
			if draw then
				local pts = {}
				local transform = info.transform or CFrame.identity
				for _, part in ipairs(char:GetChildren()) do
					if part:IsA("BasePart") then
						addPartCorners(part, transform * part.CFrame, pts, cam)
					end
				end
				if #pts > 0 then
					local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
					for _, sp in ipairs(pts) do
						if sp.X < minX then minX = sp.X end
						if sp.X > maxX then maxX = sp.X end
						if sp.Y < minY then minY = sp.Y end
						if sp.Y > maxY then maxY = sp.Y end
					end
					local w, h = maxX - minX, maxY - minY
					if w >= 2 and h >= 4 then
						local padX = math.max(2, w * 0.1)
						minX -= padX
						maxX += padX
						minY -= 2
						maxY += 2
						if maxX > 0 and minX < vpX and maxY > 0 and minY < vpY then
							local e = espEntries[char]
							if not e then
								e = createEntry()
								espEntries[char] = e
							end
							activeSet[char] = true
							local pos = Vector2.new(minX, minY)
							local size = Vector2.new(maxX - minX, maxY - minY)
							local cx = (minX + maxX) * 0.5
							if e.box then
								e.box.Position = pos
								e.box.Size = size
								e.box.Color = color
								e.box.Thickness = 2
								e.box.Visible = cfg.espBox == true
							end
							if e.fill then
								e.fill.Position = pos
								e.fill.Size = size
								e.fill.Color = color
								e.fill.Visible = cfg.espFill == true and cfg.espBox == true
							end
							if e.healthBg then
								e.healthBg.Position = Vector2.new(minX - 6, minY)
								e.healthBg.Size = Vector2.new(3, maxY - minY)
								e.healthBg.Visible = cfg.espHealth == true and cfg.espBox == true
							end
							if e.healthBar then
								local frac = math.clamp((info.health or 1) / (info.maxHealth or 1), 0, 1)
								local bh = (maxY - minY) * frac
								e.healthBar.Position = Vector2.new(minX - 6, maxY - bh)
								e.healthBar.Size = Vector2.new(3, bh)
								e.healthBar.Color = Color3.fromRGB(255, 70, 70):Lerp(Color3.fromRGB(90, 240, 120), frac)
								e.healthBar.Visible = cfg.espHealth == true and cfg.espBox == true
							end
							if e.name then
								local nameCenterY = minY - 4 - textSize * 0.62
								e.name.Text = info.name
								e.name.Size = textSize
								e.name.Position = Vector2.new(cx, nameCenterY)
								e.name.Color = nameColor
								e.name.Visible = cfg.espName == true
								if e.nameBg then
									local nameW = math.max(18, #tostring(info.name) * textSize * 0.58 + 10)
									local nameH = textSize + 4
									e.nameBg.Position = Vector2.new(cx - nameW * 0.5, nameCenterY - nameH * 0.5)
									e.nameBg.Size = Vector2.new(nameW, nameH)
									e.nameBg.Visible = cfg.espName == true and cfg.espNameBg == true
								end
							elseif e.nameBg then
								e.nameBg.Visible = false
							end
							if cfg.espParticles then
								local cy = (minY + maxY) * 0.5
								local rx = w * 0.5 + 10 + math.min(w, h) * 0.16
								local ry = h * 0.5 + 10
								for i = 1, MAX_PARTICLES do
									local pc = e.particles[i]
									if not pc and i <= particleCount then
										pc = createParticle(e, i)
									end
									if pc then
										if i <= particleCount then
											local ang = nowClock * 1.9 + i * ((math.pi * 2) / particleCount)
											local bob = math.sin(nowClock * 2.4 + i * 1.7) * 5
											local tw = 0.5 + 0.5 * math.sin(nowClock * 3.1 + i * 2.1)
											pc.Position = Vector2.new(cx + math.cos(ang) * rx, cy + math.sin(ang) * ry + bob)
											pc.Radius = 1.4 + tw * 2.2
											pc.Color = particleColor:Lerp(Color3.new(1, 1, 1), 0.35 * tw)
											pc.Transparency = 0.1 + 0.35 * (1 - tw)
											pc.Visible = true
										else
											pc.Visible = false
										end
									end
								end
							elseif next(e.particles) ~= nil then
								for _, pc in pairs(e.particles) do
									if pc.Visible then
										pc.Visible = false
									end
								end
							end
							if e.dist then
								local ds = math.max(11, textSize - 3)
								e.dist.Text = formatDistance(dist)
								e.dist.Size = ds
								e.dist.Position = Vector2.new(cx, maxY + 4 + ds * 0.62)
								e.dist.Color = color
								e.dist.Visible = cfg.espDistance == true
							end
							if e.tracer then
								e.tracer.From = tracerOrigin
								e.tracer.To = Vector2.new(cx, maxY)
								e.tracer.Color = color
								e.tracer.Visible = cfg.espTracer == true
							end
							if e.headDot then
								local hsp, onScreen = cam:WorldToViewportPoint(info.headPos)
								if onScreen and hsp.Z > 0 then
									e.headDot.Position = Vector2.new(hsp.X, hsp.Y)
									e.headDot.Radius = math.max(2, textSize * 0.16)
									e.headDot.Color = color
									e.headDot.Visible = cfg.espHeadDot == true
								else
									e.headDot.Visible = false
								end
							end
							if cfg.espHighlight then
								local adornee = char
								local bodies = GameLib.bodies
								if bodies and type(bodies.drawn) == "function" then
									local okDraw, drawn = pcall(bodies.drawn, char)
									if okDraw and typeof(drawn) == "Instance" then
										adornee = drawn
									end
								end
								ensureHighlight(e, adornee, chamColor, chamFill, chamOutline)
							elseif e.highlight and e.highlight.Enabled then
								e.highlight.Enabled = false
							end
						end
					end
				end
			end
		end
	end
	local count = 0
	for char in pairs(activeSet) do
		count += 1
	end
	runtime.espCount = count
	for char, e in pairs(espEntries) do
		if not char.Parent or not char:IsDescendantOf(Workspace) then
			destroyEntry(char)
		elseif not activeSet[char] then
			hideEntry(e)
		end
	end
end

local aimCircle = makeDrawing("Circle", { Filled = false, Thickness = 1.5, Transparency = 1, NumSides = 64, Visible = false, ZIndex = 2 })
local autoShootCircle = makeDrawing("Circle", { Filled = false, Thickness = 1.5, Transparency = 1, NumSides = 64, Visible = false, ZIndex = 2 })

renderFov = function()
	if not hasDrawing then
		return
	end
	local cam = Workspace.CurrentCamera
	if not cam then
		return
	end
	local vp = cam.ViewportSize
	local center = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	if aimCircle then
		if cfg.aimEnabled and cfg.aimShowFov then
			aimCircle.Position = center
			aimCircle.Radius = math.clamp(tonumber(cfg.aimFov) or 140, 4, 2000)
			aimCircle.Color = Color3.fromHex("#f59e0b")
			aimCircle.Visible = true
		else
			aimCircle.Visible = false
		end
	end
	if autoShootCircle then
		if cfg.autoShoot and cfg.autoShootShowFov then
			autoShootCircle.Position = center
			autoShootCircle.Radius = math.clamp(tonumber(cfg.autoShootFov) or 120, 4, 2000)
			autoShootCircle.Color = Color3.fromHex("#ef4444")
			autoShootCircle.Visible = true
		else
			autoShootCircle.Visible = false
		end
	end
end





local KILL_PARTICLES = 42
local KILL_RINGS = 3
local KILL_BOLTS = 12
local killPool = nil

local function ensureKillPool()
	if killPool then
		return killPool
	end
	if not hasDrawing then
		return nil
	end
	local pool = { parts = {}, rings = {}, bolts = {}, title = newText(34), sub = newText(15) }
	for i = 1, KILL_PARTICLES do
		pool.parts[i] = makeDrawing("Circle", { Filled = true, Thickness = 1, Transparency = 1, NumSides = 12, Visible = false, ZIndex = 30 })
	end
	for i = 1, KILL_RINGS do
		pool.rings[i] = makeDrawing("Circle", { Filled = false, Thickness = 2.5, Transparency = 1, NumSides = 48, Visible = false, ZIndex = 29 })
	end
	for i = 1, KILL_BOLTS do
		pool.bolts[i] = makeDrawing("Line", { Thickness = 2, Transparency = 1, Visible = false, ZIndex = 31 })
	end
	if pool.title then
		pool.title.Size = 34
		pool.title.ZIndex = 32
	end
	if pool.sub then
		pool.sub.Size = 15
		pool.sub.ZIndex = 32
	end
	killPool = pool
	return pool
end

clearKillFx = function()
	runtime.killFx = nil
	if not killPool then
		return
	end
	for _, list in ipairs({ killPool.parts, killPool.rings, killPool.bolts }) do
		for _, obj in ipairs(list) do
			if obj then
				pcall(function()
					obj.Visible = false
				end)
			end
		end
	end
	if killPool.title then
		pcall(function()
			killPool.title.Visible = false
		end)
	end
	if killPool.sub then
		pcall(function()
			killPool.sub.Visible = false
		end)
	end
end

spawnKillEffect = function(worldPos, headshot, victimName)
	runtime.killTotal += 1
	if not cfg.killEffects or not running then
		return
	end
	local pool = ensureKillPool()
	if not pool then
		return
	end
	local cam = Workspace.CurrentCamera
	local ox, oy = 640, 360
	if cam then
		local vp = cam.ViewportSize
		ox, oy = vp.X * 0.5, vp.Y * 0.5
		if worldPos then
			local okPos, sp, onScreen = pcall(function()
				return cam:WorldToViewportPoint(worldPos)
			end)
			if okPos and onScreen and sp.Z > 0 then
				ox, oy = sp.X, sp.Y
			end
		end
	end
	local color = toColor3(cfg.killEffectColor, Color3.fromRGB(255, 200, 80))
	local parts = {}
	for i = 1, KILL_PARTICLES do
		local ang = (i / KILL_PARTICLES) * math.pi * 2 + math.random() * 0.4
		local speed = 130 + math.random() * 400
		parts[i] = {
			vx = math.cos(ang) * speed,
			vy = math.sin(ang) * speed - 140,
			size = 2 + math.random() * 4.5,
			life = 0.55 + math.random() * 0.45,
			tint = math.random(),
		}
	end
	local bolts = {}
	for i = 1, KILL_BOLTS do
		local ang = (i / KILL_BOLTS) * math.pi * 2 + (math.random() - 0.5) * 0.45
		local len = 70 + math.random() * 95
		local jitter = (math.random() - 0.5) * 52
		local px, py = math.cos(ang + math.pi * 0.5), math.sin(ang + math.pi * 0.5)
		bolts[i] = {
			fromX = ox + math.cos(ang) * len * 0.12 + px * jitter,
			fromY = oy + math.sin(ang) * len * 0.12 + py * jitter,
			toX = ox + math.cos(ang) * len - px * jitter * 0.5,
			toY = oy + math.sin(ang) * len - py * jitter * 0.5,
		}
	end
	runtime.killFx = {
		t0 = os.clock(),
		x = ox,
		y = oy,
		color = color,
		title = headshot and "HEADSHOT" or "KILL",
		sub = tostring(victimName or ""),
		parts = parts,
		bolts = bolts,
	}
end

local function renderKillFx()
	local fx = runtime.killFx
	if not fx then
		return
	end
	local pool = killPool
	if not pool then
		runtime.killFx = nil
		return
	end
	local elapsed = os.clock() - fx.t0
	if elapsed > 1.35 then
		clearKillFx()
		return
	end
	local style = tostring(cfg.killEffectStyle or "All")
	local showBurst = style == "Burst" or style == "All"
	local showRings = style == "Shockwave" or style == "All"
	local showBolts = style == "Lightning" or style == "All"
	local color = fx.color
	for i, obj in ipairs(pool.parts) do
		if obj then
			local p = fx.parts[i]
			if showBurst and p and elapsed < p.life then
				local fade = 1 - (elapsed / p.life)
				obj.Position = Vector2.new(fx.x + p.vx * elapsed, fx.y + p.vy * elapsed + 260 * elapsed * elapsed)
				obj.Radius = p.size * (0.45 + 0.55 * fade)
				obj.Color = color:Lerp(Color3.new(1, 1, 1), p.tint * 0.6)
				obj.Transparency = math.clamp(1 - fade, 0, 1)
				obj.Visible = true
			elseif obj.Visible then
				obj.Visible = false
			end
		end
	end
	for i, obj in ipairs(pool.rings) do
		if obj then
			local rp = (elapsed - (i - 1) * 0.12) / 0.62
			if showRings and rp >= 0 and rp <= 1 then
				obj.Position = Vector2.new(fx.x, fx.y)
				obj.Radius = 10 + rp * 150
				obj.Thickness = 2.5 * (1 - rp * 0.6)
				obj.Color = color
				obj.Transparency = 0.1 + rp * 0.85
				obj.Visible = true
			elseif obj.Visible then
				obj.Visible = false
			end
		end
	end
	for i, obj in ipairs(pool.bolts) do
		if obj then
			local b = fx.bolts[i]
			local flash = math.floor(elapsed * 36 + i) % 3 ~= 0
			if showBolts and b and elapsed < 0.34 and flash then
				obj.From = Vector2.new(b.fromX, b.fromY)
				obj.To = Vector2.new(b.toX, b.toY)
				obj.Color = color:Lerp(Color3.new(1, 1, 1), 0.5)
				obj.Transparency = 0.05 + elapsed * 0.9
				obj.Visible = true
			elseif obj.Visible then
				obj.Visible = false
			end
		end
	end
	if pool.title then
		local tp = math.clamp(elapsed / 1.0, 0, 1)
		pool.title.Text = fx.title
		pool.title.Position = Vector2.new(fx.x, fx.y - 36 - 46 * tp)
		pool.title.Size = 30 + 10 * (1 - tp)
		pool.title.Color = color:Lerp(Color3.new(1, 1, 1), 0.35)
		pool.title.Transparency = math.clamp(tp * 1.35, 0, 1)
		pool.title.Visible = elapsed < 1.0
	end
	if pool.sub then
		local tp = math.clamp(elapsed / 1.15, 0, 1)
		pool.sub.Text = fx.sub
		pool.sub.Position = Vector2.new(fx.x, fx.y + 4 - 20 * tp)
		pool.sub.Color = Color3.new(1, 1, 1)
		pool.sub.Transparency = math.clamp(tp * 1.3, 0, 1)
		pool.sub.Visible = elapsed < 1.15 and fx.sub ~= ""
	end
end

local function installKillHook()
	if runtime.killHooked then
		return true
	end
	local rs = ReplicatedStorage:FindFirstChild("Counterstrafe")
	local network = rs and rs:FindFirstChild("Network")
	local wireInst = network and network:FindFirstChild("Wire")
	local remotes = rs and rs:FindFirstChild("Remotes")
	local killRemote = remotes and remotes:FindFirstChild("Kill")
	if not (wireInst and killRemote) then
		return false
	end
	local wire = safeRequire(wireInst)
	if type(wire) ~= "table" or type(wire.observe) ~= "function" then
		return false
	end
	local ok, conn = pcall(wire.observe, killRemote, function(killerName, victimName, headshot, killerId, victimId)
		if not running then
			return
		end
		if killerId == LocalPlayer.UserId and victimId ~= LocalPlayer.UserId then
			local worldPos = nil
			local tracked = victimId and runtime.lastEnemyPos[victimId] or nil
			if not tracked and victimName then
				tracked = runtime.lastEnemyPos[victimName]
			end
			if tracked and os.clock() - tracked.at < 3 then
				worldPos = tracked.pos
			elseif runtime.aimPoint and os.clock() - (runtime.aimAt or 0) < 1.5 then
				worldPos = runtime.aimPoint
			end
			spawnKillEffect(worldPos, headshot == true, victimName)
		end
	end)
	if ok and conn then
		runtime.killConn = conn
		runtime.killHooked = true
		return true
	end
	return false
end

local function uninstallKillHook()
	if runtime.killConn then
		pcall(function()
			runtime.killConn:Disconnect()
		end)
	end
	runtime.killConn = nil
	runtime.killHooked = false
end

local function trackEnemies()
	local now = os.clock()
	for _, info in ipairs(getEnemyList()) do
		local entry = { pos = info.headPos, at = now, name = info.name }
		if info.userId then
			runtime.lastEnemyPos[info.userId] = entry
		end
		if info.name then
			runtime.lastEnemyPos[info.name] = entry
		end
	end
end





startAimbot = function(silent)
	if cfg.aimEnabled then
		return
	end
	cfg.aimEnabled = true
	ensureGameLib()
	local installed = installAimHook()
	if not silent then
		if installed then
			notify("Aimbot", "Silent aim enabled - shots redirect to the best enemy in the FOV", "crosshair", 4)
		else
			notify("Aimbot", "Waiting for the weapon module...", "crosshair", 4)
		end
	end
end

stopAimbot = function(silent)
	local was = cfg.aimEnabled
	cfg.aimEnabled = false
	uninstallAimHook()
	if was and not silent then
		notify("Aimbot", "Silent aim disabled", "crosshair", 3)
	end
end

panicStop = function()
	stopAimbot(true)
	releaseAutoShoot()
	cfg.autoShoot = false
	setToggleProgrammatic("autoShoot", false)
	if cfg.espEnabled then
		cfg.espEnabled = false
		setToggleProgrammatic("espEnabled", false)
	end
	clearEsp()
	setToggleProgrammatic("aimEnabled", false)
	notify("Panic stop", "Aimbot, auto shoot and ESP are off", "square", 3)
end

applyHvHPreset = function()
	
	cfg.espEnabled = true
	setToggleProgrammatic("espEnabled", true)
	for _, flag in ipairs({ "espBox", "espName", "espDistance", "espHealth", "espHeadDot", "espHighlight" }) do
		cfg[flag] = true
		setToggleProgrammatic(flag, true)
	end
	cfg.espMaxDist = 600
	setSliderProgrammatic("espMaxDist", 600)
	
	cfg.aimFov = 260
	setSliderProgrammatic("aimFov", 260)
	cfg.aimMaxDist = 500
	setSliderProgrammatic("aimMaxDist", 500)
	cfg.aimBone = "Head"
	setDropdownProgrammatic("aimBone", "Head")
	cfg.aimVisibleCheck = true
	setToggleProgrammatic("aimVisibleCheck", true)
	cfg.aimShowFov = true
	setToggleProgrammatic("aimShowFov", true)
	cfg.noRecoil = true
	setToggleProgrammatic("noRecoil", true)
	cfg.recoilComp = true
	setToggleProgrammatic("recoilComp", true)
	
	cfg.autoShootFov = 140
	setSliderProgrammatic("autoShootFov", 140)
	cfg.autoShootMaxDist = 450
	setSliderProgrammatic("autoShootMaxDist", 450)
	cfg.autoShootShowFov = true
	setToggleProgrammatic("autoShootShowFov", true)
	cfg.autoShoot = true
	setToggleProgrammatic("autoShoot", true)
	
	cfg.thirdPerson = true
	setToggleProgrammatic("thirdPerson", true)
	cfg.thirdPersonDist = 8
	setSliderProgrammatic("thirdPersonDist", 8)
	cfg.noFlash = true
	setToggleProgrammatic("noFlash", true)
	cfg.spinbot = true
	setToggleProgrammatic("spinbot", true)
	cfg.spinSpeed = 720
	setSliderProgrammatic("spinSpeed", 720)
	cfg.pitchDown = true
	setToggleProgrammatic("pitchDown", true)
	
	cfg.aimEnabled = true
	startAimbot(true)
	setToggleProgrammatic("aimEnabled", true)
	if scheduleSave then
		scheduleSave()
	end
	notify("HvH Preset", "ESP, silent aim, recoil control, third person, spinbot, pitch down and auto shoot (visible only) are on", "swords", 6)
end

applyLegitPreset = function()
	
	setToggleProgrammatic("espEnabled", true)
	setToggleProgrammatic("espBox", true)
	setToggleProgrammatic("espFill", false)
	setToggleProgrammatic("espName", true)
	setToggleProgrammatic("espDistance", true)
	setToggleProgrammatic("espHealth", true)
	setToggleProgrammatic("espHeadDot", true)
	setToggleProgrammatic("espTracer", false)
	setToggleProgrammatic("espHighlight", false)
	setToggleProgrammatic("espNameBg", true)
	setToggleProgrammatic("espParticles", false)
	setSliderProgrammatic("espMaxDist", 350)
	setSliderProgrammatic("espTextSize", 14)
	
	setSliderProgrammatic("aimFov", 50)
	setSliderProgrammatic("aimMaxDist", 260)
	setDropdownProgrammatic("aimBone", "Head")
	setToggleProgrammatic("aimVisibleCheck", true)
	setToggleProgrammatic("aimShowFov", false)
	
	setToggleProgrammatic("noRecoil", true)
	setToggleProgrammatic("recoilComp", true)
	
	releaseAutoShoot()
	setToggleProgrammatic("autoShoot", false)
	
	setToggleProgrammatic("thirdPerson", false)
	setToggleProgrammatic("spinbot", false)
	setToggleProgrammatic("pitchDown", false)
	setToggleProgrammatic("noFlash", true)
	setToggleProgrammatic("killEffects", true)
	
	cfg.aimEnabled = true
	startAimbot(true)
	setToggleProgrammatic("aimEnabled", true)
	if scheduleSave then
		scheduleSave()
	end
	notify("Legit Preset", "Subtle setup: ESP box/name/health, small 50px silent aim with visibility check, recoil control, no flash and kill effects", "crosshair", 6)
end

applySemiLegitPreset = function()
	
	setToggleProgrammatic("espEnabled", true)
	setToggleProgrammatic("espBox", true)
	setToggleProgrammatic("espFill", false)
	setToggleProgrammatic("espName", true)
	setToggleProgrammatic("espNameBg", true)
	setToggleProgrammatic("espDistance", true)
	setToggleProgrammatic("espHealth", true)
	setToggleProgrammatic("espHeadDot", true)
	setToggleProgrammatic("espTracer", false)
	setToggleProgrammatic("espHighlight", false)
	setToggleProgrammatic("espParticles", false)
	setSliderProgrammatic("espMaxDist", 450)
	setSliderProgrammatic("espTextSize", 15)
	
	setSliderProgrammatic("aimFov", 120)
	setSliderProgrammatic("aimMaxDist", 400)
	setDropdownProgrammatic("aimBone", "Head")
	setToggleProgrammatic("aimVisibleCheck", true)
	setToggleProgrammatic("aimShowFov", false)
	
	setToggleProgrammatic("noRecoil", true)
	setToggleProgrammatic("recoilComp", true)
	
	releaseAutoShoot()
	setToggleProgrammatic("autoShoot", false)
	
	setToggleProgrammatic("thirdPerson", false)
	setToggleProgrammatic("spinbot", false)
	setToggleProgrammatic("pitchDown", false)
	setToggleProgrammatic("noFlash", true)
	setToggleProgrammatic("killEffects", true)
	
	cfg.aimEnabled = true
	startAimbot(true)
	setToggleProgrammatic("aimEnabled", true)
	if scheduleSave then
		scheduleSave()
	end
	notify("Semi Legit Preset", "ESP (box, name tag, health, distance, head dot) + silent aim (FOV 120, 400 studs, Head, visibility check) with recoil control, no flash and kill effects", "crosshair", 6)
end

for _, key in ipairs({ SCRIPT_KEY }) do
	local old = genv[key]
	if type(old) == "table" and type(old.Unload) == "function" then
		pcall(old.Unload)
	end
end

local function startupFail(message, detail)
	warn(string.format("[%s] %s: %s", SCRIPT_NAME, message, tostring(detail)))
end

local okFetch, winduiSource = pcall(function()
	return game:HttpGet(WINDUI_URL)
end)
if not okFetch or type(winduiSource) ~= "string" then
	startupFail("Download failed", winduiSource)
	return
end

local winduiChunk, compileErr = loadstring(winduiSource)
if not winduiChunk then
	startupFail("Compile error", compileErr)
	return
end

local okExec, winduiResult = pcall(winduiChunk)
if not okExec or type(winduiResult) ~= "table" then
	startupFail("Interface error", winduiResult)
	return
end
WindUI = winduiResult

pcall(function()
	WindUI:AddTheme({
		Name = "Lunarium Blue",
		Accent = Color3.fromHex("#2563eb"),
		Accent = Color3.fromHex("#2563eb"),
		Dialog = Color3.fromHex("#0c1e42"),
		Text = Color3.fromHex("#e6f0ff"),
		Placeholder = Color3.fromHex("#6ea8ff"),
		Background = Color3.fromHex("#060d1c"),
		Button = Color3.fromHex("#1d4ed8"),
		Icon = Color3.fromHex("#60a5fa"),
		Toggle = Color3.fromHex("#3b82f6"),
		Slider = Color3.fromHex("#38bdf8"),
		Checkbox = Color3.fromHex("#38bdf8"),
		PanelBackground = Color3.fromHex("#0f1d38"),
		PanelBackgroundTransparency = 0.85,
		ElementBackground = Color3.fromHex("#142544"),
		ElementBackgroundTransparency = 0,
	})
	WindUI:SetTheme("Lunarium Blue")
end)

local okWindow, windowResult = pcall(function()
	return WindUI:CreateWindow({
		Title = "lunarium.space",
		Author = GAME_NAME,
		Folder = "lunarium",
		Icon = "moon",
		Theme = "Lunarium Blue",
		Size = UDim2.fromOffset(760, 580),
		ToggleKey = Enum.KeyCode.RightShift,
		Resizable = true,
		NewElements = true,
		Topbar = { Height = 44, ButtonsType = "Mac" },
	})
end)
if not okWindow or not windowResult then
	startupFail("Menu error", windowResult)
	return
end
Window = windowResult

local TAB_BAR_HEIGHT = 42
local addTab

do
	local ui = Window.UIElements
	local side = ui.SideBar
	local container = ui.SideBarContainer
	local mainBar = ui.MainBar
	local mainFrame = ui.Main.Main
	local topbar = mainFrame:FindFirstChild("Topbar")
	local topH = 44
	if topbar and topbar:IsA("GuiObject") then
		topH = topbar.AbsoluteSize.Y > 0 and topbar.AbsoluteSize.Y or topH
	end
	container.Visible = false
	container.Size = UDim2.new(0, 0, 1, -topH)
	mainBar.Size = UDim2.new(1, 0, 1, -(topH + TAB_BAR_HEIGHT))
	mainBar.Position = UDim2.new(1, 0, 1, 0)
	side.Parent = mainFrame
	side.Name = "TopTabs"
	side.AnchorPoint = Vector2.new(0, 0)
	side.Position = UDim2.new(0, 0, 0, topH)
	side.Size = UDim2.new(1, -64, 0, TAB_BAR_HEIGHT + 0)
	side.Size = UDim2.new(1, -64, 0, TAB_BAR_HEIGHT)
	side.BackgroundTransparency = 1
	side.BorderSizePixel = 0
	side.ScrollingDirection = Enum.ScrollingDirection.X
	side.AutomaticCanvasSize = Enum.AutomaticSize.X
	side.CanvasSize = UDim2.new(0, 0, 0, 0)
	side.CanvasPosition = Vector2.new(0, 0)
	side.ScrollBarThickness = 3
	side.ScrollBarImageColor3 = Color3.fromHex("#2563eb")
	side.ScrollBarImageColor3 = Color3.fromHex("#2563eb")
	side.ScrollBarImageTransparency = 0.2
	side.ElasticBehavior = Enum.ElasticBehavior.Never
	side.ClipsDescendants = true
	side.ZIndex = 2
	local pad = side:FindFirstChildOfClass("UIPadding")
	if pad then
		pad.PaddingLeft = UDim.new(0, 8)
		pad.PaddingRight = UDim.new(0, 8)
		pad.PaddingTop = UDim.new(0, 0)
		pad.PaddingBottom = UDim.new(0, 0)
	end
	local frame = side:FindFirstChild("Frame")
	if frame then
		frame.AnchorPoint = Vector2.new(0, 0)
		frame.Position = UDim2.new(0, 0, 0, 0)
		frame.Size = UDim2.new(0, 0, 1, 0)
		frame.AutomaticSize = Enum.AutomaticSize.X
		frame.BackgroundTransparency = 1
		frame.ClipsDescendants = false
		local list = frame:FindFirstChildOfClass("UIListLayout")
		if list then
			list.FillDirection = Enum.FillDirection.Horizontal
			list.SortOrder = Enum.SortOrder.LayoutOrder
			list.HorizontalAlignment = Enum.HorizontalAlignment.Left
			list.VerticalAlignment = Enum.VerticalAlignment.Center
			list.Padding = UDim.new(0, 4)
		end
	end
	local function scrollTabs(delta)
		local maxScroll = math.max(0, side.AbsoluteCanvasSize.X - side.AbsoluteWindowSize.X)
		local nextX = math.clamp(side.CanvasPosition.X + delta, 0, maxScroll)
		side.CanvasPosition = Vector2.new(nextX, 0)
	end
	local arrows = Instance.new("Frame")
	arrows.Name = "TabScrollArrows"
	arrows.BackgroundTransparency = 1
	arrows.AnchorPoint = Vector2.new(1, 0)
	arrows.Position = UDim2.new(1, -8, 0, topH + 5)
	arrows.Size = UDim2.new(0, 52, 0, 32)
	arrows.ZIndex = 6
	arrows.Parent = mainFrame
	local arrowList = Instance.new("UIListLayout")
	arrowList.FillDirection = Enum.FillDirection.Horizontal
	arrowList.SortOrder = Enum.SortOrder.LayoutOrder
	arrowList.HorizontalAlignment = Enum.HorizontalAlignment.Right
	arrowList.VerticalAlignment = Enum.VerticalAlignment.Center
	arrowList.Padding = UDim.new(0, 4)
	arrowList.Parent = arrows
	local function makeArrow(text, order, delta)
		local btn = Instance.new("TextButton")
		btn.Name = order == 1 and "ScrollLeft" or "ScrollRight"
		btn.LayoutOrder = order
		btn.Size = UDim2.new(0, 24, 0, 32)
		btn.BackgroundColor3 = Color3.fromHex("#142544")
		btn.BackgroundTransparency = 0.1
		btn.BorderSizePixel = 0
		btn.Text = text
		btn.TextColor3 = Color3.fromHex("#93c5fd")
		btn.TextSize = 20
		btn.Font = Enum.Font.GothamBold
		btn.AutoButtonColor = true
		btn.ZIndex = 6
		btn.Parent = arrows
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = btn
		btn.Activated:Connect(function()
			scrollTabs(delta)
		end)
		return btn
	end
	makeArrow("<", 1, -190)
	makeArrow(">", 2, 190)
	addTab = function(spec)
		local tab = Window:Tab(spec)
		local btn = tab and tab.UIElements and tab.UIElements.Main
		if btn then
			local title = tostring(spec.Title or tab.Title or "")
			local width = math.clamp(58 + #title * 7.8, 86, 196)
			btn.Size = UDim2.new(0, width, 0, 0)
			btn.AutomaticSize = Enum.AutomaticSize.Y
			btn.LayoutOrder = tab.Index or 0
			btn.ZIndex = 4
			local tabFrame = btn:FindFirstChild("Frame")
			local label = tabFrame and tabFrame:FindFirstChildOfClass("TextLabel")
			if label then
				label.TextWrapped = false
				label.TextTruncate = Enum.TextTruncate.None
			end
		end
		return tab
	end
end





local function addToggle(parent, flag, title, desc, callback, noFlag)
	local default = DEFAULTS[flag]
	local el = parent:Toggle({
		Title = title,
		Desc = desc,
		Value = default,
		Flag = (not noFlag) and flag or nil,
		Callback = function(value)
			cfg[flag] = value
			if suppress > 0 or configLoading then
				return
			end
			if callback then
				callback(value)
			end
			if scheduleSave then
				scheduleSave()
			end
		end,
	})
	elements[flag] = { kind = "toggle", el = el, default = default }
	return el
end

local function addSlider(parent, flag, title, desc, min, max, step, callback)
	local default = DEFAULTS[flag]
	local el = parent:Slider({
		Title = title,
		Desc = desc,
		Value = { Min = min, Max = max, Default = default },
		Step = step,
		Flag = flag,
		Callback = function(value)
			cfg[flag] = value
			if suppress > 0 or configLoading then
				return
			end
			if callback then
				callback(value)
			end
			if scheduleSave then
				scheduleSave()
			end
		end,
	})
	elements[flag] = { kind = "slider", el = el, default = default, min = min, max = max, step = step }
	return el
end

local function addDropdown(parent, flag, title, desc, values, callback)
	local default = DEFAULTS[flag]
	local el = parent:Dropdown({
		Title = title,
		Desc = desc,
		Values = values,
		Value = default,
		Flag = flag,
		Callback = function(value)
			cfg[flag] = value
			if suppress > 0 or configLoading then
				return
			end
			if callback then
				callback(value)
			end
			if scheduleSave then
				scheduleSave()
			end
		end,
	})
	elements[flag] = { kind = "dropdown", el = el, default = default, values = values }
	return el
end

local function addColor(parent, flag, title, desc, callback)
	local default = DEFAULTS[flag]
	local el = parent:Colorpicker({
		Title = title,
		Desc = desc,
		Default = default,
		Flag = flag,
		Callback = function(color, transparency)
			cfg[flag] = color
			if suppress > 0 or configLoading then
				return
			end
			if callback then
				callback(color, transparency)
			end
			if scheduleSave then
				scheduleSave()
			end
		end,
	})
	elements[flag] = { kind = "colorpicker", el = el, default = default }
	return el
end

setToggleProgrammatic = function(flag, value)
	local info = elements[flag]
	cfg[flag] = value
	if info and info.kind == "toggle" then
		if info.el.Value ~= value then
			pcall(function()
				info.el:Set(value, false, false)
			end)
		end
	end
end

setSliderProgrammatic = function(flag, value)
	local info = elements[flag]
	cfg[flag] = value
	if info and info.kind == "slider" then
		suppress += 1
		pcall(function()
			info.el:Set(value)
		end)
		suppress -= 1
	end
end

setDropdownProgrammatic = function(flag, value)
	local info = elements[flag]
	cfg[flag] = value
	if info and info.kind == "dropdown" then
		suppress += 1
		pcall(function()
			info.el:Set(value)
		end)
		suppress -= 1
	end
end

setColorProgrammatic = function(flag, value)
	local info = elements[flag]
	cfg[flag] = value
	if info and info.kind == "colorpicker" then
		suppress += 1
		pcall(function()
			info.el:Set(value)
		end)
		suppress -= 1
	end
end





suppress += 1


local overviewTab = addTab({ Title = "Overview", Icon = "house" })
local heroSection = overviewTab:Section({ Title = "lunarium.space" })
heroSection:Paragraph({
	Title = "Counter Duels",
	Desc = "Player ESP with custom colours, name tags, chams and floating particles, silent aim that redirects your shots to the best enemy inside your FOV circle, auto shoot that only fires when the enemy is visible, recoil control, third person, spinbot, pitch down anti-aim, no flash, night mode and kill effects.\nUse the HvH, Semi Legit or Legit Preset buttons (or the Configs tab) to set everything up in one click.\nPress RightShift to open or close the menu.",
})
heroSection:Paragraph({
	Title = "Disclaimer",
	Desc = "Use at your own risk. Not responsible for bans. Educational purposes only.",
})
overviewStatusPara = heroSection:Paragraph({ Title = "Status", Desc = "Idle" })
overviewStatsPara = heroSection:Paragraph({ Title = "Stats", Desc = "Loading..." })
local quickSection = overviewTab:Section({ Title = "Quick actions" })
quickSection:Button({
	Title = "HvH Preset",
	Desc = "ESP, silent aim, recoil control, third person, spinbot, pitch down and auto shoot that only fires when the enemy is visible",
	Icon = "swords",
	Callback = function()
		applyHvHPreset()
	end,
})
quickSection:Button({
	Title = "Legit Preset",
	Desc = "Subtle setup: ESP, small 50px silent aim with visibility check, recoil control, no flash and kill effects (no spinbot, pitch down or third person)",
	Icon = "shield",
	Callback = function()
		applyLegitPreset()
	end,
})
quickSection:Button({
	Title = "Semi Legit Preset",
	Desc = "Middle ground: ESP with name tags and health, 120px silent aim with visibility check, recoil control, no flash and kill effects (no auto shoot, spinbot, pitch down or third person)",
	Icon = "eye",
	Callback = function()
		applySemiLegitPreset()
	end,
})
quickSection:Button({
	Title = "Start Aimbot",
	Desc = "Turns on silent aim",
	Icon = "crosshair",
	Callback = function()
		startAimbot()
		setToggleProgrammatic("aimEnabled", true)
	end,
})
quickSection:Button({
	Title = "Panic stop",
	Desc = "Turns off aimbot and ESP",
	Icon = "square",
	Callback = function()
		panicStop()
	end,
})


local espTab = addTab({ Title = "Player ESP", Icon = "eye" })
local espSection = espTab:Section({
	Title = "Player ESP",
	Desc = "Overlay for enemies in your match (uses the game's own enemy list).",
})
addToggle(espSection, "espEnabled", "Player ESP", "Draw enemies on screen", function(value)
	if not value then
		clearEsp()
	end
end)
addToggle(espSection, "espBox", "Box", "2D box around each enemy")
addToggle(espSection, "espFill", "Box fill", "Translucent fill inside the box")
addToggle(espSection, "espName", "Name tag", "Player name above the box")
addToggle(espSection, "espNameBg", "Name tag background", "Dark backdrop behind the name tag")
addToggle(espSection, "espDistance", "Distance", "Distance below the box")
addToggle(espSection, "espHealth", "Health bar", "Vertical health bar beside the box")
addToggle(espSection, "espHeadDot", "Head marker", "Dot on the enemy's head")
addToggle(espSection, "espTracer", "Tracer", "Line from the bottom of the screen to the enemy")
addSlider(espSection, "espMaxDist", "Max distance", "Hide enemies further than this", 50, 2000, 10)
addSlider(espSection, "espTextSize", "Text size", "Name and distance text size", 10, 26, 1)
espInfo = espSection:Paragraph({ Title = "Info", Desc = "Tracked enemies: 0" })

local espColorSection = espTab:Section({
	Title = "Colours",
	Desc = "Pick your own colours for the ESP overlay and name tags.",
})
addColor(espColorSection, "espColor", "ESP colour", "Colour of the box, box fill, tracer, head dot and distance text")
addColor(espColorSection, "espNameColor", "Name tag colour", "Colour of the player name tag")

local chamSection = espTab:Section({
	Title = "Chams (3D highlight)",
	Desc = "Coloured highlight over the enemy's visible body with your own colour and transparency.",
})
addToggle(chamSection, "espHighlight", "3D highlight (chams)", "Coloured highlight over the enemy's body")
addColor(chamSection, "espChamColor", "Cham colour", "Fill and outline colour of the chams")
addSlider(chamSection, "espChamFill", "Cham fill opacity", "0 = fully transparent fill, 1 = solid fill", 0, 1, 0.05)
addSlider(chamSection, "espChamOutline", "Cham outline transparency", "0 = solid outline, 1 = no outline", 0, 1, 0.05)

local particleSection = espTab:Section({
	Title = "Floating particles",
	Desc = "Sparkles floating in orbit around each enemy box.",
})
addToggle(particleSection, "espParticles", "Floating particles", "Draw particles floating around enemies")
addColor(particleSection, "espParticleColor", "Particle colour", "Colour of the floating particles")
addSlider(particleSection, "espParticleCount", "Particle count", "How many particles orbit each enemy", 4, 24, 1)


local aimTab = addTab({ Title = "Aimbot", Icon = "crosshair" })
local aimSection = aimTab:Section({
	Title = "Silent Aim",
	Desc = "Your shots redirect to the best enemy inside the FOV circle while your camera stays where you look.",
})
addToggle(aimSection, "aimEnabled", "Silent aim", "Redirect your shots to the best enemy in the FOV circle", function(value)
	if value then
		startAimbot()
	else
		stopAimbot()
	end
end, true)
addSlider(aimSection, "aimFov", "FOV radius (pixels)", "Circle around the middle of the screen to look for targets", 10, 800, 5)
addSlider(aimSection, "aimMaxDist", "Max distance", "Ignore enemies farther than this", 20, 1000, 10)
addDropdown(aimSection, "aimBone", "Hit part", "Where redirected shots land: Head, Torso or Closest point to your crosshair", { "Head", "Torso", "Closest" })
addToggle(aimSection, "aimVisibleCheck", "Visibility check", "Only redirect to enemies you can actually see (no walls, no smoke)")
addToggle(aimSection, "aimShowFov", "Show FOV circle", "Draw the aimbot FOV circle on screen")
aimStatusPara = aimSection:Paragraph({ Title = "Status", Desc = "Idle" })
aimStatsPara = aimSection:Paragraph({ Title = "Shots", Desc = "Fired: 0  |  Redirected: 0" })

local autoShootSection = aimTab:Section({
	Title = "Auto Shoot",
	Desc = "Automatically fires while an enemy is visible inside the auto shoot circle. Uses a line of sight check, so it never fires through walls or cover.",
})
addToggle(autoShootSection, "autoShoot", "Auto shoot when visible", "Fire automatically only when an enemy is visible inside the auto shoot circle", nil, true)
addSlider(autoShootSection, "autoShootFov", "Auto shoot FOV radius (pixels)", "Fire when a visible enemy is inside this circle", 10, 600, 5)
addSlider(autoShootSection, "autoShootMaxDist", "Auto shoot max distance", "Ignore enemies farther than this", 20, 1000, 10)
addToggle(autoShootSection, "autoShootShowFov", "Show auto shoot circle", "Draw the auto shoot circle on screen (red)")
autoShootStatusPara = autoShootSection:Paragraph({ Title = "Status", Desc = "Idle" })

local recoilSection = aimTab:Section({
	Title = "Recoil Control",
	Desc = "Keeps your view steady while shooting and compensates the recoil pattern on redirected shots.",
})
addToggle(recoilSection, "noRecoil", "No recoil (steady view)", "Stop the camera from kicking up while spraying")
addToggle(recoilSection, "recoilComp", "Recoil compensation", "Pre-compensate the aimbot for the game's recoil pattern so redirected shots still land")


local extrasTab = addTab({ Title = "Extras", Icon = "swords" })
local thirdSection = extrasTab:Section({
	Title = "Third Person",
	Desc = "Shows the camera behind your character while the game is in first person.",
})
addToggle(thirdSection, "thirdPerson", "Third person", "Move the camera behind your character")
addSlider(thirdSection, "thirdPersonDist", "Camera distance", "How far behind the character the camera sits", 4, 20, 1)
local antiAimSection = extrasTab:Section({
	Title = "Anti-Aim (HvH)",
	Desc = "Spinbot and pitch down: the server sees your character spinning and looking down while your own aim stays where you look.",
})
addToggle(antiAimSection, "spinbot", "Spinbot", "Spin your character yaw rapidly (server sees the spin, your camera stays normal)", nil, true)
addSlider(antiAimSection, "spinSpeed", "Spin speed (deg/s)", "How fast the character spins", 180, 1800, 30)
addToggle(antiAimSection, "pitchDown", "Pitch down", "Force your character's aim pitch straight down", nil, true)
local visualsSection = extrasTab:Section({ Title = "Visuals", Desc = "Screen effects and visual tweaks." })
addToggle(visualsSection, "noFlash", "No flash", "Hide the flashbang whiteout on your screen")
addToggle(visualsSection, "nightMode", "Night mode", "Darken the whole map: dim ambient lighting, night clock and a cool blue colour correction")

local killSection = extrasTab:Section({
	Title = "Kill effects",
	Desc = "Plays a screen effect where you got the kill whenever you eliminate an enemy (KILL / HEADSHOT text, burst, shockwave and lightning).",
})
addToggle(killSection, "killEffects", "Kill effects", "Show a burst, shockwave, lightning and KILL / HEADSHOT text when you get a kill")
addColor(killSection, "killEffectColor", "Kill effect colour", "Colour of the kill particles, rings, lightning and text")
addDropdown(killSection, "killEffectStyle", "Kill effect style", "Burst, Shockwave, Lightning or All of them", { "All", "Burst", "Shockwave", "Lightning" })


local configsTab = addTab({ Title = "Configs", Icon = "folder-open" })
local presetSection = configsTab:Section({
	Title = "Presets",
	Desc = "One-click setups. HvH is the full rage setup; Legit is a subtle setup for normal play.",
})
presetSection:Button({
	Title = "HvH Preset",
	Desc = "ESP (box, name, health, head dot, chams), silent aim (FOV 260, 500 studs, Head, visibility check), visible-only auto shoot, recoil control, third person, spinbot, pitch down and no flash",
	Icon = "swords",
	Callback = function()
		applyHvHPreset()
	end,
})
presetSection:Button({
	Title = "Legit Preset",
	Desc = "Subtle setup: ESP (box, name tag, health, head dot, no chams), small 50px silent aim with visibility check and no FOV circle, recoil control, no flash and kill effects (no auto shoot, spinbot, pitch down or third person)",
	Icon = "shield",
	Callback = function()
		applyLegitPreset()
	end,
})
presetSection:Button({
	Title = "Semi Legit Preset",
	Desc = "Middle ground: ESP (box, name tag + background, distance, health, head dot, no chams), silent aim (FOV 120, 400 studs, Head, visibility check, no FOV circle), recoil control, no flash and kill effects (no auto shoot, spinbot, pitch down or third person)",
	Icon = "crosshair",
	Callback = function()
		applySemiLegitPreset()
	end,
})
local configSection = configsTab:Section({
	Title = "Config file",
	Desc = "Your settings (including colours, particles, night mode and kill effects) are saved automatically.",
})
configInfo = configSection:Paragraph({ Title = "Config", Desc = "Auto-save: loading..." })
configSection:Button({
	Title = "Save config now",
	Desc = "Write the current settings to disk",
	Icon = "save",
	Callback = function()
		if saveConfigNow and saveConfigNow() then
			notify("Config", "Settings saved", "save", 3)
		else
			notify("Config", "Could not write the config file", "triangle-alert", 4)
		end
	end,
})
configSection:Button({
	Title = "Reload saved config",
	Desc = "Discard unsaved changes and load the config file",
	Icon = "folder-open",
	Callback = function()
		if reloadConfigFromDisk then
			reloadConfigFromDisk()
		end
	end,
})
configSection:Button({
	Title = "Reset to defaults",
	Desc = "Reset every setting to its default value",
	Icon = "rotate-ccw",
	Callback = function()
		if resetConfigDefaults then
			resetConfigDefaults()
		end
	end,
})
configSection:Paragraph({
	Title = "Disclaimer",
	Desc = "Use at your own risk. Not responsible for bans. Educational purposes only.",
})


local settingsTab = addTab({ Title = "Settings", Icon = "settings" })
local settingsSection = settingsTab:Section({ Title = "Settings", Desc = "Notifications and script controls." })
addToggle(settingsSection, "farmNotify", "Notifications", "Show Lunarium notifications")
settingsSection:Button({
	Title = "Panic stop",
	Desc = "Turns off aimbot, auto shoot and ESP",
	Icon = "square",
	Callback = function()
		panicStop()
	end,
})
settingsSection:Button({
	Title = "Unload script",
	Desc = "Stop everything and remove the menu and drawings",
	Icon = "log-out",
	Callback = function()
		if api.Unload then
			api.Unload()
		end
	end,
})
settingsSection:Paragraph({
	Title = "Disclaimer",
	Desc = "Use at your own risk. Not responsible for bans. Educational purposes only.",
})

suppress -= 1
Window:SelectTab(1)





local function readElementValue(info)
	local ok, value = pcall(function()
		return info.el.Value
	end)
	if not ok then
		return nil
	end
	if info.kind == "slider" then
		if type(value) == "table" then
			return tonumber(value.Default)
		end
		return tonumber(value)
	end
	if info.kind == "colorpicker" then
		return info.el.Default
	end
	return value
end

local function syncConfigFromElements()
	suppress += 1
	for flag, info in pairs(elements) do
		local value = readElementValue(info)
		local default = DEFAULTS[flag]
		if value ~= nil then
			if info.kind == "slider" then
				local n = tonumber(value) or default
				cfg[flag] = math.clamp(n, info.min or -1e12, info.max or 1e12)
			elseif type(value) == type(default) then
				cfg[flag] = value
			end
		end
	end
	suppress -= 1
	cfg.aimFov = math.clamp(tonumber(cfg.aimFov) or 140, 10, 800)
	cfg.aimMaxDist = math.clamp(tonumber(cfg.aimMaxDist) or 350, 20, 1000)
	cfg.autoShootFov = math.clamp(tonumber(cfg.autoShootFov) or 120, 10, 600)
	cfg.autoShootMaxDist = math.clamp(tonumber(cfg.autoShootMaxDist) or 400, 20, 1000)
	cfg.espMaxDist = math.clamp(tonumber(cfg.espMaxDist) or 400, 50, 2000)
	cfg.espTextSize = math.clamp(tonumber(cfg.espTextSize) or 15, 10, 26)
	cfg.thirdPersonDist = math.clamp(tonumber(cfg.thirdPersonDist) or 8, 4, 20)
	cfg.spinSpeed = math.clamp(tonumber(cfg.spinSpeed) or 720, 180, 1800)
	cfg.espChamFill = math.clamp(tonumber(cfg.espChamFill) or 0.6, 0, 1)
	cfg.espChamOutline = math.clamp(tonumber(cfg.espChamOutline) or 0, 0, 1)
	cfg.espParticleCount = math.clamp(math.floor(tonumber(cfg.espParticleCount) or 14), 4, 24)
	if cfg.espParticleCount ~= math.floor(cfg.espParticleCount) then
		cfg.espParticleCount = math.floor(cfg.espParticleCount)
	end
	if cfg.aimBone ~= "Head" and cfg.aimBone ~= "Torso" and cfg.aimBone ~= "Closest" then
		cfg.aimBone = "Head"
	end
	if cfg.killEffectStyle ~= "All" and cfg.killEffectStyle ~= "Burst" and cfg.killEffectStyle ~= "Shockwave" and cfg.killEffectStyle ~= "Lightning" then
		cfg.killEffectStyle = "All"
	end
	for _, flag in ipairs({ "aimFov", "aimMaxDist", "autoShootFov", "autoShootMaxDist", "espMaxDist", "espTextSize", "espChamFill", "espChamOutline", "espParticleCount", "thirdPersonDist", "spinSpeed" }) do
		local info = elements[flag]
		if info and readElementValue(info) ~= cfg[flag] then
			setSliderProgrammatic(flag, cfg[flag])
		end
	end
	if elements.aimBone and readElementValue(elements.aimBone) ~= cfg.aimBone then
		setDropdownProgrammatic("aimBone", cfg.aimBone)
	end
	if elements.killEffectStyle and readElementValue(elements.killEffectStyle) ~= cfg.killEffectStyle then
		setDropdownProgrammatic("killEffectStyle", cfg.killEffectStyle)
	end
end

local function applyRuntimeFromConfig()
	if not cfg.aimEnabled then
		stopAimbot(true)
	end
	if cfg.aimEnabled then
		cfg.aimEnabled = false
		setToggleProgrammatic("aimEnabled", false)
	end
	if cfg.autoShoot then
		cfg.autoShoot = false
		setToggleProgrammatic("autoShoot", false)
	end
	if cfg.spinbot then
		cfg.spinbot = false
		setToggleProgrammatic("spinbot", false)
	end
	if cfg.pitchDown then
		cfg.pitchDown = false
		setToggleProgrammatic("pitchDown", false)
	end
end

local saveToken = 0
saveConfigNow = function()
	if not configObj then
		return false
	end
	local ok = pcall(function()
		configObj:Save()
	end)
	if not ok then
		log("Config save failed")
		return false
	end
	return true
end

scheduleSave = function()
	if not running or not configObj then
		return
	end
	saveToken += 1
	local token = saveToken
	task.delay(0.6, function()
		if not running or token ~= saveToken then
			return
		end
		saveConfigNow()
	end)
end

reloadConfigFromDisk = function()
	if not configObj then
		notify("Config unavailable", "Config manager is not available in this environment.", "triangle-alert", 4)
		return
	end
	if type(isfile) == "function" and not isfile(configObj.Path) then
		notify("No saved config", "Press Save config now first to create the file.", "triangle-alert", 4)
		return
	end
	configLoading = true
	local ok, result, err = pcall(function()
		return configObj:Load()
	end)
	task.wait(0.25)
	configLoading = false
	if not ok or result == false then
		local msg = tostring(ok and (err or result) or result)
		notify("Load failed", msg, "triangle-alert", 5)
		return
	end
	syncConfigFromElements()
	applyRuntimeFromConfig()
	notify("Config loaded", "Saved settings were applied.", "folder-open", 3)
end

resetConfigDefaults = function()
	suppress += 1
	for flag, info in pairs(elements) do
		local default = DEFAULTS[flag]
		cfg[flag] = default
		if info.kind == "slider" then
			setSliderProgrammatic(flag, default)
		elseif info.kind == "dropdown" then
			setDropdownProgrammatic(flag, default)
		elseif info.kind == "colorpicker" then
			setColorProgrammatic(flag, default)
		elseif info.kind == "toggle" then
			setToggleProgrammatic(flag, default)
		end
	end
	suppress -= 1
	applyRuntimeFromConfig()
	saveConfigNow()
	notify("Config", "Every setting is back to its default value.", "rotate-ccw", 3)
end

configLoading = true
if Window.ConfigManager then
	local okCfg, cfgResult = pcall(function()
		return Window.ConfigManager:CreateConfig(CONFIG_NAME, true)
	end)
	if okCfg and cfgResult then
		configObj = cfgResult
		if configInfo then
			configInfo:SetDesc("Auto-save: on  |  File: " .. tostring(configObj.Path))
		end
	else
		configLoading = false
		if configInfo then
			configInfo:SetDesc("Config manager unavailable: " .. tostring(cfgResult))
		end
	end
else
	configLoading = false
	if configInfo then
		configInfo:SetDesc("Config manager unavailable in this environment.")
	end
end

task.delay(0.9, function()
	if not running then
		configLoading = false
		return
	end
	if configObj then
		syncConfigFromElements()
	end
	configLoading = false
	applyRuntimeFromConfig()
	if configObj then
		log("Config ready:", tostring(configObj.Path))
	end
end)





if type(RunService.BindToRenderStep) == "function" then
	pcall(function()
		RunService:BindToRenderStep("LunariumThirdPerson", Enum.RenderPriority.Camera.Value + 2, function()
			if not running or not cfg.thirdPerson then
				return
			end
			if not inCombat() then
				return
			end
			local cam = Workspace.CurrentCamera
			local char, _, hrp = getLocalChar()
			if not (cam and char and hrp) then
				return
			end
			if cam.CameraType ~= Enum.CameraType.Scriptable then
				return
			end
			local cf = cam.CFrame
			local eye = cf.Position
			if (eye - hrp.Position).Magnitude > 12 then
				return
			end
			local look = cf.LookVector
			local dist = math.clamp(tonumber(cfg.thirdPersonDist) or 8, 3, 24)
			local offset = -look * dist + Vector3.new(0, 1.5, 0) + cf.RightVector * 1.0
			local desired = eye + offset
			rayParams.FilterDescendantsInstances = { char, cam }
			local hit = Workspace:Raycast(eye, offset, rayParams)
			if hit then
				desired = eye + offset.Unit * math.max(hit.Distance - 0.4, 0.5)
			end
			cam.CFrame = CFrame.lookAt(desired, eye + look * 80)
		end)
	end)
end





task.spawn(function()
	while running do
		local ok, err = pcall(function()
			local now = os.clock()
			ensureGameLib()
			if now - (runtime.lastHookTry or 0) > 0.5 then
				runtime.lastHookTry = now
				if not runtime.recoilHooked then
					installRecoilHook()
				end
				if not runtime.movementHooked then
					installMovementHook()
				end
				if not runtime.motionInputHooked then
					installMotionInputHook()
				end
				if cfg.aimEnabled and not runtime.hookInstalled then
					installAimHook()
				end
				if not runtime.killHooked then
					installKillHook()
				end
			end
			autoShootTick(now)
			noFlashTick()
			nightModeTick()
			renderKillFx()
		end)
		if not ok then
			log("loop error:", err)
		end
		task.wait(0.03)
	end
end)

task.spawn(function()
	while running do
		local ok, err = pcall(function()
			if cfg.espEnabled or cfg.aimEnabled or cfg.autoShoot then
				renderEsp()
				renderFov()
			elseif next(espEntries) ~= nil then
				clearEsp()
				renderFov()
			end
		end)
		if not ok then
			log("esp error:", err)
		end
		task.wait(0.03)
	end
end)

task.spawn(function()
	while running do
		local ok, err = pcall(function()
			trackEnemies()
			local weapon = GameLib.weapon
			local ammo = weapon and tonumber(weapon.ammo) or 0
			local maxAmmo = 0
			if weapon then
				local stats = nil
				pcall(function()
					stats = weapon.stats()
				end)
				maxAmmo = type(stats) == "table" and tonumber(stats.MagSize) or 0
			end
			local tracking = runtime.aimActive and (os.clock() - (runtime.aimAt or 0) < 0.5)
			local aimText
			if not cfg.aimEnabled then
				aimText = "Idle - silent aim is off"
			elseif not runtime.hookInstalled then
				aimText = "Waiting for the weapon module..."
			elseif tracking then
				aimText = string.format("Locked on %s - %.0f studs", tostring(runtime.aimName or "enemy"), tonumber(runtime.aimDist) or 0)
			else
				aimText = "No enemy in the FOV circle"
			end
			if overviewStatusPara then
				local parts = {}
				if cfg.aimEnabled then
					parts[#parts + 1] = "Aimbot: " .. aimText
				end
				if cfg.autoShoot then
					parts[#parts + 1] = "Auto shoot: " .. (runtime.autoShootTarget and ("firing at " .. tostring(runtime.autoShootTarget)) or "waiting for a visible enemy")
				end
				if cfg.noRecoil and (cfg.aimEnabled or cfg.autoShoot) then
					parts[#parts + 1] = "Recoil control: on"
				end
				if #parts > 0 then
					overviewStatusPara:SetDesc(table.concat(parts, "  |  "))
				elseif cfg.espEnabled then
					overviewStatusPara:SetDesc(string.format("ESP only - tracking %d enemies", runtime.espCount))
				else
					overviewStatusPara:SetDesc("Idle - enable Player ESP, Aimbot or the HvH Preset in the tabs.")
				end
			end
			if overviewStatsPara then
				overviewStatsPara:SetDesc(string.format("Phase: %s  |  Weapon: %s %d/%d  |  Shots: %d  |  Redirected: %d  |  Auto shoot bursts: %d  |  Kills: %d  |  ESP targets: %d", rawPhase(), tostring(weapon and weapon.current or "?"), ammo, maxAmmo, runtime.shots, runtime.redirected, runtime.autoShootPulses, runtime.killTotal, runtime.espCount))
			end
			if espInfo then
				espInfo:SetDesc(string.format("Tracked enemies: %d  |  Drawing overlay: %s", runtime.espCount, hasDrawing and "on" or "unavailable"))
			end
			if aimStatusPara then
				aimStatusPara:SetDesc(aimText .. string.format("  |  FOV %dpx  |  %s", math.floor(tonumber(cfg.aimFov) or 140), tostring(cfg.aimBone or "Head")))
			end
			if aimStatsPara then
				aimStatsPara:SetDesc(string.format("Fired: %d  |  Redirected: %d  |  Hook: %s  |  Recoil control: %s / comp: %s", runtime.shots, runtime.redirected, runtime.hookInstalled and "installed" or "off", cfg.noRecoil and "on" or "off", cfg.recoilComp and "on" or "off"))
			end
			if autoShootStatusPara then
				if cfg.autoShoot then
					if runtime.autoShootTarget then
						autoShootStatusPara:SetDesc("Firing at " .. tostring(runtime.autoShootTarget))
					elseif not inCombat() then
						autoShootStatusPara:SetDesc("Waiting for a live round")
					else
						autoShootStatusPara:SetDesc("Watching for a visible enemy in the auto shoot circle")
					end
				else
					autoShootStatusPara:SetDesc("Idle - auto shoot is off")
				end
			end
		end)
		if not ok then
			log("ui error:", err)
		end
		task.wait(0.25)
	end
end)





api.Unload = function()
	if not running then
		return
	end
	running = false
	if configObj then
		pcall(function()
			configObj:Save()
		end)
	end
	pcall(stopAimbot, true)
	pcall(releaseAutoShoot)
	pcall(uninstallAimHook)
	pcall(uninstallRecoilHook)
	pcall(uninstallMovementHook)
	pcall(uninstallMotionInputHook)
	pcall(uninstallKillHook)
	pcall(restoreNightMode)
	pcall(clearKillFx)
	if killPool then
		for _, list in ipairs({ killPool.parts, killPool.rings, killPool.bolts }) do
			for _, obj in ipairs(list) do
				removeDrawing(obj)
			end
		end
		removeDrawing(killPool.title)
		removeDrawing(killPool.sub)
		killPool = nil
	end
	pcall(function()
		if type(RunService.UnbindFromRenderStep) == "function" then
			RunService:UnbindFromRenderStep("LunariumThirdPerson")
		end
	end)
	pcall(clearEsp)
	removeDrawing(aimCircle)
	removeDrawing(autoShootCircle)
	aimCircle = nil
	autoShootCircle = nil
	local win = Window
	Window = nil
	if win then
		pcall(function()
			win:Destroy()
		end)
	end
	if genv[SCRIPT_KEY] == api then
		genv[SCRIPT_KEY] = nil
	end
	log("Unloaded.")
end

api.StartAimbot = function()
	startAimbot()
	setToggleProgrammatic("aimEnabled", true)
end
api.StopAimbot = function()
	stopAimbot()
	setToggleProgrammatic("aimEnabled", false)
end
api.StartAutoShoot = function()
	cfg.autoShoot = true
	setToggleProgrammatic("autoShoot", true)
	notify("Auto Shoot", "Enabled - fires only when an enemy is visible", "crosshair", 4)
end
api.StopAutoShoot = function()
	cfg.autoShoot = false
	releaseAutoShoot()
	setToggleProgrammatic("autoShoot", false)
	notify("Auto Shoot", "Disabled", "crosshair", 3)
end
api.HvHPreset = function()
	applyHvHPreset()
end
api.LegitPreset = function()
	applyLegitPreset()
end
api.SemiLegitPreset = function()
	applySemiLegitPreset()
end
api.TestKillEffect = function(headshot)
	spawnKillEffect(runtime.aimPoint, headshot == true, "TestEnemy")
end
api.PanicStop = function()
	panicStop()
end
api.Config = cfg
api.State = {
	runtime = runtime,
	lib = GameLib,
	espEntries = espEntries,
}
api.Refresh = function()
	ensureGameLib()
	renderEsp()
	renderFov()
end
api.Button = true
api.Version = "1.3.1"
genv[SCRIPT_KEY] = api

log("Loaded. Press RightShift to toggle the menu; Unload is in Settings.")
