local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf15]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local ctl = LP.PlayerScripts.Client.Controllers
local FieldController = require(ctl.FieldController)
local KnifeStage = require(ctl.KnifeStage)
local KnifeField = require(RS.Shared.Game.KnifeField)
local cc = require(RS.Shared.Game.ContentConfig)
if getgenv().__kf15Running then log("busy") return end
getgenv().__kf15Running = true
task.spawn(function()
	pcall(function() KnifeStage.stop() end)
	local deck = KnifeField.deck()
	log("deck=", deck and string.format("x %.1f..%.1f z %.1f..%.1f y=%.1f", deck.x0, deck.x1, deck.z0, deck.z1, deck.y) or "nil")
	local rem = RS:FindFirstChild("Remotes")
	local function flat(t)
		local o = {}
		for k, v in pairs(t) do
			if type(v) == "table" then
				local sub = {}
				for a, b in pairs(v) do if #sub < 10 then sub[#sub + 1] = tostring(a) .. "=" .. tostring(b):sub(1, 20) end end
				o[#o + 1] = tostring(k) .. "={" .. table.concat(sub, ",") .. "}"
			else
				o[#o + 1] = tostring(k) .. "=" .. tostring(v):sub(1, 40)
			end
		end
		table.sort(o)
		return table.concat(o, ", ")
	end
	local conns = {}
	conns[#conns + 1] = rem.CatchResult.OnClientEvent:Connect(function(payload)
		if type(payload) == "table" then log("CATCHRESULT: " .. flat(payload):sub(1, 700)) else log("CATCHRESULT raw", tostring(payload)) end
	end)
	conns[#conns + 1] = rem.CatchToast.OnClientEvent:Connect(function(payload)
		if type(payload) == "table" then log("CATCHTOAST: " .. flat(payload):sub(1, 500)) end
	end)
	conns[#conns + 1] = rem.KnifeThrow.OnClientEvent:Connect(function(kind, plr, payload)
		if plr == LP and kind ~= "move" then
			log("KT " .. tostring(kind) .. ": " .. (type(payload) == "table" and flat(payload):sub(1, 400) or tostring(payload)))
		end
	end)
	-- teleport & setup
	local char = LP.Character
	if deck then
		char:PivotTo(CFrame.lookAt(Vector3.new(12, 7, deck.z0 + 2), Vector3.new(12, 7, deck.z0 - 20)))
		task.wait(0.8)
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local tool = char:FindFirstChild("Knife") or (LP.Backpack and LP.Backpack:FindFirstChild("Knife"))
	if tool and tool.Parent ~= char and hum then hum:EquipTool(tool) end
	task.wait(0.5)
	local data = require(RS.Shared.Game.Data).client
	log("pos=", string.format("%.1f,%.1f,%.1f", char:GetPivot().Position.X, char:GetPivot().Position.Y, char:GetPivot().Position.Z), "tool=", tostring(char:FindFirstChild("Knife") ~= nil), "coins=", data.coins())
	local pi = LP:FindFirstChild("PetInventory")
	if pi then
		pi.ChildAdded:Connect(function(c)
			local a = {}
			for k, v in pairs(c:GetAttributes()) do a[#a + 1] = k .. "=" .. tostring(v) end
			table.sort(a)
			log("PETINV + " .. c.Name .. " val=" .. tostring(c:IsA("StringValue") and c.Value) .. " {" .. table.concat(a, ", "):sub(1, 300) .. "}")
		end)
	end
	local function reachableList()
		local out = {}
		for _, a in ipairs(FieldController.list()) do if a.reachable then out[#out + 1] = a end end
		return out
	end
	local firedIds = {}
	for i = 1, 4 do
		local best, bestInc
		for _, a in ipairs(reachableList()) do
			if not firedIds[a.id] then
				local info = cc.Animals[a.speciesId]
				local inc = info and tonumber(info.IncomePerSecond) or 0
				if not best or inc > bestInc then best = a bestInc = inc end
			end
		end
		if not best then log("throw" .. i .. ": no reachable"); break end
		firedIds[best.id] = true
		local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		local camCF = workspace.CurrentCamera.CFrame
		local from = head.Position + camCF:VectorToWorldSpace(Vector3.new(0.6, -0.5, -1.5))
		local to = FieldController.aimPoint(best)
		log(string.format("throw%d target=%s id=%s inc=%s rarity=%s", i, best.speciesId, tostring(best.id), tostring(bestInc), tostring(cc.Animals[best.speciesId] and cc.Animals[best.speciesId].Rarity)))
		rem.KnifeThrow:FireServer("throw", { id = best.id, from = from, to = to })
		task.wait(2.2)
	end
	task.wait(1.0)
	local ep = LP:FindFirstChild("EquippedPets")
	log("before EquipBest: PetInv=", pi and #pi:GetChildren() or -1, "Equipped=", ep and #ep:GetChildren() or -1, "coins=", data.coins())
	local pe = rem:FindFirstChild("PetEquipmentAction")
	if pe then
		pe:FireServer("EquipBest")
		task.wait(1.5)
		log("after EquipBest: PetInv=", pi and #pi:GetChildren() or -1, "Equipped=", ep and #ep:GetChildren() or -1, "EquippedPetCount=", tostring(LP:GetAttribute("EquippedPetCount")), "coins=", data.coins())
		if ep then
			for _, c in ipairs(ep:GetChildren()) do
				log("  eq: " .. c.Name .. " " .. tostring(c.Value) .. " inc=" .. tostring(c:GetAttribute("IncomePerSecond")) .. " rarity=" .. tostring(c:GetAttribute("Rarity")))
			end
		end
	end
	for _, c in ipairs(conns) do c:Disconnect() end
	getgenv().__kf15Running = nil
end)
