local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf18]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local rem = RS:FindFirstChild("Remotes")
local data = require(RS.Shared.Game.Data).client
local ctl = LP.PlayerScripts.Client.Controllers
local FieldController = require(ctl.FieldController)
if getgenv().__kf18Running then log("busy") return end
getgenv().__kf18Running = true
task.spawn(function()
	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	-- 1) upgrade treadmill near base
	local myBase
	for _, b in ipairs(workspace.Map.Bases:GetChildren()) do
		if b:GetAttribute("OwnerUserId") == LP.UserId then myBase = b end
	end
	if myBase and char then
		local top = myBase.TreadmillSign.UpgradeButton.ButtonTop
		log("treadmill button pos=", string.format("%.1f,%.1f,%.1f", top.Position.X, top.Position.Y, top.Position.Z))
		char:PivotTo(CFrame.new(top.Position + Vector3.new(0, 4, 0)))
		task.wait(0.8)
		log("before upgrade: lvl=", tostring(LP:GetAttribute("TreadmillLevel")), "coins=", data.coins(), "attr Cost=", tostring(myBase:GetAttribute("TreadmillUpgradeCost")))
		rem.ProgressionAction:FireServer("UpgradeTreadmill")
		task.wait(0.9)
		log("after upgrade: lvl=", tostring(LP:GetAttribute("TreadmillLevel")), "coins=", data.coins(), "attr Cost=", tostring(myBase:GetAttribute("TreadmillUpgradeCost")), "StepReward=", tostring(myBase:GetAttribute("TreadmillStepReward")))
	end
	-- 2) throw after ensuring knife
	local KnifeStage = require(ctl.KnifeStage)
	pcall(function() KnifeStage.stop() end)
	local deck = require(RS.Shared.Game.KnifeField).deck()
	if deck and char then
		char:PivotTo(CFrame.lookAt(Vector3.new(12, 7, deck.z0 + 2), Vector3.new(12, 7, deck.z0 - 20)))
		task.wait(0.8)
	end
	hum = char:FindFirstChildOfClass("Humanoid")
	local tool = char:FindFirstChild("Knife") or (LP.Backpack and LP.Backpack:FindFirstChild("Knife"))
	log("knife tool=", tostring(tool), " parent=", tool and tool.Parent and tool.Parent.Name or "nil")
	if tool and tool.Parent ~= char and hum then hum:EquipTool(tool) end
	task.wait(0.6)
	log("tool in char after equip=", tostring(char:FindFirstChild("Knife") ~= nil), "pos=", string.format("%.1f,%.1f,%.1f", char:GetPivot().Position.X, char:GetPivot().Position.Y, char:GetPivot().Position.Z))
	local conns = {}
	conns[#conns + 1] = rem.CatchResult.OnClientEvent:Connect(function(payload)
		if type(payload) == "table" then
			local t = {}
			for k, v in pairs(payload) do if type(v) ~= "table" then t[#t + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 36) end end
			table.sort(t)
			log("CATCHRESULT: " .. table.concat(t, ", "):sub(1, 800))
		end
	end)
	conns[#conns + 1] = rem.CatchToast.OnClientEvent:Connect(function(payload)
		if type(payload) == "table" then
			local t = {}
			for k, v in pairs(payload) do if type(v) ~= "table" then t[#t + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 30) end end
			table.sort(t)
			log("CATCHTOAST: " .. table.concat(t, ", "):sub(1, 500))
		end
	end)
	local function pick()
		local best, bestScore
		for _, a in ipairs(FieldController.list()) do
			if a.reachable then
				local rarity = tostring(a.rarity)
				local info = require(RS.Shared.Game.ContentConfig).Animals[a.speciesId]
				local inc = info and tonumber(info.IncomePerSecond) or 0
				if not best or inc > bestScore then best = a bestScore = inc end
			end
		end
		return best, bestScore
	end
	local c0 = data.coins()
	for i = 1, 2 do
		local target, score = pick()
		if not target then log("no target") break end
		local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		local from = head.Position + workspace.CurrentCamera.CFrame:VectorToWorldSpace(Vector3.new(0.6, -0.5, -1.5))
		local to = FieldController.aimPoint(target)
		log("throw", i, target.speciesId, "rarity=" .. tostring(target.rarity), "inc=" .. tostring(score), "id=" .. tostring(target.id))
		rem.KnifeThrow:FireServer("throw", { id = target.id, from = from, to = to })
		task.wait(3.2)
		log("  coins now=", data.coins(), "deltaFromStart=", data.coins() - c0)
	end
	local pi = LP:FindFirstChild("PetInventory")
	local ep = LP:FindFirstChild("EquippedPets")
	log("PetInv=", pi and #pi:GetChildren() or -1, "Equipped=", ep and #ep:GetChildren() or -1)
	for _, c in ipairs(conns) do c:Disconnect() end
	getgenv().__kf18Running = nil
end)
