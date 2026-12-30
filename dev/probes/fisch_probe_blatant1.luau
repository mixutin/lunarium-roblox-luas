local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fbl1]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local lp = game.Players.LocalPlayer
local char = lp.Character
local tool = char and char:FindFirstChildOfClass("Tool")
if not tool then
	log("no tool")
	return
end
local values = tool:FindFirstChild("values")
local state = values and values:FindFirstChild("state")
log("tool", tool.Name, "state", state and state.Value)

local okDC, DC = pcall(require, rs.client.legacyControllers.DataController)
local data = okDC and DC.PlayerDataReplicator and DC.PlayerDataReplicator.Data
local function snapshot()
	if not data then return "no data" end
	local function summarize(t)
		if type(t) ~= "table" then return tostring(t) end
		local n = 0
		local extra = {}
		for k, v in pairs(t) do
			n += 1
			if type(v) == "number" or type(v) == "string" then
				extra[#extra + 1] = tostring(k) .. "=" .. tostring(v)
			end
		end
		return "n=" .. n .. " " .. table.concat(extra, ",")
	end
	return "LifetimeCatches{" .. summarize(data.LifetimeCatches) .. "} NewStats{" .. summarize(data.NewStats) .. "}"
end
log("before", snapshot())

-- wrap Reel/Start OnClientInvoke
local rf = rs.packages.Net:FindFirstChild("RF/Reel/Start")
local origInvoke = rf.OnClientInvoke
log("origInvoke", type(origInvoke))
local lastPayload = nil
rf.OnClientInvoke = function(...)
	local args = { ... }
	local first = args[1]
	if type(first) == "table" then
		local keys = {}
		for k, v in pairs(first) do
			if type(v) == "table" then
				keys[#keys + 1] = tostring(k) .. ":table"
			elseif type(v) == "Vector3" or type(v) == "CFrame" then
				keys[#keys + 1] = tostring(k) .. ":" .. tostring(v)
			else
				keys[#keys + 1] = tostring(k) .. "=" .. tostring(v)
			end
		end
		table.sort(keys)
		log("Reel/Start payload", table.concat(keys, ", "))
		if type(first.fish) == "table" then
			local fk = {}
			for k, v in pairs(first.fish) do
				if type(v) ~= "table" then fk[#fk + 1] = tostring(k) .. "=" .. tostring(v) end
			end
			log("fish", table.concat(fk, ", "))
		end
		if type(first.stats) == "table" then
			local sk = {}
			for k, v in pairs(first.stats) do
				if type(v) ~= "table" then sk[#sk + 1] = tostring(k) .. "=" .. tostring(v) end
			end
			table.sort(sk)
			log("stats", table.concat(sk, ", "))
		end
		lastPayload = first
	else
		log("Reel/Start payload type", type(first))
	end
	local ok, err = pcall(origInvoke, table.unpack(args, 1, select("#", ...)))
	if not ok then
		log("origInvoke error", tostring(err))
	end
	return true
end

local ReelController = require(rs.client.legacyControllers.ReelController)
local created = false
ReelController.OnReelCreated:Connect(function(reel)
	created = true
	local fishName = reel.fish and reel.fish.Name
	log(string.format("OnReelCreated fish=%s progress=%s active=%s ready=%s barPos=%s barSize=%s fishPos=%s eff=%s",
		tostring(fishName), tostring(reel.progress), tostring(reel.active), tostring(reel.ready),
		tostring(reel.barPosition), tostring(reel.barSize), tostring(reel.fishPosition), tostring(reel.progressefficiency)))
	task.delay(0.2, function()
		if ReelController.ActiveReel == reel and reel.active then
			log("calling EndMinigame(true) t=" .. string.format("%.2f", os.clock() - t0))
			local ok, err = pcall(function()
				reel:EndMinigame(true)
			end)
			log("EndMinigame ok", tostring(ok), tostring(err))
		else
			log("reel not active at 0.2s; active=" .. tostring(reel.active))
		end
	end)
end)

local castRF = rs.packages.Net:FindFirstChild("RF/FishingRod/Cast")
local t0 = os.clock()
local lastState = state and state.Value
local ok, res = pcall(function()
	return castRF:InvokeServer(95, true)
end)
log("cast", tostring(ok), tostring(res), "t=" .. string.format("%.2f", os.clock() - t0))

local start = os.clock()
local lastLog = ""
while os.clock() - start < 35 do
	if state and state.Value ~= lastState then
		lastState = state.Value
		log(string.format("t=%.2f state=%s", os.clock() - start, tostring(lastState)))
	end
	local s = string.format("t=%.1f", os.clock() - start)
	if s ~= lastLog and math.floor((os.clock() - start) * 10) % 50 == 0 then
		lastLog = s
	end
	if lastState == 3 and created and os.clock() - start > 3 then
		break
	end
	task.wait(0.03)
end
task.wait(1.0)
log("after", snapshot())
log("final state", state and state.Value, "created", created, "activeReel", ReelController.ActiveReel ~= nil)
