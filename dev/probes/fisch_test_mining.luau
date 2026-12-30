local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[mn]", table.concat(parts, " "))
end
local ws = workspace
local lp = game.Players.LocalPlayer
local rs = game.ReplicatedStorage
local cs = game:GetService("CollectionService")
local runService = game:GetService("RunService")
local char = lp.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
if not (char and hrp) then
	log("no character")
	return
end
local saved = hrp.CFrame
char:PivotTo(CFrame.new(Vector3.new(20125, 214, 5449)))
task.wait(2.0)
local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
local ice = north and north:FindFirstChild("Ice")
local ore = ice and ice:FindFirstChild("Blue Energy Crystal")
log("ore model:", tostring(ore), ore and ("attrs Health=" .. tostring(ore:GetAttribute("Health"))) or "")
local hitbox
if ore then
	for _, d in ipairs(ore:GetDescendants()) do
		for _, tag in ipairs(cs:GetTags(d)) do
			if tag == "OreHitBox" then
				hitbox = d
			end
		end
	end
	local names = {}
	for _, d in ipairs(ore:GetDescendants()) do
		if #names < 25 then
			names[#names + 1] = d:GetFullName():sub(#ore:GetFullName() + 2) .. "[" .. d.ClassName .. "]"
		end
	end
	log("ore descendants:", table.concat(names, ", "))
end
log("hitbox:", tostring(hitbox), hitbox and tostring(hitbox.Position) or "")
-- listen to ore state updates
local updateOre = rs.packages.Net:FindFirstChild("RE/MiningService/UpdateOreState")
local conn
if updateOre then
	conn = updateOre.OnClientEvent:Connect(function(...)
		log("UpdateOreState:", ...)
	end)
end
-- equip pickaxe
local bp = lp:FindFirstChild("Backpack")
local pick = bp and bp:FindFirstChild("Pickaxe")
log("pickaxe in backpack:", tostring(pick))
local hum = char:FindFirstChildOfClass("Humanoid")
if pick and hum then
	local okE, errE = pcall(function()
		hum:EquipTool(pick)
	end)
	log("equip ok", okE, tostring(errE))
	task.wait(0.8)
	local equipped = char:FindFirstChild("Pickaxe")
	log("equipped:", tostring(equipped), "pick parent:", tostring(pick.Parent))
end
-- try VirtualInputManager
local okV, vim = pcall(function()
	return game:GetService("VirtualInputManager")
end)
log("VirtualInputManager:", okV, type(vim))
-- hook tool.Activated
local tool = char:FindFirstChild("Pickaxe")
if tool then
	tool.Activated:Connect(function()
		log("tool Activated fired locally")
	end)
end
-- aim at hitbox and click
if hitbox and tool then
	for i = 1, 10 do
		local cam = ws.CurrentCamera
		if cam then
			local target = hitbox.Position
			cam.CFrame = CFrame.lookAt(cam.CFrame.Position, target)
		end
		if okV and vim then
			pcall(function()
				vim:SendMouseButtonEvent(ws.CurrentCamera.ViewportSize.X / 2, ws.CurrentCamera.ViewportSize.Y / 2, 0, true, game, 1)
				vim:SendMouseButtonEvent(ws.CurrentCamera.ViewportSize.X / 2, ws.CurrentCamera.ViewportSize.Y / 2, 0, false, game, 1)
			end)
		end
		if i == 1 and tool.handle then
			pcall(function()
				firetouchinterest(tool.handle, hitbox, 0)
				firetouchinterest(tool.handle, hitbox, 1)
			end)
		end
		task.wait(0.35)
		local m = north and north:FindFirstChild("Ice") and north.Ice:FindFirstChild("Blue Energy Crystal")
		log("tick", i, "ore exists=" .. tostring(m ~= nil), "health=" .. tostring(m and m:GetAttribute("Health")), "promptEnabled=" .. tostring((function()
			local nfp = north:FindFirstChild("17ad4b44-a7d0-4359-a959-b5fb7b073304")
			local root = nfp and nfp:FindFirstChild("Root")
			local p = root and root:FindFirstChild("Prompt")
			return p and p.Enabled
		end)()))
	end
else
	log("skipping click loop (no hitbox or tool)")
end
if conn then conn:Disconnect() end
char:PivotTo(saved)
log("restored; done")
