local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf17]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local rem = RS:FindFirstChild("Remotes")
local data = require(RS.Shared.Game.Data).client
if getgenv().__kf17Running then log("busy") return end
getgenv().__kf17Running = true
task.spawn(function()
	local function flat(t, depth, maxDepth)
		if type(t) ~= "table" then return tostring(t) end
		depth = depth or 0
		maxDepth = maxDepth or 1
		if depth > maxDepth then return "{...}" end
		local o = {}
		for k, v in pairs(t) do
			if #o < 14 then o[#o + 1] = tostring(k) .. "=" .. flat(v, depth + 1, maxDepth) end
		end
		return "{" .. table.concat(o, ",") .. "}"
	end
	log("initial: coins=", data.coins(), "equippedFood=", tostring(LP:GetAttribute("EquippedBait")), "HolsterKnifeId=", tostring(LP:GetAttribute("HolsterKnifeId")), "TreadmillLevel=", tostring(LP:GetAttribute("TreadmillLevel")))
	-- 1) BaitAction buy/equip Shrimp
	local bait = rem:FindFirstChild("BaitAction")
	if bait then
		local ok, res = pcall(function() return bait:InvokeServer("Buy", "Shrimp") end)
		log("BaitAction Buy Shrimp ok=", ok, "res=", flat(res))
		task.wait(0.4)
		ok, res = pcall(function() return bait:InvokeServer("Equip", "Shrimp") end)
		log("BaitAction Equip Shrimp ok=", ok, "res=", flat(res))
		task.wait(0.5)
		local snap = data()
		log("after bait: attrEquipped=", tostring(LP:GetAttribute("EquippedBait")), "snapEquipped=", tostring(snap.equippedFood), "ownedShrimp=", tostring(snap.foodsOwned and snap.foodsOwned.Shrimp), "coins=", data.coins(), "KnifeId=", tostring(LP:GetAttribute("HolsterKnifeId")))
	end
	-- 2) UpgradeTreadmill
	local prog = rem:FindFirstChild("ProgressionAction")
	if prog then
		log("before treadmill upgrade: TreadmillLevel=", tostring(LP:GetAttribute("TreadmillLevel")), "coins=", data.coins())
		pcall(function() prog:FireServer("UpgradeTreadmill") end)
		task.wait(0.7)
		log("after treadmill upgrade: TreadmillLevel=", tostring(LP:GetAttribute("TreadmillLevel")), "coins=", data.coins(), "base attr TreadmillLevel=", tostring((function() local b = workspace.Map.Bases:FindFirstChild("Base2") return b and b:GetAttribute("TreadmillLevel") end)()))
	end
	-- 3) Claims
	local dr = rem:FindFirstChild("DailyRewardAction")
	if dr then
		local ok, res = pcall(function() return dr:InvokeServer("Claim") end)
		log("DailyReward claim ok=", ok, "res=", flat(res))
	end
	local fg = rem:FindFirstChild("FreeGiftAction")
	if fg then
		local ok, res = pcall(function() return fg:InvokeServer("Claim") end)
		log("FreeGift claim ok=", ok, "res=", flat(res))
	end
	local okPG, PlaytimeGifts = pcall(function() return require(RS.Shared.Game.PlaytimeGifts) end)
	if okPG and type(PlaytimeGifts) == "table" and type(PlaytimeGifts.state) == "function" then
		local snap = data()
		local okSt, st = pcall(PlaytimeGifts.state, snap, workspace:GetServerTimeNow())
		log("playtime state ok=", okSt, "type=", type(st), okSt and flat(st, 0, 1):sub(1, 400) or tostring(st))
		if okSt and type(st) == "table" and type(st.gifts) == "table" then
			local pt = rem:FindFirstChild("PlaytimeAction")
			for _, g in ipairs(st.gifts) do
				if g.ready and pt then
					local ok, res = pcall(function() return pt:InvokeServer("Claim", g.id or g.index or g.seconds) end)
					log("Playtime claim ", tostring(g.id or g.index), " ok=", ok, "res=", flat(res))
					task.wait(0.2)
				end
			end
		end
	end
	-- 4) autoSell Common + throw at Common
	local settings = rem:FindFirstChild("SettingsAction")
	if settings then
		settings:FireServer("autoSell", "Common", true)
		task.wait(0.5)
		local snap = data()
		local as = snap.settings and snap.settings.autoSell or {}
		local keys = {}
		for k, v in pairs(as) do keys[#keys + 1] = tostring(k) .. "=" .. tostring(v) end
		log("autoSell now: " .. table.concat(keys, ","))
	end
	local ctl = LP.PlayerScripts.Client.Controllers
	local FieldController = require(ctl.FieldController)
	local KnifeStage = require(ctl.KnifeStage)
	pcall(function() KnifeStage.stop() end)
	local target
	for _, a in ipairs(FieldController.list()) do
		if a.reachable and a.rarity == "Common" then target = a break end
	end
	log("common target=", target and (target.speciesId .. " id=" .. tostring(target.id)) or "none")
	if target then
		local catchers = {}
		catchers[#catchers + 1] = rem.CatchResult.OnClientEvent:Connect(function(payload)
			if type(payload) == "table" then log("CATCHRESULT: " .. flat(payload, 0, 1):sub(1, 600)) end
		end)
		catchers[#catchers + 1] = rem.KnifeField.OnClientEvent:Connect(function(kind, a, b)
			if kind ~= "add" then log("KFIELD: ", tostring(kind), " ", tostring(a), " ", tostring(b)) end
		end)
		local char = LP.Character
		local hum = char:FindFirstChildOfClass("Humanoid")
		local tool = char:FindFirstChild("Knife") or (LP.Backpack and LP.Backpack:FindFirstChild("Knife"))
		if tool and tool.Parent ~= char and hum then hum:EquipTool(tool) end
		task.wait(0.4)
		local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		local from = head.Position + workspace.CurrentCamera.CFrame:VectorToWorldSpace(Vector3.new(0.6, -0.5, -1.5))
		local to = FieldController.aimPoint(target)
		local c0 = data.coins()
		rem.KnifeThrow:FireServer("throw", { id = target.id, from = from, to = to })
		task.wait(3.3)
		log("after common throw: coins ", c0, " -> ", data.coins())
		for _, c in ipairs(catchers) do c:Disconnect() end
	end
	getgenv().__kf17Running = nil
end)
