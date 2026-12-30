local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf13]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local ctl = LP.PlayerScripts.Client.Controllers
local FieldController = require(ctl.FieldController)
local KnifeController = require(ctl.KnifeController)
local KnifeStage = require(ctl.KnifeStage)
local cc = require(RS.Shared.Game.ContentConfig)
if getgenv().__kf13Running then log("busy") return end
getgenv().__kf13Running = true
task.spawn(function()
	local function bestReachable()
		local best, bestScore, bestDist
		local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		local pos = hrp and hrp.Position or Vector3.new()
		for _, a in ipairs(FieldController.list()) do
			if a.reachable then
				local info = cc.Animals[a.speciesId]
				local inc = info and tonumber(info.IncomePerSecond) or 0
				local dist = (a.root.Position - pos).Magnitude
				if not best or inc > bestScore or (inc == bestScore and dist < bestDist) then
					best = a
					bestScore = inc
					bestDist = dist
				end
			end
		end
		return best, bestScore
	end
	local list = FieldController.list()
	local reachN = 0
	for _, a in ipairs(list) do if a.reachable then reachN += 1 end end
	local worst = FieldController.list()
	log("initial state=", tostring(KnifeStage.state()), "list=", #list, "reachable=", reachN, "busy=", tostring(KnifeController.isBusy()), "BackpackFull=", tostring(LP:GetAttribute("BackpackFull")))
	local b, score = bestReachable()
	log("best before enter:", b and (b.speciesId .. " id=" .. tostring(b.id) .. " inc=" .. tostring(score)) or "none")
	local okE = KnifeStage.enterNow()
	log("enterNow=", tostring(okE))
	local t0 = os.clock()
	while os.clock() - t0 < 8 and KnifeStage.state() ~= "aiming" do task.wait(0.1) end
	log("after enter wait: state=", tostring(KnifeStage.state()), "pos=", LP.Character and string.format("%.1f,%.1f,%.1f", LP.Character:GetPivot().Position.X, LP.Character:GetPivot().Position.Y, LP.Character:GetPivot().Position.Z) or "nil")
	-- wait a bit for reach updates
	task.wait(1.0)
	reachN = 0
	for _, a in ipairs(FieldController.list()) do if a.reachable then reachN += 1 end end
	local target, tscore = bestReachable()
	log("at deck: list=", #FieldController.list(), "reachable=", reachN, "best=", target and (target.speciesId .. " id=" .. tostring(target.id) .. " inc=" .. tostring(tscore)) or "none")
	if target then
		local okT = KnifeController.throwAt(target)
		log("throwAt returned=", tostring(okT), "busy=", tostring(KnifeController.isBusy()))
		local tw = os.clock()
		while os.clock() - tw < 8 and (KnifeController.isBusy() or KnifeStage.state() == "throwing") do task.wait(0.1) end
		log("after throw wait: state=", tostring(KnifeStage.state()), "busy=", tostring(KnifeController.isBusy()), "pos=", LP.Character and string.format("%.1f,%.1f,%.1f", LP.Character:GetPivot().Position.X, LP.Character:GetPivot().Position.Y, LP.Character:GetPivot().Position.Z) or "nil")
		local pi = LP:FindFirstChild("PetInventory")
		local ep = LP:FindFirstChild("EquippedPets")
		log("PetInventory=", pi and #pi:GetChildren() or -1, "EquippedPets=", ep and #ep:GetChildren() or -1, "BackpackFull=", tostring(LP:GetAttribute("BackpackFull")))
	end
	KnifeStage.leave()
	task.wait(2)
	log("after leave: state=", tostring(KnifeStage.state()))
	getgenv().__kf13Running = nil
end)
