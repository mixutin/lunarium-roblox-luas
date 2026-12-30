local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[nkt]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
if getgenv().__nktRunning then log("busy") return end
getgenv().__nktRunning = true
task.spawn(function()
	local okM, mod = pcall(function() return require(RS.client.legacyControllers.Items.Nukes.NukeController) end)
	if not (okM and type(mod) == "table") then log("no module") getgenv().__nktRunning = nil return end
	local handler = mod.StartMinigame and mod.StartMinigame._handlerListHead and mod.StartMinigame._handlerListHead._fn
	if type(handler) ~= "function" then log("no handler") getgenv().__nktRunning = nil return end
	local pg = LP:FindFirstChild("PlayerGui")
	local ng = pg:FindFirstChild("NukeMinigame")
	if not ng then log("no NukeMinigame gui") getgenv().__nktRunning = nil return end
	local center = ng:FindFirstChild("Center")
	local marker = center and center:FindFirstChild("Marker")
	local pointer = marker and marker:FindFirstChild("Pointer")
	local left = center and center:FindFirstChild("Left")
	local right = center and center:FindFirstChild("Right")
	local second = center and center:FindFirstChild("SecondTimer")
	if not (pointer and left and right and second) then log("missing gui parts") getgenv().__nktRunning = nil return end
	local fakeInput = { UserInputType = Enum.UserInputType.MouseButton1 }
	local function pressButton(btn)
		local used = false
		if type(getconnections) == "function" then
			local okC, conns = pcall(getconnections, btn.Activated)
			if okC and type(conns) == "table" then
				for _, c in ipairs(conns) do
					local fn = c.Function or c.func
					if type(fn) == "function" then
						local okF = pcall(fn, fakeInput)
						if okF then used = true end
						break
					end
				end
			end
		end
		if not used and type(firesignal) == "function" then
			pcall(firesignal, btn.Activated, fakeInput)
			used = true
		end
		return used
	end
	log("starting local minigame test; cam before=", tostring(workspace.CurrentCamera.CameraType))
	local okStart, errStart = pcall(handler)
	log("handler call ok=", okStart, tostring(errStart))
	local t0 = os.clock()
	local started = false
	local presses = 0
	local maxAbs = 0
	local failSeen = false
	local lastLog = 0
	local lastRot = 0
	while os.clock() - t0 < 13 do
		if ng.Enabled then
			started = true
			local rot = tonumber(pointer.Rotation) or 0
			if math.abs(rot) > maxAbs then maxAbs = math.abs(rot) end
			if rot >= 89 or rot <= -89 then failSeen = true end
			if rot > 12 then
				if pressButton(left) then presses += 1 end
			elseif rot < -12 then
				if pressButton(right) then presses += 1 end
			end
			if os.clock() - lastLog > 0.8 then
				lastLog = os.clock()
				log(string.format("t=%.1f rot=%.1f sec=%s presses=%d enabled=%s", os.clock() - t0, rot, tostring(second.Text), presses, tostring(ng.Enabled)))
			end
		elseif started then
			break
		end
		task.wait(0)
	end
	log(string.format("done started=%s enabled=%s presses=%d maxAbs=%.1f failSeen=%s secVisible=%s elapsed=%.1f cam=%s", tostring(started), tostring(ng.Enabled), presses, maxAbs, tostring(failSeen), tostring(second.Visible), os.clock() - t0, tostring(workspace.CurrentCamera.CameraType)))
	task.wait(0.5)
	log("after wait enabled=", tostring(ng.Enabled), "cam=", tostring(workspace.CurrentCamera.CameraType), "rot=", tostring(pointer.Rotation))
	getgenv().__nktRunning = nil
end)
