-- volt_dump_scripts.luau
-- Dumps client-visible scripts from the running Roblox game to base64 files in
-- the Volt workspace folder using getscriptbytecode + writefile.
--
-- Usage: edit the two lists below, then: volt run --client <id> volt_dump_scripts.luau
-- Output: <Volt workspace>/kfa_<label>.b64  (decode with batch_decompile.py)
--
-- Only inspect games/scripts you are authorised to analyse. Use the results for
-- learning and interoperability; do not redistribute game source code.

local RS = game:GetService("ReplicatedStorage")
local LP = game:GetService("Players").LocalPlayer

-- ModuleScript names under ReplicatedStorage.Shared.Game (configs, data, helpers)
local WANT_SHARED = {
	"ContentConfig", "Data", "Shop", "KnifeCatalog", "KnifeField", "KnifeThrow", "KnifeMultiplier",
	"AutoThrowRules", "ThrowPower", "ThrowLevels", "ThrowXp", "PowerThrow", "TripleThrow", "Bait",
	"CatchRoll", "TrainingCircle", "Fusion", "Mutation", "PenArea", "AnimalScale", "ScaledRewards",
	"LuckTiers", "InstantHatch", "PlaytimeGifts", "DailyRewards", "FormatNumber",
}

-- ModuleScript names under PlayerScripts.Client.Controllers (client UI/logic)
local WANT_CONTROLLERS = {
	"KnifeController", "AutoThrow", "FieldController", "KnifeStage", "KnifeArcAim", "KnifeZoom",
	"TreadmillTapController", "TreadmillRewardController", "TreadmillHop", "LeaveTreadmillController",
	"ProgressionController", "ThrowPowerPanel", "ThrowBarController", "ThrowViewController", "ShopController",
	"SellAnimalsPanel", "FusePodController", "FusionHudController", "HeldPetController", "PlacementController",
	"BaitShopController", "FishingController", "LuckyCastController", "HudController", "ToolbarController",
	"QuestsPanel", "DailyRewardsPanel", "DailyRewardController", "PlaytimeController", "PhoneLayout",
	"SettingsController", "TrainingBoostController", "TrainingCircleController", "EggStandController",
	"HatchNowController", "FreeGiftController", "UnlockNotice", "CatchToast", "CatchController",
}

local function dumpScript(obj, label, log)
	if not obj then
		log[#log + 1] = label .. "\tMISSING"
		return
	end
	local ok, code = pcall(getscriptbytecode, obj)
	if not ok or type(code) ~= "string" then
		log[#log + 1] = label .. "\tFAIL\t" .. tostring(code)
		return
	end
	local okB, b64 = pcall(function()
		return base64.encode(code)
	end)
	if not okB then
		log[#log + 1] = label .. "\tB64FAIL\t" .. tostring(b64)
		return
	end
	local okW, errW = pcall(writefile, "kfa_" .. label .. ".b64", b64)
	log[#log + 1] = label .. "\t" .. #code .. "\t" .. tostring(okW) .. "\t" .. tostring(errW or "")
end

local log = {}
local shared = RS:FindFirstChild("Shared")
local gameFolder = shared and shared:FindFirstChild("Game")
if gameFolder then
	for _, name in ipairs(WANT_SHARED) do
		dumpScript(gameFolder:FindFirstChild(name), "S_" .. name, log)
	end
end

local ps = LP:FindFirstChild("PlayerScripts")
local client = ps and ps:FindFirstChild("Client")
local controllers = client and client:FindFirstChild("Controllers")
if controllers then
	for _, name in ipairs(WANT_CONTROLLERS) do
		dumpScript(controllers:FindFirstChild(name), "C_" .. name, log)
	end
end

local okW, errW = pcall(writefile, "kfa_dump_log.txt", table.concat(log, "\n"))
print("[dumper] dumped", #log, "scripts; log saved=", tostring(okW), tostring(errW or ""))
