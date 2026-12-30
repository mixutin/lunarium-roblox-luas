--=============================================================================
-- Teleport to player + zone unlock (antizone) check
--=============================================================================

do
	local cachedLpd = nil
	local lpdNextTry = 0

	local function getLocalData()
		if cachedLpd then
			return cachedLpd
		end
		local now = os.clock()
		if now < lpdNextTry then
			return nil
		end
		lpdNextTry = now + 3
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.client.modules.legacyLocalPlayerData)
		end)
		if ok and type(mod) == "table" and type(mod.fetch) == "function" then
			cachedLpd = mod
		end
		return cachedLpd
	end

	local function getDiscoveredFolder()
		local mod = getLocalData()
		if not mod then
			return nil
		end
		local ok, data = pcall(function()
			return mod.fetch()
		end)
		if not ok or not data then
			return nil
		end
		local stats = data:FindFirstChild("Stats")
		return stats and stats:FindFirstChild("tracker_locationsdiscovered")
	end

	local function getZonesPlayerFolder()
		local zones = Workspace:FindFirstChild("zones")
		return zones and zones:FindFirstChild("player")
	end

	local function resolveZone(character, pos)
		if character then
			local zoneVal = character:FindFirstChild("zone")
			if zoneVal and zoneVal:IsA("ObjectValue") and zoneVal.Value then
				return zoneVal.Value
			end
		end
		local folder = getZonesPlayerFolder()
		if not folder or not pos then
			return nil
		end
		local best, bestPri = nil, nil
		for _, z in ipairs(folder:GetChildren()) do
			if z:IsA("BasePart") then
				local ok, cp = pcall(function()
					return z:GetClosestPointOnSurface(pos)
				end)
				if ok and cp and (cp - pos).Magnitude <= 0.6 then
					local priVal = z:FindFirstChild("priority")
					local pri = priVal and tonumber(priVal.Value) or 0
					if not best or pri > bestPri then
						best, bestPri = z, pri
					end
				end
			end
		end
		return best
	end

	local function zoneDetails(zoneInst)
		if not zoneInst then
			return { name = "Ocean", discoverKey = nil, locked = false }
		end
		local nameVal = zoneInst:FindFirstChild("zonename")
		local name = nameVal and tostring(nameVal.Value) or zoneInst.Name
		if name == "" or name == "???" then
			name = zoneInst.Name
		end
		local discVal = zoneInst:FindFirstChild("discover")
		local key = discVal and tostring(discVal.Value) or nil
		if key == "" then
			key = nil
		end
		local locked = false
		if cfg.tpCheckUnlock and key then
			local tld = getDiscoveredFolder()
			if tld then
				locked = tld:FindFirstChild(key .. "Discovered") == nil
			end
		end
		return { name = name, discoverKey = key, locked = locked, instance = zoneInst }
	end

	local function setTpStatus(main, detail)
		if tpStatusPara then
			tpStatusPara:SetDesc(detail and (main .. " - " .. detail) or main)
		end
	end

	local function playerZoneInfo(player)
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (char and hrp and hrp:IsA("BasePart") and hum and hum.Health > 0) then
			return nil, "not spawned", char, nil
		end
		local zoneInst = resolveZone(char, hrp.Position)
		return zoneDetails(zoneInst), nil, char, hrp
	end

	local function rebuildPlayerButtons(entries)
		for _, el in ipairs(tpState.buttons) do
			pcall(function()
				if type(el.Destroy) == "function" then
					el:Destroy()
				end
			end)
		end
		tpState.buttons = {}
		if not tpSection then
			return
		end
		for _, e in ipairs(entries) do
			local plr = e.player
			local title = plr.DisplayName ~= plr.Name and (plr.Name .. " (" .. plr.DisplayName .. ")") or plr.Name
			local desc = string.format("Zone: %s  ·  %s", e.zoneName, formatDistance(e.dist))
			if e.locked then
				desc ..= "  ·  LOCKED (antizone)"
			end
			local okBtn, btn = pcall(function()
				return tpSection:Button({
					Title = title,
					Desc = desc,
					Icon = e.locked and "triangle-alert" or "move",
					IconColor = e.locked and Color3.fromHex("#f87171") or nil,
					Callback = function()
						teleportToPlayer(plr)
					end,
				})
			end)
			if okBtn and btn then
				tpState.buttons[#tpState.buttons + 1] = btn
			end
		end
	end

	refreshPlayerList = function(force)
		if not running then
			return
		end
		local entries = {}
		local char = LocalPlayer.Character
		local myHrp = char and char:FindFirstChild("HumanoidRootPart")
		local myPos = myHrp and myHrp.Position or (Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position)
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local info, why, tChar, hrp = playerZoneInfo(plr)
				local dist = math.huge
				if info and myPos and hrp then
					dist = (hrp.Position - myPos).Magnitude
				end
				entries[#entries + 1] = {
					player = plr,
					zoneName = info and info.name or ("unknown - " .. tostring(why)),
					locked = info and info.locked or false,
					dist = dist,
					ready = info ~= nil,
				}
			end
		end
		table.sort(entries, function(a, b)
			if a.ready ~= b.ready then
				return a.ready
			end
			return a.dist < b.dist
		end)
		local keyParts = {}
		for _, e in ipairs(entries) do
			keyParts[#keyParts + 1] = string.format("%d:%s:%s", e.player.UserId, e.zoneName, e.locked and "1" or "0")
		end
		local key = table.concat(keyParts, "|")
		if force or key ~= tpState.key then
			tpState.key = key
			rebuildPlayerButtons(entries)
		end
		local lockedCount = 0
		for _, e in ipairs(entries) do
			if e.locked then
				lockedCount += 1
			end
		end
		local nearestText = "-"
		if #entries > 0 then
			nearestText = string.format("%s (%s, %s)", entries[1].player.Name, formatDistance(entries[1].dist), entries[1].zoneName)
		end
		tpState.count = #entries
		tpState.lockedCount = lockedCount
		if tpPlayersPara then
			if #entries == 0 then
				tpPlayersPara:SetDesc("No other players in the server right now.")
			else
				tpPlayersPara:SetDesc(string.format("%d player%s  ·  nearest: %s  ·  %d locked", #entries, #entries == 1 and "" or "s", nearestText, lockedCount))
			end
		end
		return entries
	end

	teleportToPlayer = function(player)
		if not running or not player or player == LocalPlayer or tpState.busy then
			return
		end
		local info, why, tChar, tHrp = playerZoneInfo(player)
		if not info or not tHrp then
			setTpStatus("Target not ready", player.Name .. " is " .. tostring(why) .. " right now.")
			hudSetMessage("Target not ready", player.Name .. " is not spawned", "warn", 3)
			notify("Teleport failed", player.Name .. " is not spawned right now.", "triangle-alert", 4, false)
			return
		end
		if info.locked then
			local zoneName = info.name
			setTpStatus("antizone", "You don't have the " .. zoneName .. " zone unlocked yet.")
			hudSetMessage("antizone", "You don't have the " .. zoneName .. " zone unlocked yet", "bad", 4.5)
			notify("antizone", "You don't have the " .. zoneName .. " zone unlocked yet. Teleport blocked.", "triangle-alert", 5, false)
			return
		end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local myHrp = char and char:FindFirstChild("HumanoidRootPart")
		if not (char and hum and hum.Health > 0 and myHrp) then
			setTpStatus("No character", "Wait for your character to respawn.")
			return
		end
		tpState.busy = true
		local ok, err = pcall(function()
			local hrpNow = (tChar.Parent and tChar:FindFirstChild("HumanoidRootPart")) or tHrp
			local dest = hrpNow.CFrame * CFrame.new(0, 0, 4)
			char:PivotTo(dest)
		end)
		tpState.busy = false
		if not ok then
			setTpStatus("Teleport failed", tostring(err))
			notify("Teleport failed", tostring(err), "triangle-alert", 4, false)
			return
		end
		local msg = "next to " .. player.Name .. " in " .. info.name
		setTpStatus("Teleported", msg)
		hudSetMessage("Teleported", msg, "good", 3.5)
		notify("Teleport", "Teleported to " .. player.Name .. " (" .. info.name .. ")", "move", 3, false)
	end
end

--=============================================================================
-- Forsaken Shores levers + TNT
--=============================================================================

do
	local cachedLpd = nil
	local lpdNextTry = 0

	local function getLocalData()
		if cachedLpd then
			return cachedLpd
		end
		local now = os.clock()
		if now < lpdNextTry then
			return nil
		end
		lpdNextTry = now + 3
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.client.modules.legacyLocalPlayerData)
		end)
		if ok and type(mod) == "table" and type(mod.fetch) == "function" then
			cachedLpd = mod
		end
		return cachedLpd
	end

	local function getAtlantisQuest()
		local mod = getLocalData()
		if not mod then
			return nil
		end
		local ok, data = pcall(function()
			return mod.fetch()
		end)
		if not ok or not data then
			return nil
		end
		return data:FindFirstChild("AtlantisQuest")
	end

	local function readFlag(aq, name)
		if not aq then
			return nil
		end
		local c = aq:FindFirstChild(name)
		if c and c:IsA("ValueBase") then
			return c.Value == true
		end
		return nil
	end

	local function getFsActives()
		local world = Workspace:FindFirstChild("world")
		local map = world and world:FindFirstChild("map")
		local fs = map and map:FindFirstChild("Forsaken Shores")
		local actives = fs and fs:FindFirstChild("Actives")
		if not actives and map then
			for _, c in ipairs(map:GetChildren()) do
				local a = c:FindFirstChild("Actives")
				if a and a:FindFirstChild("Levers") then
					actives = a
					break
				end
			end
		end
		return actives
	end

	local function leverPrompt(lever)
		local p = lever:FindFirstChild("ProximityPrompt")
		if p and p:IsA("ProximityPrompt") then
			return p
		end
		for _, d in ipairs(lever:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				return d
			end
		end
		return nil
	end

	local function leverCenter(lever)
		local sum, n = Vector3.new(0, 0, 0), 0
		for _, d in ipairs(lever:GetDescendants()) do
			if d:IsA("BasePart") then
				sum += d.Position
				n += 1
			end
		end
		if n == 0 then
			return nil
		end
		return sum / n
	end

	refreshLeverTargets = function(force)
		local now = os.clock()
		if not force and now < (leverEspState.refreshAt or 0) then
			return leverEspState.list, leverEspState.actives
		end
		leverEspState.refreshAt = now + 1.5
		local actives = getFsActives()
		local leversFolder = actives and actives:FindFirstChild("Levers")
		local aq = getAtlantisQuest()
		local list = {}
		local completed, total = 0, 0
		if leversFolder then
			for _, c in ipairs(leversFolder:GetChildren()) do
				if c:IsA("Model") or c:IsA("Folder") or c:IsA("BasePart") then
					local prompt = c:IsA("BasePart") and nil or leverPrompt(c)
					local center = c:IsA("BasePart") and c.Position or leverCenter(c)
					if center and (prompt or c:IsA("BasePart")) then
						total += 1
						local idx = tonumber(c.Name) or total
						local doneFlag = readFlag(aq, "Lever " .. tostring(idx))
						local activatedAttr = c:GetAttribute("Activated") == true
						local done = doneFlag == true or (doneFlag == nil and activatedAttr)
						if done then
							completed += 1
						end
						list[#list + 1] = {
							model = c,
							prompt = prompt,
							center = center,
							index = idx,
							name = c.Name,
							done = done,
						}
					end
				end
			end
		end
		table.sort(list, function(a, b)
			if a.index ~= b.index then
				return a.index < b.index
			end
			return tostring(a.model.Name) < tostring(b.model.Name)
		end)
		leverEspState.list = list
		leverEspState.actives = actives
		leverState.completed = completed
		leverState.total = total
		return list, actives
	end

	local function findTntModel(actives)
		local function firstPrompt(model)
			local p = model:FindFirstChild("ProximityPrompt")
			if p and p:IsA("ProximityPrompt") then
				return p
			end
			for _, x in ipairs(model:GetDescendants()) do
				if x:IsA("ProximityPrompt") then
					return x
				end
			end
			return nil
		end
		if actives then
			for _, d in ipairs(actives:GetDescendants()) do
				if d:IsA("Model") and d.Name == "TNT" then
					local p = firstPrompt(d)
					if p then
						return d, p
					end
				end
			end
			local fs = actives.Parent
			if fs then
				for _, d in ipairs(fs:GetDescendants()) do
					if d:IsA("Model") and d.Name == "TNT" then
						local p = firstPrompt(d)
						if p and (tostring(p.ActionText):lower():find("grab") or tostring(p.ObjectText):lower():find("tnt")) then
							return d, p
						end
					end
				end
			end
		end
		return nil, nil
	end

	local function pivotNear(char, pos, up, side)
		local offsets = {
			Vector3.new(0, up, side),
			Vector3.new(0, up, -side),
			Vector3.new(side, up, 0),
			Vector3.new(-side, up, 0),
			Vector3.new(side * 0.8, up, side * 0.8),
		}
		for _, off in ipairs(offsets) do
			if not (running and leverState.running) or not char.Parent then
				return false
			end
			local okP = pcall(function()
				char:PivotTo(CFrame.new(pos + off))
			end)
			if okP then
				task.wait(0.3)
				local hrpNow = char:FindFirstChild("HumanoidRootPart")
				if hrpNow and (hrpNow.Position - pos).Magnitude <= 11 then
					return true
				end
			end
		end
		return false
	end

	local function setLeverStatus(status, detail, tone)
		leverState.status = status
		leverState.detail = detail or ""
		leverState.tone = tone or "normal"
	end

	local function restoreSavedCF()
		if leverState.moved and leverState.savedCF then
			local char = LocalPlayer.Character
			if char and char.Parent then
				pcall(function()
					char:PivotTo(leverState.savedCF)
				end)
			end
		end
		leverState.moved = false
	end

	local function finishLeverAuto(status, detail, tone)
		leverState.running = false
		cfg.leverAutoEnabled = false
		setToggleProgrammatic("leverAutoEnabled", false)
		setLeverStatus(status, detail, tone)
		hudSetMessage(status, detail, tone == "bad" and "warn" or tone, 4.5)
		notify("Forsaken Shores", status .. " - " .. detail, tone == "good" and "zap" or "triangle-alert", 5, false)
		refreshLeverTargets(true)
	end

	local function leverLoop()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not (char and hum and hum.Health > 0 and hrp) then
			finishLeverAuto("No character", "Wait for your character to respawn", "warn")
			return
		end
		local list, actives = refreshLeverTargets(true)
		if not actives or not actives:FindFirstChild("Levers") then
			finishLeverAuto("Forsaken Shores not found", "The lever room is not loaded right now", "warn")
			return
		end
		local aq = getAtlantisQuest()
		local total = #list
		local missing = {}
		for _, lv in ipairs(list) do
			if not lv.done then
				missing[#missing + 1] = lv
			end
		end
		leverState.total = total
		leverState.completed = total - #missing
		local tnt, tntPrompt = findTntModel(actives)
		local grabbed = readFlag(aq, "TNT Grabbed") == true
		if #missing == 0 then
			if grabbed or (not tnt and not actives:FindFirstChild("DoorPart")) then
				finishLeverAuto("Already complete", "All levers are pulled and the TNT is collected", "good")
				return
			end
		end
		leverState.savedCF = hrp.CFrame
		leverState.moved = false
		setLeverStatus("Pulling levers", string.format("%d/%d done", leverState.completed, total))
		for _, lv in ipairs(missing) do
			if not (running and leverState.running) then
				break
			end
			if lv.prompt and lv.model.Parent then
				aq = getAtlantisQuest()
				local already = readFlag(aq, "Lever " .. tostring(lv.index)) == true
				if already then
					lv.done = true
					leverState.completed = math.min(total, leverState.completed + 1)
				else
					setLeverStatus("Pulling lever " .. tostring(lv.index), string.format("%d/%d done", leverState.completed, total))
					local reached = pivotNear(char, lv.center, 4.5, 5.5)
					if reached then
						leverState.moved = true
						task.wait(0.2)
						pcall(fireproximityprompt, lv.prompt)
						local firedAt = os.clock()
						local changed = false
						while running and leverState.running and os.clock() - firedAt < 1.8 do
							aq = getAtlantisQuest()
							if readFlag(aq, "Lever " .. tostring(lv.index)) == true or lv.model:GetAttribute("Activated") == true then
								changed = true
								break
							end
							if not actives:FindFirstChild("DoorPart") then
								changed = true
								break
							end
							task.wait(0.08)
						end
						if not changed and running and leverState.running and lv.prompt.Parent then
							pcall(fireproximityprompt, lv.prompt)
							task.wait(0.5)
							aq = getAtlantisQuest()
							changed = readFlag(aq, "Lever " .. tostring(lv.index)) == true or lv.model:GetAttribute("Activated") == true
						end
						if changed then
							lv.done = true
							leverState.completed = math.min(total, leverState.completed + 1)
							log("Lever " .. tostring(lv.index) .. " pulled")
						else
							log("Lever " .. tostring(lv.index) .. " did not confirm")
						end
					end
				end
			end
			task.wait(0.25)
		end
		if running and leverState.running then
			setLeverStatus("Checking vault", "Waiting for the TNT")
			actives = getFsActives() or actives
			local waitStart = os.clock()
			while running and leverState.running and os.clock() - waitStart < 3.0 do
				actives = getFsActives() or actives
				tnt, tntPrompt = findTntModel(actives)
				if tnt or (actives and not actives:FindFirstChild("DoorPart")) then
					break
				end
				task.wait(0.15)
			end
			aq = getAtlantisQuest()
			grabbed = readFlag(aq, "TNT Grabbed") == true
			if not tnt then
				task.wait(0.6)
				tnt, tntPrompt = findTntModel(actives)
			end
			if tnt and tntPrompt and not grabbed then
				setLeverStatus("Grabbing TNT", "Opening the vault reward")
				local tntPos = tnt:GetPivot().Position
				if pivotNear(char, tntPos, 4.0, 5.0) then
					leverState.moved = true
					task.wait(0.2)
					pcall(fireproximityprompt, tntPrompt)
					local firedAt = os.clock()
					while running and leverState.running and os.clock() - firedAt < 2.0 do
						aq = getAtlantisQuest()
						if readFlag(aq, "TNT Grabbed") == true or not tnt:FindFirstChild("ProximityPrompt") then
							grabbed = true
							break
						end
						task.wait(0.08)
					end
					if not grabbed and tntPrompt.Parent then
						pcall(fireproximityprompt, tntPrompt)
						task.wait(0.4)
						aq = getAtlantisQuest()
						grabbed = readFlag(aq, "TNT Grabbed") == true
					end
				end
			end
		end
		restoreSavedCF()
		if not leverState.running then
			return
		end
		refreshLeverTargets(true)
		local doneCount = leverState.completed
		local totalCount = leverState.total
		if doneCount >= totalCount and grabbed then
			finishLeverAuto("TNT collected", "All levers pulled and the TNT is in your inventory", "good")
		elseif doneCount >= totalCount then
			finishLeverAuto("Levers complete", "All levers pulled - TNT was not grabbed, try again near the vault", "warn")
		else
			finishLeverAuto("Levers incomplete", string.format("%d/%d levers pulled", doneCount, totalCount), "warn")
		end
	end

	startLeverAuto = function()
		if not running or leverState.running then
			return
		end
		if type(fireproximityprompt) ~= "function" then
			notify("Lever automation unavailable", "This executor cannot trigger proximity prompts.", "triangle-alert", 5, false)
			cfg.leverAutoEnabled = false
			setToggleProgrammatic("leverAutoEnabled", false)
			return
		end
		local list, actives = refreshLeverTargets(true)
		if not actives or not actives:FindFirstChild("Levers") then
			notify("Forsaken Shores not found", "The lever room is not loaded right now.", "triangle-alert", 4, false)
			cfg.leverAutoEnabled = false
			setToggleProgrammatic("leverAutoEnabled", false)
			return
		end
		leverState.running = true
		cfg.leverAutoEnabled = true
		setToggleProgrammatic("leverAutoEnabled", true)
		leverState.moved = false
		leverState.savedCF = nil
		setLeverStatus("Starting...", "Checking levers")
		task.spawn(leverLoop)
	end

	stopLeverAuto = function()
		local was = leverState.running
		leverState.running = false
		cfg.leverAutoEnabled = false
		setToggleProgrammatic("leverAutoEnabled", false)
		if was then
			restoreSavedCF()
			setLeverStatus("Stopped", "Lever automation is off")
			notify("Lever automation stopped", "No more levers will be pulled.", "circle-pause", 3, false)
		end
	end

	task.spawn(function()
		local warned = false
		while running do
			local ok, err = pcall(function()
				refreshLeverTargets(false)
				if leverStatusPara then
					local text = string.format("%s  |  Levers %d/%d", tostring(leverState.status), leverState.completed or 0, leverState.total or 0)
					if leverState.detail and leverState.detail ~= "" then
						text ..= "  -  " .. leverState.detail
					end
					leverStatusPara:SetDesc(text)
				end
			end)
			if not ok and not warned then
				warned = true
				log("[levers] status error:", err)
			end
			task.wait(0.4)
		end
	end)
end

