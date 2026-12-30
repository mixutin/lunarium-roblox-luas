local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kfs]", table.concat(parts, " "))
end
local api = getgenv().LunariumSpace
if not api then log("no api") return end
local LP = game:GetService("Players").LocalPlayer
local function posStr()
	local char = LP.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	return hrp and string.format("%.1f,%.1f,%.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "nil"
end
log("version=", api.Version, "tab=", tostring(api.Window and api.Window.CurrentTab))
local ui = api.Window and api.Window.UIElements
local topTabs = ui and ui.Main.Main:FindFirstChild("TopTabs")
log("TopTabs=", tostring(topTabs ~= nil), topTabs and ("canvas=" .. tostring(topTabs.AbsoluteCanvasSize.X) .. " win=" .. tostring(topTabs.AbsoluteWindowSize.X)) or "")
log("LP: ThrowLevel=", tostring(LP:GetAttribute("ThrowLevel")), "ThrowXp=", tostring(LP:GetAttribute("ThrowXp")), "TreadmillLevel=", tostring(LP:GetAttribute("TreadmillLevel")), "EquippedBait=", tostring(LP:GetAttribute("EquippedBait")), "Pets=", tostring(LP:GetAttribute("EquippedPetCount")) .. "/" .. tostring(LP:GetAttribute("PetCapacity")), "BackpackFull=", tostring(LP:GetAttribute("BackpackFull")))
log("cfg: autoBuyKnives=", tostring(api.Config.autoBuyKnives), "autoUpgrades=", tostring(api.Config.autoUpgrades), "autoEquipBest=", tostring(api.Config.autoEquipBest), "autoSkipFilms=", tostring(api.Config.autoSkipFilms), "autoClaimPlaytime=", tostring(api.Config.autoClaimPlaytime))
local snap = require(game:GetService("ReplicatedStorage").Shared.Game.Data).client()
log("snap: coins=", tostring(snap.coins), "skipFilms=", tostring(snap.settings and snap.settings.skipFilms), "autoSell=", (function() local t = {} for k, v in pairs(snap.settings and snap.settings.autoSell or {}) do t[#t + 1] = tostring(k) .. "=" .. tostring(v) end return table.concat(t, ",") end)())
if getgenv().__kfsRunning then log("busy") return end
getgenv().__kfsRunning = true
task.spawn(function()
	log("starting Auto Farm; pos=", posStr())
	api.StartFarm()
	task.wait(2.0)
	log("t=2 farm.running=", tostring(api.Farm.running), "status=", tostring(api.Farm.status), "detail=", tostring(api.Farm.detail), "pos=", posStr())
	for i = 1, 4 do
		task.wait(4)
		log(string.format("t=%d pos=%s catches=%d attempts=%d waiting=%s status=%s detail=%s", 2 + i * 4, posStr(), api.FarmStats.catches, api.FarmStats.attempts, tostring(api.Farm.waiting), tostring(api.Farm.status), tostring(api.Farm.detail)))
	end
	api.StopFarm()
	task.wait(1.0)
	log(string.format("after stop: running=%s catches=%d attempts=%d toggle=%s pos=%s", tostring(api.Farm.running), api.FarmStats.catches, api.FarmStats.attempts, tostring(api.Elements.farmEnabled and api.Elements.farmEnabled.el.Value), posStr()))
	getgenv().__kfsRunning = nil
end)
