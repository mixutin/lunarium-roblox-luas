local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf14]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local ctl = LP.PlayerScripts.Client.Controllers
local FieldController = require(ctl.FieldController)
local KnifeStage = require(ctl.KnifeStage)
local cc = require(RS.Shared.Game.ContentConfig)
if getgenv().__kf14Running then log("busy") return end
getgenv().__kf14Running = true
task.spawn(function()
	pcall(function() KnifeStage.stop() end)
	task.wait(0.4)
	log("state after stop=", tostring(KnifeStage.state()))
	local rem = RS:FindFirstChild("Remotes")
	local settings = rem:FindFirstChild("SettingsAction")
	if settings then
		settings:FireServer("skipFilms", true)
		task.wait(0.5)
		local data = require(RS.Shared.Game.Data).client
		log("skipFilms now=", tostring(data.settings().skipFilms))
	end
	-- teleport to deck spot
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not hrp then log("no char") getgenv().__kf14Running = nil return end
	char:PivotTo(CFrame.lookAt(Vector3.new(11.5, 7, -24.5), Vector3.new(11.5, 7, -100)))
	task.wait(1.0)
	local cam = workspace.CurrentCamera
	if cam then cam.CFrame = CFrame.lookAt(Vector3.new(11.5, 10.5, -24.5), Vector3.new(11.5, 8, -100)) end
	task.wait(0.5)
	-- ensure knife tool equipped
	local hum = char:FindFirstChildOfClass("Humanoid")
	local bp = LP:FindFirstChild("Backpack")
	local tool = char:FindFirstChild("Knife") or (bp and bp:FindFirstChild("Knife"))
	if tool and tool.Parent ~= char and hum then hum:EquipTool(tool) end
	task.wait(0.6)
	log("tool in char=", tostring(char:FindFirstChild("Knife") ~= nil), "pos=", string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z), "OnTreadmill=", tostring(LP:GetAttribute("OnTreadmill")))
	-- listen for answers
	local answers = {}
	local conn = rem:FindFirstChild("KnifeThrow").OnClientEvent:Connect(function(kind, player, payload)
		if player == LP then
			if kind == "throw" and type(payload) == "table" then
				local t = {}
				for k, v in pairs(payload) do
					if type(v) ~= "table" then t[#t + 1] = k .. "=" .. tostring(v) end
				end
				table.sort(t)
				log("KNIFETHROW ANSWER: " .. table.concat(t, ", "):sub(1, 500))
				answers[#answers + 1] = payload
			elseif kind == "miss" then
				log("MISS answer: " .. (type(payload) == "table" and (tostring(payload.id) .. " off=" .. tostring(payload.off)) or tostring(payload)))
			end
		end
	end)
	local function reachableList()
		local out = {}
		for _, a in ipairs(FieldController.list()) do
			if a.reachable then out[#out + 1] = a end
		end
		return out
	end
	local function throwOne(tag)
		local list = reachableList()
		if #list == 0 then log(tag, "no reachable"); return nil end
		-- pick highest income
		local best, bestInc
		for _, a in ipairs(list) do
			local info = cc.Animals[a.speciesId]
			local inc = info and tonumber(info.IncomePerSecond) or 0
			if not best or inc > bestInc then best = a bestInc = inc end
		end
		local head = char:FindFirstChild("Head")
		local camCF = workspace.CurrentCamera.CFrame
		local from = (head and head.Position or (hrp.Position + Vector3.new(0, 1.5, 0))) + camCF:VectorToWorldSpace(Vector3.new(0.6, -0.5, -1.5))
		local to = FieldController.aimPoint(best)
		log(tag, "throwing at " .. best.speciesId .. " id=" .. tostring(best.id) .. " inc=" .. tostring(bestInc) .. " reachable=" .. #list .. " from=" .. string.format("%.1f,%.1f,%.1f", from.X, from.Y, from.Z) .. " to=" .. string.format("%.1f,%.1f,%.1f", to.X, to.Y, to.Z))
		rem.KnifeThrow:FireServer("throw", { id = best.id, from = from, to = to })
		return best
	end
	local before = LP:FindFirstChild("PetInventory") and #LP.PetInventory:GetChildren() or -1
	local data = require(RS.Shared.Game.Data).client
	log("before throws: PetInv=", before, "coins=", data.coins(), "answers=", #answers)
	for i = 1, 3 do
		local target = throwOne("throw" .. i)
		task.wait(2.5)
		local nowPets = LP:FindFirstChild("PetInventory") and #LP.PetInventory:GetChildren() or -1
		local autoSold = {}
		for _, pay in ipairs(answers) do
			if type(pay) == "table" then
				if pay.autoSold then autoSold[#autoSold + 1] = tostring(pay.autoSold) end
			end
		end
		log("after throw" .. i, "PetInv=", nowPets, "coins=", data.coins(), "answers=", #answers, "autoSold=" .. table.concat(autoSold, ","))
	end
	if conn then conn:Disconnect() end
	pcall(function() KnifeStage.stop() end)
	getgenv().__kf14Running = nil
end)
