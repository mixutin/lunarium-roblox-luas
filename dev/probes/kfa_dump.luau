local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer
local gameFolder = RS:WaitForChild("Shared"):WaitForChild("Game")
local controllers = LP:WaitForChild("PlayerScripts"):WaitForChild("Client"):WaitForChild("Controllers")
local wantShared = {
	"KnifeCatalog", "KnifeField", "KnifeThrow", "AutoThrowRules", "KnifeMultiplier", "ThrowPower", "ThrowLevels",
	"ThrowXp", "PowerThrow", "TripleThrow", "Bait", "CatchRoll", "TrainingCircle", "TreadmillIcons", "Shop",
	"Fusion", "Mutation", "PenArea", "AnimalScale", "ScaledRewards", "LuckTiers", "InstantHatch", "Packs",
	"FreeGift", "DailyRewards", "ExperienceEvents", "ThrowMeter", "ThrowStage", "KnifeIcons", "KnifePose",
}
local wantControllers = {
	"KnifeController", "AutoThrow", "FieldController", "TreadmillTapController", "TreadmillRewardController",
	"LeaveTreadmillController", "ProgressionController", "ThrowPowerPanel", "ThrowBarController", "ThrowHold",
	"ThrowViewController", "ShopController", "SellAnimalsPanel", "FusePodController", "FusionHudController",
	"HeldPetController", "PlacementController", "BaitShopController", "FishingController", "LuckyCastController",
	"HudController", "ToolbarController", "QuestsPanel", "DailyRewardsPanel", "DailyRewardController",
	"PlaytimeController", "PhoneLayout", "SettingsController", "CatchController", "CatchToast",
	"TrainingBoostController", "TrainingCircleController", "UnlockNotice", "AreaUnlockNotice", "RangeBarController",
	"BoostHudController", "TutorialController", "HatchNowController", "EggStandController", "ShopTypesController",
	"LevelDisplay", "XpDisplay",
}
local log = {}
local function dump(obj, label)
	local ok, code = pcall(getscriptbytecode, obj)
	if not ok or type(code) ~= "string" then
		log[#log + 1] = label .. "\tFAIL\t" .. tostring(code)
		return
	end
	local okB, b64 = pcall(function() return base64.encode(code) end)
	if not okB then
		log[#log + 1] = label .. "\tB64FAIL\t" .. tostring(b64)
		return
	end
	local okW, errW = pcall(writefile, "kfa_" .. label .. ".b64", b64)
	log[#log + 1] = label .. "\t" .. #code .. "\t" .. tostring(okW) .. "\t" .. tostring(errW or "")
end
for _, name in ipairs(wantShared) do
	local m = gameFolder:FindFirstChild(name)
	if m then dump(m, "S_" .. name) else log[#log + 1] = "S_" .. name .. "\tMISSING" end
end
for _, name in ipairs(wantControllers) do
	local m = controllers:FindFirstChild(name)
	if m then dump(m, "C_" .. name) else log[#log + 1] = "C_" .. name .. "\tMISSING" end
end
writefile("kfa_dump_log.txt", table.concat(log, "\n"))
print("[dump] done lines=", #log)
