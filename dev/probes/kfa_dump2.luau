local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local controllers = LP:WaitForChild("PlayerScripts"):WaitForChild("Client"):WaitForChild("Controllers")
local want = {
	"TreadmillHop", "TreadmillPreloader", "KnifeStage", "KnifeArcAim", "KnifeZoom", "KnifeHands", "FieldBodies",
	"ThrowBar", "HudVisibility", "PanelCover", "EventHold", "MomentFilms", "LuckShow", "EggBuyShow", "ThrowCut",
	"ThrowHideController", "PenMarkerController", "PenSlotOffer", "PenGlow", "TapBoostClock", "HeldHeroEgg",
	"MemoryGuardController", "GiftEgg", "AnimalSideMenu", "TradeController", "PhoneNotifyController", "SecretAgentController",
	"OfflineLineController", "WelcomeBackController", "GiftHallHud", "FreeGiftController", "DailyRewardController",
}
local gameFolder = RS:WaitForChild("Shared"):WaitForChild("Game")
local wantShared = { "PenSlots", "ThrowMeter", "LuckCards", "TapBoostClock", "SeaZones", "AnimalClips", "PenArea", "TapBoost" }
local log = {}
local function dump(obj, label)
	local ok, code = pcall(getscriptbytecode, obj)
	if not ok or type(code) ~= "string" then
		log[#log + 1] = label .. "\tFAIL\t" .. tostring(code)
		return
	end
	local b64 = base64.encode(code)
	local okW, errW = pcall(writefile, "kfa_" .. label .. ".b64", b64)
	log[#log + 1] = label .. "\t" .. #code .. "\t" .. tostring(okW) .. "\t" .. tostring(errW or "")
end
for _, name in ipairs(want) do
	local m = controllers:FindFirstChild(name)
	if m then dump(m, "C_" .. name) else log[#log + 1] = "C_" .. name .. "\tMISSING" end
end
for _, name in ipairs(wantShared) do
	local m = gameFolder:FindFirstChild(name)
	if m then dump(m, "S_" .. name) else log[#log + 1] = "S_" .. name .. "\tMISSING" end
end
writefile("kfa_dump2_log.txt", table.concat(log, "\n"))
print("[dump2] done lines=", #log)
