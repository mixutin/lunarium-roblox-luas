local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fbl3]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local lp = game.Players.LocalPlayer
local char = lp.Character
local hum = char and char:FindFirstChildOfClass("Humanoid")

local function findRod()
	local tool = char:FindFirstChildOfClass("Tool")
	if tool and tool:FindFirstChild("values") then
		return tool
	end
	for _, c in ipairs(lp.Backpack:GetChildren()) do
		if c:IsA("Tool") and c:FindFirstChild("values") then
			return c
		end
	end
	return nil
end
local rod = findRod()
if rod and rod.Parent ~= char then
	hum:EquipTool(rod)
	task.wait(1.0)
end
local tool = char:FindFirstChildOfClass("Tool")
if not tool then
	log("no tool")
	return
end
local values = tool:FindFirstChild("values")
local state = values:FindFirstChild("state")
log("tool", tool.Name, "state", state.Value)

local okDC, DC = pcall(require, rs.client.legacyControllers.DataController)
local data = okDC and DC.PlayerDataReplicator and DC.PlayerDataReplicator.Data
local inv = okDC and DC.InventoryReplicator
local function flat(t, prefix, out)
	if type(t) ~= "table" then
		out[#out + 1] = prefix .. "=" .. tostring(t)
		return
	end
	for k, v in pairs(t) do
		if type(v) == "table" then
			flat(v, prefix .. "." .. tostring(k), out)
		else
			out[#out + 1] = prefix .. "." .. tostring(k) .. "=" .. tostring(v)
		end
	end
end
local function snap()
	local out = {}
	if data then
		flat(data.NewStats, "NS", out)
		flat(data.LifetimeCatches, "LC", out)
	end
	if inv and inv.Data then
		flat(inv.Data, "INV", out)
	end
	table.sort(out)
	return table.concat(out, "|")
end
local before = snap()
log("snap len", #before)

local ReelController = require(rs.client.legacyControllers.ReelController)
local created = false
local t0 = os.clock()
ReelController.OnReelCreated:Connect(function(reel)
	created = true
	local fishName = reel.fish and reel.fish.Name
	log(string.format("OnReelCreated fish=%s progress=%s active=%s ready=%s barPos=%s barSize=%s fishPos=%s eff=%s rod=%s",
		tostring(fishName), tostring(reel.progress), tostring(reel.active), tostring(reel.ready),
		tostring(reel.barPosition), tostring(reel.barSize), tostring(reel.fishPosition), tostring(reel.progressefficiency), tostring(reel.rodName)))
	local passiveNames = {}
	for _, p in ipairs(reel.ActivePassives or {}) do
		passiveNames[#passiveNames + 1] = tostring(p.Name or p)
	end
	log("passives", table.concat(passiveNames, ", "))
	task.delay(0.3, function()
		if ReelController.ActiveReel == reel and reel.active then
			log("calling EndMinigame(true) t=" .. string.format("%.2f", os.clock() - t0))
			local ok, err = pcall(function()
				reel:EndMinigame(true)
			end)
			log("EndMinigame ok", tostring(ok), tostring(err))
		else
			log("reel not active at 0.3s; active=" .. tostring(reel.active) .. " same=" .. tostring(ReelController.ActiveReel == reel))
		end
	end)
end)

local castRF = rs.packages.Net:FindFirstChild("RF/FishingRod/Cast")
local lastState = state.Value
local ok, res = pcall(function()
	return castRF:InvokeServer(95, true)
end)
log("cast", tostring(ok), tostring(res), "t=" .. string.format("%.2f", os.clock() - t0))

local start = os.clock()
local caughtAt = nil
while os.clock() - start < 40 do
	if state.Value ~= lastState then
		lastState = state.Value
		log(string.format("t=%.2f state=%s", os.clock() - start, tostring(lastState)))
		if lastState == 9 and not caughtAt then
			caughtAt = os.clock()
		end
	end
	if caughtAt and os.clock() - caughtAt > 2.5 then
		break
	end
	task.wait(0.03)
end
task.wait(0.8)
local after = snap()
log("snap changed", before ~= after)
if before ~= after then
	local function splitSet(s)
		local set = {}
		for part in string.gmatch(s, "[^|]+") do
			local k, v = part:match("^([^=]+)=(.*)$")
			if k then set[k] = v end
		end
		return set
	end
	local b, a = splitSet(before), splitSet(after)
	local n = 0
	for k, v in pairs(a) do
		if b[k] ~= v then
			log("diff", k, tostring(b[k]), "->", tostring(v))
			n += 1
			if n > 30 then break end
		end
	end
	for k, v in pairs(b) do
		if a[k] == nil then log("diff removed", k, tostring(v)) end
	end
end
log("final state", state.Value, "created", created, "activeReel", ReelController.ActiveReel ~= nil)
