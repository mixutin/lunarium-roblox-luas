local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgk]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local api = getgenv().LunariumSpace
if not api then log("no api") return end
if getgenv().__fgkRunning then log("busy") return end
getgenv().__fgkRunning = true
task.spawn(function()
	local char = LP.Character
	if not char then log("no char") getgenv().__fgkRunning = nil return end
	local spot = Vector3.new(5565, 128.5, -195)
	local dir = (spot - Vector3.new(5927, 128.5, 311))
	dir = Vector3.new(dir.X, 0, dir.Z).Unit
	char:PivotTo(CFrame.lookAt(spot, spot + dir))
	task.wait(1.5)
	-- face outward again in case physics moved us
	char = LP.Character
	if char then
		local p = char:GetPivot().Position
		char:PivotTo(CFrame.lookAt(Vector3.new(p.X, p.Y + 0.5, p.Z), Vector3.new(p.X, p.Y + 0.5, p.Z) + dir))
	end
	log("starting auto fish at S1")
	pcall(function() api.StartFish() end)
	local t0 = os.clock()
	local function invCounts()
		local RS = game:GetService("ReplicatedStorage")
		local ok, dc = pcall(function() return require(RS.client.legacyControllers.DataController) end)
		local inv = ok and dc and dc.InventoryReplicator and dc.InventoryReplicator.Data and dc.InventoryReplicator.Data.Inventory or {}
		local c = { fang = 0, spine = 0, lunar = 0, total = 0 }
		for k, v in pairs(inv) do
			if type(v) == "table" and type(v.name) == "string" then
				c.total += 1
				if v.name == "Meg's Fang" then c.fang += 1
				elseif v.name == "Meg's Spine" then c.spine += 1
				elseif v.name == "Lunar Thread" then c.lunar += 1 end
			end
		end
		return c
	end
	while os.clock() - t0 < 28 do
		task.wait(7)
		local c = invCounts()
		log(string.format("t=%.0fs fang=%d spine=%d lunar=%d inv=%d fishState=%s", os.clock() - t0, c.fang, c.spine, c.lunar, c.total, tostring(api.State and api.State.running)))
	end
	pcall(function() api.StopFish() end)
	local c = invCounts()
	log(string.format("stopped fang=%d spine=%d lunar=%d inv=%d", c.fang, c.spine, c.lunar, c.total))
	getgenv().__fgkRunning = nil
end)
