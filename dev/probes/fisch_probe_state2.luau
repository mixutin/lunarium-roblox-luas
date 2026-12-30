local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[s2]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local api = getgenv().LunariumSpace
local ev = RS:FindFirstChild("events")
local okF, fishLib = pcall(require, RS.shared.modules.library.fish)
local okDc, dc = pcall(function() return require(RS.client.legacyControllers.DataController) end)
local function getInv() return okDc and dc.InventoryReplicator.Data.Inventory or {} end
local function getCoins()
	local ok, v = pcall(function()
		return require(RS.client.modules.legacyLocalPlayerData).fetch():FindFirstChild("Stats"):FindFirstChild("coins").Value
	end)
	return ok and v or -1
end
local function fishStats()
	local n, worth, fav = 0, 0, 0
	for k, v in pairs(getInv()) do
		if type(v) == "table" and type(v.name) == "string" then
			local def = okF and fishLib[v.name]
			if type(def) == "table" and tonumber(def.Price) then
				n += 1
				local stack = tonumber(type(v.sub) == "table" and v.sub.Stack or 1) or 1
				worth += def.Price * stack
				if type(v.sub) == "table" and v.sub.Favourited == true then fav += 1 end
			end
		end
	end
	return n, worth, fav
end
if getgenv().__s2Running then log("busy") return end
getgenv().__s2Running = true
task.spawn(function()
	if api and api.MoneyFarm and api.MoneyFarm.running then
		api.StopMoneyFarm("probe2")
		task.wait(1.0)
	end
	local n0, w0, f0 = fishStats()
	local c0 = getCoins()
	local okP, p0 = pcall(function() return ev.PreviewSellAll:InvokeServer() end)
	log(string.format("before: coins=%d fish=%d worth=%d fav=%d preview=%s", c0, n0, w0, f0, tostring(p0)))
	local okS, res = pcall(function() return ev.SellAll:InvokeServer() end)
	task.wait(1.0)
	local n1, w1, f1 = fishStats()
	local c1 = getCoins()
	local okP1, p1 = pcall(function() return ev.PreviewSellAll:InvokeServer() end)
	log(string.format("after SellAll ok=%s res=%s: coins %d->%d (+%d) fish %d->%d worth %d->%d fav %d preview %s", tostring(okS), tostring(res), c0, c1, c1 - c0, n0, n1, w0, w1, f1, tostring(p1)))
	-- totem equip test
	local function findTool(name)
		for _, c in ipairs({ LP:FindFirstChild("Backpack"), LP.Character }) do
			if c then for _, t in ipairs(c:GetChildren()) do if t:IsA("Tool") and t.Name == name then return t end end end
		end
		return nil
	end
	local tool = findTool("Northstar Borealis Totem")
	log("totem tool:", tostring(tool))
	if tool then
		local link = tool:FindFirstChild("link")
		log("tool.link:", link and link.ClassName, link and tostring(link.Value))
		local char = LP.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		log("char tools before:", (function() local t = {} for _, c in ipairs(char:GetChildren()) do if c:IsA("Tool") then t[#t + 1] = c.Name end end return table.concat(t, ",") end)())
		pcall(function() hum:UnequipTools() end)
		task.wait(0.4)
		log("after unequip char tools:", (function() local t = {} for _, c in ipairs(char:GetChildren()) do if c:IsA("Tool") then t[#t + 1] = c.Name end end return table.concat(t, ",") end)(), "tool parent:", tostring(tool.Parent and tool.Parent.Name))
		local okE, errE = pcall(function() hum:EquipTool(tool) end)
		log("EquipTool ok=", okE, tostring(errE))
		for i = 1, 6 do
			task.wait(0.25)
			log(string.format("  +%dms tool.Parent=%s", i * 250, tostring(tool.Parent and tool.Parent.Name)))
		end
		log("tool.Parent final:", tostring(tool.Parent and tool:GetFullName()))
		local okA = pcall(function() tool:Activate() end)
		task.wait(0.8)
		log("after Activate: tool.Parent=", tostring(tool.Parent and tool.Parent.Name), "exists=", tostring(tool.Parent ~= nil))
	end
	getgenv().__s2Running = nil
end)
