local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf11]", table.concat(parts, " "))
end
local LP = game:GetService("Players").LocalPlayer
local RS = game:GetService("ReplicatedStorage")
if getgenv().__kf11Running then log("busy") return end
getgenv().__kf11Running = true
task.spawn(function()
	local data = require(RS.Shared.Game.Data).client
	local okS, snap = pcall(data)
	log("data.client() callable ok=", okS, "type=", type(snap))
	if okS and type(snap) == "table" then
		local keys = {}
		for k, v in pairs(snap) do
			keys[#keys + 1] = tostring(k) .. "=" .. (type(v) == "table" and ("{" .. #v .. "}") or tostring(v):sub(1, 30))
		end
		table.sort(keys)
		log("snap keys: " .. table.concat(keys, ", "):sub(1, 900))
	end
	log("before: coins=", tostring(data.coins()), "ThrowXp=", tostring(LP:GetAttribute("ThrowXp")), "ThrowLevel=", tostring(LP:GetAttribute("ThrowLevel")), "TreadmillLevel=", tostring(LP:GetAttribute("TreadmillLevel")))
	local char = LP.Character
	if not char then log("no char") getgenv().__kf11Running = nil return end
	char:PivotTo(CFrame.new(-33, 5.2, -79))
	task.wait(1.5)
	log("after tp: pos=", string.format("%.1f,%.1f,%.1f", char:GetPivot().Position.X, char:GetPivot().Position.Y, char:GetPivot().Position.Z), "OnTreadmill=", tostring(LP:GetAttribute("OnTreadmill")), "HopAt=", tostring(LP:GetAttribute("TreadmillHopAt")))
	-- dump treadmill-related attrs now
	local attrs = {}
	for k, v in pairs(LP:GetAttributes()) do
		local ks = tostring(k)
		if ks:lower():find("tread") or ks:lower():find("tap") or ks:lower():find("throw") or ks:lower():find("boost") then
			attrs[#attrs + 1] = ks .. "=" .. tostring(v):sub(1, 30)
		end
	end
	table.sort(attrs)
	log("attrs: " .. table.concat(attrs, ", "))
	local rem = RS:FindFirstChild("Remotes")
	local tap = rem:FindFirstChild("TreadmillTap")
	local exit = rem:FindFirstChild("ExitTreadmill")
	for i = 1, 3 do
		local offer = LP:GetAttribute("TreadmillTapOffer")
		local endsAt = LP:GetAttribute("TreadmillTapOfferEndsAt")
		log(string.format("t=%d offer=%s endsAt=%s now=%.1f coins=%s xp=%s", i * 2, tostring(offer), tostring(endsAt), workspace:GetServerTimeNow(), tostring(data.coins()), tostring(LP:GetAttribute("ThrowXp"))))
		if type(offer) == "number" and tap then
			pcall(function() tap:FireServer(offer) end)
			log("fired TreadmillTap", offer)
		end
		task.wait(2)
	end
	log("after wait: coins=", tostring(data.coins()), "ThrowXp=", tostring(LP:GetAttribute("ThrowXp")), "ThrowLevel=", tostring(LP:GetAttribute("ThrowLevel")), "OnTreadmill=", tostring(LP:GetAttribute("OnTreadmill")))
	if exit and LP:GetAttribute("OnTreadmill") == true then
		pcall(function() exit:FireServer() end)
		log("fired ExitTreadmill")
		task.wait(1.2)
		log("after exit: OnTreadmill=", tostring(LP:GetAttribute("OnTreadmill")), "pos=", string.format("%.1f,%.1f,%.1f", char:GetPivot().Position.X, char:GetPivot().Position.Y, char:GetPivot().Position.Z))
	end
	getgenv().__kf11Running = nil
end)
