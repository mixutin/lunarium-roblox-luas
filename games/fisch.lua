local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Workspace = workspace
local LocalPlayer = Players.LocalPlayer
local genv = (type(getgenv) == "function" and getgenv()) or _G





local SCRIPT_NAME = "lunarium.space"
local SCRIPT_KEY = "LunariumSpace"
local OLD_SCRIPT_KEY = "GrandpaCrabESP"
local WINDUI_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main/windui/main.lua"
local CONFIG_NAME = "default"

local TARGET_NAME = "Grandpa Horseshoe Crab"
local REGULAR_NAME = "Horseshoe Crab"
local RARITY_FALLBACK = "Secret"
local HITBOX_TAG = "RoamingFishHitbox"

local COLOR_PRESETS = {
	{ name = "Gold", color = Color3.fromRGB(255, 200, 50) },
	{ name = "Lunarium", color = Color3.fromRGB(79, 156, 255) },
	{ name = "Crimson", color = Color3.fromRGB(255, 70, 80) },
	{ name = "Cyan", color = Color3.fromRGB(0, 230, 255) },
	{ name = "Magenta", color = Color3.fromRGB(255, 90, 220) },
	{ name = "Lime", color = Color3.fromRGB(110, 255, 110) },
	{ name = "White", color = Color3.fromRGB(255, 255, 255) },
}
local COLOR_BY_NAME = {}
local COLOR_NAMES = {}
for _, preset in ipairs(COLOR_PRESETS) do
	COLOR_BY_NAME[preset.name] = preset.color
	COLOR_NAMES[#COLOR_NAMES + 1] = preset.name
end

local REGULAR_COLOR = Color3.fromRGB(200, 214, 230)
local RANGE_COLOR = Color3.fromRGB(90, 255, 130)

local DEFAULTS = {
	
	espEnabled = true,
	espBox = true,
	espFill = true,
	espName = true,
	espDistance = true,
	espTracer = true,
	espHighlight = true,
	espArrows = true,
	espColor = "Gold",
	espTextSize = 16,
	espRangeTint = true,
	espRangeAuto = true,
	espRangeDist = 120,
	espMaxDist = 2000,
	espNearestOnly = false,
	espIncludeRegular = false,
	espAlert = true,

	
	menuKey = "RightShift",

	
	autoEnabled = false,
	autoTargetRegular = false,
	autoTeleportMode = "Smooth",
	autoUseBestHarpoon = true,
	autoMaxDistance = 400,
	autoRestore = true,
	autoClickEnabled = true,
	autoHumanize = true,
	autoReactionMin = 0.10,
	autoReactionMax = 0.28,
	autoClickMin = 0.10,
	autoClickMax = 0.26,
	autoBetweenDelay = 0.6,
	autoFailCooldown = 8,

	
	fishEnabled = false,
	fishPreset = "Blatant (risky)",
	fishAutoEquip = true,
	fishCastPower = 95,
	fishCastDelay = 1.0,
	fishAutoShake = true,
	fishHumanize = true,

	
	hudEnabled = true,

	
	tpCheckUnlock = true,
	tpLocTarget = "Moosewood",
	tpNpcTarget = "RoRed (Roslit Bay)",

	
	leverEspEnabled = false,
	leverAutoEnabled = false,

	
	heavenAutoEnabled = false,
	heavenAutoBuy = true,

	
	moneyAutoSell = true,
	moneyUseTotems = true,
	moneyFarmDepths = false,
	moneyFarmLivingGarden = false,
	moneyFarmCastaway = false,

	
	apolloAutoEnabled = false,
	apolloAutoBuy = true,

	
	fangAutoEnabled = false,

	
	nukeAutoBalance = true,

	
	newYearsAutoTubes = false,
	newYearsAutoHandIn = true,

	
	newYearsNessieAuto = false,
	newYearsNessieTruffle = true,

	
	tryhardAutoEnabled = false,
	tryhardUseSpot = true,
	tryhardAutoEnchant = true,
	tryhardUseHuntTotem = true,
	tryhardFishForBurst = true,

	
	relicAutoEnabled = false,
	relicAutoBuy = true,
	relicUseTotem = true,
	relicMoneyWhileWaiting = true,
	relicStopAfter = 1,

	
	auroraAutoEnabled = false,
	auroraStopAfter = 3,
	auroraBuyKaito = true,
}

local cfg = {}
for key, value in pairs(DEFAULTS) do
	cfg[key] = value
end

local grandpaColor = COLOR_BY_NAME[cfg.espColor] or COLOR_PRESETS[1].color





local running = true
local Window = nil
local WindUI = nil
local api = {}

local elements = {}
local suppress = 0
local configLoading = false
local configObj = nil
local configInfo = nil
local overviewStatus, overviewStats, overviewDetected
local espTracked
local autoStatus, autoStats
local harpoonInfoEsp, harpoonInfoTab
local heroPara, controlsPara
local fishStatus, fishStatsLabel
local leverStatusPara
local tpStatusPara, tpPlayersPara, tpSection

local scheduleSave, saveConfigNow
local syncHarpoonRange, updateHarpoonUI
local refreshESP
local applyMenuKey
local startAutomation, stopAutomation
local reloadConfigFromDisk, resetConfigDefaults
local refreshStatusUI, refreshStatsUI, refreshDetectedUI
local startAutoFish, stopAutoFish
local startLeverAuto, stopLeverAuto, refreshLeverTargets
local teleportToPlayer, refreshPlayerList
local startHeavenAuto, stopHeavenAuto, refreshHeavenProgress
local heavenStatusPara
local startMoneyFarm, stopMoneyFarm
local moneyStatusPara, moneyStatsPara
local startApolloAuto, stopApolloAuto, refreshApolloProgress
local apolloStatusPara
local startFangAuto, stopFangAuto, refreshFangProgress, openFangCraftBench, fangTeleportToSpot
local fangStatusPara, fangMatsPara
local nukeStatusPara
local startNewYearsTubes, stopNewYearsTubes, refreshNewYearsStatus
local newYearsStatusPara, newYearsInfoPara
local hudSetMessage, createHUD, hudDestroy
local loader


local fish = {
	running = false,
	status = "Idle",
	detail = "Auto Fish is off",
	tone = "normal",
	phase = "IDLE",
	reel = nil,
	steerRod = nil,
	steerReel = nil,
	blatantArmedAt = nil,
	blatantDone = nil,
	shakeActive = false,
	shakePresses = 0,
	resultUntil = 0,
	rodWaitSince = nil,
	lastError = 0,
	frameConn = nil,
}
local fishStats = {
	caught = 0,
	lost = 0,
	perfect = 0,
	casts = 0,
	castsFailed = 0,
	shakes = 0,
	sessionStart = os.clock(),
	lastFish = nil,
	lastResult = nil,
}
local moneyFarm = {
	running = false,
	method = nil,
	methodName = nil,
	flag = nil,
	status = "Idle",
	detail = "Money Farm is off",
	tone = "normal",
	hudDetail = "",
	statsText = "Earned 0 C$  |  0 C$/hour  |  0 sales  |  0 catches  |  Session 0s",
	sessionStart = 0,
	earned = 0,
	lastSale = 0,
	lastSaleAt = 0,
	sales = 0,
	catchesStart = 0,
	catches = 0,
	soldCatchMark = 0,
	nextSellAt = 0,
	rateNow = 0,
	coinsNow = nil,
	prevPreset = nil,
	prevCastDelay = nil,
	prevAutoEquip = nil,
	selling = false,
	knownInv = {},
	samples = {},
	rateLabel = "...",
}
local apollo = {
	running = false,
	status = "Idle",
	detail = "Apollo automation is off",
	tone = "normal",
	progressText = "",
}
local fang = {
	running = false,
	status = "Idle",
	detail = "Forgotten Fang automation is off",
	tone = "normal",
	phase = "IDLE",
	sessionStart = 0,
	catchesStart = 0,
	coins = nil,
	counts = { fang = 0, spine = 0, lunar = 0 },
	owned = false,
	prevPreset = nil,
	prevCastDelay = nil,
	prevAutoEquip = nil,
	craftTries = 0,
	lastError = nil,
}
local nuke = {
	active = false,
	status = "Idle - waiting for a Nuke minigame",
	startedAt = 0,
	presses = 0,
	maxAbs = 0,
	failed = false,
	lastRot = 0,
	lastSeconds = nil,
}
local newYears = {
	running = false,
	status = "Idle - Auto Tube Hunt is off.",
	detail = "",
	tone = "normal",
	phase = "IDLE",
	found = 0,
	total = 6,
	handedIn = false,
	runToken = 0,
	startedAt = 0,
}
newYears.nessie = {
	running = false,
	status = "Idle - Auto Catch New Year Nessie is off.",
	detail = "",
	tone = "normal",
	phase = "IDLE",
	runToken = 0,
	startedAt = 0,
	sessionStart = 0,
	castsStart = 0,
	caughtStart = 0,
	caught = false,
	prevPreset = nil,
	prevCastDelay = nil,
	prevAutoEquip = nil,
	prevAutoShake = nil,
	prevBait = nil,
	baitChanged = false,
	fishLine = "",
}
local leverState = {
	running = false,
	status = "Idle",
	detail = "Levers idle",
	tone = "normal",
	total = 0,
	completed = 0,
	moved = false,
	savedCF = nil,
	pendingStop = false,
}
local leverEspState = { list = {}, refreshAt = 0, supported = nil }
local hud = {
	gui = nil,
	root = nil,
	main = nil,
	detail = nil,
	badge = nil,
	badgeBg = nil,
	shakePill = nil,
	shakeLabel = nil,
	stopBtn = nil,
}
local hudMessage = { text = nil, detail = nil, tone = "info", untilAt = 0 }
local tpState = { key = nil, buttons = {}, count = 0, lockedCount = 0, busy = false, lastRefresh = 0 }


tpState.npcData = {
	{ label = "..? (Moosewood)", x = 693, y = 168, z = 303 },
	{ label = "Abe (Trade Plaza)", x = 629, y = 80, z = 2092 },
	{ label = "Adam (Northstar Station)", x = -6707, y = 156, z = -18274 },
	{ label = "Aero (Skycrest)", x = 3216, y = 1673, z = 709 },
	{ label = "Aeronaut Vance (Skycrest)", x = 2909, y = 1638, z = 945 },
	{ label = "Agaric (Mushgrove Swamp;Personal Aquarium)", x = 2595, y = 130, z = -725 },
	{ label = "Alexandria (The Chapel)", x = 1350, y = -2580, z = 2460 },
	{ label = "Alfie (Roslit Hamlet)", x = -1515, y = 141, z = 765 },
	{ label = "Amanojaku Idol (Skycrest)", x = 3516, y = 1742, z = 841 },
	{ label = "Amora (Sweetheart Shores)", x = 20656, y = 142, z = -17823 },
	{ label = "Amulet (NPC) (The Sanctum)", x = 4338, y = -2704, z = -4665 },
	{ label = "Analyst Archaeologist (Ancient Isle)", x = 6085, y = 195, z = 277 },
	{ label = "Andy (Northstar Station)", x = -6678, y = 156, z = -18220 },
	{ label = "Angus McBait (Waveborne)", x = 236, y = 222, z = 461 },
	{ label = "Anna (Sweetheart Shores)", x = 20651, y = 144, z = -17590 },
	{ label = "Appraiser (Moosewood)", x = 445, y = 150, z = 210 },
	{ label = "Apprentice Agatha (Caustic Hallow)", x = -14735, y = 145, z = -10036 },
	{ label = "Apprentice Archaeologist (Ancient Isle)", x = 6087, y = 195, z = 283 },
	{ label = "Aquarium Guy (Trade Plaza)", x = 915, y = -1175, z = 912 },
	{ label = "Architect Brickshell (The Laboratory)", x = -1945, y = 225, z = -445 },
	{ label = "Arnold (Moosewood)", x = 320, y = 134, z = 264 },
	{ label = "Artisan Nix (Deep City)", x = 680, y = -2290, z = -11655 },
	{ label = "Ash (Scoria Reach)", x = -5132, y = 157, z = -1791 },
	{ label = "Ashe (Roslit Bay)", x = -1705, y = 150, z = 735 },
	{ label = "Asher (Enchanted Crevice)", x = 824, y = -756, z = -63 },
	{ label = "Aspicientis (The Depths)", x = 1215, y = -705, z = 1320 },
	{ label = "Astraeus (NPC) (Astraeus' Void)", x = -177, y = -1537, z = 6476 },
	{ label = "Astronomer Vega (The Laboratory)", x = -1878, y = 225, z = -414 },
	{ label = "Axel (Sunstone Island) (Sunstone Island)", x = -970, y = 202, z = -1066 },
	{ label = "Axel (Underground Music Venue) (Underground Music Venue)", x = 2027, y = -645, z = 2472 },
	{ label = "Bait Dealer (The Shady Bazaar)", x = -2940, y = -1030, z = 6054 },
	{ label = "Bald Elf (Toy Factory)", x = -8039, y = 191, z = -17843 },
	{ label = "Barrett (Moosewood)", x = 375, y = 135, z = 198 },
	{ label = "BasePart (Underground Music Venue)", x = 2040, y = -645, z = 2487 },
	{ label = "Bauble Bella (Northstar Village)", x = -7755, y = 170, z = -17686 },
	{ label = "Bazaar Guard (Moosewood)", x = 688, y = 138, z = 322 },
	{ label = "Beach Vendor (Sunstone Island)", x = -895, y = 134, z = -1111 },
	{ label = "Bella (Northstar Station)", x = -6827, y = 146, z = -18161 },
	{ label = "Bellona's Overseer (Bellona's Frenzy of War)", x = -8721, y = -2362, z = 788 },
	{ label = "Bellringer Boone (Caustic Hallow)", x = -15229, y = 172, z = -9667 },
	{ label = "Ben Elf (Northstar Station)", x = -6844, y = 142, z = -17993 },
	{ label = "Billie (Moosewood)", x = 407, y = 135, z = 248 },
	{ label = "Black Market Shopkeeper (The Shady Bazaar)", x = -3060, y = -1030, z = 6065 },
	{ label = "Blitzen Barry (Northstar Village)", x = -7899, y = 177, z = -17722 },
	{ label = "Bob (Moosewood)", x = 420, y = 145, z = 260 },
	{ label = "Boneyard Bernie (Sunstone Island)", x = -1016, y = 223, z = -967 },
	{ label = "Boone Tiller (Waveborne)", x = 390, y = 87, z = 764 },
	{ label = "Bounty Tracker (Deep City)", x = 486, y = -2255, z = -11790 },
	{ label = "Brainy Smurf (NPC) (Moosewood)", x = 300, y = 135, z = 346 },
	{ label = "Brandon (Moosewood)", x = 341, y = 130, z = 331 },
	{ label = "Brasshook Benji (Trade Plaza)", x = 557, y = 82, z = 1815 },
	{ label = "Brayden (Boreal Pines)", x = 21627, y = 140, z = 4483 },
	{ label = "Brett (Moosewood)", x = 413, y = 147, z = 261 },
	{ label = "Brianana (Crook's Hallow)", x = 284, y = 164, z = -11739 },
	{ label = "Brickford Masterson (Moosewood)", x = 412, y = 132, z = 365 },
	{ label = "Brindle Oakshade (Everturn Forest)", x = 2515, y = 130, z = -2520 },
	{ label = "Broomhilda (Caustic Hallow)", x = -14784, y = 146, z = -10021 },
	{ label = "Brother Gleem (The Cursed Shores)", x = -244, y = 84, z = 1946 },
	{ label = "Brother Kaede (Skycrest)", x = 2789, y = 1621, z = 826 },
	{ label = "Brother Murk (The Cursed Shores)", x = -432, y = 99, z = 2195 },
	{ label = "Brother Squib (The Cursed Shores)", x = -538, y = 100, z = 2082 },
	{ label = "Bubba (Netter's Haven)", x = -816, y = 90, z = 992 },
	{ label = "Bubble Mermaid (Grand Reef)", x = -3550, y = 130, z = 568 },
	{ label = "Buildaroo (Underground Music Venue)", x = 2024, y = -641, z = 2471 },
	{ label = "Builder Archaeologist (Ancient Isle)", x = 5550, y = 170, z = -315 },
	{ label = "Butler Bartholomew (Caustic Hallow)", x = -15028, y = 268, z = -9960 },
	{ label = "Cadet Shimmerfin (Ocean)", x = 240, y = 136, z = -11880 },
	{ label = "Caleb (Enchanted Crevice) (Enchanted Crevice)", x = 793, y = -756, z = -198 },
	{ label = "Caleb (Toxic Grove) (Toxic Grove)", x = -2760, y = -316, z = -2288 },
	{ label = "Caleia (The Arch)", x = 980, y = 130, z = -1235 },
	{ label = "Callie (Moosewood)", x = 394, y = 136, z = 324 },
	{ label = "Calming Shadow (Boreal Pines)", x = 22186, y = 217, z = 4379 },
	{ label = "Calvin (Moosewood)", x = 619, y = 164, z = 273 },
	{ label = "Calyra (Mermaid Cove)", x = -3822, y = -1280, z = 500 },
	{ label = "Cam (Roslit Bay)", x = -1702, y = 155, z = 402 },
	{ label = "Captain Ahab (Moosewood)", x = 441, y = 135, z = 358 },
	{ label = "Captain Bloodfin (Isle of New Beginnings)", x = -362, y = 131, z = -605 },
	{ label = "Captain Harvestbeard (Maple Meadow)", x = 528, y = 134, z = 3429 },
	{ label = "Captain Neptune (Grand Reef)", x = -3820, y = 135, z = 575 },
	{ label = "Carbon (The Bunker)", x = 1860, y = -320, z = -2400 },
	{ label = "CarbonMeister (Santa's Factory)", x = 17357, y = 147, z = -14700 },
	{ label = "Carl (Lost Jungle)", x = -2796, y = 163, z = 1905 },
	{ label = "Caroling Carla (Northstar Village)", x = -7624, y = 169, z = -17677 },
	{ label = "Carpenter Doma (Skycrest)", x = 3239, y = 1678, z = 987 },
	{ label = "Carrot Bany (Lushgrove)", x = 1302, y = 131, z = -994 },
	{ label = "Carver Caleb (Maple Meadow)", x = 468, y = 182, z = 3700 },
	{ label = "Castaway Kev (Isle of New Beginnings)", x = -347, y = 80, z = -478 },
	{ label = "Cathy (Northstar Station)", x = -6805, y = 146, z = -18182 },
	{ label = "Cepo (Crimson Cavern)", x = -1161, y = -313, z = -4970 },
	{ label = "Challenges (Moosewood)", x = 665, y = 168, z = 300 },
	{ label = "Chef Ghoulash (Caustic Hallow)", x = -15054, y = 268, z = -9985 },
	{ label = "Chef Larry (Lobster Shores)", x = -607, y = 155, z = 2697 },
	{ label = "Chicken Suit (Crook's Hallow)", x = 375, y = 220, z = -11649 },
	{ label = "Chief Engineer Nereus (Deep City)", x = 353, y = -2243, z = -11895 },
	{ label = "Chilly Hearth Hailey (Maple Meadow)", x = 563, y = 149, z = 3647 },
	{ label = "Chiseler (Ancient Isle)", x = 6087, y = 195, z = 294 },
	{ label = "Chloe (Sunstone Island)", x = -920, y = 207, z = -1049 },
	{ label = "Choirmaster Crowe (Caustic Hallow)", x = -15196, y = 168, z = -9607 },
	{ label = "Cinderfeast Cooper (Maple Meadow)", x = 443, y = 135, z = 3496 },
	{ label = "Clarence (Desolate Deep)", x = -1625, y = -230, z = -2900 },
	{ label = "Clark (Waveborne)", x = 443, y = 84, z = 703 },
	{ label = "Claudia (Sovereignty Mines)", x = -8, y = 157, z = -1066 },
	{ label = "Clover McRich (Moosewood)", x = 345, y = 136, z = 330 },
	{ label = "Clumsy Elf (Toy Factory)", x = -8035, y = 191, z = -17828 },
	{ label = "Clumsy Smurf (NPC) (Moosewood)", x = 320, y = 135, z = 356 },
	{ label = "Cole (Fischmas) (Moosewood)", x = 402, y = 136, z = 306 },
	{ label = "Cole (Statue of Sovereignty) (Sovereignty Mines)", x = -20, y = 135, z = -1130 },
	{ label = "Colton (Enchanted Crevice)", x = 824, y = -755, z = -338 },
	{ label = "Companion Dealer (The Shady Bazaar)", x = -3016, y = -1025, z = 6120 },
	{ label = "Construction Jim (The Laboratory)", x = -1955, y = 225, z = -495 },
	{ label = "Construction Lead (Sunstone Island)", x = -943, y = 222, z = -969 },
	{ label = "Construction Sam (The Laboratory)", x = -1815, y = 130, z = -520 },
	{ label = "Construction Steel (The Laboratory)", x = -1999, y = 256, z = -463 },
	{ label = "Cooper Elf (Northstar Village)", x = -7788, y = 169, z = -17842 },
	{ label = "Corbin (Crystal Fissure)", x = 21783, y = 137, z = 4029 },
	{ label = "Cornelius Kernel (Caustic Hallow)", x = -14840, y = 145, z = -9723 },
	{ label = "Corvus (Abyssal Zenith - Astral Cavern)", x = -13830, y = -11565, z = -120 },
	{ label = "Cozy Clara (Northstar Village)", x = -7811, y = 170, z = -17662 },
	{ label = "Crazy Cat Lady (Underground Music Venue)", x = 2011, y = -644, z = 2462 },
	{ label = "Crazy Man (Isle of New Beginnings)", x = -470, y = 83, z = 378 },
	{ label = "Crazy Stylist (Moosewood)", x = 407, y = 135, z = 248 },
	{ label = "Crew Architect (Moosewood)", x = 622, y = 164, z = 240 },
	{ label = "Crew Herald (Moosewood)", x = 605, y = 163, z = 210 },
	{ label = "Crew Overseer (Moosewood)", x = 606, y = 164, z = 232 },
	{ label = "Crimson Guard (Luminescent Cavern)", x = -1019, y = -336, z = -4332 },
	{ label = "Crimson King (Crimson Cavern)", x = -1012, y = -335, z = -4904 },
	{ label = "Crumbs the Elf (Santa's Factory)", x = 17328, y = 149, z = -14842 },
	{ label = "Cupid Carl (Sweetheart Shores)", x = 20739, y = 142, z = -17684 },
	{ label = "Curator Lyra (Lower Deep)", x = 1375, y = -2595, z = -11860 },
	{ label = "Daily Challenger (Moosewood)", x = 625, y = 164, z = 213 },
	{ label = "Daily Shopkeeper (Moosewood)", x = 229, y = 139, z = 42 },
	{ label = "Daisy (Living Garden) (Living Garden)", x = -2495, y = -316, z = -2846 },
	{ label = "Daisy (Moosewood)", x = 580, y = 165, z = 220 },
	{ label = "Dan (Trade Plaza)", x = 732, y = 83, z = 1659 },
	{ label = "Dave (NPC) (The Arch)", x = 1078, y = 306, z = -1244 },
	{ label = "Dead Man Joe (Forsaken Shores)", x = -2951, y = 184, z = 1623 },
	{ label = "Deep Diver (Ocean)", x = 3221, y = 129, z = 896 },
	{ label = "Deep Merchant (The Deep)", x = 640, y = -2287, z = -11595 },
	{ label = "Deep Sea Stylist Corin (Deep City)", x = 557, y = -2280, z = -12125 },
	{ label = "Demaris (Moosewood)", x = 375, y = 135, z = 200 },
	{ label = "Dentist Dreadmore (Caustic Hallow)", x = -14674, y = 148, z = -9702 },
	{ label = "Digger Doyle (Caustic Hallow)", x = -15113, y = 147, z = -9678 },
	{ label = "Diggity Dredge (Castaway Cliffs)", x = 277, y = 213, z = -2092 },
	{ label = "Disco Dan (Sunstone Island)", x = 1063, y = 207, z = -937 },
	{ label = "Diver (Moosewood)", x = 517, y = 153, z = 304 },
	{ label = "Diver Barry (Tidefall)", x = 3320, y = -1093, z = 930 },
	{ label = "Diver Benny (Coral Bastion)", x = 2561, y = -1084, z = 740 },
	{ label = "Diver Billy (Collapsed Ruins)", x = 3246, y = -1133, z = 1546 },
	{ label = "Diver Bobby (Coral Bastion)", x = 2547, y = -1095, z = 901 },
	{ label = "Diver Buddy (Tidefall)", x = 2966, y = -1101, z = 919 },
	{ label = "Diver Corey (Sunken Reliquary)", x = 2912, y = -1102, z = 456 },
	{ label = "Diver Danny (Coral Bastion)", x = 2621, y = -1099, z = 877 },
	{ label = "Diver Eddie (Sunken Reliquary)", x = 2902, y = -1102, z = 202 },
	{ label = "Diver Frankie (Sunken Reliquary)", x = 2980, y = -1101, z = -104 },
	{ label = "Diver Freddie (Tidefall)", x = 3099, y = -1093, z = 930 },
	{ label = "Diver Gary (Tidefall)", x = 3181, y = -1090, z = 685 },
	{ label = "Diver Henry (Tidefall)", x = 3039, y = -1100, z = 663 },
	{ label = "Diver Jerry (Tidefall)", x = 3254, y = -1100, z = 1137 },
	{ label = "Diver Jim (Sunken Reliquary)", x = 2992, y = -1102, z = 182 },
	{ label = "Diver Jimmy (Collapsed Ruins)", x = 3290, y = -1066, z = 1416 },
	{ label = "Diver Joey (Crowned Ruins)", x = 3160, y = -1126, z = 2028 },
	{ label = "Diver Johnny (Coral Bastion)", x = 2802, y = -1067, z = 849 },
	{ label = "Diver Kenny (Crowned Ruins)", x = 3202, y = -1126, z = 1995 },
	{ label = "Diver Larry (Tidefall)", x = 3397, y = -1099, z = 857 },
	{ label = "Diver Lenny (Coral Bastion)", x = 2613, y = -1083, z = 799 },
	{ label = "Diver Manny (Sunken Reliquary)", x = 2970, y = -1102, z = 23 },
	{ label = "Diver Mikey (Crowned Ruins)", x = 3075, y = -1128, z = 2054 },
	{ label = "Diver Nicky (Sunken Reliquary)", x = 2923, y = -1096, z = 557 },
	{ label = "Diver Percy (Tidefall)", x = 3125, y = -1052, z = 1204 },
	{ label = "Diver Perry (Tidefall)", x = 3173, y = -1052, z = 1297 },
	{ label = "Diver Ricky (Crowned Ruins)", x = 3158, y = -1126, z = 1930 },
	{ label = "Diver Ronnie (Coral Bastion)", x = 2510, y = -1063, z = 871 },
	{ label = "Diver Rudy (Tidefall)", x = 3029, y = -1107, z = 1086 },
	{ label = "Diver Sammy (Collapsed Ruins)", x = 2944, y = -1077, z = 1554 },
	{ label = "Diver Sonny (Coral Bastion)", x = 2460, y = -1096, z = 758 },
	{ label = "Diver Teddy (Tidefall)", x = 3152, y = -1100, z = 795 },
	{ label = "Diver Terry (Tidefall)", x = 3371, y = -1098, z = 987 },
	{ label = "Diver Timmy (Collapsed Ruins)", x = 3121, y = -1102, z = 1585 },
	{ label = "Diver Tommy (Collapsed Ruins)", x = 3180, y = -1125, z = 1851 },
	{ label = "Diver Tony (Sunken Reliquary)", x = 2961, y = -1102, z = 312 },
	{ label = "Diver Wesley (Tidefall)", x = 2861, y = -1089, z = 749 },
	{ label = "Divine Hunter (Ocean)", x = -1527, y = 127, z = 2199 },
	{ label = "Dockhand Dreadlow (Roslit Bay)", x = -1363, y = 152, z = 290 },
	{ label = "Dockhand Rin (Skycrest)", x = 2905, y = 1638, z = 1029 },
	{ label = "Doomsekkar (NPC) (Caustic Hallow)", x = -14993, y = 147, z = 9666 },
	{ label = "Doug (The Laboratory)", x = -1868, y = 224, z = -602 },
	{ label = "Dove (NPC) (Sweetheart Shores)", x = 20840, y = 218, z = -18205 },
	{ label = "Dr Glimmerfin (The Laboratory)", x = -1942, y = 133, z = -365 },
	{ label = "Dr. Anton (Underground Music Venue)", x = 2027, y = -645, z = 2470 },
	{ label = "Dr. Blackfin (Moosewood)", x = 355, y = 136, z = 329 },
	{ label = "Dr. Crookspine (The Laboratory)", x = -1915, y = 225, z = -530 },
	{ label = "Dr. Finneus (Roslit Bay)", x = -1610, y = 135, z = 510 },
	{ label = "Dr. Isbert (Frozen Furnace)", x = 19708, y = 143, z = 5300 },
	{ label = "Dr. It Fish (Dr. It Fish's Lair)", x = -888, y = -256, z = -2653 },
	{ label = "Dr. Monty (Monty's Lab)", x = -10277, y = -494, z = 992 },
	{ label = "Dr. Vane (Outer Deep)", x = -430, y = -2390, z = -12703 },
	{ label = "Draven (Underground Music Venue)", x = 2053, y = -640, z = 2458 },
	{ label = "Drew (Fischfest 2) (Water Park)", x = -23760, y = 2620, z = -3397 },
	{ label = "Drew (Sovereignty Mines)", x = -36, y = 140, z = -1105 },
	{ label = "Drowned (Crystal Cove)", x = 1380, y = -608, z = 2375 },
	{ label = "Drowned Appraiser (Tidefall)", x = 3165, y = -1100, z = 780 },
	{ label = "Dullahan (Caustic Hallow)", x = -15031, y = 268, z = -9925 },
	{ label = "Dusekkar (NPC) (Crook's Hallow)", x = 303, y = 162, z = -11566 },
	{ label = "Dutchman Captain (Moosewood;Caustic Hallow)", x = 409, y = 148, z = 399 },
	{ label = "Easter Bunny (NPC) (Sunstone Island)", x = -955, y = 220, z = -975 },
	{ label = "Ebisu Idol (Skycrest)", x = 2937, y = 1642, z = 1134 },
	{ label = "Echo (Underground Music Venue)", x = 2056, y = -644, z = 2479 },
	{ label = "Edris (Crook's Hallow)", x = 177, y = 143, z = -11752 },
	{ label = "Eggnog Edna (Northstar Village)", x = -7890, y = 177, z = -17686 },
	{ label = "Elara (Crook's Hallow)", x = 207, y = 145, z = -11540 },
	{ label = "Elder Kaito (Skycrest)", x = 3006, y = 1637, z = 902 },
	{ label = "Elf Gabriel (Northstar Village)", x = -7670, y = 169, z = -17863 },
	{ label = "Elfred (Northstar Village)", x = -7838, y = 169, z = -17825 },
	{ label = "Elias (The Laboratory)", x = -1987, y = 227, z = -478 },
	{ label = "Elijah (Toxic Grove)", x = -2533, y = -272, z = -2327 },
	{ label = "Erika (Sunstone Island)", x = -870, y = 135, z = 1251 },
	{ label = "Ethan (Sweetheart Shores)", x = 20582, y = 142, z = -17744 },
	{ label = "Evelyn (Enchanted Crevice)", x = 803, y = -757, z = -461 },
	{ label = "Evil Clown (Crook's Hallow)", x = 425, y = 211, z = -11634 },
	{ label = "Eyeball Eddie (Caustic Hallow)", x = -15069, y = 156, z = -9601 },
	{ label = "Fabulous Deity (Calm Zone)", x = -4303, y = -11003, z = 3655 },
	{ label = "Fan Boy (Trade Plaza)", x = 945, y = -1175, z = 960 },
	{ label = "Fayelie (Underground Music Venue)", x = 2037, y = -643, z = 2484 },
	{ label = "Felina (Underground Music Venue)", x = 2038, y = -644, z = 2476 },
	{ label = "Felix (Toxic Grove)", x = -2638, y = -315, z = -2398 },
	{ label = "Finn Carter (Coconut Town)", x = -24455, y = 2648, z = -4482 },
	{ label = "Fisch-Slinging Caster (Caustic Hallow)", x = -15189, y = 167, z = -9577 },
	{ label = "Fisher (Moosewood)", x = 635, y = 164, z = 195 },
	{ label = "Flint (Forsaken Shores)", x = -2599, y = 150, z = 1066 },
	{ label = "Flying Dutchman (NPC) (Crook's Hallow)", x = 392, y = 142, z = 400 },
	{ label = "Forager Frank (Maple Meadow)", x = 516, y = 138, z = 3618 },
	{ label = "Forge Hand Marcus (Deep City)", x = 1040, y = -2470, z = -11800 },
	{ label = "Forgemaster Torin (Skycrest)", x = 2984, y = 1640, z = 1010 },
	{ label = "Frankenstein (Caustic Hallow)", x = -15107, y = 147, z = -9620 },
	{ label = "Frightful Merchant (Caustic Hallow)", x = -14575, y = 145, z = -9602 },
	{ label = "Fritz (Living Garden)", x = -2535, y = -309, z = -3058 },
	{ label = "Frost-Born Smith (Frozen Furnace)", x = 19970, y = 86, z = 5650 },
	{ label = "Frostbite Fiona (Northstar Village)", x = -7581, y = 169, z = -17725 },
	{ label = "Fruitcake Frank (Northstar Village)", x = -7783, y = 171, z = -17525 },
	{ label = "Fudo Idol (Skycrest)", x = 3137, y = 1736, z = 1228 },
	{ label = "Furnisher (Sunstone Island)", x = -981, y = 224, z = -1000 },
	{ label = "Gale (Skycrest)", x = 2980, y = 1635, z = 812 },
	{ label = "Gardener (Living Garden)", x = -2394, y = -316, z = -2763 },
	{ label = "Gatekeeper Scarecrow (Scarecrow's Maze)", x = -14960, y = 186, z = -9431 },
	{ label = "Ghost (NPC) (Crook's Hallow)", x = 414, y = 214, z = -11630 },
	{ label = "Gianni (Enchanted Crevice)", x = 791, y = -751, z = -249 },
	{ label = "Glacius (Challenger's Deep)", x = 730, y = -3363, z = -1692 },
	{ label = "Glorp (Roslit Bay)", x = -1521, y = 141, z = 333 },
	{ label = "Goggobite (Ancient Isle)", x = 5525, y = 165, z = -277 },
	{ label = "Goriki Idol (Skycrest)", x = 3142, y = 1688, z = 794 },
	{ label = "Goth (Underground Music Venue)", x = 2011, y = -644, z = 2486 },
	{ label = "Granny Gristle (Caustic Hallow)", x = -14613, y = 146, z = -9618 },
	{ label = "Greeter (Trade Plaza)", x = 900, y = -1175, z = 895 },
	{ label = "Greg Elf (Northstar Village)", x = -7705, y = 169, z = -17707 },
	{ label = "Grint Wilder (Lushgrove)", x = 1107, y = 132, z = -925 },
	{ label = "Groovin' Gavin (Coconut Town)", x = -24471, y = 2649, z = -4326 },
	{ label = "Grouchy Smurf (NPC) (Moosewood)", x = 334, y = 135, z = 355 },
	{ label = "Guard (Mushgrove Swamp)", x = 2520, y = 135, z = -890 },
	{ label = "Gumshoe Gus (Caustic Hallow)", x = -14764, y = 147, z = -9790 },
	{ label = "Hana (Skycrest)", x = 2936, y = 1635, z = 871 },
	{ label = "Harker Holt (Caustic Hallow)", x = -15156, y = 167, z = -9655 },
	{ label = "Harper (Enchanted Crevice)", x = 758, y = -755, z = -352 },
	{ label = "Harris (Grand Reef)", x = -3808, y = 136, z = 568 },
	{ label = "Harry Fischer (Moosewood)", x = 396, y = 134, z = 381 },
	{ label = "Harvestman Hank (Maple Meadow)", x = 447, y = 135, z = 3581 },
	{ label = "Hayate Idol (Skycrest)", x = 2864, y = 1648, z = 1151 },
	{ label = "Hayden (The Laboratory)", x = -1863, y = 225, z = -546 },
	{ label = "Headless Horseman (Caustic Chapel)", x = -15188, y = 168, z = -9623 },
	{ label = "Hefty (NPC) (Moosewood)", x = 325, y = 135, z = 361 },
	{ label = "Henry (Moosewood)", x = 484, y = 152, z = 236 },
	{ label = "Hex (Underground Music Venue)", x = 2052, y = -645, z = 2468 },
	{ label = "Holladay (Underground Music Venue)", x = 2050, y = -642, z = 2484 },
	{ label = "Hollow (Underground Music Venue)", x = 2038, y = -645, z = 2463 },
	{ label = "Hollow Hank (Lost Jungle)", x = -2437, y = 132, z = -2049 },
	{ label = "Holly Hannah (Northstar Village)", x = -7780, y = 170, z = -17687 },
	{ label = "Horatio (Frozen Furnace)", x = 20071, y = 73, z = 5634 },
	{ label = "Huang (Forsaken Shores)", x = -2620, y = 147, z = 1615 },
	{ label = "Hunter Dan (Outer Deep)", x = -570, y = -2080, z = -12010 },
	{ label = "Hunting Angler (The Shady Bazaar)", x = -2999, y = -1027, z = 6107 },
	{ label = "Ignis (Volcanic Vents)", x = -3146, y = -2034, z = 4141 },
	{ label = "Illusioned Shadow (Boreal Pines)", x = 21948, y = 378, z = 4183 },
	{ label = "Inspector Halden (Skycrest)", x = 2939, y = 1635, z = 864 },
	{ label = "Jack (Terrapin Island)", x = -180, y = 145, z = 1955 },
	{ label = "Jack Marrow (Forsaken Shores)", x = -2830, y = 215.2, z = 1518 },
	{ label = "Jack Skellington (Crook's Hallow)", x = 394, y = 214, z = -11602 },
	{ label = "Jak (Waveborne)", x = 474, y = 84, z = 758 },
	{ label = "James (Enchanted Crevice) (Enchanted Crevice)", x = 786, y = -756, z = -254 },
	{ label = "James (Moosewood) (Moosewood)", x = 601, y = 164, z = 265 },
	{ label = "Jasper (Crook's Hallow)", x = 239, y = 163, z = -11574 },
	{ label = "Jeb (Isle of New Beginnings)", x = -573, y = 104, z = -596 },
	{ label = "Jeremy (Crook's Hallow)", x = 436, y = 214, z = -11577 },
	{ label = "Jim (Fischfest 2) (Coconut Town)", x = -24565, y = 2675, z = -4236 },
	{ label = "Jim (Lost Jungle) (Lost Jungle)", x = -2694, y = 222, z = -2219 },
	{ label = "Jingle Jim (Northstar Village)", x = -7766, y = 169, z = -17629 },
	{ label = "John (Lost Jungle)", x = -2889, y = 255, z = -2077 },
	{ label = "Jolly Jorah (Northstar Village)", x = -7710, y = 170, z = -17756 },
	{ label = "Jordan (Living Garden)", x = -2448, y = -316, z = -2961 },
	{ label = "Joseph (Sunstone Island) (Sunstone Island)", x = -925, y = 187, z = -1055 },
	{ label = "Joseph (Toxic Grove) (Toxic Grove)", x = -2632, y = -316, z = -2200 },
	{ label = "Jungle Adventurer (Forgotten Temple)", x = -5226, y = -1758, z = -10009 },
	{ label = "Kael (The Cursed Shores)", x = -556, y = 84, z = 1824 },
	{ label = "Kareth (Hall of Whispers)", x = 4389, y = -2233, z = -4663 },
	{ label = "Kate Elf (Northstar Village)", x = -7896, y = 177, z = -17767 },
	{ label = "Keeper of the Sky (Skycrest)", x = 2722, y = 1615, z = 869 },
	{ label = "Keeper Warden (Enchanted Crevice)", x = 662, y = -755, z = -469 },
	{ label = "Ken (NPC) (Moosewood)", x = 303, y = 135, z = 383 },
	{ label = "Ken Carson (Underground Music Venue)", x = 2070, y = -641, z = 2473 },
	{ label = "Kenith (Sunstone Cave)", x = -1143, y = 135, z = -1077 },
	{ label = "Kim (Coconut Town)", x = -24795, y = 2715, z = -4310 },
	{ label = "Kitty (Caustic Hallow)", x = -14705, y = 145, z = -9710 },
	{ label = "Klaus (Snowcap Island)", x = 3499, y = 131, z = 2848 },
	{ label = "Lady Lenore (Caustic Hallow)", x = -15073, y = 268, z = -9898 },
	{ label = "Lantern Keeper (Moosewood)", x = 710, y = 165, z = 335 },
	{ label = "Lars Timberjaw (Pine Shoals)", x = 1217, y = 87, z = 574 },
	{ label = "Lazy Elf (Toy Factory)", x = -8020, y = 191, z = -17847 },
	{ label = "Lazy Worker (Roslit Pond)", x = -1780, y = 150, z = -655 },
	{ label = "Lepo (Luminescent Cavern)", x = -1023, y = -329, z = -4423 },
	{ label = "Leprechaun Guide (Moosewood)", x = 372, y = 134, z = 251 },
	{ label = "Leprechaun Sno (Boreal Pines)", x = 21831, y = 135, z = 4447 },
	{ label = "Lilith (Crook's Hallow)", x = 137, y = 146, z = -11496 },
	{ label = "Little Timmy Tombs (Caustic Hallow)", x = -14708, y = 147, z = -9759 },
	{ label = "Lobster Cultist (The Cursed Shores)", x = -123, y = 105, z = 1996 },
	{ label = "Lookout Suzu (Skycrest)", x = 3093, y = 1725, z = 1219 },
	{ label = "Lorelei (Isle of New Beginnings)", x = -368, y = 78, z = -470 },
	{ label = "Lucas (Moosewood) (Moosewood)", x = 450, y = 180, z = 175 },
	{ label = "Luka (Isle of New Beginnings)", x = -251, y = 79, z = -415 },
	{ label = "Lulled Ghost (Desolate Deep)", x = -1007, y = -225, z = -2691 },
	{ label = "Lumberjack Alex (Boreal Pines)", x = 21449, y = 252, z = 3852 },
	{ label = "Lumberjack Pat (Boreal Pines)", x = 21600, y = 135, z = 4348 },
	{ label = "Lumberjack Tim (Boreal Pines)", x = 21799, y = 137, z = 4123 },
	{ label = "Luminis (Calm Zone)", x = -4225, y = -11183, z = 3696 },
	{ label = "Luneth (Underground Music Venue)", x = 2058, y = -645, z = 2475 },
	{ label = "Lyren (Boreal Hollow)", x = 1000, y = -2600, z = 1630 },
	{ label = "Mad Chemist (Toxic Grove)", x = -2573, y = -316, z = -2390 },
	{ label = "Magical Diver (Sunken Reliquary)", x = 2996, y = -1101, z = -40 },
	{ label = "Maid Marrow (Caustic Hallow)", x = -15110, y = 268, z = -9929 },
	{ label = "Makh (Underground Music Venue)", x = 2050, y = -645, z = 2473 },
	{ label = "Mama Poot (NPC) (Moosewood)", x = 348, y = 136, z = 345 },
	{ label = "Man Working On Rowboat (Roslit Bay)", x = -1446, y = 135, z = 702 },
	{ label = "Marina (Statue of Sovereignty)", x = 68, y = 159, z = -1040 },
	{ label = "Mariner Mike (Maple Meadow)", x = 595, y = 134, z = 3558 },
	{ label = "Marla Fern (Lushgrove)", x = 1011, y = 135, z = -702 },
	{ label = "Marley (Moosewood)", x = 505, y = 134, z = 120 },
	{ label = "Marlon Friend (Moosewood)", x = 358, y = 132, z = 199 },
	{ label = "Marsh-Feast Mason (Maple Meadow)", x = 387, y = 143, z = 3669 },
	{ label = "Marvin (Boreal Pines)", x = 21579, y = 134, z = 4151 },
	{ label = "Maryana (Moosewood)", x = 409, y = 135, z = 189 },
	{ label = "Master Hiroto (Skycrest)", x = 2804, y = 1631, z = 771 },
	{ label = "Mella (Sunken Reliquary)", x = 2910, y = -1107, z = -140 },
	{ label = "Merlin (Sunstone Island)", x = -950, y = 222, z = -990 },
	{ label = "Meteor Maniac Matthew (Frigid Cavern)", x = 19748, y = 435, z = 5342 },
	{ label = "Meteoriticist (Ancient Isle)", x = 5922, y = 262, z = 596 },
	{ label = "Meteorologist (Moosewood)", x = 414, y = 134, z = 316 },
	{ label = "Migura (Underground Music Venue)", x = 2050, y = -645, z = 2473 },
	{ label = "Mike (Living Garden) (Living Garden)", x = -2527, y = -310, z = 2935 },
	{ label = "Mike (Waveborne) (Waveborne)", x = 210, y = 115, z = 640 },
	{ label = "Milo (Fischfest 2) (Water Park)", x = -23774, y = 2606, z = -3542 },
	{ label = "Milo (Moosewood) (Moosewood)", x = 308, y = 132, z = 50 },
	{ label = "Minish (Harvesters Spike)", x = -1322, y = 140, z = 1543 },
	{ label = "Miso (Nate's Cave)", x = -431, y = -853, z = -1244 },
	{ label = "Mistletoe Max (Northstar Village)", x = -7598, y = 170, z = -17785 },
	{ label = "Moonwatcher Mira (Castaway Cliffs)", x = 679, y = 157, z = -1754 },
	{ label = "Mortimer Mortis (Caustic Hallow)", x = -15040, y = 148, z = -9653 },
	{ label = "Moxie (NPC) (Moosewood)", x = 309, y = 135, z = 326 },
	{ label = "Mysterious Shadow (The Shady Bazaar)", x = -2905, y = -1010, z = 5988 },
	{ label = "Mysterious Songstress (Underground Music Venue)", x = 2032, y = -628, z = 2481 },
	{ label = "Nagomi Idol (Skycrest)", x = 3077, y = 1648, z = 668 },
	{ label = "Nanny Nocturne (Caustic Hallow)", x = -15033, y = 291, z = -9928 },
	{ label = "Nate (Dr. It Fish's Lair)", x = -867, y = -240, z = -2744 },
	{ label = "Nessa Plushington (Caustic Hallow)", x = -14796, y = 152, z = -9807 },
	{ label = "New Years (NPC) (Moosewood)", x = 359, y = 133, z = 310 },
	{ label = "Nick (The Depths)", x = 1261, y = -723, z = 1289 },
	{ label = "Nina (Coconut Town)", x = -24508, y = 2651, z = -4310 },
	{ label = "No Name (NPC) (Moosewood)", x = 328, y = 136, z = 352 },
	{ label = "Northwind Ned (Northstar Village)", x = -7700, y = 168, z = -17542 },
	{ label = "Nurse May (Sweetheart Shores)", x = 20836, y = 143, z = -17583 },
	{ label = "Nutmeg the Elf (Santa's Factory)", x = 17316, y = 149, z = -14842 },
	{ label = "Nyx (The Chapel)", x = 1380, y = -2582, z = 2460 },
	{ label = "Occultus (The Depths)", x = 1020, y = -705, z = 1560 },
	{ label = "Oddie (Sunstone Island)", x = -936, y = 202, z = -921 },
	{ label = "Old Benzo (Skycrest)", x = 3301, y = 1681, z = 806 },
	{ label = "Old Man (Roslit Bay) (Roslit Bay)", x = -1429, y = 134, z = 719 },
	{ label = "Old Salt Sorrow (Moosewood)", x = 289, y = 134, z = 217 },
	{ label = "Oliver (Lost Jungle)", x = -2972, y = 143, z = -2161 },
	{ label = "Olivia (Toxic Grove)", x = -2617, y = -317, z = -2447 },
	{ label = "Orc (Roslit Bay)", x = -1850, y = 165, z = 160 },
	{ label = "Orin (Skycrest)", x = 3111, y = 1640, z = 1070 },
	{ label = "Ornament Ozzie (Northstar Village)", x = -7619, y = 171, z = -17807 },
	{ label = "Oscar IV (Pine Shoals)", x = 1392, y = 116, z = 493 },
	{ label = "Owen (Mushgrove Swamp)", x = 2599, y = 132, z = -715 },
	{ label = "Owen Drift (Coconut Town)", x = -24376, y = 2646, z = -4495 },
	{ label = "Paleontologist Petri (Dunehaven)", x = -6449, y = 207, z = -1561 },
	{ label = "Papa Smurf (NPC) (Moosewood)", x = 311, y = 135, z = 364 },
	{ label = "Patchen (Crook's Hallow)", x = -2, y = 151, z = -11345 },
	{ label = "Paul (Moosewood) (Moosewood)", x = 368, y = 134, z = 322 },
	{ label = "Paul (Oil Rig) (The Laboratory)", x = -1865, y = 225, z = -431 },
	{ label = "Penny (Sweetheart Shores)", x = 20485, y = 141, z = -17826 },
	{ label = "Penny Elf (Northstar Station)", x = -6816, y = 143, z = -18024 },
	{ label = "Pepper (The Bunker)", x = 1859, y = -327, z = -2391 },
	{ label = "Peppermint Patty (Northstar Village)", x = -7786, y = 170, z = -17623 },
	{ label = "Perdido (Vertigo)", x = -95, y = -565, z = 1550 },
	{ label = "Pete (Crook's Hallow)", x = 187, y = 144, z = -11424 },
	{ label = "Phineas (Moosewood)", x = 470, y = 150, z = 275 },
	{ label = "Pierre (Moosewood)", x = 390, y = 135, z = 200 },
	{ label = "Pilgrim (Moosewood)", x = 502, y = 153, z = 337 },
	{ label = "Pilgrim Pyre (Terrapin Island)", x = -244, y = 142, z = 1943 },
	{ label = "Pilgrim Sable (Skycrest)", x = 2705, y = 1618, z = 954 },
	{ label = "Pirate (Ancient Isle)", x = 5467, y = 133.5, z = -299.8 },
	{ label = "Plagued Reaper (Toxic Grove)", x = -2676, y = -316, z = -2293 },
	{ label = "Polyhistor (The Chapel)", x = 1398, y = -2580, z = 2477 },
	{ label = "Portrait of Percival (Caustic Hallow)", x = -15076, y = 291, z = -9928 },
	{ label = "Present Piper (Northstar Village)", x = -7671, y = 169, z = -17679 },
	{ label = "Prized Shadow (Boreal Pines)", x = 21135, y = 255, z = 3762 },
	{ label = "Professor Gunk (Lushgrove)", x = 1171, y = 118, z = -741 },
	{ label = "Pumpkin King (Caustic Hallow)", x = -14576, y = 146, z = -9673 },
	{ label = "Pumpkin Paul (Crook's Hallow)", x = -26, y = 142, z = -11525 },
	{ label = "Pumpkin Pete (Caustic Hallow)", x = -14720, y = 154, z = -10019 },
	{ label = "Quartermaster Bram (Skycrest)", x = 3008, y = 1636, z = 874 },
	{ label = "Quartermaster Val (Deep City)", x = 500, y = -2255, z = -11750 },
	{ label = "Ralph (Living Garden)", x = -2302, y = -320, z = -2994 },
	{ label = "Randy Elf (Northstar Station)", x = -6848, y = 143, z = -18104 },
	{ label = "Rare Goods Dealer (The Shady Bazaar)", x = -2982, y = -1021, z = 6043 },
	{ label = "Rave (Caustic Hallow)", x = -14591, y = 198, z = -9936 },
	{ label = "Reaper (Underground Music Venue)", x = 2025, y = -645, z = 2460 },
	{ label = "Red Keeper (Trade Plaza)", x = 640, y = 89, z = 1813 },
	{ label = "Reed-Roast Rachel (Maple Meadow)", x = 474, y = 138, z = 3659 },
	{ label = "Reef-Scout Ryan (Maple Meadow)", x = 549, y = 134, z = 3375 },
	{ label = "Resonus (Veil of the Forsaken)", x = -2370, y = -11145, z = 6542 },
	{ label = "Rhea (Sunstone Island)", x = -1038, y = 203, z = -1115 },
	{ label = "Rick (Underground Music Venue)", x = 2030, y = -645, z = 2469 },
	{ label = "Ringo (Moosewood)", x = 410, y = 135, z = 235 },
	{ label = "Rivet (Underground Music Venue)", x = 2012, y = -645, z = 2485 },
	{ label = "Rod Dealer (The Shady Bazaar)", x = -2924, y = -1028, z = 6105 },
	{ label = "Roddy (Desolate Deep)", x = -1000, y = -245, z = -2735 },
	{ label = "Rokko (Luminescent Cavern)", x = -985, y = -334, z = -4217 },
	{ label = "RoRed (Roslit Bay)", x = -1921, y = 262, z = 119 },
	{ label = "Rory (Living Garden)", x = -2376, y = -314, z = -2850 },
	{ label = "Royal Guard 1 (Bellona's Frenzy of War)", x = -8632, y = -2343, z = 620 },
	{ label = "Royal Guard 2 (Bellona's Frenzy of War)", x = -9000, y = -2362, z = 952 },
	{ label = "Royal Guard 3 (Bellona's Frenzy of War)", x = -8996, y = -2292, z = 206 },
	{ label = "Ryder (Water Park)", x = -23863, y = 2667, z = -3396 },
	{ label = "Ryder Vex (Waveborne)", x = 233, y = 116, z = 746 },
	{ label = "Ryusei (Skycrest)", x = 3208, y = 1705, z = 573 },
	{ label = "Sage (Moosewood)", x = 513, y = 134, z = 125 },
	{ label = "Sammy Hark (Coconut Town)", x = -24670, y = 2694, z = -4187 },
	{ label = "Samuel (The Laboratory)", x = -1863, y = 225, z = -546 },
	{ label = "Sangry (Castaway Cliffs)", x = 632, y = 160, z = -1863 },
	{ label = "Santa (Santa's Factory)", x = 17321, y = 152, z = -14843 },
	{ label = "Santa Shark (Northstar Village)", x = -7747, y = 169, z = -17572 },
	{ label = "Santa's Supercomputer (Santa's Factory)", x = 17320, y = 151, z = -14846 },
	{ label = "Sarah (Lost Jungle)", x = -2673, y = 147, z = -2021 },
	{ label = "Scarecrows (Scarecrow's Maze)", x = -15048, y = 187, z = -9553 },
	{ label = "Scoria Guard (Scoria Reach)", x = -4903, y = 138, z = -1358 },
	{ label = "Scourge (The Chapel)", x = 1355, y = -2580, z = 2425 },
	{ label = "Scribe Ume (Skycrest)", x = 3077, y = 1636, z = 751 },
	{ label = "Scrip Vendor (The Shady Bazaar;Trade Plaza)", x = -2913, y = -1030, z = 5957 },
	{ label = "Sea Traveler (Terrapin Island)", x = 149, y = 150, z = 2031 },
	{ label = "Selene (Crook's Hallow)", x = 140, y = 204, z = -11667 },
	{ label = "Seraphel (Underground Music Venue)", x = 2055, y = -645, z = 2463 },
	{ label = "Seraphine (Behind Waterfall)", x = 20628, y = 140, z = -17973 },
	{ label = "Seth (Living Garden)", x = -2476, y = -317, z = -2926 },
	{ label = "Shady Alchemist (The Shady Bazaar)", x = -3000, y = -1018, z = 6200 },
	{ label = "Shady Angler (The Shady Bazaar)", x = -2928, y = -1030, z = 5900 },
	{ label = "Shady Appraiser (The Shady Bazaar)", x = -3028, y = -1029, z = 6055 },
	{ label = "Shady Merchant (The Shady Bazaar)", x = -3058, y = -1029, z = 6042 },
	{ label = "Shipwright Kael (Deep City)", x = 667, y = -2500, z = -12010 },
	{ label = "Short Elf (Toy Factory)", x = -8127, y = 190, z = -17820 },
	{ label = "Shunsoku Idol (Skycrest)", x = 2767, y = 1627, z = 771 },
	{ label = "Silas (Cultist) (Terrapin Island)", x = 1545, y = 1690, z = 6310 },
	{ label = "Silas (FischFright) (Crook's Hallow)", x = 94, y = 144, z = -11379 },
	{ label = "Silly Clown (Underground Music Venue)", x = 2049, y = -640, z = 2477 },
	{ label = "Silver Scalper (Underground Music Venue)", x = 2012, y = -645, z = 2488 },
	{ label = "Simon (Hawaii)", x = -1345, y = 130, z = -39935 },
	{ label = "Sister Sepulcher (Caustic Hallow)", x = -15186, y = 167, z = -9640 },
	{ label = "Skullkeeper Sable (Mushgrove Swamp)", x = 2472, y = 131, z = -845 },
	{ label = "Skye Palmer (Coconut Town)", x = -24420, y = 2647, z = -4621 },
	{ label = "Sledge (Outer Deep)", x = 1540, y = -2480, z = -12025 },
	{ label = "Smurfette (Moosewood)", x = 334, y = 135, z = 327 },
	{ label = "Sno (Snowcap Island)", x = 2878, y = 355, z = 2657 },
	{ label = "Snowball Sam (Northstar Village)", x = -7713, y = 170, z = -17854 },
	{ label = "Some Shady Guy (Moosewood)", x = 693, y = 168, z = 303 },
	{ label = "Spirit Gatherer Sam (Maple Meadow)", x = 534, y = 136, z = 3518 },
	{ label = "Spirit of Darkness (Cursed Isle)", x = 1922, y = 142, z = 1134 },
	{ label = "Spirit of Hades (Kraken Lair)", x = -4413, y = -996, z = 2048 },
	{ label = "Spirit of Light (Glacial Grotto)", x = 20096, y = 1228, z = 5395 },
	{ label = "Sporeticus (Castaway Cliffs) (Castaway Cliffs)", x = 318, y = 200, z = -1835 },
	{ label = "Sporeticus (Treasure Island;Personal Aquarium)", x = -1648, y = 107, z = -12224 },
	{ label = "Sprinkles the Elf (Santa's Factory)", x = 17320, y = 149, z = -14839 },
	{ label = "Sprout (Lost Jungle)", x = -2578, y = 159, z = -2078 },
	{ label = "Stocking Steve (Northstar Village)", x = -7701, y = 169, z = -17615 },
	{ label = "Stonecutter Garo (Skycrest)", x = 2984, y = 1640, z = 957 },
	{ label = "Streamer (Streamer Hideout)", x = 1924, y = -2778, z = 803 },
	{ label = "Summersweet Sam (Coconut Town)", x = -24705, y = 2715, z = -4640 },
	{ label = "Sunberry Mae (Maple Meadow)", x = 626, y = 136, z = 3533 },
	{ label = "Sunshell Merchant (Coconut Town)", x = -24505, y = 2645, z = -4420 },
	{ label = "Sweet Tooth Sal (Caustic Hallow)", x = -14630, y = 146, z = -9725 },
	{ label = "Sweetheart Sam (Sweetheart Shores)", x = 20652, y = 142, z = -17697 },
	{ label = "Sweetheart Sarah (Sweetheart Shores)", x = 20658, y = 142, z = -17708 },
	{ label = "Synth (Vertigo;Moosewood;Trade Plaza)", x = -145, y = -515, z = 1140 },
	{ label = "Sythra (Passage of Oaths)", x = 4255, y = -2482, z = -4634 },
	{ label = "Takeover Challenger (Moosewood)", x = 412, y = 135, z = 311 },
	{ label = "Talon (Ancient Isle)", x = 6368, y = 139, z = 379 },
	{ label = "Tanktop Tony (Lushgrove)", x = 1142, y = 130, z = -625 },
	{ label = "Tawou (Underground Music Venue)", x = 2050, y = -645, z = 2473 },
	{ label = "Taylor Elf (Northstar Village)", x = -7835, y = 169, z = -17720 },
	{ label = "Tempest (NPC) (The Chapel)", x = 1380, y = -2580, z = 2430 },
	{ label = "Tenebris (Abyssal Zenith) (Abyssal Zenith)", x = -14039, y = -11044, z = 81 },
	{ label = "Tenebris (Ghosts Tavern) (Ghosts Tavern)", x = 282, y = 800, z = -6905 },
	{ label = "Tenebris (The Depths) (The Depths)", x = 1060, y = -630, z = 1310 },
	{ label = "Tessael (The Sanctum)", x = 4248, y = -2704, z = -4678 },
	{ label = "Thalor Virewood (Everturn Forest)", x = 2395, y = 145, z = -2445 },
	{ label = "The Alpine Climbers (Snowcap Island)", x = 2640, y = 142, z = 2446 },
	{ label = "The Blind Oracle (Outer Deep)", x = 1511, y = -2485, z = -11965 },
	{ label = "The Canopy Explorers (Lost Jungle)", x = -2378, y = 135, z = -2120 },
	{ label = "The Cartographer (Outer Deep)", x = 450, y = -2070, z = -13245 },
	{ label = "The Cloud Visitors (Skycrest)", x = -2707, y = 1627, z = 1104 },
	{ label = "The Coastal Bakers (Roslit Bay)", x = -1671, y = 148, z = 620 },
	{ label = "The Desert Nomads (Sunstone Island)", x = -1170, y = 223, z = -1162 },
	{ label = "The Dreamers Eye (Moosewood)", x = 670, y = 170, z = 325 },
	{ label = "The Everturn Herbalists (Everturn Forest)", x = 2469, y = 137, z = -2569 },
	{ label = "The Evil Guide (Underground Music Venue)", x = 2070, y = -645, z = 2458 },
	{ label = "The Fossil Hunters (Ancient Isle)", x = 5654, y = 153, z = 621 },
	{ label = "The Guide (Underground Music Venue)", x = 2045, y = -645, z = 2475 },
	{ label = "The Keeper (Vertigo)", x = 20, y = -705, z = 1255 },
	{ label = "The Marooned Castaways (Castaway Cliffs)", x = 601, y = 161, z = -1773 },
	{ label = "The Phantom Mariners (Forsaken Shores)", x = -2695, y = 145, z = 1327 },
	{ label = "The Shellbound Settlers (Terrapin Island)", x = -144, y = 144, z = 1878 },
	{ label = "The Swamp Spore Clan (Mushgrove Swamp)", x = 2719, y = 133, z = -753 },
	{ label = "The Woodcutter Dynasty (Boreal Pines)", x = 21555, y = 138, z = 3803 },
	{ label = "Theo (The Laboratory)", x = -1957, y = 224, z = -423 },
	{ label = "Thomas (Boreal Pines) (Boreal Pines)", x = 21830, y = 137, z = 4383 },
	{ label = "Thomas (Sunstone Island) (Sunstone Island)", x = -952, y = 202, z = -922 },
	{ label = "Tibion (Crook's Hallow)", x = 168, y = 146, z = -11598 },
	{ label = "Tilli (Crimson Cavern)", x = -1070, y = -353, z = -4763 },
	{ label = "Tim (Coconut Town)", x = -24380, y = 2645, z = -4360 },
	{ label = "Tinkerer Orik (Outer Deep)", x = 1105, y = -2175, z = -12085 },
	{ label = "Tinsel Tom (Northstar Village)", x = -7577, y = 169, z = -17642 },
	{ label = "Title Writer (The Shady Bazaar)", x = -2978, y = -1027, z = 6087 },
	{ label = "Toad Tobias (Caustic Hallow)", x = -14736, y = 146, z = -9965 },
	{ label = "Tobi (Skycrest)", x = 3059, y = 1636, z = 828 },
	{ label = "Todd (Moosewood)", x = 500, y = 155, z = 220 },
	{ label = "Tom Elf (Moosewood)", x = 382, y = 133, z = 378 },
	{ label = "Tormentor (The Auditorium)", x = 2070, y = -640, z = 3344 },
	{ label = "Totem Carver (Sunstone Island)", x = -1025, y = 205, z = -935 },
	{ label = "Trade Plaza Traveler (Moosewood)", x = 380, y = 135, z = 370 },
	{ label = "Treasure Appraiser (Treasure Island)", x = 8189, y = 232, z = -17175 },
	{ label = "Tryce (Underground Music Venue)", x = 2038, y = -645, z = 2489 },
	{ label = "Turkey Tim (Moosewood)", x = 385, y = 134, z = 331 },
	{ label = "Twitch Viewer (Moosewood)", x = 359, y = 133, z = 223 },
	{ label = "Tyler (Lost Jungle)", x = -2793, y = 163, z = -1886 },
	{ label = "Vaelor (Roslit Bay)", x = -1415, y = 134, z = 482 },
	{ label = "Valen (Sweetheart Shores)", x = 20820, y = 143, z = -17606 },
	{ label = "Valentides Shopkeeper Tim (Sweetheart Shores)", x = 20646, y = 142, z = -17854 },
	{ label = "Valentides Shopkeeper Tom (Sweetheart Shores)", x = 20614, y = 142, z = -17867 },
	{ label = "Valentine's Day (NPC) (Moosewood)", x = 347, y = 136, z = 330 },
	{ label = "Valentine's Merchant (Sweetheart Shores)", x = 20626, y = 143, z = -17857 },
	{ label = "Vanity (NPC) (Moosewood)", x = 345, y = 135, z = 355 },
	{ label = "Varn (Passage of Oaths)", x = 4225, y = -2482, z = -4698 },
	{ label = "Vesper of the Deep (Lower Deep)", x = 1610, y = -2830, z = -11765 },
	{ label = "Vimble (Luminescent Cavern)", x = -1065, y = -335, z = -4113 },
	{ label = "Vincent (Crook's Hallow)", x = -31, y = 190, z = -11685 },
	{ label = "Vlad (Crook's Hallow)", x = 77, y = 142, z = -11510 },
	{ label = "Voodoo Vera (Caustic Hallow)", x = -14789, y = 146, z = -9965 },
	{ label = "Wanderer Kestrel (Skycrest)", x = 3056, y = 1636, z = 834 },
	{ label = "Watchman (Moosewood)", x = 503, y = 154, z = 381 },
	{ label = "Waterpark Wade (Water Park)", x = -23881, y = 2607, z = -3649 },
	{ label = "Webby Winston (Webridden Cavern)", x = -15069, y = 142, z = -9981 },
	{ label = "Weekly Challenger (Moosewood)", x = 628, y = 164, z = 217 },
	{ label = "Whale Merchant (Whale Interior)", x = -52, y = -1349, z = -2162 },
	{ label = "Willow (Cultist) (Moosewood)", x = 501, y = 134, z = 125 },
	{ label = "Willow (FischFright) (Crook's Hallow)", x = 200, y = 164, z = -11453 },
	{ label = "Wilson (Snowcap Island)", x = 2935, y = 280, z = 2565 },
	{ label = "Wind Master (Glacial Grotto)", x = 19947, y = 1212, z = 5276 },
	{ label = "Wish Echo (Skycrest)", x = 3206, y = 1705, z = 578 },
	{ label = "Witch (Caustic Hallow)", x = -14697, y = 153, z = -9647 },
	{ label = "Wixie (Crimson Cavern)", x = -1034, y = -353, z = -4868 },
	{ label = "Wren (Moosewood)", x = 368, y = 135, z = 286 },
	{ label = "Wyatt (Living Garden)", x = -2444, y = -316, z = -3106 },
	{ label = "Yorick (Nevermoor (Sub-Location))", x = 20267, y = -38, z = 6096 },
	{ label = "Youngster Goblin (Caustic Hallow)", x = -14750, y = 145, z = -9837 },
	{ label = "Zach (Northstar Station)", x = -6734, y = 156, z = -18081 },
	{ label = "Zane (Living Garden) (Living Garden)", x = -2637, y = -316, z = -2839 },
	{ label = "Zane (Scoria Reach) (Scoria Reach)", x = -5350, y = 182, z = -1532 },
	{ label = "Zara (Ashbrook Town)", x = -5157, y = 153, z = -1335 },
	{ label = "Zeke (Ashbrook Town)", x = -5267, y = 143, z = -1439 },
	{ label = "Zen (Scoria Reach)", x = -5042, y = 156, z = -1237 },
	{ label = "Zion (Ashbrook Town)", x = -5096, y = 138, z = -1455 },
	{ label = "Zoe (Lost Jungle)", x = -2820, y = 188, z = -1781 },
	{ label = "Zoey (Ashbrook Town)", x = -5235, y = 141, z = -1455 },
}

tpState.locationData = {
	{ name = "Above The Clouds", x = 1450, y = 2600, z = -1725 },
	{ name = "Ancient Isle", x = 5833, y = 125, z = 401 },
	{ name = "Astral Observatory", x = -13800, y = -11230, z = 165 },
	{ name = "Atlantis", x = -4300, y = -580, z = 1800 },
	{ name = "Azure Lagoon", x = 1310, y = 80, z = 2113 },
	{ name = "Boreal Pines", x = 21400, y = 135, z = 4123 },
	{ name = "Castaway Cliffs", x = 690, y = 135, z = -1693 },
	{ name = "Crimson Cavern", x = -1035, y = -360, z = -4800 },
	{ name = "Crystal Cove", x = 1364, y = -612, z = 2472 },
	{ name = "Cultist Lair", x = 4450, y = -2000, z = -4675 },
	{ name = "Cursed Isle", x = 1860, y = 135, z = 1210 },
	{ name = "Desolate Deep", x = -790, y = 125, z = -3100 },
	{ name = "Drylands", x = -6200, y = 180, z = -1500 },
	{ name = "Emberreach", x = 2390, y = 83, z = -490 },
	{ name = "Everturn Forest", x = 2365, y = 130, z = -2330 },
	{ name = "Forsaken Shores", x = -2425, y = 135, z = 1555 },
	{ name = "Gilded Arch", x = 450, y = 90, z = 2850 },
	{ name = "Grand Reef", x = -3530, y = 130, z = 550 },
	{ name = "Isle of New Beginnings", x = -300, y = 83, z = -380 },
	{ name = "Jungle's Echo", x = -3080, y = 140, z = -1125 },
	{ name = "Lobster Shores", x = -550, y = 150, z = 2640 },
	{ name = "Lost Jungle", x = -2680, y = 154, z = -2078 },
	{ name = "Luminescent Cavern", x = -1013, y = -313, z = -4038 },
	{ name = "Lushgrove", x = 1133, y = 105, z = -560 },
	{ name = "Mariana's Veil", x = -1500, y = 125, z = 530 },
	{ name = "Moosewood", x = 350, y = 135, z = 250 },
	{ name = "Mushgrove Swamp", x = 2425, y = 130, z = -670 },
	{ name = "Netter's Haven", x = -640, y = 85, z = 1030 },
	{ name = "Northern Expedition", x = 20000, y = 133, z = 5300 },
	{ name = "Ocean", x = -1270, y = 125, z = 1580 },
	{ name = "Personal Aquarium", x = 3699, y = 4252, z = 2999 },
	{ name = "Pine Shoals", x = 1165, y = 80, z = 480 },
	{ name = "Roslit Bay", x = -1450, y = 135, z = 750 },
	{ name = "Scoria Reach", x = -4781, y = 138, z = -1378 },
	{ name = "Shark Sanctuary", x = -4026, y = -1890, z = -731 },
	{ name = "Skycrest", x = 2900, y = 1620, z = 900 },
	{ name = "Snowcap Island", x = 2600, y = 150, z = 2400 },
	{ name = "Statue of Sovereignty", x = 20, y = 160, z = -1040 },
	{ name = "Sunstone Island", x = -935, y = 130, z = -1105 },
	{ name = "Terrapin Island", x = -200, y = 130, z = 1925 },
	{ name = "The Cursed Shores", x = -235, y = 85, z = 1930 },
	{ name = "The Deep", x = -194, y = 130, z = -4669 },
	{ name = "The Depths", x = 472, y = -706, z = 1231 },
	{ name = "The Laboratory", x = -1785, y = 130, z = -485 },
	{ name = "The Shady Bazaar", x = 693, y = 134, z = 320 },
	{ name = "Tidefall", x = 3223, y = 130, z = 850 },
	{ name = "Trade Plaza", x = 535, y = 82, z = 775 },
	{ name = "Treasure Island", x = 8582, y = 175, z = -17304 },
	{ name = "Underground Music Venue", x = 2015, y = -645, z = 2460 },
	{ name = "Vertigo", x = -110, y = -515, z = 1040 },
	{ name = "Waveborne", x = 360, y = 90, z = 780 },
	{ name = "Wrath of Olympus", x = -4265, y = -1117, z = 1825 },
}


local pdataCache = { mod = nil, discovered = nil, aq = nil, ready = false, nextTry = 0 }
local heaven = {
	running = false,
	status = "Idle",
	detail = "Heaven's Rod automation is off",
	tone = "normal",
	progress = { owned = false, finished = false },
	progressText = "",
}
local tryhard = {
	running = false,
	status = "Idle - Auto Tryhard Rod is off.",
	detail = "",
	tone = "normal",
	phase = "IDLE",
	runToken = 0,
	startedAt = 0,
	quest = 0,
	progress = 0,
	target = 0,
	stage = "Idle",
	spot = nil,
	huntSpot = nil,
	prevPreset = nil,
	prevCastDelay = nil,
	prevCastPower = nil,
	prevAutoEquip = nil,
	prevAutoShake = nil,
	prevBait = nil,
	baitChanged = false,
	fishLine = "",
	enchantTries = 0,
	cosmicTries = 0,
	huntsUsed = 0,
	keeperLevel = 0,
	powerBurst = false,
	lastRollResult = "",
}





local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print(string.format("[%s] %s", SCRIPT_NAME, table.concat(parts, " ")))
end

local function formatDistance(d)
	if d == math.huge then
		return "-"
	end
	if d >= 1000 then
		return string.format("%.2fkm", d / 1000)
	end
	return string.format("%dm", math.floor(d + 0.5))
end

local function formatDuration(seconds)
	seconds = math.max(0, math.floor(seconds))
	return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function parseFishNameFromModel(modelName)
	local parsed = string.match(modelName, "^(.-)_%x+$")
	return parsed or modelName
end

local function getFishName(hb)
	local attr = hb:GetAttribute("FishName")
	if type(attr) == "string" and #attr > 0 then
		return attr
	end
	local model = hb.Parent
	if model then
		return parseFishNameFromModel(model.Name)
	end
	return nil
end

local function getUid(hb)
	local attr = hb:GetAttribute("UID")
	if type(attr) == "string" and #attr > 0 then
		return attr
	end
	local model = hb.Parent
	if model then
		local suffix = string.match(model.Name, "_([%x]+)$")
		if suffix and #suffix > 0 then
			return suffix
		end
	end
	return nil
end

local function getRarity(hb, fishName)
	local model = hb.Parent
	local folder = model and model.Parent
	if folder and folder ~= Workspace and folder.Name ~= "roamingFish" and (folder:IsA("Folder") or folder:IsA("Model")) then
		return folder.Name
	end
	if fishName == TARGET_NAME then
		return RARITY_FALLBACK
	end
	return "Common"
end

local function getCharacterParts()
	local char = LocalPlayer.Character
	if not char then
		return nil
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hum or hum.Health <= 0 or not hrp or not hrp:IsA("BasePart") then
		return nil
	end
	return char, hum, hrp
end





local LOADER_KEY = "LunariumSpaceLoader"

local LC = {
	bgTop = Color3.fromHex("#0a1733"),
	bgMid = Color3.fromHex("#060d1f"),
	bgBottom = Color3.fromHex("#03060f"),
	accent = Color3.fromHex("#2563eb"),
	accentLight = Color3.fromHex("#60a5fa"),
	cyan = Color3.fromHex("#38bdf8"),
	text = Color3.fromHex("#e6f0ff"),
	textDim = Color3.fromHex("#9db9e8"),
	muted = Color3.fromHex("#5c82c4"),
	title = Color3.fromHex("#f2f7ff"),
	titleShade = Color3.fromHex("#9ec5ff"),
	moon = Color3.fromHex("#f8fbff"),
	moonShade = Color3.fromHex("#b9d4ff"),
	cut = Color3.fromHex("#060d1f"),
	error = Color3.fromHex("#f87171"),
}

local function lNew(className, props, children)
	local obj = Instance.new(className)
	for k, v in pairs(props or {}) do
		obj[k] = v
	end
	for _, child in ipairs(children or {}) do
		child.Parent = obj
	end
	return obj
end

local function lCircle(size, color, transparency, zindex)
	local f = lNew("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(size, size),
		BackgroundColor3 = color,
		BackgroundTransparency = transparency,
		BorderSizePixel = 0,
		ZIndex = zindex or 1,
	})
	lNew("UICorner", { CornerRadius = UDim.new(1, 0) }).Parent = f
	return f
end

local function createLoader(gameName, features)
	local rng = Random.new()

	local guiParent
	do
		local okHui, hui = pcall(function()
			return (type(gethui) == "function" and gethui()) or nil
		end)
		if okHui and hui then
			guiParent = hui
		else
			local okPg, pg = pcall(function()
				return LocalPlayer:WaitForChild("PlayerGui", 5)
			end)
			guiParent = okPg and pg or nil
		end
	end
	if not guiParent then
		return nil
	end

	local gui = lNew("ScreenGui", {
		Name = "LunariumLoader",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 999998,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})
	local root = lNew("CanvasGroup", {
		Name = "Root",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		GroupTransparency = 0,
	})
	root.Parent = gui

	local bg = lNew("Frame", {
		Name = "Backdrop",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = LC.bgMid,
		BorderSizePixel = 0,
	}, {
		lNew("UIGradient", {
			Rotation = 90,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, LC.bgTop),
				ColorSequenceKeypoint.new(0.55, LC.bgMid),
				ColorSequenceKeypoint.new(1, LC.bgBottom),
			}),
		}),
	})
	bg.Parent = root

	local starLayer = lNew("Frame", { Name = "Stars", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	starLayer.Parent = root
	local particleLayer = lNew("Frame", { Name = "Particles", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 })
	particleLayer.Parent = root

	local stars = {}
	for i = 1, 60 do
		local size = rng:NextNumber(1, 2.6)
		local tint = rng:NextNumber()
		local color = Color3.fromRGB(255, 255, 255)
		if tint < 0.3 then
			color = LC.accentLight
		elseif tint < 0.42 then
			color = LC.cyan
		end
		local base = rng:NextNumber(0.2, 0.68)
		local star = lNew("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(rng:NextNumber(0, 1), rng:NextNumber(0, 1)),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = color,
			BackgroundTransparency = base,
			BorderSizePixel = 0,
		}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		star.Parent = starLayer
		stars[i] = {
			frame = star,
			phase = rng:NextNumber(0, math.pi * 2),
			speed = rng:NextNumber(0.7, 2.6),
			base = base,
			amp = rng:NextNumber(0.12, 0.3),
		}
	end

	local particles = {}
	for i = 1, 22 do
		local size = rng:NextNumber(2, 5.5)
		local pick = rng:NextNumber()
		local color = Color3.fromRGB(255, 255, 255)
		if pick < 0.45 then
			color = LC.accentLight
		elseif pick < 0.7 then
			color = LC.cyan
		end
		local p = lNew("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(rng:NextNumber(0, 1), rng:NextNumber(0, 1)),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = color,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
		}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		p.Parent = particleLayer
		particles[i] = {
			frame = p,
			x = rng:NextNumber(0, 1),
			y = rng:NextNumber(-0.05, 1.05),
			speed = rng:NextNumber(0.03, 0.085),
			sway = rng:NextNumber(0.01, 0.04),
			swaySpeed = rng:NextNumber(0.5, 1.6),
			phase = rng:NextNumber(0, math.pi * 2),
			life = rng:NextNumber(3.5, 7.5),
			age = rng:NextNumber(0, 7.5),
			drift = rng:NextNumber(-0.012, 0.012),
		}
	end

	local center = lNew("Frame", {
		Name = "Center",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.47),
		Size = UDim2.fromOffset(560, 420),
		BackgroundTransparency = 1,
	})
	center.Parent = root

	local moonContainer = lNew("Frame", {
		Name = "Moon",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 0),
		Size = UDim2.fromOffset(210, 210),
		BackgroundTransparency = 1,
	})
	moonContainer.Parent = center

	local nebula1 = lCircle(470, LC.accent, 0.93, 0)
	nebula1.Parent = moonContainer
	local nebula2 = lCircle(300, LC.accent, 0.9, 0)
	nebula2.Parent = moonContainer
	local glow3 = lCircle(206, Color3.fromHex("#3b82f6"), 0.9, 1)
	glow3.Parent = moonContainer
	local glow2 = lCircle(162, LC.accentLight, 0.84, 1)
	glow2.Parent = moonContainer
	local glow1 = lCircle(124, Color3.fromHex("#bfdbfe"), 0.66, 1)
	glow1.Parent = moonContainer

	local moonGroup = lNew("CanvasGroup", {
		Name = "MoonDisc",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(96, 96),
		BackgroundColor3 = LC.moon,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 2,
	}, {
		lNew("UICorner", { CornerRadius = UDim.new(1, 0) }),
		lNew("UIGradient", { Rotation = 45, Color = ColorSequence.new(LC.moon, LC.moonShade) }),
	})
	local cutout = lNew("Frame", {
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(34, -10),
		Size = UDim2.fromOffset(86, 86),
		BackgroundColor3 = LC.cut,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	cutout.Parent = moonGroup
	for _, c in ipairs({
		{ x = 20, y = 40, size = 7 },
		{ x = 31, y = 65, size = 5 },
		{ x = 15, y = 57, size = 4 },
		{ x = 26, y = 27, size = 3.5 },
	}) do
		lNew("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(c.x, c.y),
			Size = UDim2.fromOffset(c.size, c.size),
			BackgroundColor3 = Color3.fromHex("#c7dcff"),
			BackgroundTransparency = 0.35,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) }).Parent = moonGroup
	end
	moonGroup.Parent = moonContainer

	local orbits = {}
	for i, def in ipairs({
		{ rx = 116, ry = 46, speed = 0.9, phase = 0.4, size = 4 },
		{ rx = 100, ry = 40, speed = -0.7, phase = 2.1, size = 3 },
		{ rx = 128, ry = 52, speed = 0.55, phase = 4.0, size = 5 },
		{ rx = 92, ry = 36, speed = 1.15, phase = 5.3, size = 3 },
	}) do
		local core = lNew("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(105, 105),
			Size = UDim2.fromOffset(def.size, def.size),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.1,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		core.Parent = moonContainer
		local halo = lNew("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromOffset(def.size * 3.4, def.size * 3.4),
			BackgroundColor3 = Color3.fromHex("#93c5fd"),
			BackgroundTransparency = 0.8,
			BorderSizePixel = 0,
			ZIndex = 3,
		}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) })
		halo.Parent = moonContainer
		orbits[i] = { frame = core, halo = halo, rx = def.rx, ry = def.ry, speed = def.speed, phase = def.phase }
	end

	local title = lNew("TextLabel", {
		Name = "Title",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 222),
		Size = UDim2.fromOffset(520, 46),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 38,
		TextColor3 = LC.title,
		Text = "lunarium.space",
	}, {
		lNew("UIGradient", { Rotation = 90, Color = ColorSequence.new(LC.title, LC.titleShade) }),
		lNew("UIStroke", { Color = Color3.fromHex("#3b82f6"), Thickness = 1.5, Transparency = 0.35 }),
	})
	title.Parent = center

	lNew("TextLabel", {
		Name = "Subtitle",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 274),
		Size = UDim2.fromOffset(420, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 12,
		TextColor3 = LC.accentLight,
		Text = "P U B L I C   S C R I P T   H U B",
		Parent = center,
	})
	lNew("TextLabel", {
		Name = "Game",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 298),
		Size = UDim2.fromOffset(520, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 15,
		TextColor3 = Color3.fromHex("#c7d8f5"),
		Text = gameName or "Fisch",
		Parent = center,
	})

	local featureList = features or {}
	for i, feature in ipairs(featureList) do
		lNew("TextLabel", {
			Name = "Feature" .. i,
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 322 + (i - 1) * 21),
			Size = UDim2.fromOffset(520, 18),
			BackgroundTransparency = 1,
			RichText = true,
			Font = Enum.Font.Gotham,
			TextSize = 13,
			TextColor3 = LC.textDim,
			Text = string.format('<font color="#93c5fd">%s</font>  Â·  %s', feature[1], feature[2]),
			Parent = center,
		})
	end
	local featureOffset = #featureList > 0 and (#featureList * 21 + 8) or 0

	lNew("TextLabel", {
		Name = "Caption",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0.5, -210, 0, 323 + featureOffset),
		Size = UDim2.fromOffset(160, 16),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = LC.muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "L O A D I N G",
		Parent = center,
	})
	local percentLabel = lNew("TextLabel", {
		Name = "Percent",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(0.5, 210, 0, 321 + featureOffset),
		Size = UDim2.fromOffset(120, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		TextSize = 14,
		TextColor3 = LC.text,
		TextXAlignment = Enum.TextXAlignment.Right,
		Text = "0%",
		Parent = center,
	})
	local barBg = lNew("Frame", {
		Name = "Bar",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 344 + featureOffset),
		Size = UDim2.fromOffset(420, 12),
		BackgroundColor3 = Color3.fromHex("#0c1b36"),
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, {
		lNew("UICorner", { CornerRadius = UDim.new(1, 0) }),
		lNew("UIStroke", { Color = Color3.fromHex("#1e3a8a"), Thickness = 1, Transparency = 0.35 }),
	})
	barBg.Parent = center

	local fill = lNew("Frame", {
		Name = "Fill",
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = LC.cyan,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, { lNew("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	local fillGradient = lNew("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, LC.accent),
			ColorSequenceKeypoint.new(0.55, LC.cyan),
			ColorSequenceKeypoint.new(1, Color3.fromHex("#93c5fd")),
		}),
	})
	fillGradient.Parent = fill
	local shimmer = lNew("Frame", {
		Name = "Shimmer",
		Size = UDim2.new(0.32, 0, 1, 0),
		Position = UDim2.new(-0.4, 0, 0, 0),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
	}, {
		lNew("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0.35),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}),
	})
	shimmer.Parent = fill
	fill.Parent = barBg

	local statusLabel = lNew("TextLabel", {
		Name = "Status",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 366 + featureOffset),
		Size = UDim2.fromOffset(520, 20),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		TextSize = 14,
		TextColor3 = LC.textDim,
		Text = "Preparing...",
		TextTruncate = Enum.TextTruncate.AtEnd,
	})
	statusLabel.Parent = center

	gui.Parent = guiParent

	local controller = { alive = true, failed = false, progress = 0.05, target = 0.05 }
	local conn = nil

	function controller:SetStage(target, status)
		if not self.alive then
			return
		end
		self.target = math.clamp(target or self.target, 0, 1)
		if status then
			self.status = status
			if not self.failed then
				statusLabel.Text = status
			end
		end
	end

	function controller:SetStatus(status)
		if not self.alive or not status then
			return
		end
		self.status = status
		if not self.failed then
			statusLabel.Text = status
		end
	end

	function controller:GetProgress()
		return self.progress
	end

	function controller:Fail(message)
		if not self.alive then
			return
		end
		self.failed = true
		self.target = self.progress
		statusLabel.Text = tostring(message)
		statusLabel.TextColor3 = Color3.fromHex("#fca5a5")
		percentLabel.TextColor3 = Color3.fromHex("#fca5a5")
		fillGradient.Color = ColorSequence.new(Color3.fromHex("#b91c1c"), LC.error)
		shimmer.Visible = false
	end

	function controller:FadeOut(duration)
		if not self.alive then
			self:Destroy()
			return
		end
		self.alive = false
		if conn then
			pcall(function()
				conn:Disconnect()
			end)
			conn = nil
		end
		local tween = TweenService:Create(
			root,
			TweenInfo.new(duration or 0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ GroupTransparency = 1 }
		)
		tween:Play()
		tween.Completed:Wait()
		self:Destroy()
	end

	function controller:Destroy()
		if conn then
			pcall(function()
				conn:Disconnect()
			end)
			conn = nil
		end
		self.alive = false
		if gui then
			pcall(function()
				gui:Destroy()
			end)
			gui = nil
		end
		local entry = genv[LOADER_KEY]
		if type(entry) == "table" and entry.Loader == self then
			genv[LOADER_KEY] = nil
		end
	end

	local time = 0
	conn = RunService.RenderStepped:Connect(function(dt)
		if not controller.alive then
			return
		end
		dt = math.min(dt, 0.1)
		time += dt

		local diff = controller.target - controller.progress
		if diff > 0.0004 then
			controller.progress += diff * math.min(1, dt * 4.5)
			if controller.target - controller.progress < 0.0012 then
				controller.progress = controller.target
			end
		elseif diff < 0 then
			controller.progress = controller.target
		end

		local progress = math.clamp(controller.progress, 0, 1)
		fill.Size = UDim2.new(progress, 0, 1, 0)
		percentLabel.Text = string.format("%d%%", math.floor(progress * 100 + 0.5))
		shimmer.Position = UDim2.new(((time * 0.85) % 1.5) - 0.4, 0, 0, 0)

		local pulse = 0.5 + 0.5 * math.sin(time * 1.8)
		glow3.BackgroundTransparency = 0.9 - pulse * 0.07
		glow2.BackgroundTransparency = 0.84 - pulse * 0.09
		glow1.BackgroundTransparency = 0.66 - pulse * 0.09
		nebula1.BackgroundTransparency = 0.94 - pulse * 0.03
		nebula2.BackgroundTransparency = 0.91 - pulse * 0.04
		moonGroup.Rotation = math.sin(time * 0.8) * 3

		for i = 1, #stars do
			local s = stars[i]
			local alpha = s.base + math.sin(time * s.speed + s.phase) * s.amp
			s.frame.BackgroundTransparency = math.clamp(alpha, 0.05, 0.95)
		end

		for i = 1, #particles do
			local p = particles[i]
			p.age += dt
			if p.age >= p.life then
				p.age = 0
				p.x = rng:NextNumber(0, 1)
				p.y = 1.06
				p.life = rng:NextNumber(3.5, 7.5)
				p.speed = rng:NextNumber(0.03, 0.085)
				p.sway = rng:NextNumber(0.01, 0.04)
				p.swaySpeed = rng:NextNumber(0.5, 1.6)
				p.phase = rng:NextNumber(0, math.pi * 2)
				p.drift = rng:NextNumber(-0.012, 0.012)
			end
			p.y -= p.speed * dt
			local lifeT = p.age / p.life
			local alpha = math.sin(lifeT * math.pi)
			local twinkle = 0.75 + 0.25 * math.sin(time * 3 + p.phase)
			p.frame.BackgroundTransparency = math.clamp(1 - alpha * twinkle * 0.85, 0.05, 1)
			local px = p.x + math.sin(p.age * p.swaySpeed + p.phase) * p.sway + p.drift * p.age
			p.frame.Position = UDim2.fromScale(px, p.y)
		end

		for i = 1, #orbits do
			local o = orbits[i]
			local ang = time * o.speed + o.phase
			local x = 105 + math.cos(ang) * o.rx
			local y = 105 + math.sin(ang) * o.ry
			local depth = (math.sin(ang) + 1) * 0.5
			local z = depth > 0.5 and 4 or 1
			o.frame.Position = UDim2.fromOffset(x, y)
			o.halo.Position = UDim2.fromOffset(x, y)
			o.frame.ZIndex = z
			o.halo.ZIndex = z
			o.frame.BackgroundTransparency = 0.1 + (1 - depth) * 0.5
			o.halo.BackgroundTransparency = 0.72 + (1 - depth) * 0.2
		end
	end)

	return controller
end





for _, key in ipairs({ SCRIPT_KEY, OLD_SCRIPT_KEY }) do
	local old = genv[key]
	if type(old) == "table" and type(old.Unload) == "function" then
		pcall(old.Unload)
	end
end


do
	local prev = genv[LOADER_KEY]
	if type(prev) == "table" and type(prev.Destroy) == "function" then
		pcall(prev.Destroy)
	end
	loader = nil
end

local function startupFail(message, detail)
	warn(string.format("[%s] %s: %s", SCRIPT_NAME, message, tostring(detail)))
	if loader then
		loader:Fail(message .. "  Â·  " .. tostring(detail))
		task.wait(2.2)
		loader:FadeOut(0.4)
		loader = nil
	end
end

if loader then
	loader:SetStage(0.24, "Loading interface...")
end
local okFetch, winduiSource = pcall(function()
	return game:HttpGet(WINDUI_URL)
end)
if not okFetch or type(winduiSource) ~= "string" then
	startupFail("Download failed", winduiSource)
	return
end

if loader then
	loader:SetStage(0.55, string.format("Downloaded %.0f KB  Â·  compiling...", #winduiSource / 1024))
end
local winduiChunk, compileErr = loadstring(winduiSource)
if not winduiChunk then
	startupFail("Compile error", compileErr)
	return
end

if loader then
	loader:SetStage(0.63, "Starting interface...")
end
local okExec, winduiResult = pcall(winduiChunk)
if not okExec or type(winduiResult) ~= "table" then
	startupFail("Interface error", winduiResult)
	return
end
WindUI = winduiResult
if loader then
	loader:SetStage(0.72, "Building menu...")
end

pcall(function()
	WindUI:AddTheme({
		Name = "Lunarium Blue",
		Accent = Color3.fromHex("#2563eb"),
		Dialog = Color3.fromHex("#0c1e42"),
		Text = Color3.fromHex("#e6f0ff"),
		Placeholder = Color3.fromHex("#6ea8ff"),
		Background = Color3.fromHex("#060d1c"),
		Button = Color3.fromHex("#1d4ed8"),
		Icon = Color3.fromHex("#60a5fa"),
		Toggle = Color3.fromHex("#3b82f6"),
		Slider = Color3.fromHex("#38bdf8"),
		Checkbox = Color3.fromHex("#38bdf8"),
		PanelBackground = Color3.fromHex("#0f1d38"),
		PanelBackgroundTransparency = 0.85,
		ElementBackground = Color3.fromHex("#142544"),
		ElementBackgroundTransparency = 0,
	})
	WindUI:SetTheme("Lunarium Blue")
end)

local okWindow, windowResult = pcall(function()
	return WindUI:CreateWindow({
		Title = "lunarium.space",
		Author = "Fisch",
		Folder = "lunarium",
		Icon = "moon",
		Theme = "Lunarium Blue",
		Size = UDim2.fromOffset(760, 580),
		ToggleKey = Enum.KeyCode.RightShift,
		Resizable = true,
		NewElements = true,
		Topbar = { Height = 44, ButtonsType = "Mac" },
	})
end)
if not okWindow or not windowResult then
	startupFail("Menu error", windowResult)
	return
end
Window = windowResult
if loader then
	loader:SetStage(0.84, "Loading features...")
end



local TAB_BAR_HEIGHT = 42
local addTab

do
	local ui = Window.UIElements
	local side = ui.SideBar
	local container = ui.SideBarContainer
	local mainBar = ui.MainBar
	local mainFrame = ui.Main.Main
	local topbar = mainFrame:FindFirstChild("Topbar")
	local topH = 44
	if topbar and topbar:IsA("GuiObject") then
		topH = topbar.AbsoluteSize.Y > 0 and topbar.AbsoluteSize.Y or topH
	end

	container.Visible = false
	container.Size = UDim2.new(0, 0, 1, -topH)
	mainBar.Size = UDim2.new(1, 0, 1, -(topH + TAB_BAR_HEIGHT))
	mainBar.Position = UDim2.new(1, 0, 1, 0)

	side.Parent = mainFrame
	side.Name = "TopTabs"
	side.AnchorPoint = Vector2.new(0, 0)
	side.Position = UDim2.new(0, 0, 0, topH)
	side.Size = UDim2.new(1, -64, 0, TAB_BAR_HEIGHT)
	side.BackgroundTransparency = 1
	side.BorderSizePixel = 0
	side.ScrollingDirection = Enum.ScrollingDirection.X
	side.AutomaticCanvasSize = Enum.AutomaticSize.X
	side.CanvasSize = UDim2.new(0, 0, 0, 0)
	side.CanvasPosition = Vector2.new(0, 0)
	side.ScrollBarThickness = 3
	side.ScrollBarImageColor3 = Color3.fromHex("#2563eb")
	side.ScrollBarImageTransparency = 0.2
	side.ElasticBehavior = Enum.ElasticBehavior.Never
	side.ClipsDescendants = true
	side.ZIndex = 2

	local pad = side:FindFirstChildOfClass("UIPadding")
	if pad then
		pad.PaddingLeft = UDim.new(0, 8)
		pad.PaddingRight = UDim.new(0, 8)
		pad.PaddingTop = UDim.new(0, 0)
		pad.PaddingBottom = UDim.new(0, 0)
	end

	local frame = side:FindFirstChild("Frame")
	if frame then
		frame.AnchorPoint = Vector2.new(0, 0)
		frame.Position = UDim2.new(0, 0, 0, 0)
		frame.Size = UDim2.new(0, 0, 1, 0)
		frame.AutomaticSize = Enum.AutomaticSize.X
		frame.BackgroundTransparency = 1
		frame.ClipsDescendants = false
		local list = frame:FindFirstChildOfClass("UIListLayout")
		if list then
			list.FillDirection = Enum.FillDirection.Horizontal
			list.SortOrder = Enum.SortOrder.LayoutOrder
			list.HorizontalAlignment = Enum.HorizontalAlignment.Left
			list.VerticalAlignment = Enum.VerticalAlignment.Center
			list.Padding = UDim.new(0, 4)
		end
	end

	local function scrollTabs(delta)
		local maxScroll = math.max(0, side.AbsoluteCanvasSize.X - side.AbsoluteWindowSize.X)
		local nextX = math.clamp(side.CanvasPosition.X + delta, 0, maxScroll)
		side.CanvasPosition = Vector2.new(nextX, 0)
	end

	local arrows = Instance.new("Frame")
	arrows.Name = "TabScrollArrows"
	arrows.BackgroundTransparency = 1
	arrows.AnchorPoint = Vector2.new(1, 0)
	arrows.Position = UDim2.new(1, -8, 0, topH + 5)
	arrows.Size = UDim2.new(0, 52, 0, 32)
	arrows.ZIndex = 6
	arrows.Parent = mainFrame

	local arrowList = Instance.new("UIListLayout")
	arrowList.FillDirection = Enum.FillDirection.Horizontal
	arrowList.SortOrder = Enum.SortOrder.LayoutOrder
	arrowList.HorizontalAlignment = Enum.HorizontalAlignment.Right
	arrowList.VerticalAlignment = Enum.VerticalAlignment.Center
	arrowList.Padding = UDim.new(0, 4)
	arrowList.Parent = arrows

	local function makeArrow(text, order, delta)
		local btn = Instance.new("TextButton")
		btn.Name = order == 1 and "ScrollLeft" or "ScrollRight"
		btn.LayoutOrder = order
		btn.Size = UDim2.new(0, 24, 0, 32)
		btn.BackgroundColor3 = Color3.fromHex("#142544")
		btn.BackgroundTransparency = 0.1
		btn.BorderSizePixel = 0
		btn.Text = text
		btn.TextColor3 = Color3.fromHex("#93c5fd")
		btn.TextSize = 20
		btn.Font = Enum.Font.GothamBold
		btn.AutoButtonColor = true
		btn.ZIndex = 6
		btn.Parent = arrows
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = btn
		btn.Activated:Connect(function()
			scrollTabs(delta)
		end)
		return btn
	end
	makeArrow("<", 1, -190)
	makeArrow(">", 2, 190)

	addTab = function(spec)
		local tab = Window:Tab(spec)
		local btn = tab and tab.UIElements and tab.UIElements.Main
		if btn then
			local title = tostring(spec.Title or tab.Title or "")
			local width = math.clamp(58 + #title * 7.8, 86, 196)
			btn.Size = UDim2.new(0, width, 0, 0)
			btn.AutomaticSize = Enum.AutomaticSize.Y
			btn.LayoutOrder = tab.Index or 0
			btn.ZIndex = 4
			local tabFrame = btn:FindFirstChild("Frame")
			local label = tabFrame and tabFrame:FindFirstChildOfClass("TextLabel")
			if label then
				label.TextWrapped = false
				label.TextTruncate = Enum.TextTruncate.None
			end
		end
		return tab
	end
end

local function notify(title, content, icon, duration, robloxToast)
	if not running then
		return
	end
	pcall(function()
		WindUI:Notify({
			Title = title,
			Content = content,
			Icon = icon or "info",
			Duration = duration or 5,
		})
	end)
	if robloxToast then
		task.spawn(function()
			pcall(function()
				StarterGui:SetCore("SendNotification", {
					Title = title,
					Text = content,
					Duration = duration or 5,
				})
			end)
		end)
	end
end





local function addToggle(parent, flag, title, desc, callback, noFlag)
	local default = DEFAULTS[flag]
	local el = parent:Toggle({
		Title = title,
		Desc = desc,
		Value = default,
		Flag = (not noFlag) and flag or nil,
		Callback = function(value)
			cfg[flag] = value
			if suppress > 0 then
				return
			end
			if callback then
				callback(value)
			end
			scheduleSave()
		end,
	})
	elements[flag] = { kind = "toggle", el = el, default = default }
	return el
end

local function addSlider(parent, flag, title, desc, min, max, step, callback)
	local default = DEFAULTS[flag]
	local el = parent:Slider({
		Title = title,
		Desc = desc,
		Value = { Min = min, Max = max, Default = default },
		Step = step,
		Flag = flag,
		Callback = function(value)
			local previous = cfg[flag]
			cfg[flag] = value
			if suppress > 0 then
				return
			end
			if callback then
				callback(value, previous)
			end
			scheduleSave()
		end,
	})
	elements[flag] = { kind = "slider", el = el, default = default, min = min, max = max, step = step }
	return el
end

local function addDropdown(parent, flag, title, desc, values, callback)
	local default = DEFAULTS[flag]
	local el = parent:Dropdown({
		Title = title,
		Desc = desc,
		Values = values,
		Value = default,
		Flag = flag,
		Callback = function(value)
			cfg[flag] = value
			if suppress > 0 then
				return
			end
			if callback then
				callback(value)
			end
			scheduleSave()
		end,
	})
	elements[flag] = { kind = "dropdown", el = el, default = default }
	return el
end

local function addKeybind(parent, flag, title, desc)
	local default = DEFAULTS[flag]
	local el = parent:Keybind({
		Title = title,
		Desc = desc,
		Value = default,
		Flag = flag,
		Callback = function()
			
			
		end,
	})
	elements[flag] = { kind = "keybind", el = el, default = default }
	return el
end

local function setToggleProgrammatic(flag, value)
	local info = elements[flag]
	local previous = cfg[flag]
	cfg[flag] = value
	if info and info.kind == "toggle" then
		
		
		if previous ~= value or info.el.Value ~= value then
			pcall(function()
				info.el:Set(value, false, false)
			end)
		end
	end
end

local function setSliderProgrammatic(flag, value)
	local info = elements[flag]
	cfg[flag] = value
	if info and info.kind == "slider" then
		suppress += 1
		pcall(function()
			info.el:Set(value)
		end)
		suppress -= 1
	end
end

local function setDropdownProgrammatic(flag, value)
	local info = elements[flag]
	cfg[flag] = value
	if info and info.kind == "dropdown" then
		suppress += 1
		pcall(function()
			info.el:Select(value)
		end)
		suppress -= 1
	end
end


suppress += 1






local overviewTab = addTab({ Title = "Overview", Icon = "house" })
local overviewHero = overviewTab:Section({ Title = "lunarium.space" })
heroPara = overviewHero:Paragraph({
	Title = "Fisch hub",
	Desc = "Auto Fish, teleport to players, Forsaken Shores levers + TNT, lever ESP and Grandpa Horseshoe Crab ESP + harpoon automation.\nPress RightShift to open or close this menu. Unload lives in Settings.",
})
local overviewQuick = overviewTab:Section({ Title = "Quick Actions" })
overviewQuick:Button({
	Title = "Start auto-catch",
	Desc = "Targets Grandpa Horseshoe Crab only unless regular targeting is enabled",
	Icon = "circle-play",
	Callback = function()
		startAutomation()
	end,
})
overviewQuick:Button({
	Title = "Stop auto-catch",
	Desc = "Finishes any minigame already in progress, then restores position",
	Icon = "circle-pause",
	Callback = function()
		stopAutomation()
	end,
})
overviewQuick:Button({
	Title = "Refresh ESP targets",
	Desc = "Force a roaming fish rescan",
	Icon = "refresh-cw",
	Callback = function()
		refreshESP()
		refreshDetectedUI()
	end,
})
local overviewLive = overviewTab:Section({ Title = "Live Status" })
overviewStatus = overviewLive:Paragraph({ Title = "Automation", Desc = "Idle - automation is off." })
overviewStats = overviewLive:Paragraph({ Title = "Session", Desc = "Caught 0  |  Failed 0  |  Attempts 0" })
overviewDetected = overviewLive:Paragraph({ Title = "Detected", Desc = "Scanning..." })




local grandpaTab = addTab({ Title = "Grandpa Crab", Icon = "anchor" })



local espMaster = grandpaTab:Section({
	Title = "Grandpa Horseshoe Crab ESP",
	Desc = "Dedicated ESP area for Grandpa Horseshoe Crab. Master switches, live tracking and alerts live here; visual settings are grouped below.",
	Icon = "scan-eye",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(espMaster, "espEnabled", "ESP enabled", "Master switch for all 2D overlays and 3D highlights")
addToggle(espMaster, "espIncludeRegular", "Also track regular Horseshoe Crab", "Off by default; useful for testing or optional farming", function()
	refreshESP()
end)
addToggle(espMaster, "espAlert", "Grandpa spawn alert", "WindUI toast + Roblox notification when a new Grandpa spawns")
espTracked = espMaster:Paragraph({ Title = "Tracked", Desc = "Scanning..." })

local espVisuals = grandpaTab:Section({ Title = "ESP Â· Visuals", Icon = "eye" })
addToggle(espVisuals, "espBox", "Box", "2D box around the fish hitbox")
addToggle(espVisuals, "espFill", "Box fill", "Translucent fill inside the box")
addToggle(espVisuals, "espName", "Name + rarity", "Name tag with rarity above the box")
addToggle(espVisuals, "espDistance", "Distance", "Live distance below the box, with [IN RANGE] when applicable")
addToggle(espVisuals, "espTracer", "Tracer line", "Line from the bottom of the screen to the target")
addToggle(espVisuals, "espHighlight", "3D highlight (chams)", "Always-on-top Highlight on the fish model")
addToggle(espVisuals, "espArrows", "Off-screen arrows", "Edge arrows pointing at tracked fish outside the view")

local espAppearance = grandpaTab:Section({ Title = "ESP Â· Appearance", Icon = "palette" })
addDropdown(espAppearance, "espColor", "Grandpa color", "Color used for Grandpa Horseshoe Crab ESP", COLOR_NAMES, function(value)
	grandpaColor = COLOR_BY_NAME[value] or COLOR_PRESETS[1].color
end)
addSlider(espAppearance, "espTextSize", "Text size", "Name and distance text size", 10, 28, 1)

local espRange = grandpaTab:Section({ Title = "ESP Â· Range Highlight", Icon = "ruler" })
addToggle(espRange, "espRangeTint", "Green when in range", "Tint tracked fish green when inside your harpoon range")
addToggle(espRange, "espRangeAuto", "Auto-detect owned range", "Use the highest range harpoon gun you own", function(value)
	if value then
		syncHarpoonRange(true, false)
	end
end)
addSlider(espRange, "espRangeDist", "Harpoon range", "Manual range in studs; moving this switches auto-detect off", 20, 500, 10, function(value, previous)
	if configLoading or suppress > 0 then
		return
	end
	if previous ~= nil and value ~= previous and cfg.espRangeAuto then
		setToggleProgrammatic("espRangeAuto", false)
	end
end)
harpoonInfoEsp = espRange:Paragraph({ Title = "Owned harpoon", Desc = "Scanning owned harpoon guns..." })
espRange:Button({
	Title = "Use detected range",
	Desc = "Re-read your best owned harpoon and apply its range",
	Icon = "scan-eye",
	Callback = function()
		setToggleProgrammatic("espRangeAuto", true)
		syncHarpoonRange(true, false)
		scheduleSave()
	end,
})

local espFilters = grandpaTab:Section({ Title = "ESP Â· Filters", Icon = "list-filter" })
addSlider(espFilters, "espMaxDist", "Max ESP distance", "Hide tracked fish farther than this", 100, 5000, 50)
addToggle(espFilters, "espNearestOnly", "Nearest only", "Only draw the closest tracked fish")


local harpoonTab = addTab({ Title = "Harpoon", Icon = "fish" })
local harpoonLoadout = harpoonTab:Section({ Title = "Harpoon Loadout" })
harpoonInfoTab = harpoonLoadout:Paragraph({ Title = "Best owned harpoon", Desc = "Scanning owned harpoon guns..." })
harpoonLoadout:Button({
	Title = "Refresh owned harpoons",
	Desc = "Re-scan character and backpack for harpoon guns",
	Icon = "refresh-cw",
	Callback = function()
		updateHarpoonUI()
		syncHarpoonRange(false, true)
		notify("Harpoon scan", "Owned harpoon guns refreshed.", "anchor", 3, false)
	end,
})
addToggle(harpoonLoadout, "autoUseBestHarpoon", "Auto-equip highest-range harpoon", "On: always use the highest Range gun you own. Off: keep your current harpoon if one is equipped.")
local harpoonNotes = harpoonTab:Section({ Title = "Notes" })
harpoonNotes:Paragraph({
	Title = "Auto-catch",
	Desc = "Fires your harpoon and plays the minigame for you.",
})


local autoControl = grandpaTab:Section({
	Title = "Grandpa Horseshoe Crab Automation",
	Desc = "Dedicated automation area for Grandpa Horseshoe Crab. Quick control, status and stats live here; detailed settings are grouped below.",
	Icon = "crosshair",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(autoControl, "autoEnabled", "Enable auto-catch (start / stop)", "Grandpa Horseshoe Crab only by default", function(value)
	if value then
		startAutomation()
	else
		stopAutomation()
	end
end, true)
addToggle(autoControl, "autoTargetRegular", "Also target regular Horseshoe Crab", "Off by default. Enable for full-loop testing or optional farming.", function()
	refreshESP()
end)
autoStatus = autoControl:Paragraph({ Title = "Status", Desc = "Idle - automation is off." })
autoStats = autoControl:Paragraph({ Title = "Session Stats", Desc = "Caught 0  |  Failed 0  |  Attempts 0" })

local autoPosition = grandpaTab:Section({ Title = "Automation Â· Positioning", Icon = "move" })
addDropdown(autoPosition, "autoTeleportMode", "Teleport style", "Smooth = quick stepped move, Instant = single pivot", { "Smooth", "Instant" })
addSlider(autoPosition, "autoMaxDistance", "Max target distance", "Ignore targets farther than this from your character", 50, 1000, 10)
addToggle(autoPosition, "autoRestore", "Restore position & tool", "Return to where you were and re-equip your original tool after each attempt")

local autoMinigame = grandpaTab:Section({ Title = "Automation Â· Minigame", Icon = "mouse-pointer-click" })
addToggle(autoMinigame, "autoClickEnabled", "Auto-play harpoon minigame", "Clicks pull buttons on any active harpoon minigame, including manual shots. Required for auto-catch.", function(value)
	if not value and cfg.autoEnabled then
		stopAutomation()
		notify("Auto-catch stopped", "Minigame auto-play is required for auto-catch.", "triangle-alert", 4, false)
	end
end)
autoMinigame:Paragraph({
	Title = "Safe stop behavior",
	Desc = "Switching auto-catch off after firing still finishes the current minigame. Unloading stops immediately.",
})

local autoHuman = grandpaTab:Section({ Title = "Automation Â· Humanization", Icon = "sliders-horizontal" })
addToggle(autoHuman, "autoHumanize", "Randomized timing + stand variation", "When off, automation uses fast, fixed micro-delays")
addSlider(autoHuman, "autoReactionMin", "Min reaction delay", "Seconds between equipping and firing (humanized)", 0.04, 0.60, 0.01, function(value)
	if not configLoading and value > cfg.autoReactionMax then
		setSliderProgrammatic("autoReactionMax", value)
	end
end)
addSlider(autoHuman, "autoReactionMax", "Max reaction delay", "Seconds between equipping and firing (humanized)", 0.08, 0.90, 0.01, function(value)
	if not configLoading and value < cfg.autoReactionMin then
		setSliderProgrammatic("autoReactionMin", value)
	end
end)
addSlider(autoHuman, "autoClickMin", "Min button click delay", "Delay before clicking a newly spawned pull button", 0.04, 0.40, 0.01, function(value)
	if not configLoading and value > cfg.autoClickMax then
		setSliderProgrammatic("autoClickMax", value)
	end
end)
addSlider(autoHuman, "autoClickMax", "Max button click delay", "Delay before clicking a newly spawned pull button", 0.08, 0.60, 0.01, function(value)
	if not configLoading and value < cfg.autoClickMin then
		setSliderProgrammatic("autoClickMin", value)
	end
end)

local autoCooldowns = grandpaTab:Section({ Title = "Automation Â· Cooldowns", Icon = "timer" })
addSlider(autoCooldowns, "autoBetweenDelay", "Delay between attempts", "Seconds to wait after a failed or lost attempt", 0.2, 3.0, 0.1)
addSlider(autoCooldowns, "autoFailCooldown", "Failed target cooldown", "Seconds before retrying the same failed target", 2, 30, 1)


local fishTab = addTab({ Title = "Auto Fish", Icon = "fish" })
local fishControl = fishTab:Section({
	Title = "Auto Fish",
	Desc = "Equips a rod, casts, plays the fishing minigame and reels in, one fish after another.",
	Icon = "fish",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(fishControl, "fishEnabled", "Enable Auto Fish (start / stop)", "Runs the full fish loop until switched off", function(value)
	if value then
		if fang.running and stopFangAuto then
			stopFangAuto("Auto Fish switched to manual", true)
		end
		if moneyFarm.running and stopMoneyFarm then
			stopMoneyFarm("Auto Fish switched to manual", true)
		end
		if apollo.running and stopApolloAuto then
			stopApolloAuto("Auto Fish switched to manual", true)
		end
		startAutoFish()
	else
		if fang.running and stopFangAuto then
			stopFangAuto("Auto Fish stopped", true)
		elseif moneyFarm.running and stopMoneyFarm then
			stopMoneyFarm("Auto Fish stopped")
		elseif apollo.running and stopApolloAuto then
			stopApolloAuto("Auto Fish stopped")
		else
			stopAutoFish()
		end
	end
end, true)
addDropdown(fishControl, "fishPreset", "Preset", "Legit plays the minigame for you. Blatant (risky) finishes it instantly.", { "Legit", "Blatant (risky)" }, function(value)
	if fish.running then
		notify("Auto Fish preset", "Now using " .. tostring(value) .. ".", "fish", 3, false)
	end
end)
fishStatus = fishControl:Paragraph({ Title = "Status", Desc = "Idle - Auto Fish is off." })
fishStatsLabel = fishControl:Paragraph({ Title = "Session", Desc = "Caught 0  |  Lost 0  |  Perfect 0  |  Casts 0" })

local fishSetup = fishTab:Section({ Title = "Casting & Shake", Icon = "anchor" })
addSlider(fishSetup, "fishCastPower", "Cast power", "Power sent with each cast", 40, 100, 1)
addSlider(fishSetup, "fishCastDelay", "Delay between casts", "Seconds to rest after each fish", 0.3, 5.0, 0.1)
addToggle(fishSetup, "fishAutoShake", "Auto shake (LureShake)", "Clicks the on-screen shake button during LureShake minigames")
addToggle(fishSetup, "fishHumanize", "Humanized timing", "Small random delays on casts, shakes and Blatant finishes")

local fishHelp = fishTab:Section({ Title = "Presets", Icon = "info", Opened = false })
fishHelp:Paragraph({
	Title = "Legit",
	Desc = "Plays the minigame for you, keeps the fish centred and banks charges. Low risk.",
})
fishHelp:Paragraph({
	Title = "Blatant (risky)",
	Desc = "Instant catch the moment the reel starts. Fastest results, higher risk. Use at your own risk.",
})

local hudSection = fishTab:Section({ Title = "On-screen status", Icon = "eye" })
addToggle(hudSection, "hudEnabled", "Show on-screen status", "Always-on pill with what Auto Fish and the levers are doing, including Shaking")
hudSection:Paragraph({
	Title = "STOP button",
	Desc = "The pill has a STOP button that switches Auto Fish, the Money Farm and lever automation off instantly.",
})


local moneyTab = addTab({ Title = "Money Farm", Icon = "banknote" })
local moneySection = moneyTab:Section({
	Title = "Auto Money Farm",
	Desc = "Farms a popular money spot, sells your fish automatically and shows real C$ earned and C$ per hour.",
	Icon = "banknote",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(moneySection, "moneyAutoSell", "Auto-sell fish", "Sells every fish you catch during the farm (including rare expensive ones) and counts the C$ you actually receive. Fish already in your inventory are never sold.")
addToggle(moneySection, "moneyUseTotems", "Use owned luck totems", "Pops the method's luck totems at the spot when they are in your backpack (consumes them)")
moneyStatusPara = moneySection:Paragraph({ Title = "Status", Desc = "Idle - Money Farm is off." })
moneyStatsPara = moneySection:Paragraph({ Title = "Live stats", Desc = "Earned 0 C$  |  0 C$/hour  |  0 sales  |  0 catches  |  Session 0s" })

local moneyMethodsSection = moneyTab:Section({
	Title = "Money methods",
	Desc = "Popular money spots with toggles. Turning one on starts fishing + auto-selling there and turns the others off.",
	Icon = "coins",
	Opened = true,
})
local function addMoneyMethod(flag, methodId, title, desc)
	addToggle(moneyMethodsSection, flag, title, desc, function(value)
		if value then
			if startMoneyFarm then
				startMoneyFarm(methodId)
			end
		elseif moneyFarm.running and moneyFarm.method == methodId then
			if stopMoneyFarm then
				stopMoneyFarm("Switched off")
			end
		else
			setToggleProgrammatic(flag, false)
		end
	end)
end
addMoneyMethod("moneyFarmLivingGarden", "living", "Living Garden", "Top late-game money spot - Living Garden pond with Northstar Borealis + Clearcast totems (when owned) and auto-sell")
addMoneyMethod("moneyFarmCastaway", "castaway", "Castaway Cliffs", "Cliff pond fishing with auto-sell (low-value spot, Living Garden pays far more)")
addMoneyMethod("moneyFarmDepths", "depths", "The Depths", "Deep cave pool fishing with auto-sell (low-value spot, Living Garden pays far more)")

local moneyHelp = moneyTab:Section({ Title = "Info", Icon = "info", Opened = false })
moneyHelp:Paragraph({
	Title = "Real stats",
	Desc = "Earned C$, C$ per hour, sales, catches and average per catch are tracked live from the C$ you actually receive when fish are sold.",
})
moneyHelp:Paragraph({
	Title = "Auto-sell",
	Desc = "The farm sells only the fish it catches during the session - including rare and expensive ones such as Petal Ray, Orchid Anglerfish, Garden Crab and Flower Guardian. Fish that were already in your inventory (favourited or not) are never touched, and the last catch is flushed when you stop.",
})
moneyHelp:Paragraph({
	Title = "Rate",
	Desc = "C$ per hour is a rolling 60 second window over the C$ you actually received, so it settles after the first minute instead of showing inflated numbers.",
})
moneyHelp:Paragraph({
	Title = "Totems",
	Desc = "When 'Use owned luck totems' is on, the Living Garden method pops your Northstar Borealis and Clearcast totems if they are in your backpack. Each is consumed once.",
})
moneyHelp:Paragraph({
	Title = "Methods",
	Desc = "Living Garden (top money spot), Castaway Cliffs and The Depths. Each method teleports you to a fishing spot on the shore, casts, reels and sells for you.",
})


local tpTab = addTab({ Title = "Teleport", Icon = "moon-star" })
tpSection = tpTab:Section({
	Title = "Teleport to Player",
	Desc = "Pick a player below to teleport right next to them. Locked zones answer antizone.",
	Icon = "move",
	Opened = true,
})
addToggle(tpSection, "tpCheckUnlock", "Zone unlock check (antizone)", "On: blocks teleports to zones you have not unlocked yet and says antizone")
tpSection:Button({
	Title = "Refresh player list",
	Desc = "Re-scan who is in the server",
	Icon = "refresh-cw",
	Callback = function()
		refreshPlayerList(true)
	end,
})
tpPlayersPara = tpSection:Paragraph({ Title = "Players", Desc = "Scanning players..." })
tpStatusPara = tpSection:Paragraph({ Title = "Status", Desc = "Teleport idle." })

local tpHelp = tpTab:Section({ Title = "Notes", Icon = "info", Opened = false })
tpHelp:Paragraph({
	Title = "Unlock check",
	Desc = "A zone counts as unlocked when you have discovered it. If the target player is in a zone you have not unlocked, the teleport is blocked and the status says antizone.",
})
tpState.auroraSection = tpTab:Section({
	Title = "Aurora Totem Hunter",
	Desc = "Automatically finds the scattered Aurora Totem purchase spots around the map, teleports to them, confirms the 500,000 C$ purchase and repeats as the totem relocates, plus buys Aurora Totems from Kaito's weekly shop (150,000 C$). Locked zones are blocked with antizone.",
	Icon = "moon-star",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(tpState.auroraSection, "auroraAutoEnabled", "Auto-find & buy Aurora Totems around the map", "Scans the world's interactables for the scatter Aurora Totem, teleports to it if the zone is unlocked, fires its prompt and confirms the purchase, then follows it to its next random location. Stops after the selected number of new Aurora Totems or when you run out of C$ / the totem is in a locked zone.", function(value)
	if value then
		if tpState.auroraStart then
			tpState.auroraStart()
		end
	else
		if tpState.auroraStop then
			tpState.auroraStop("Stopped")
		end
	end
end, true)
addToggle(tpState.auroraSection, "auroraBuyKaito", "Buy Aurora Totems from Kaito's weekly shop too", "Also buys any Aurora Totem in stock at Kaito's weekly shop in Skycrest (150,000 C$ each) before hunting the in-world Aurora Totem.")
addSlider(tpState.auroraSection, "auroraStopAfter", "Stop after this many new Aurora Totems", "The Aurora Totem Hunter stops once you own this many more Aurora Totems than when you started.", 1, 25, 1)
tpState.auroraSection:Button({
	Title = "Find & buy Aurora Totem now",
	Desc = "One pass: finds the current Aurora Totem, teleports to it (if the zone is unlocked) and buys it for 500,000 C$.",
	Icon = "moon-star",
	Callback = function()
		if tpState.auroraBuyNow then
			tpState.auroraBuyNow()
		end
	end,
})
tpState.auroraStatusPara = tpState.auroraSection:Paragraph({ Title = "Status", Desc = "Idle - Aurora Totem Hunter is off." })
tpState.auroraInfoPara = tpState.auroraSection:Paragraph({ Title = "Aurora Totems", Desc = "Aurora Totems: 0 | C$: 0" })
tpState.locOptions = {}
for _, e in ipairs(tpState.locationData) do
	tpState.locOptions[#tpState.locOptions + 1] = e.name
end
tpState.npcOptions = {}
for _, e in ipairs(tpState.npcData) do
	tpState.npcOptions[#tpState.npcOptions + 1] = e.label
end
tpState.worldSection = tpTab:Section({
	Title = "Teleport to Locations & NPCs",
	Desc = string.format("%d locations and %d NPCs around the map. Pick one from the dropdowns and press the button - locked zones are blocked with antizone when the zone unlock check is on.", #tpState.locationData, #tpState.npcData),
	Icon = "map-pin",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addDropdown(tpState.worldSection, "tpLocTarget", "Location", "Choose an island, area, cave or landmark to teleport to.", tpState.locOptions)
tpState.worldSection:Button({
	Title = "Teleport to selected location",
	Desc = "Teleports to the selected location if its zone is unlocked (otherwise antizone).",
	Icon = "map-pin",
	Callback = function()
		if tpState.tpLocationGo then
			tpState.tpLocationGo()
		end
	end,
})
addDropdown(tpState.worldSection, "tpNpcTarget", "NPC", "Choose an NPC to teleport next to.", tpState.npcOptions)
tpState.worldSection:Button({
	Title = "Teleport to selected NPC",
	Desc = "Teleports next to the selected NPC if their zone is unlocked (otherwise antizone).",
	Icon = "map-pin",
	Callback = function()
		if tpState.tpNpcGo then
			tpState.tpNpcGo()
		end
	end,
})
tpState.worldInfoPara = tpState.worldSection:Paragraph({ Title = "Directory", Desc = string.format("Locations: %d | NPCs: %d | Zone unlock check follows the antizone toggle above.", #tpState.locationData, #tpState.npcData) })


local fsTab = addTab({ Title = "Forsaken Shores", Icon = "zap" })
local leverSection = fsTab:Section({
	Title = "Forsaken Shores Levers + TNT",
	Desc = "Pulls the levers you still need, grabs the TNT and adds ESP to the levers.",
	Icon = "zap",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(leverSection, "leverAutoEnabled", "Auto-pull levers + grab TNT", "Only touches levers that are not pulled yet, grabs the TNT when the vault opens, then returns you", function(value)
	if value then
		startLeverAuto()
	else
		stopLeverAuto()
	end
end, true)
addToggle(leverSection, "leverEspEnabled", "Lever ESP", "Boxes, names and distance for the five Forsaken Shores levers")
leverStatusPara = leverSection:Paragraph({ Title = "Status", Desc = "Levers idle." })
leverSection:Button({
	Title = "Refresh lever scan",
	Desc = "Re-scan the Forsaken Shores lever room",
	Icon = "refresh-cw",
	Callback = function()
		refreshLeverTargets(true)
		notify("Lever scan", "Forsaken Shores levers rescanned.", "zap", 3, false)
	end,
})

local leverHelp = fsTab:Section({ Title = "Notes", Icon = "info", Opened = false })
leverHelp:Paragraph({
	Title = "Auto-pull",
	Desc = "Only levers you have not pulled yet are used. When the vault opens, the TNT is grabbed and you are put back where you started.",
})
leverHelp:Paragraph({
	Title = "Lever ESP",
	Desc = "Gold = not pulled yet, green = already pulled.",
})


local rodsTab = addTab({ Title = "Rods", Icon = "trophy" })


local fangSection = rodsTab:Section({
	Title = "Rod of the Forgotten Fang",
	Desc = "Automates getting the Rod Of The Forgotten Fang: fishes the Ancient Isle ocean for 2x Meg's Fang and 2x Meg's Spine, then crafts the rod at the Ancient Archives.",
	Icon = "trophy",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(fangSection, "fangAutoEnabled", "Auto-get Rod of the Forgotten Fang", "Fishes the Ancient Isle ocean until Meg's Fang x2 and Meg's Spine x2 drop, then crafts the rod (needs 1 Lunar Thread and 500,000 C$).", function(value)
	if value then
		if startFangAuto then
			startFangAuto()
		end
	else
		if stopFangAuto then
			stopFangAuto("Switched off")
		end
	end
end, true)
fangStatusPara = fangSection:Paragraph({ Title = "Status", Desc = "Idle - Forgotten Fang automation is off." })
fangMatsPara = fangSection:Paragraph({ Title = "Progress", Desc = "Meg's Fang 0/2  |  Meg's Spine 0/2  |  Lunar Thread 0/1  |  Coins -" })
fangSection:Button({
	Title = "Go to Ancient Isle fishing spot",
	Desc = "Teleport to the Ancient Isle ocean spot used by the automation",
	Icon = "map-pin",
	Callback = function()
		if fangTeleportToSpot then
			fangTeleportToSpot()
		end
	end,
})
fangSection:Button({
	Title = "Open crafting bench",
	Desc = "Teleport to the Rod Crafting anvil in Ancient Archives and select Rod Of The Forgotten Fang",
	Icon = "hammer",
	Callback = function()
		task.spawn(function()
			if openFangCraftBench then
				openFangCraftBench()
			end
		end)
	end,
})
local fangHelp = rodsTab:Section({ Title = "Forgotten Fang - Info", Icon = "info", Opened = false })
fangHelp:Paragraph({
	Title = "How auto-get works",
	Desc = "Teleports to the Ancient Isle ocean, fishes with the Blatant preset until you have Meg's Fang x2, Meg's Spine x2 and a Lunar Thread, then teleports to the Rod Crafting anvil in Ancient Archives, selects Rod Of The Forgotten Fang and presses Craft for you.",
})
fangHelp:Paragraph({
	Title = "Materials",
	Desc = "Meg's Fang and Meg's Spine are rare Mythical catches from the Ancient Isle ocean (surrounding water). Lunar Thread comes from treasure chests. Materials you already own are counted automatically.",
})
fangHelp:Paragraph({
	Title = "Recipe",
	Desc = "Costs 500,000 C$, requires Level 450 and can only be crafted once. Auto-get stops as soon as the rod is in your inventory.",
})


local rodEquipSection = rodsTab:Section({ Title = "Rod Equipping", Icon = "anchor" })
addToggle(rodEquipSection, "fishAutoEquip", "Auto-equip rod", "Equips a fishing rod from your inventory and re-equips it if it gets unequipped")


local heavenSection = rodsTab:Section({
	Title = "Heaven's Rod",
	Desc = "Automates the Northern Summit crystal puzzle: crystals, the 5 red buttons, shard placement and buying the Heaven's Rod.",
	Icon = "coins",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(heavenSection, "heavenAutoEnabled", "Auto-get Heaven's Rod", "Runs the full chain: Blue, Green, Yellow, Red crystal, place the shards, buy the rod", function(value)
	if value then
		startHeavenAuto()
	else
		stopHeavenAuto()
	end
end, true)
addToggle(heavenSection, "heavenAutoBuy", "Auto-buy Red crystal, Totem & rod", "Needs 250,000 C$ for the Red crystal, 150,000 C$ for an Avalanche Totem if needed, and 800,000 C$ for the rod")
heavenStatusPara = heavenSection:Paragraph({ Title = "Status", Desc = "Heaven's Rod: idle" })
heavenSection:Button({
	Title = "Refresh progress",
	Desc = "Check crystals, buttons, placed shards and rod status",
	Icon = "refresh-cw",
	Callback = function()
		refreshHeavenProgress()
	end,
})
local heavenHelp = rodsTab:Section({ Title = "Heaven's Rod - Steps", Icon = "info", Opened = false })
heavenHelp:Paragraph({
	Title = "What it does",
	Desc = "Blue: mines the frozen crystal with your Pickaxe (buys one if missing). Green: talks to the NPC in the cavern. Yellow: uses an Avalanche Totem (buys one if needed) and collects the crystal during the Avalanche. Red: presses the 5 buttons across the islands, then pays Hiker #12 at the summit 250,000 C$. Then it places all 4 shards at the peak, climbs the rope and buys the Heaven's Rod for 800,000 C$.",
})
heavenHelp:Paragraph({
	Title = "Oxygen",
	Desc = "While up on the Northern Summit it watches your oxygen bar and teleports to the nearest Refill Station to refill when oxygen drops low, including before stopping.",
})
heavenHelp:Paragraph({
	Title = "Note",
	Desc = "Placed shards reset if you leave the server - finish the puzzle in one session. Crystals you already own are detected and skipped.",
})


local apolloSection = rodsTab:Section({
	Title = "Apollo's Song of Light",
	Desc = "Auto-completes the second floor of Wrath of Olympus: instruments, mirrors, Solar Chorus tablets, the Helios Sunray and the Apollo boss fight.",
	Icon = "sun",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(apolloSection, "apolloAutoEnabled", "Auto-complete Apollo floor", "Runs the whole floor loop until Apollo's Divine Seal is broken", function(value)
	if value then
		startApolloAuto()
	else
		stopApolloAuto()
	end
end, true)
addToggle(apolloSection, "apolloAutoBuy", "Auto-buy Apollo's Sunshot", "Buys Apollo's Sunshot for 17,500,000 C$ when it has spawned and your Apollo bestiary is 100%")
apolloStatusPara = apolloSection:Paragraph({ Title = "Status", Desc = "Idle - Apollo automation is off." })
apolloSection:Button({
	Title = "Refresh progress",
	Desc = "Check instruments, Solar Tablets, Divine Seal, Sunshot and bestiary",
	Icon = "refresh-cw",
	Callback = function()
		refreshApolloProgress()
	end,
})
local apolloHelp = rodsTab:Section({ Title = "Apollo - Steps", Icon = "info", Opened = false })
apolloHelp:Paragraph({
	Title = "Floor loop",
	Desc = "Plays the five instruments in order, aligns the five mirrors at the seal, then waits for a Solar Chorus. During the event it fishes next to each Solar Tablet to light all 8, fishes for the Helios Sunray hunt, catches the Helios Sunray and wins the Apollo boss fight automatically.",
})
apolloHelp:Paragraph({
	Title = "Sunshot",
	Desc = "With auto-buy on, Apollo's Sunshot is bought for 17,500,000 C$ when it spawns and the Apollo bestiary is 100%.",
})

local plannedRods = rodsTab:Section({ Title = "Planned rods", Icon = "list", Opened = false })
plannedRods:Paragraph({
	Title = "On the list",
	Desc = "Verdant Oath and Ruinous Oath automation are on the list for later.",
})
plannedRods:Paragraph({
	Title = "Onirifalx (planned)",
	Desc = "Nick's quests in The Depths: Charred Boot (Zeus Rod thunderstorm), Wrath Scylla (Scylla Hunt totem in Veil of the Forsaken, including the chessboard statue puzzle and Scylla boss fight) and Shiny Sparkling Wrath Floppy (Rod Of The Zenith at Ancient Isle pond). Planned for a later update.",
})

local tryhardSection = rodsTab:Section({
	Title = "Tryhard Rod - RoRed's Quests",
	Desc = "The True Tryhard: 10 Perfect Catches in a row with the Flimsy Rod, then 25 Perfect Casts + Catches in a row, then a Megalodon on a Hasty + Tryhard Flimsy Rod with Tryhard Worm bait.",
	Icon = "trophy",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(tryhardSection, "tryhardAutoEnabled", "Auto Tryhard Rod (RoRed's 3 quests)", "Talks to RoRed at Roslit Volcano, fishes the two Flimsy Rod perfect streaks with Auto Fish Blatant at your saved fishing spot, enchants the Flimsy Rod (Hasty + Tryhard) at the Keeper's Altar and catches a Megalodon during a Megalodon Hunt with Tryhard Worm bait.", function(value)
	if value then
		if tryhard.start then
			tryhard.start()
		end
	else
		if tryhard.stop then
			tryhard.stop("Stopped")
		end
	end
end, true)
addToggle(tryhardSection, "tryhardUseSpot", "Teleport to my saved fishing spot", "Teleports to your saved spot (position + facing) before fishing and returns there if you get moved. Save the spot with the button below while standing where you want to fish.")
addToggle(tryhardSection, "tryhardAutoEnchant", "Auto enchant Flimsy Rod (Hasty + Tryhard)", "Waits at the Keeper's Altar for a Power Burst at night, offers Enchant Relic / Cosmic Relic to the raised pillars and rolls until the Flimsy Rod has Hasty (primary) and Tryhard (Cosmic secondary). The Cosmic pillar needs Keeper Level 2.")
addToggle(tryhardSection, "tryhardFishForBurst", "Fish Enchanted Crevice while waiting for Power Burst", "Power Burst chance rises with time and +0.25% per catch in the Enchanted Crevice (+5% during Sovereign weather). While no burst is active the auto fishes at the safe crevice spot next to Evelyn; when a burst starts it stops and goes to the altar.")
addToggle(tryhardSection, "tryhardUseHuntTotem", "Use a Megalodon Hunt Totem if needed", "Once the Flimsy Rod is Hasty + Tryhard, uses a Megalodon Hunt Totem at the saved Megalodon spot when no hunt is active, then fishes the hunt with Tryhard Worm bait.")
tryhardSection:Button({
	Title = "Set fishing spot to my current position",
	Desc = "Saves where you are standing and the direction you are facing as the spot the auto teleports to before fishing.",
	Icon = "map-pin",
	Callback = function()
		if tryhard.captureSpot then
			tryhard.captureSpot(true)
		end
	end,
})
tryhardSection:Button({
	Title = "Set Megalodon spot to my current position",
	Desc = "Saves where you stand at Ancient Isle for the Megalodon Hunt step (face the red hunt pool behind the island).",
	Icon = "map-pin",
	Callback = function()
		if tryhard.captureHuntSpot then
			tryhard.captureHuntSpot(true)
		end
	end,
})
tryhard.statusPara = tryhardSection:Paragraph({ Title = "Status", Desc = "Idle - Auto Tryhard Rod is off." })
tryhard.infoPara = tryhardSection:Paragraph({ Title = "Progress", Desc = "Checking RoRed's quests..." })
tryhard.spotPara = tryhardSection:Paragraph({ Title = "Fishing spot", Desc = "Saved spot loading..." })
tryhard.relicSection = rodsTab:Section({
	Title = "Relic Farm - Cosmic, Enchant + Exalted",
	Desc = "Automates Cosmic Relic farming: buys Cosmic Relics with C$ from Kaito's weekly shop (50,000 C$) and the Rare Goods Dealer at the Shady Bazaar (125 S$ = 12,500,000 C$), loots Fallen Stars during Starfall, uses a Starfall Totem if owned, and runs Money Farm (Living Garden) while waiting so you can afford the next relic.",
	Icon = "coins",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(tryhard.relicSection, "relicAutoEnabled", "Auto Relic Farm (Starfall + shop buying)", "Farms Cosmic Relics: buys them from Kaito and the Rare Goods Dealer when affordable, uses a Starfall Totem if owned, loots Fallen Stars during Starfall and runs Money Farm at Living Garden while waiting. Stops once you own the selected number of new Cosmic Relics.", function(value)
	if value then
		if tryhard.relicStart then
			tryhard.relicStart()
		end
	else
		if tryhard.relicStop then
			tryhard.relicStop("Stopped")
		end
	end
end, true)
addToggle(tryhard.relicSection, "relicAutoBuy", "Auto-buy Cosmic Relics with C$", "Buys Cosmic Relics from Kaito's weekly shop (50,000 C$ each) and the Rare Goods Dealer at the Shady Bazaar (125 S$ = 12,500,000 C$ each; C$ is exchanged to Shady Scrip at 100,000 C$ = 1 S$). Only buys what you can afford.")
addToggle(tryhard.relicSection, "relicUseTotem", "Use Starfall Totem if owned", "Uses a Starfall Totem from your backpack to summon Starfall when the weather is not already Starfall.")
addToggle(tryhard.relicSection, "relicMoneyWhileWaiting", "Run Money Farm (Living Garden) while waiting", "Fishes and auto-sells at Living Garden while waiting for Starfall so the session earns C$ for Cosmic Relics. Stops for Starfall and resumes after.")
addSlider(tryhard.relicSection, "relicStopAfter", "Stop after this many new Cosmic Relics", "The Relic Farm stops once you own this many more Cosmic Relics than when you started.", 1, 10, 1)
tryhard.relicSection:Button({
	Title = "Buy Cosmic Relics now (uses C$)",
	Desc = "Checks Kaito's weekly shop and the Rare Goods Dealer at the Shady Bazaar and buys every Cosmic Relic you can currently afford (Rare Goods Dealer is 12.5M C$ each).",
	Icon = "coins",
	Callback = function()
		if tryhard.relicBuyNow then
			tryhard.relicBuyNow()
		end
	end,
})
tryhard.relicSection:Button({
	Title = "Loot Fallen Stars now",
	Desc = "One pass: teleports to and loots any Fallen Stars currently on the map during Starfall.",
	Icon = "map-pin",
	Callback = function()
		if tryhard.relicLootNow then
			tryhard.relicLootNow()
		end
	end,
})
tryhard.relicStatusPara = tryhard.relicSection:Paragraph({ Title = "Status", Desc = "Idle - Relic Farm is off." })
tryhard.relicInfoPara = tryhard.relicSection:Paragraph({ Title = "Relics", Desc = "Cosmic Relics: 0 | Enchant: 0 | Exalted: 0" })
local tryhardHelp = rodsTab:Section({ Title = "Tryhard Rod - how it works", Icon = "info", Opened = false })
tryhardHelp:Paragraph({
	Title = "RoRed's quests",
	Desc = "RoRed stands at the Roslit Volcano exit (-1922, 260, 121) and only gives the quest at Level 999. Part 1: 10 Perfect Catches in a row with the Flimsy Rod. Part 2: 25 Perfect Casts + Catches in a row with the Flimsy Rod. Part 3: catch a Megalodon during a Megalodon Hunt with Tryhard Worm bait while using a Flimsy Rod enchanted Hasty (primary) + Tryhard (Cosmic secondary).",
})
tryhardHelp:Paragraph({
	Title = "Fishing spot",
	Desc = "The auto fishes with your Flimsy Rod and Auto Fish (Blatant preset, Auto shake, cast power 95) so every cast is a Perfect Cast and every catch a Perfect Catch. Stand where you want to fish, face the water and press 'Set fishing spot to my current position'. The saved spot (position + facing) is written to lunarium_space_tryhard_spot.json and reused in future sessions.",
})
tryhardHelp:Paragraph({
	Title = "Hasty + Tryhard enchanting",
	Desc = "Enchanting happens at the Keepers Altar under the Statue of Sovereignty, only at Night and while a Power Burst is active (the pillars rise for 5 minutes; Power Bursts are random and catching fish at the Enchanted Crevice builds their chance). The Enchant pillar needs any Keeper level and rolls the primary enchant (Hasty is 1 of 29, ~3.5% per Enchant Relic). The Cosmic pillar needs Keeper Level 2 (Keeper Warden's quests) and rolls one of 7 Cosmic secondary enchants (Tryhard is 1/7 per Cosmic Relic). The auto offers the relics, rolls until both are on the Flimsy Rod, and tells you if your Keeper level is too low.",
})
tryhardHelp:Paragraph({
	Title = "Megalodon step",
	Desc = "When the Flimsy Rod has Hasty + Tryhard, the auto equips Tryhard Worm bait (100 come from RoRed when Part 3 starts), uses a Megalodon Hunt Totem at the saved Megalodon spot if no Megalodon Hunt is active and fishes the red hunt pool behind Ancient Isle with Auto Fish Blatant. Finishing Part 3 rewards the Tryhard Rod, Elite Chair boat, Tryhard title and Tryhard Chroma skin.",
})


local nukeTab = addTab({ Title = "Nuke", Icon = "bomb" })
local nukeSection = nukeTab:Section({
	Title = "Nuke Minigame",
	Desc = "Auto-balances the 'Balance The Nuke!' minigame for every Nuke type.",
	Icon = "bomb",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(nukeSection, "nukeAutoBalance", "Auto-balance Nuke minigame", "On by default. Keeps the pointer near the centre with Q / E until the 10 second timer finishes.", nil)
nukeStatusPara = nukeSection:Paragraph({ Title = "Status", Desc = "Idle - waiting for a Nuke minigame." })
local nukeHelp = nukeTab:Section({ Title = "How it works", Icon = "info", Opened = false })
nukeHelp:Paragraph({
	Title = "Balance",
	Desc = "When a Nuke minigame starts, the pointer drifts away from the centre faster over 10 seconds. The automation taps Q / E (left / right) to push it back whenever it gets too far from the middle. Survive the 10 seconds and the Nuke is stored in your inventory.",
})
nukeHelp:Paragraph({
	Title = "Types",
	Desc = "Works for Nuke, Atomic Nuke, Cursed Nuke, Love Nuke, Shady Nuke and Northstar Nuke.",
})


local newYearsTab = addTab({ Title = "New Years", Icon = "trophy" })
local newYearsSection = newYearsTab:Section({
	Title = "Boomer's Launch Tubes (Tube Hunt)",
	Desc = "New Years 2027 quest automation. Finds the 6 Launch Tubes scattered around Moosewood and hands Tube Hunt in to Boomer.",
	Icon = "trophy",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(newYearsSection, "newYearsAutoTubes", "Auto Tube Hunt (find all 6 + hand in)", "Teleports to each uncollected Launch Tube, picks it up, then talks to Boomer when all 6 are found. Tube Hunt must be active first.", function(value)
	if value then
		if startNewYearsTubes then
			startNewYearsTubes()
		end
	else
		if stopNewYearsTubes then
			stopNewYearsTubes("Stopped")
		end
	end
end, true)
addToggle(newYearsSection, "newYearsAutoHandIn", "Hand in to Boomer after 6/6", "After collecting all 6 Launch Tubes, teleport to Boomer in Moosewood and talk to him to finish Tube Hunt.")
newYearsStatusPara = newYearsSection:Paragraph({ Title = "Status", Desc = "Idle - Auto Tube Hunt is off." })
newYearsInfoPara = newYearsSection:Paragraph({ Title = "Tube Hunt progress", Desc = "Checking quest..." })
local newYearsActions = newYearsTab:Section({ Title = "Actions" })
newYearsActions:Button({
	Title = "Refresh Tube Hunt status",
	Desc = "Re-read the quest state, collected tubes and Launch Tube positions",
	Icon = "refresh-cw",
	Callback = function()
		if refreshNewYearsStatus then
			refreshNewYearsStatus(true)
		end
	end,
})
local newYearsHelp = newYearsTab:Section({ Title = "Launch Tube locations", Icon = "map-pin", Opened = false })
newYearsHelp:Paragraph({
	Title = "Moosewood - 6 Launch Tubes",
	Desc = "1: (436, 148, 204) - chest and banner near the doorway\n2: (504, 148, 290) - snow pile near the Angler's hut\n3: (606, 161, 257) - crew screen and timer\n4: (402, 132, 332) - near Callie\n5: (582, 161, 206) - poster, banner and chest on the east side\n6: (462, 149, 254) - by the Fish Market",
})
newYearsHelp:Paragraph({
	Title = "How it works",
	Desc = "The game tags each Launch Tube with its quest objective (1-1 to 1-6). Auto Tube Hunt reads the Tube Hunt quest through QuestShared, skips tubes you already collected, teleports next to each remaining tube, fires its Pick up prompt, waits for the objective to tick, then returns to Boomer.",
})

local nessieSection = newYearsTab:Section({
	Title = "New Year Nessie (Auto Catch)",
	Desc = "Fishes for the limited New Year Nessie until one is caught. Needs Boomer's Big Show finished; if Light It Up is ready to turn in, the automation talks to Boomer first.",
	Icon = "fish",
	Box = true,
	BoxBorder = true,
	Opened = true,
})
addToggle(nessieSection, "newYearsNessieAuto", "Auto Catch New Year Nessie", "Checks Boomer's Big Show, turns in Light It Up with Boomer if it is ready, equips Truffle Worm when owned, fishes at Moosewood Docks with Auto Fish Blatant + Auto shake, and stops as soon as New Year Nessie is caught.", function(value)
	if value then
		if newYears.startNessie then
			newYears.startNessie()
		end
	else
		if newYears.stopNessie then
			newYears.stopNessie("Stopped")
		end
	end
end, true)
addToggle(nessieSection, "newYearsNessieTruffle", "Equip Truffle Worm bait if owned", "Truffle Worm is New Year Nessie's favourite bait. Night and Clear weather are preferred too, but not required. Restores your previous bait when the hunt stops.")
newYears.nessieStatusPara = nessieSection:Paragraph({ Title = "Status", Desc = "Idle - Auto Catch New Year Nessie is off." })
newYears.nessieInfoPara = nessieSection:Paragraph({ Title = "Nessie hunt", Desc = "Checking event, quest and bait..." })
local nessieHelp = newYearsTab:Section({ Title = "New Year Nessie - how it works", Icon = "info", Opened = false })
nessieHelp:Paragraph({
	Title = "Requirements and odds",
	Desc = "Finish Boomer's Big Show (through Light It Up) first. After that New Year Nessie can be hooked at any fishing location. The event config lists first-catch odds of 0.6667% (about 1/150), base odds of 0.1%, and group odds that rise up to 1% with more players fishing together.",
})
nessieHelp:Paragraph({
	Title = "Preferences and Celebration",
	Desc = "Favourite bait: Truffle Worm. Favourite time: Night. Favourite weather: Clear. Season: Winter. The Celebration buff (automatic during the event) boosts Luck, Progress Speed and New Year Nessie chance when fishing near other players; Moosewood Docks is used because the event crowd gathers there.",
})
nessieHelp:Paragraph({
	Title = "The fight and what the auto does",
	Desc = "Nessie counts down from 10 and fires 7 fireworks across the bar; fireworks that hit your bar take 5 progress. The auto uses Auto Fish Blatant, which finishes the minigame instantly, and Auto shake. On a catch it notifies you, stops Auto Fish, restores your old rod/bait settings and stops itself. Works only while the New Years 2027 event is active (until Jan 9, 2027 17:00 UTC).",
})


local settingsTab = addTab({ Title = "Settings", Icon = "settings" })
local settingsMenu = settingsTab:Section({ Title = "Menu" })
addKeybind(settingsMenu, "menuKey", "Menu toggle key", "Default: RightShift. Click, then press the new key. Applies immediately.")
controlsPara = settingsMenu:Paragraph({
	Title = "Controls",
	Desc = "RightShift opens and closes the window. Drag the title bar to move it. The close (x) button only closes the window; use Unload below to stop the script cleanly.",
})

local settingsConfig = settingsTab:Section({ Title = "Configuration" })
configInfo = settingsConfig:Paragraph({ Title = "Auto-save", Desc = "Config path loading..." })
settingsConfig:Button({
	Title = "Save config now",
	Desc = "Write all current settings to the config file",
	Icon = "save",
	Callback = function()
		if saveConfigNow() then
			notify("Config saved", "All current settings were written to disk.", "save", 3, false)
		else
			notify("Save failed", "Could not write the config file.", "triangle-alert", 5, false)
		end
	end,
})
settingsConfig:Button({
	Title = "Reload saved config",
	Desc = "Discard unsaved changes and load the config file",
	Icon = "refresh-cw",
	Callback = function()
		reloadConfigFromDisk()
	end,
})
settingsConfig:Button({
	Title = "Reset to defaults",
	Desc = "Restore every setting to its default value",
	Icon = "rotate-ccw",
	Callback = function()
		resetConfigDefaults()
	end,
})

local settingsSession = settingsTab:Section({ Title = "Session" })
settingsSession:Button({
	Title = "Unload lunarium.space",
	Desc = "Stop automation, remove all ESP drawings/highlights, close the menu and clear the API",
	Icon = "power",
	Justify = "Center",
	Color = Color3.fromHex("#ef4444"),
	Callback = function()
		api.Unload()
	end,
})


suppress -= 1
pcall(function()
	Window:SelectTab(1)
end)





local tracked = {}
local connections = {}
local initialScanDone = false
local renderWarned = false
local harpoonState = { guns = nil, best = nil, equipped = nil, list = {} }
local moduleState = { net = nil, mgc = nil, fireRemote = nil, guns = nil }
local auto = {
	running = false,
	state = "IDLE",
	status = "Idle - automation is off.",
	targetName = nil,
	targetUid = nil,
	savedCF = nil,
	savedTool = nil,
	savedChar = nil,
	lastFireAt = 0,
	cooldowns = {},
	hasSaved = false,
}
local stats = {
	caught = 0,
	failed = 0,
	attempts = 0,
	sessionStart = os.clock(),
	lastCatch = nil,
	lastFailReason = nil,
}





do
	local hasDrawing = Drawing ~= nil and type(Drawing.new) == "function"
	local FONT_UI = 0
	if hasDrawing and Drawing.Fonts then
		FONT_UI = Drawing.Fonts.UI or Drawing.Fonts.System or 0
	end

	local function connect(signal, fn)
		local conn = signal:Connect(fn)
		connections[#connections + 1] = conn
		return conn
	end

	local function makeDrawing(kind, props)
		if not hasDrawing then
			return nil
		end
		local ok, obj = pcall(Drawing.new, kind)
		if not ok or not obj then
			return nil
		end
		if props then
			for k, v in pairs(props) do
				pcall(function()
					obj[k] = v
				end)
			end
		end
		return obj
	end

	local function removeDrawing(obj)
		if not obj then
			return
		end
		local ok = pcall(function()
			obj:Remove()
		end)
		if not ok then
			pcall(function()
				obj:Destroy()
			end)
		end
	end

	local function newTextDrawing(size, zindex)
		return makeDrawing("Text", {
			Text = "",
			Size = size,
			Font = FONT_UI,
			ZIndex = zindex,
			Center = true,
			Centered = true,
			Outline = true,
			Outlined = true,
			OutlineColor = Color3.new(0, 0, 0),
			OutlineOpacity = 1,
			Transparency = 1,
			Visible = false,
		})
	end

	local function newDrawingSet()
		local d = {}
		d.fill = makeDrawing("Square", { Filled = true, Thickness = 0, Transparency = 0.16, Visible = false, ZIndex = 4 })
		d.box = makeDrawing("Square", { Filled = false, Thickness = 2, Transparency = 1, Visible = false, ZIndex = 5 })
		d.tracer = makeDrawing("Line", { Thickness = 1.5, Transparency = 1, Visible = false, ZIndex = 3 })
		d.name = newTextDrawing(16, 7)
		d.dist = newTextDrawing(13, 7)
		d.arrow = makeDrawing("Triangle", { Filled = true, Thickness = 1, Transparency = 1, Visible = false, ZIndex = 6 })
		d.arrowText = newTextDrawing(14, 7)
		return d
	end

	local function isWantedName(name)
		if name == TARGET_NAME then
			return true
		end
		if (cfg.espIncludeRegular or cfg.autoTargetRegular) and name == REGULAR_NAME then
			return true
		end
		return false
	end

	local function hideEntry(e)
		local d = e.drawings
		if d then
			for _, obj in pairs(d) do
				if obj then
					pcall(function()
						obj.Visible = false
					end)
				end
			end
		end
		if e.highlight and e.highlight.Enabled then
			pcall(function()
				e.highlight.Enabled = false
			end)
		end
	end

	local function removeEntry(hb)
		local e = tracked[hb]
		if not e then
			return
		end
		tracked[hb] = nil
		if e.highlight then
			pcall(function()
				e.highlight:Destroy()
			end)
			e.highlight = nil
		end
		if e.drawings then
			for _, obj in pairs(e.drawings) do
				removeDrawing(obj)
			end
			e.drawings = nil
		end
	end

	local function createEntry(hb)
		local model = hb.Parent
		if not model then
			return nil
		end
		local fishName = getFishName(hb) or "?"
		local rarity = getRarity(hb, fishName)
		local isGrandpa = fishName == TARGET_NAME
		local e = {
			hitbox = hb,
			model = model,
			fishName = fishName,
			rarity = rarity,
			isGrandpa = isGrandpa,
			displayName = string.format("%s [%s]", fishName, rarity),
			shortName = isGrandpa and "Grandpa Crab" or fishName,
			drawings = newDrawingSet(),
			highlight = nil,
			dist = math.huge,
			pos = hb.Position,
		}
		tracked[hb] = e
		return e
	end

	local function alertSpawn(e)
		if not cfg.espAlert then
			return
		end
		local dist = e.dist
		local cam = Workspace.CurrentCamera
		if cam and e.hitbox and e.hitbox.Parent then
			dist = (e.hitbox.Position - cam.CFrame.Position).Magnitude
		end
		if dist == math.huge then
			dist = 0
		end
		local distText = formatDistance(dist)
		local msg = string.format("Spawned nearby  -  %s away", distText)
		log("Grandpa Horseshoe Crab spawned! Distance:", distText)
		notify("Grandpa Horseshoe Crab", msg, "bell", 7, true)
	end

	refreshESP = function()
		if not running then
			return
		end
		local seen = {}
		local newGrandpas = {}

		local function consider(hb)
			if not hb or seen[hb] then
				return
			end
			if not hb:IsA("BasePart") or not hb.Parent or not hb:IsDescendantOf(Workspace) then
				return
			end
			local name = getFishName(hb)
			if not isWantedName(name) then
				return
			end
			seen[hb] = true
			if not tracked[hb] then
				local e = createEntry(hb)
				if e and e.isGrandpa and initialScanDone then
					newGrandpas[#newGrandpas + 1] = e
				end
			end
		end

		
		for _, inst in ipairs(CollectionService:GetTagged(HITBOX_TAG)) do
			consider(inst)
		end

		
		local active = Workspace:FindFirstChild("active")
		local roaming = active and active:FindFirstChild("roamingFish")
		if roaming then
			for _, rarityFolder in ipairs(roaming:GetChildren()) do
				for _, model in ipairs(rarityFolder:GetChildren()) do
					local hb = model:FindFirstChild("Hitbox")
					if hb and hb:IsA("BasePart") then
						consider(hb)
					end
				end
			end
		end

		
		for hb in pairs(tracked) do
			if not seen[hb] then
				removeEntry(hb)
			end
		end

		for _, e in ipairs(newGrandpas) do
			task.spawn(function()
				pcall(alertSpawn, e)
			end)
		end

		if refreshDetectedUI then
			pcall(refreshDetectedUI)
		end
	end

	
	local function ensureHighlight(e)
		if e.highlight and e.highlight.Parent then
			return e.highlight
		end
		if e.highlight then
			pcall(function()
				e.highlight:Destroy()
			end)
			e.highlight = nil
		end
		local model = e.model
		if not model or not model.Parent then
			return nil
		end
		local ok, hl = pcall(Instance.new, "Highlight")
		if not ok or not hl then
			return nil
		end
		hl.Name = "LunariumESP_Highlight"
		pcall(function()
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		end)
		pcall(function()
			hl.Adornee = model
		end)
		hl.FillTransparency = 0.62
		hl.OutlineTransparency = 0
		hl.Enabled = false
		local ok2 = pcall(function()
			hl.Parent = model
		end)
		if not ok2 then
			pcall(function()
				hl:Destroy()
			end)
			return nil
		end
		e.highlight = hl
		return hl
	end

	local function updateHighlight(e, show, color)
		if show and cfg.espHighlight and cfg.espEnabled then
			local hl = ensureHighlight(e)
			if hl then
				hl.FillColor = color
				hl.OutlineColor = color
				hl.Enabled = true
			end
		elseif e.highlight and e.highlight.Enabled then
			e.highlight.Enabled = false
		end
	end

	
	local function projectBox(cam, cf, size, vpX, vpY)
		local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
		local minX, minY = math.huge, math.huge
		local maxX, maxY = -math.huge, -math.huge
		for ix = -1, 1, 2 do
			for iy = -1, 1, 2 do
				for iz = -1, 1, 2 do
					local wp = cf:PointToWorldSpace(Vector3.new(ix * hx, iy * hy, iz * hz))
					local sp = cam:WorldToViewportPoint(wp)
					if sp.Z <= 0.05 then
						return nil
					end
					if sp.X < minX then
						minX = sp.X
					end
					if sp.Y < minY then
						minY = sp.Y
					end
					if sp.X > maxX then
						maxX = sp.X
					end
					if sp.Y > maxY then
						maxY = sp.Y
					end
				end
			end
		end
		local pad = 240
		minX = math.max(minX, -pad)
		minY = math.max(minY, -pad)
		maxX = math.min(maxX, vpX + pad)
		maxY = math.min(maxY, vpY + pad)
		return minX, minY, maxX, maxY
	end

	local function screenDirection(camCF, targetPos)
		local to = targetPos - camCF.Position
		local dx = to:Dot(camCF.RightVector)
		local dy = to:Dot(camCF.UpVector)
		local len = math.sqrt(dx * dx + dy * dy)
		if len < 1e-3 then
			local dz = to:Dot(camCF.LookVector)
			if dz < 0 then
				return 0, 1
			end
			return 0, -1
		end
		return dx / len, -dy / len
	end

	local function renderESP()
		if not running then
			return
		end
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local vpX, vpY = vp.X, vp.Y
		local camCF = cam.CFrame
		local camPos = camCF.Position

		
		for hb in pairs(tracked) do
			if not hb.Parent or not hb:IsDescendantOf(Workspace) then
				removeEntry(hb)
			end
		end

		
		local list = {}
		if cfg.espEnabled then
			for _, e in pairs(tracked) do
				if e.isGrandpa or cfg.espIncludeRegular then
					local hb = e.hitbox
					local pos = hb.Position
					local dist = (pos - camPos).Magnitude
					if dist <= cfg.espMaxDist then
						e.dist = dist
						e.pos = pos
						list[#list + 1] = e
					end
				end
			end
		end

		if cfg.espNearestOnly and #list > 1 then
			table.sort(list, function(a, b)
				return a.dist < b.dist
			end)
			for i = #list, 2, -1 do
				list[i] = nil
			end
		end

		local activeSet = {}
		for i = 1, #list do
			activeSet[list[i]] = true
		end

		
		for _, e in pairs(tracked) do
			local show = activeSet[e] == true
			if not show then
				hideEntry(e)
			end
			local baseColor = e.isGrandpa and grandpaColor or REGULAR_COLOR
			local hlColor = (show and cfg.espRangeTint and e.dist <= cfg.espRangeDist) and RANGE_COLOR or baseColor
			updateHighlight(e, show, hlColor)
		end

		local screenCenter = Vector2.new(vpX * 0.5, vpY * 0.5)
		local tracerOrigin = Vector2.new(vpX * 0.5, vpY)

		for i = 1, #list do
			local e = list[i]
			local d = e.drawings
			if d and d.box then
				local hb = e.hitbox
				local pos = e.pos
				local dist = e.dist
				local inRange = cfg.espRangeTint and dist <= cfg.espRangeDist
				local color = inRange and RANGE_COLOR or (e.isGrandpa and grandpaColor or REGULAR_COLOR)

				local sp = cam:WorldToViewportPoint(pos)
				local minX, minY, maxX, maxY
				if sp.Z > 0 then
					minX, minY, maxX, maxY = projectBox(cam, hb.CFrame, hb.Size, vpX, vpY)
					if not minX then
						
						local fov = math.rad(cam.FieldOfView)
						local depth = math.max(sp.Z, 0.1)
						local scale = vpY / (2 * math.tan(fov * 0.5) * depth)
						local w = math.max(10, math.max(hb.Size.X, hb.Size.Z) * scale)
						local h = math.max(10, hb.Size.Y * scale)
						minX, minY, maxX, maxY = sp.X - w * 0.5, sp.Y - h * 0.5, sp.X + w * 0.5, sp.Y + h * 0.5
					end
				end

				local boxOk = false
				if minX then
					if maxX > 0 and minX < vpX and maxY > 0 and minY < vpY then
						local w, h = maxX - minX, maxY - minY
						if w < 8 then
							local c = (minX + maxX) * 0.5
							minX, maxX = c - 4, c + 4
						end
						if h < 8 then
							local c = (minY + maxY) * 0.5
							minY, maxY = c - 4, c + 4
						end
						boxOk = true
					end
				end

				if boxOk then
					local pos2 = Vector2.new(minX, minY)
					local size2 = Vector2.new(maxX - minX, maxY - minY)
					local cx = (minX + maxX) * 0.5

					
					d.box.Position = pos2
					d.box.Size = size2
					d.box.Color = color
					d.box.Thickness = inRange and 2.5 or 2
					d.box.Visible = cfg.espBox

					
					if cfg.espFill and cfg.espBox then
						d.fill.Position = pos2
						d.fill.Size = size2
						d.fill.Color = color
						d.fill.Visible = true
					else
						d.fill.Visible = false
					end

					
					if cfg.espName then
						local ts = cfg.espTextSize
						d.name.Text = e.displayName
						d.name.Size = ts
						d.name.Position = Vector2.new(cx, minY - 6 - ts * 0.62)
						d.name.Color = color
						d.name.Visible = true
					else
						d.name.Visible = false
					end

					
					if cfg.espDistance then
						local ds = math.max(11, cfg.espTextSize - 3)
						d.dist.Text = inRange and (formatDistance(dist) .. "  [IN RANGE]") or formatDistance(dist)
						d.dist.Size = ds
						d.dist.Position = Vector2.new(cx, maxY + 5 + ds * 0.62)
						d.dist.Color = color
						d.dist.Visible = true
					else
						d.dist.Visible = false
					end

					
					if cfg.espTracer then
						d.tracer.From = tracerOrigin
						d.tracer.To = Vector2.new(cx, maxY)
						d.tracer.Color = color
						d.tracer.Visible = true
					else
						d.tracer.Visible = false
					end

					d.arrow.Visible = false
					d.arrowText.Visible = false
				else
					d.box.Visible = false
					d.fill.Visible = false
					d.name.Visible = false
					d.dist.Visible = false
					d.tracer.Visible = false

					
					if cfg.espArrows then
						local nx, ny = screenDirection(camCF, pos)
						local rx, ry = vpX * 0.36, vpY * 0.36
						local ax = screenCenter.X + nx * rx
						local ay = screenCenter.Y + ny * ry
						local dir = Vector2.new(nx, ny)
						local perp = Vector2.new(-ny, nx)
						local base = Vector2.new(ax, ay)
						d.arrow.PointA = base + dir * 17
						d.arrow.PointB = base - dir * 9 + perp * 9
						d.arrow.PointC = base - dir * 9 - perp * 9
						d.arrow.Color = color
						d.arrow.Visible = true

						local label = e.shortName
						if inRange then
							label ..= "  [IN RANGE]"
						end
						d.arrowText.Text = label .. "\n" .. formatDistance(dist)
						d.arrowText.Size = math.max(11, cfg.espTextSize - 2)
						d.arrowText.Position = Vector2.new(ax + nx * 34, ay + ny * 34)
						d.arrowText.Color = color
						d.arrowText.Visible = true
					else
						d.arrow.Visible = false
						d.arrowText.Visible = false
					end
				end
			end
		end
	end

	
	local leverDrawings = {}

	local function hideLeverSet(set)
		if not set then
			return
		end
		for _, obj in pairs(set) do
			if obj then
				pcall(function()
					obj.Visible = false
				end)
			end
		end
	end

	local function removeLeverSet(model)
		local set = leverDrawings[model]
		if not set then
			return
		end
		leverDrawings[model] = nil
		for _, obj in pairs(set) do
			removeDrawing(obj)
		end
	end

	local function ensureLeverSet(model)
		local set = leverDrawings[model]
		if set then
			return set
		end
		set = {}
		set.box = makeDrawing("Square", { Filled = false, Thickness = 2, Transparency = 1, Visible = false, ZIndex = 5 })
		set.fill = makeDrawing("Square", { Filled = true, Thickness = 0, Transparency = 0.18, Visible = false, ZIndex = 4 })
		set.name = newTextDrawing(14, 7)
		set.dist = newTextDrawing(12, 7)
		leverDrawings[model] = set
		return set
	end

	local function renderLeverESP()
		if not hasDrawing then
			return
		end
		if refreshLeverTargets then
			refreshLeverTargets(false)
		end
		local list = leverEspState.list
		local byModel = {}
		if cfg.leverEspEnabled and list then
			for _, lv in ipairs(list) do
				byModel[lv.model] = lv
			end
		end
		for model in pairs(leverDrawings) do
			local lv = byModel[model]
			if not lv or not model.Parent then
				removeLeverSet(model)
			end
		end
		if not cfg.leverEspEnabled or not list or #list == 0 then
			return
		end
		local cam = Workspace.CurrentCamera
		if not cam then
			return
		end
		local vp = cam.ViewportSize
		local vpX, vpY = vp.X, vp.Y
		local camPos = cam.CFrame.Position
		local maxDist = math.max(cfg.espMaxDist or 2000, 500)
		for _, lv in ipairs(list) do
			local center = lv.center
			local model = lv.model
			if center and model.Parent then
				local set = leverDrawings[model]
				local dist = (center - camPos).Magnitude
				local sp = cam:WorldToViewportPoint(center)
				if dist <= maxDist and sp.Z > 0 then
					set = ensureLeverSet(model)
					local color = lv.done and Color3.fromRGB(110, 200, 140) or Color3.fromRGB(255, 196, 64)
					local minX, minY, maxX, maxY = projectBox(cam, CFrame.new(center), Vector3.new(7, 10, 7), vpX, vpY)
					if not minX then
						local fov = math.rad(cam.FieldOfView)
						local depth = math.max(sp.Z, 0.1)
						local scale = vpY / (2 * math.tan(fov * 0.5) * depth)
						local w = math.max(14, 7 * scale)
						local h = math.max(14, 10 * scale)
						minX, minY, maxX, maxY = sp.X - w * 0.5, sp.Y - h * 0.5, sp.X + w * 0.5, sp.Y + h * 0.5
					end
					if maxX > 0 and minX < vpX and maxY > 0 and minY < vpY then
						if maxX - minX < 12 then
							local c = (minX + maxX) * 0.5
							minX, maxX = c - 6, c + 6
						end
						if maxY - minY < 12 then
							local c = (minY + maxY) * 0.5
							minY, maxY = c - 6, c + 6
						end
						local pos2 = Vector2.new(minX, minY)
						local size2 = Vector2.new(maxX - minX, maxY - minY)
						local cx = (minX + maxX) * 0.5
						set.box.Position = pos2
						set.box.Size = size2
						set.box.Color = color
						set.box.Thickness = 2
						set.box.Visible = true
						set.fill.Position = pos2
						set.fill.Size = size2
						set.fill.Color = color
						set.fill.Visible = true
						local label = "Lever " .. tostring(lv.index) .. (lv.done and "  [PULLED]" or "")
						set.name.Text = label
						set.name.Size = 14
						set.name.Position = Vector2.new(cx, minY - 6 - 14 * 0.62)
						set.name.Color = color
						set.name.Visible = true
						set.dist.Text = formatDistance(dist)
						set.dist.Size = 12
						set.dist.Position = Vector2.new(cx, maxY + 5 + 12 * 0.62)
						set.dist.Color = color
						set.dist.Visible = true
					else
						hideLeverSet(set)
					end
				elseif set then
					hideLeverSet(set)
				end
			end
		end
	end

	connect(RunService.RenderStepped, function()
		if not running then
			return
		end
		local ok, err = pcall(renderESP)
		if not ok and not renderWarned then
			renderWarned = true
			log("ESP render error:", err)
		end
		local okLever, leverErr = pcall(renderLeverESP)
		if not okLever and not renderWarned then
			renderWarned = true
			log("Lever ESP render error:", leverErr)
		end
	end)

	
	local rescanQueued = false
	local function queueRescan()
		if rescanQueued or not running then
			return
		end
		rescanQueued = true
		task.defer(function()
			rescanQueued = false
			if running then
				refreshESP()
			end
		end)
	end
	connect(CollectionService:GetInstanceAddedSignal(HITBOX_TAG), queueRescan)
	connect(CollectionService:GetInstanceRemovedSignal(HITBOX_TAG), queueRescan)

	moduleState.cleanupESP = function()
		for hb in pairs(tracked) do
			removeEntry(hb)
		end
		for model in pairs(leverDrawings) do
			removeLeverSet(model)
		end
	end
end





do
	local function new(className, props)
		local o = Instance.new(className)
		for k, v in pairs(props or {}) do
			o[k] = v
		end
		return o
	end

	local function corner(parent, radius)
		local c = Instance.new("UICorner")
		c.CornerRadius = radius or UDim.new(1, 0)
		c.Parent = parent
		return c
	end

	local hudWarned = false

	hudSetMessage = function(text, detail, tone, duration)
		hudMessage.text = text
		hudMessage.detail = detail or ""
		hudMessage.tone = tone or "info"
		hudMessage.untilAt = os.clock() + (duration or 3.5)
	end

	createHUD = function()
		if hud.gui then
			return
		end
		local parent
		pcall(function()
			parent = (type(gethui) == "function" and gethui()) or nil
		end)
		if not parent then
			parent = LocalPlayer:FindFirstChild("PlayerGui")
		end
		if not parent then
			return
		end

		local gui = new("ScreenGui", {
			Name = "LunariumStatusHUD",
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			DisplayOrder = 500,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		})
		local root = new("CanvasGroup", {
			Name = "Root",
			AnchorPoint = Vector2.new(0, 0),
			Position = UDim2.new(0, 14, 0, 48),
			Size = UDim2.fromOffset(520, 78),
			BackgroundColor3 = Color3.fromHex("#0c1e42"),
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			GroupTransparency = 0,
		})
		corner(root, UDim.new(0, 14))
		local stroke = new("UIStroke", { Color = Color3.fromHex("#1e3a8a"), Thickness = 1, Transparency = 0.35 })
		stroke.Parent = root
		root.Parent = gui

		local accent = new("Frame", {
			Size = UDim2.new(0, 3, 1, -16),
			Position = UDim2.new(0, 8, 0, 8),
			BackgroundColor3 = Color3.fromHex("#3b82f6"),
			BorderSizePixel = 0,
		})
		corner(accent)
		accent.Parent = root

		local moonDot = new("Frame", {
			Position = UDim2.fromOffset(20, 10),
			Size = UDim2.fromOffset(13, 13),
			BackgroundColor3 = Color3.fromHex("#f8fbff"),
			BorderSizePixel = 0,
			ZIndex = 2,
		})
		corner(moonDot)
		moonDot.Parent = root
		local cut = new("Frame", {
			Position = UDim2.fromOffset(4, -3),
			Size = UDim2.fromOffset(12, 12),
			BackgroundColor3 = Color3.fromHex("#0c1e42"),
			BorderSizePixel = 0,
			ZIndex = 3,
		})
		corner(cut)
		cut.Parent = moonDot

		local title = new("TextLabel", {
			Position = UDim2.fromOffset(40, 8),
			Size = UDim2.fromOffset(110, 16),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = Color3.fromHex("#9ec5ff"),
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "lunarium.space",
		})
		title.Parent = root

		local badgeBg = new("Frame", {
			Position = UDim2.fromOffset(150, 8),
			Size = UDim2.fromOffset(88, 18),
			BackgroundColor3 = Color3.fromHex("#1d4ed8"),
			BorderSizePixel = 0,
			Visible = false,
		})
		corner(badgeBg)
		badgeBg.Parent = root
		local badge = new("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextColor3 = Color3.fromHex("#ffffff"),
			Text = "LEGIT",
		})
		badge.Parent = badgeBg

		local main = new("TextLabel", {
			Position = UDim2.fromOffset(20, 29),
			Size = UDim2.fromOffset(424, 20),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 16,
			TextColor3 = Color3.fromHex("#f2f7ff"),
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "Idle",
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		main.Parent = root

		local detail = new("TextLabel", {
			Position = UDim2.fromOffset(20, 52),
			Size = UDim2.fromOffset(326, 16),
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			TextSize = 12,
			TextColor3 = Color3.fromHex("#9db9e8"),
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = "",
			TextTruncate = Enum.TextTruncate.AtEnd,
		})
		detail.Parent = root

		local shakePill = new("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -78, 0, 50),
			Size = UDim2.fromOffset(88, 20),
			BackgroundColor3 = Color3.fromHex("#0a1733"),
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
		})
		corner(shakePill)
		shakePill.Parent = root
		local shakeLabel = new("TextLabel", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextColor3 = Color3.fromHex("#5c82c4"),
			Text = "shake off",
		})
		shakeLabel.Parent = shakePill

		local stopBtn = new("TextButton", {
			Name = "StopButton",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -10, 0.5, 0),
			Size = UDim2.fromOffset(56, 56),
			BackgroundColor3 = Color3.fromHex("#b91c1c"),
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
			AutoButtonColor = true,
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			TextColor3 = Color3.fromHex("#ffffff"),
			Text = "STOP",
			ZIndex = 5,
		})
		corner(stopBtn, UDim.new(0, 12))
		stopBtn.Parent = root
		stopBtn.Activated:Connect(function()
			if not running then
				return
			end
			local stopped = false
			if fang.running and stopFangAuto then
				stopFangAuto("Stopped from the on-screen STOP button")
				stopped = true
			end
			if apollo.running and stopApolloAuto then
				stopApolloAuto("Stopped from the on-screen STOP button")
				stopped = true
			end
			if newYears.running and stopNewYearsTubes then
				stopNewYearsTubes("Stopped from the on-screen STOP button")
				stopped = true
			end
			if newYears.nessie.running and newYears.stopNessie then
				newYears.stopNessie("Stopped from the on-screen STOP button")
				stopped = true
			end
			if moneyFarm.running and stopMoneyFarm then
				stopMoneyFarm("Stopped from the on-screen STOP button")
				stopped = true
			end
			if fish.running then
				stopAutoFish("Stopped from the on-screen STOP button")
				stopped = true
			end
			if leverState.running then
				stopLeverAuto()
				stopped = true
			end
			if not stopped then
				hudSetMessage("Idle", "Nothing is running right now", "info", 2.5)
			end
		end)

		gui.Parent = parent
		hud.gui = gui
		hud.root = root
		hud.main = main
		hud.detail = detail
		hud.badge = badge
		hud.badgeBg = badgeBg
		hud.shakePill = shakePill
		hud.shakeLabel = shakeLabel
		hud.stopBtn = stopBtn
	end

	hudDestroy = function()
		if hud.gui then
			pcall(function()
				hud.gui:Destroy()
			end)
		end
		hud.gui = nil
		hud.root = nil
		hud.main = nil
		hud.detail = nil
		hud.badge = nil
		hud.badgeBg = nil
		hud.shakePill = nil
		hud.shakeLabel = nil
		hud.stopBtn = nil
	end

	local function refreshHud()
		if not running or not hud.gui then
			return
		end
		hud.root.Visible = cfg.hudEnabled == true
		if not cfg.hudEnabled then
			return
		end

		local mainText, detailText, tone
		local now = os.clock()
		if hudMessage.text and now < hudMessage.untilAt then
			mainText, detailText, tone = hudMessage.text, hudMessage.detail, hudMessage.tone
		elseif moneyFarm.running then
			mainText, detailText, tone = moneyFarm.status, moneyFarm.hudDetail, moneyFarm.tone
		elseif apollo.running then
			mainText, detailText, tone = apollo.status, apollo.detail, apollo.tone
		elseif newYears.running then
			mainText, detailText, tone = newYears.status, newYears.detail, newYears.tone
		elseif newYears.nessie.running then
			mainText, detailText, tone = newYears.nessie.status, newYears.nessie.detail, newYears.nessie.tone
		elseif fish.running then
			mainText, detailText, tone = fish.status, fish.detail, fish.tone
			if detailText == nil or detailText == "" then
				detailText = string.format("%d caught  Â·  %d lost  Â·  %d casts", fishStats.caught, fishStats.lost, fishStats.casts)
			else
				detailText = string.format("%s  Â·  %d caught", tostring(detailText), fishStats.caught)
			end
		elseif leverState.running then
			mainText, detailText, tone = leverState.status, leverState.detail, leverState.tone
		elseif heaven.running then
			mainText, detailText, tone = heaven.status, heaven.detail, heaven.tone
		else
			mainText = "Idle"
			detailText = "Auto Fish off  Â·  levers idle"
			tone = "normal"
		end

		hud.main.Text = tostring(mainText or "Idle")
		if tone == "good" then
			hud.main.TextColor3 = Color3.fromHex("#86efac")
		elseif tone == "bad" then
			hud.main.TextColor3 = Color3.fromHex("#fca5a5")
		elseif tone == "warn" then
			hud.main.TextColor3 = Color3.fromHex("#fde68a")
		elseif tone == "info" then
			hud.main.TextColor3 = Color3.fromHex("#93c5fd")
		else
			hud.main.TextColor3 = Color3.fromHex("#f2f7ff")
		end
		hud.detail.Text = tostring(detailText or "")

		if moneyFarm.running then
			hud.badge.Text = "MONEY"
			hud.badgeBg.BackgroundColor3 = Color3.fromHex("#15803d")
			hud.badgeBg.Visible = true
		elseif apollo.running then
			hud.badge.Text = "APOLLO"
			hud.badgeBg.BackgroundColor3 = Color3.fromHex("#b45309")
			hud.badgeBg.Visible = true
		elseif newYears.running then
			hud.badge.Text = "TUBES"
			hud.badgeBg.BackgroundColor3 = Color3.fromHex("#0e7490")
			hud.badgeBg.Visible = true
		elseif newYears.nessie.running then
			hud.badge.Text = "NESSIE"
			hud.badgeBg.BackgroundColor3 = Color3.fromHex("#be185d")
			hud.badgeBg.Visible = true
		elseif fish.running then
			local blatant = cfg.fishPreset ~= "Legit"
			hud.badge.Text = blatant and "BLATANT" or "LEGIT"
			hud.badgeBg.BackgroundColor3 = Color3.fromHex(blatant and "#b91c1c" or "#1d4ed8")
			hud.badgeBg.Visible = true
		elseif leverState.running then
			hud.badge.Text = "LEVERS"
			hud.badgeBg.BackgroundColor3 = Color3.fromHex("#b45309")
			hud.badgeBg.Visible = true
		elseif heaven.running then
			hud.badge.Text = "HEAVEN"
			hud.badgeBg.BackgroundColor3 = Color3.fromHex("#7c3aed")
			hud.badgeBg.Visible = true
		else
			hud.badgeBg.Visible = false
		end

		local shaking = fish.running and cfg.fishAutoShake and fish.shakeActive
		if shaking then
			hud.shakePill.BackgroundColor3 = Color3.fromHex("#14532d")
			hud.shakePill.BackgroundTransparency = 0
			hud.shakeLabel.TextColor3 = Color3.fromHex("#86efac")
			hud.shakeLabel.Text = "â— SHAKING"
		else
			hud.shakePill.BackgroundColor3 = Color3.fromHex("#0a1733")
			hud.shakePill.BackgroundTransparency = 0.25
			hud.shakeLabel.TextColor3 = Color3.fromHex("#5c82c4")
			hud.shakeLabel.Text = (fish.running and cfg.fishAutoShake) and "shake idle" or "shake off"
		end
	end

	task.spawn(function()
		while running do
			local ok, err = pcall(refreshHud)
			if not ok and not hudWarned then
				hudWarned = true
				log("HUD error:", err)
			end
			task.wait(0.1)
		end
	end)
end





do
	local LEG = {
		HORIZON = 0.6,
		STEP = 1 / 60,
		SWITCH_PENALTY = 0.02,
		HARVEST_FILL = 0.86,
		ZONE_FRAC = 0.58,
		HARD_FRAC = 0.97,
		SOFT_W = 30,
		HARD_W = 300,
		CENTER_W = 0.02,
	}

	local rcModule = nil
	local rcNextTry = 0
	local trackedReel = nil
	local fishWarnedAt = 0
	local uiWarned = false

	local function fishLog(...)
		local parts = {}
		for i = 1, select("#", ...) do
			parts[#parts + 1] = tostring(select(i, ...))
		end
		log("[fish]", table.concat(parts, " "))
	end

	local function getNetChild(name)
		local packages = ReplicatedStorage:FindFirstChild("packages")
		local net = packages and packages:FindFirstChild("Net")
		return net and net:FindFirstChild(name) or nil
	end

	local function getReelController()
		if rcModule then
			return rcModule
		end
		local now = os.clock()
		if now < rcNextTry then
			return nil
		end
		rcNextTry = now + 2
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.client.legacyControllers.ReelController)
		end)
		if ok and type(mod) == "table" then
			rcModule = mod
		end
		return rcModule
	end

	local function isRodTool(tool)
		if not tool or not tool:IsA("Tool") then
			return false
		end
		local values = tool:FindFirstChild("values")
		return values ~= nil and values:FindFirstChild("state") ~= nil
	end

	local function rodStateOf(tool)
		if not tool then
			return nil
		end
		local values = tool:FindFirstChild("values")
		local st = values and values:FindFirstChild("state")
		if st and st:IsA("ValueBase") then
			return tonumber(st.Value)
		end
		return nil
	end

	local function getEquippedRod()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		for _, c in ipairs(char:GetChildren()) do
			if isRodTool(c) then
				return c
			end
		end
		return nil
	end

	local function getBackpackRods()
		local out = {}
		local bp = LocalPlayer:FindFirstChild("Backpack")
		if bp then
			for _, c in ipairs(bp:GetChildren()) do
				if isRodTool(c) then
					out[#out + 1] = c
				end
			end
		end
		return out
	end

	local function pickRodFromBackpack()
		local rods = getBackpackRods()
		if #rods == 0 then
			return nil
		end
		local current = LocalPlayer:GetAttribute("CurrentRod")
		if type(current) == "string" then
			for _, rod in ipairs(rods) do
				if rod.Name == current then
					return rod
				end
			end
		end
		for _, rod in ipairs(rods) do
			if rod.Name == "Maelstrom" then
				return rod
			end
		end
		table.sort(rods, function(a, b)
			return a.Name < b.Name
		end)
		return rods[1]
	end

	local function equipRod(rod)
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (hum and rod) then
			return false
		end
		if rod.Parent == char then
			return true
		end
		local ok = pcall(function()
			hum:EquipTool(rod)
		end)
		return ok
	end

	local function setStatus(text, detail, tone, force)
		if not force and os.clock() < fish.resultUntil then
			return
		end
		fish.status = text
		fish.detail = detail or ""
		fish.tone = tone or "normal"
	end

	local function onReelEnd(reel, won, perfect)
		local now = os.clock()
		if won then
			fishStats.caught += 1
			if perfect then
				fishStats.perfect += 1
			end
			local fname = nil
			if reel and reel.fish then
				local okN, n = pcall(function()
					return reel.fish.Name
				end)
				if okN and n ~= nil then
					fname = tostring(n)
				end
			end
			fishStats.lastFish = fname
			fishStats.lastResult = "Caught" .. (fname and (" " .. fname) or "")
			fish.status = "Caught" .. (fname and (": " .. fname) or "!")
			fish.detail = perfect and "Perfect catch" or "Reeled in"
			fish.tone = "good"
			fishLog("caught", fname or "?", perfect and "perfect" or "")
		else
			fishStats.lost += 1
			fishStats.lastResult = "Lost fish"
			fish.status = "Lost fish"
			fish.detail = "Trying again"
			fish.tone = "warn"
			fishLog("lost fish")
		end
		fish.resultUntil = now + 1.6
		if fish.steerReel == reel then
			local sr = fish.steerRod
			fish.steerReel = nil
			fish.steerRod = nil
			if sr and sr.CurrentInputDirection == 1 then
				pcall(function()
					sr:InputEnded()
				end)
			end
		end
	end

	
	local function simulate(reel, rod, fishObj, dir, horizon)
		local bar = reel.barPosition
		local bvel = rod.CurrentVelocity
		local bacc = rod.CurrentAcceleration
		if dir ~= rod.CurrentInputDirection then
			bacc = 0
		end
		local barSize = reel.barSize
		local minBar, maxBar = reel.minBarPosition, reel.maxBarPosition
		local lo = minBar + barSize / 2
		local hi = maxBar - barSize / 2
		local bmv = reel:GetValueNow("barMoveSpeed") or 1
		local accel = reel:GetValueNow("accel") or 1
		local clampAccel = math.clamp(accel, -1, 1)
		local smoothTime = math.clamp(0.85 / math.sqrt(math.abs(accel)), -1e6, 1e6)
		local elastic = rod.BarElasticity or 0.5
		local maxAcc = rod.MaxAcceleration or math.huge
		local targetV = dir * bmv * clampAccel * 1.5

		local fpos = reel.fishPosition
		local fvel = fishObj.CurrentVelocity
		local ftgt = fishObj.CurrentTarget
		local ftm = fishObj.CurrentMoveTime
		local fmax = fishObj.CurrentMaxSpeed
		local fmode = fishObj.MovementBehavior and fishObj.MovementBehavior.Name
		local mfac = reel:GetValueNow("movementfactor") or 1
		local minFish, maxFish = reel.minFishPosition, reel.maxFishPosition
		local frozenRemain = math.max(0, reel.frozenUntil - tick())
		local fishPaused = fishObj.MovementPaused

		local steps = math.max(1, math.floor(horizon / LEG.STEP + 0.5))
		local cost = 0
		local half = barSize / 2
		local softHalf = half * LEG.ZONE_FRAC
		local hardHalf = half * LEG.HARD_FRAC
		for _ = 1, steps do
			local tv = targetV
			if bar <= lo and tv < 0 then
				tv = 0
			elseif hi <= bar and tv > 0 then
				tv = 0
			end
			local nv, na = TweenService:SmoothDamp(bvel, tv, bacc, smoothTime, maxAcc, LEG.STEP)
			bvel = nv
			bacc = na
			bar += bvel * LEG.STEP
			if bar <= lo then
				bar = lo
				if bvel < 0 then
					bvel = -bvel * elastic
				end
			elseif hi <= bar then
				bar = hi
				if bvel > 0 then
					bvel = -bvel * elastic
				end
			end
			if frozenRemain > 0 then
				frozenRemain -= LEG.STEP
			elseif not fishPaused then
				local dtf = LEG.STEP / mfac
				if fmode == "Follow" then
					ftgt = math.clamp(bar, minFish, maxFish)
					ftm = mfac / 1
				end
				local np, nfv = TweenService:SmoothDamp(fpos, ftgt, fvel, ftm, fmax, dtf)
				fpos = np
				fvel = nfv
				if fpos <= 0 then
					fpos = 0
					if fvel < 0 then
						fvel = 0
					end
				elseif fpos >= 1 then
					fpos = 1
					if fvel > 0 then
						fvel = 0
					end
				end
			end
			local d = bar - fpos
			local ad = math.abs(d)
			cost += LEG.CENTER_W * d * d
			if ad > softHalf then
				local e = ad - softHalf
				cost += e * e * LEG.SOFT_W
			end
			if ad > hardHalf then
				local e = ad - hardHalf
				cost += e * e * LEG.HARD_W
			end
		end
		return cost
	end

	local function legitStep(reel)
		local rod = reel.core and reel.core.rod
		local fishObj = reel.core and reel.core.fish
		if not (rod and fishObj) then
			return
		end
		if reel.isPaused or reel.logicPaused or rod.Paused then
			return
		end

		local now = Workspace:GetServerTimeNow()
		local locked = now < (rod.InputLockedUntil or 0)
		local currentDir = rod.CurrentInputDirection
		local wantDir
		if locked then
			wantDir = currentDir
		else
			local cHold = simulate(reel, rod, fishObj, 1, LEG.HORIZON)
			local cRel = simulate(reel, rod, fishObj, -1, LEG.HORIZON)
			if currentDir ~= 1 then
				cHold += LEG.SWITCH_PENALTY
			else
				cRel += LEG.SWITCH_PENALTY
			end
			wantDir = (cHold < cRel) and 1 or -1
		end

		
		if not locked and currentDir == 1 and wantDir == 1 then
			local chargeBar = reel.reel_bar and reel.reel_bar.playerbar and reel.reel_bar.playerbar:FindFirstChild("ChargeBar")
			local fillRef = chargeBar and chargeBar:FindFirstChild("Bar") and chargeBar.Bar:FindFirstChild("Fill")
			if fillRef and fillRef.Size.X.Scale >= LEG.HARVEST_FILL and reel.onbar == true then
				wantDir = -1
			end
		end

		if wantDir ~= currentDir then
			if wantDir == 1 then
				pcall(function()
					rod:InputBegan()
				end)
			else
				pcall(function()
					rod:InputEnded()
				end)
			end
		end
	end

	local function onFrame()
		if not (running and fish.running) then
			return
		end
		local controller = getReelController()
		local reel = controller and controller.ActiveReel

		if fish.steerRod and (not reel or fish.steerReel ~= reel) then
			local sr = fish.steerRod
			fish.steerRod = nil
			fish.steerReel = nil
			if sr.CurrentInputDirection == 1 then
				pcall(function()
					sr:InputEnded()
				end)
			end
		end
		if not reel then
			return
		end

		if reel ~= trackedReel then
			trackedReel = reel
			fish.reel = reel
			fish.blatantArmedAt = nil
			fish.blatantDone = nil
			pcall(function()
				reel.OnMinigameEnd:Connect(function(won, perfect)
					onReelEnd(reel, won, perfect)
				end)
			end)
		end

		if not (reel.active and reel.ready) then
			return
		end

		if cfg.fishPreset == "Legit" then
			fish.steerReel = reel
			fish.steerRod = reel.core and reel.core.rod or fish.steerRod
			legitStep(reel)
		else
			if fish.blatantDone ~= reel then
				local now = os.clock()
				if not fish.blatantArmedAt then
					fish.blatantArmedAt = now
				end
				local waitFor = cfg.fishHumanize and (0.12 + math.random() * 0.16) or 0.10
				if now - fish.blatantArmedAt >= waitFor then
					fish.blatantDone = reel
					fish.blatantArmedAt = nil
					local okE, errE = pcall(function()
						reel:EndMinigame(true)
					end)
					if okE then
						fishLog("blatant finish")
					else
						fishLog("blatant finish error:", errE)
					end
				end
			end
		end
	end

	local function findShakeButton()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local ui = pg and pg:FindFirstChild("shakeui")
		if not ui then
			return nil
		end
		if ui:IsA("ScreenGui") and ui.Enabled == false then
			return nil
		end
		local safe = ui:FindFirstChild("safezone")
		if not safe then
			return nil
		end
		for _, c in ipairs(safe:GetChildren()) do
			if c:IsA("GuiButton") then
				return c
			end
		end
		for _, c in ipairs(safe:GetDescendants()) do
			if c:IsA("GuiButton") then
				return c
			end
		end
		return nil
	end

	local function pressShakeButton(btn)
		if type(firesignal) == "function" then
			local ok = pcall(firesignal, btn.Activated)
			if ok then
				return true
			end
		end
		if type(getconnections) == "function" then
			local ok, conns = pcall(getconnections, btn.Activated)
			if ok and type(conns) == "table" then
				local fired = false
				for _, c in ipairs(conns) do
					local fn = c.Function or c.func
					if type(fn) == "function" then
						pcall(fn)
						fired = true
					end
				end
				return fired
			end
		end
		return false
	end

	
	
	local function shakeLoop()
		while running and fish.running do
			local btn = cfg.fishAutoShake and findShakeButton() or nil
			if not btn then
				fish.shakeActive = false
				task.wait(0.06)
			else
				local pressed = pressShakeButton(btn)
				if pressed then
					fish.shakeActive = true
					fish.shakePresses += 1
					fishStats.shakes += 1
					local waitFor
					if cfg.fishPreset == "Legit" then
						waitFor = cfg.fishHumanize and (0.26 + math.random() * 0.06) or 0.27
					else
						waitFor = 0.26
					end
					task.wait(waitFor)
				else
					task.wait(0.06)
				end
			end
		end
		fish.shakeActive = false
	end

	local function fishLoop()
		while running and fish.running do
			local castRF = getNetChild("RF/FishingRod/Cast")
			local resetRE = getNetChild("RE/FishingRod/Reset")
			if not castRF then
				setStatus("Waiting for rod", "Fishing service not ready", "normal", true)
				task.wait(0.5)
				continue
			end

			local rod = getEquippedRod()
			if not rod then
				if cfg.fishAutoEquip then
					setStatus("Equipping rod", "Picking your rod", "normal", true)
					local pick = pickRodFromBackpack()
					if pick then
						equipRod(pick)
					end
					local waitUntil = os.clock() + 2.5
					while running and fish.running and os.clock() < waitUntil do
						rod = getEquippedRod()
						if rod then
							break
						end
						task.wait(0.08)
					end
					if not rod then
						setStatus("No rod found", "Keep a fishing rod in your inventory", "warn", true)
						task.wait(1.5)
						continue
					end
				else
					setStatus("No rod equipped", "Equip a rod or turn on Auto-equip rod", "warn", true)
					task.wait(1.0)
					continue
				end
			end

			local st = rodStateOf(rod)
			if not st then
				task.wait(0.2)
				continue
			end
			if st ~= 3 then
				if st == 1 and cfg.fishAutoEquip then
					equipRod(rod)
				end
				if st == 1 or st == 2 then
					setStatus("Equipping rod", rod.Name, "normal", true)
					fish.rodWaitSince = fish.rodWaitSince or os.clock()
					if os.clock() - fish.rodWaitSince > 5 then
						fish.rodWaitSince = nil
						local char = LocalPlayer.Character
						local hum = char and char:FindFirstChildOfClass("Humanoid")
						if hum then
							pcall(function()
								hum:UnequipTools()
							end)
						end
						task.wait(0.25)
					end
				elseif st >= 4 and st <= 9 then
					if os.clock() >= fish.resultUntil then
						if st == 8 then
							setStatus(cfg.fishPreset == "Legit" and "Reeling (Legit)" or "Reeling (Blatant)", rod.Name, "normal", true)
						elseif st == 6 then
							setStatus(fish.shakeActive and "Shaking" or "Waiting for bite", rod.Name, "normal", true)
						else
							setStatus("Waiting for rod", rod.Name, "normal", true)
						end
					end
				else
					setStatus("Waiting for rod", rod.Name, "normal", true)
				end
				task.wait(0.12)
				continue
			end
			fish.rodWaitSince = nil

			
			fish.resultUntil = 0
			setStatus("Casting", rod.Name, "normal", true)
			local power = math.clamp(tonumber(cfg.fishCastPower) or 95, 0, 100)
			local okCast, castRes = pcall(function()
				return castRF:InvokeServer(power, true)
			end)
			if not okCast or castRes == false then
				fishStats.castsFailed += 1
				setStatus("Cast rejected", "Retrying...", "warn", true)
				task.wait(1.0)
				continue
			end
			fishStats.casts += 1
			local castStart = os.clock()

			
			local sawStart = false
			local startWaitUntil = os.clock() + 8
			while running and fish.running and os.clock() < startWaitUntil do
				local s = rodStateOf(rod)
				if s and s ~= 3 then
					sawStart = true
					break
				end
				local controller = getReelController()
				if controller and controller.ActiveReel then
					sawStart = true
					break
				end
				task.wait(0.03)
			end
			if not sawStart then
				setStatus("Cast failed", "No response from the rod", "warn", true)
				task.wait(0.8)
				continue
			end

			
			local timeoutAt = os.clock() + 75
			local resetTries = 0
			local sawActiveState = false
			local hadReel = false
			while running and fish.running do
				local s = rodStateOf(rod)
				if s == nil then
					break
				end
				if s ~= 3 then
					sawActiveState = true
				end
				local controller = getReelController()
				local activeReel = controller and controller.ActiveReel
				if activeReel then
					hadReel = true
				end
				if s == 3 and (sawActiveState or (hadReel and not activeReel)) then
					break
				end
				local now = os.clock()
				if now >= fish.resultUntil then
					if s == 4 then
						setStatus("Casting", rod.Name, "normal", true)
					elseif s == 5 then
						setStatus("Waiting for bite", rod.Name, "normal", true)
					elseif s == 6 then
						setStatus(fish.shakeActive and "Shaking" or "Waiting for bite", rod.Name, "normal", true)
					elseif s == 7 then
						setStatus("Fish hooked!", rod.Name, "good", true)
					elseif s == 8 then
						setStatus(cfg.fishPreset == "Legit" and "Reeling (Legit)" or "Reeling (Blatant)", rod.Name, "normal", true)
					elseif s == 9 then
						setStatus("Landed!", rod.Name, "good", true)
					else
						setStatus("Busy", rod.Name, "normal", true)
					end
				end
				if now > timeoutAt then
					resetTries += 1
					if resetTries <= 2 and resetRE then
						setStatus("Resetting...", "Cast took too long", "warn", true)
						pcall(function()
							resetRE:FireServer()
						end)
						timeoutAt = now + 30
						task.wait(1.2)
					else
						setStatus("Stuck", "Waiting for the rod", "warn", true)
						timeoutAt = now + 30
						task.wait(0.5)
					end
				else
					task.wait(0.035)
				end
			end

			if not (running and fish.running) then
				break
			end

			local delay = math.clamp(tonumber(cfg.fishCastDelay) or 1.0, 0.1, 15)
			if cfg.fishHumanize then
				delay = delay * (0.85 + math.random() * 0.35)
			end
			local resumeAt = os.clock() + delay
			while running and fish.running and os.clock() < resumeAt do
				task.wait(0.05)
			end
		end
	end

	local function refreshFishUI()
		if fishStatus then
			local text = fish.status or "Idle"
			if fish.detail and fish.detail ~= "" then
				text ..= " - " .. fish.detail
			end
			fishStatus:SetDesc(text)
		end
		if fishStatsLabel then
			fishStatsLabel:SetDesc(string.format(
				"Caught %d  |  Lost %d  |  Perfect %d  |  Casts %d  |  Shake presses %d  |  Session %s",
				fishStats.caught,
				fishStats.lost,
				fishStats.perfect,
				fishStats.casts,
				fishStats.shakes,
				formatDuration(os.clock() - fishStats.sessionStart)
			))
		end
	end

	startAutoFish = function()
		if not running or fish.running then
			return
		end
		fish.running = true
		cfg.fishEnabled = true
		fish.resultUntil = 0
		fish.tone = "normal"
		fish.status = "Starting..."
		fish.detail = "Preparing rod"
		fish.blatantDone = nil
		fish.blatantArmedAt = nil
		fish.steerRod = nil
		fish.steerReel = nil
		fish.reel = nil
		fish.rodWaitSince = nil
		fish.lastError = 0
		fishStats.sessionStart = os.clock()
		trackedReel = nil
		fish.frameConn = RunService.RenderStepped:Connect(function()
			if not (running and fish.running) then
				return
			end
			local ok, err = pcall(onFrame)
			if not ok then
				local now = os.clock()
				if now - fish.lastError > 2 then
					fish.lastError = now
					if fishWarnedAt < 5 then
						fishWarnedAt += 1
						fishLog("controller error:", err)
					end
				end
			end
		end)
		setToggleProgrammatic("fishEnabled", true)
		task.spawn(fishLoop)
		task.spawn(shakeLoop)
		local presetLabel = cfg.fishPreset == "Legit" and "Legit" or "Blatant (risky)"
		notify("Auto Fish started", "Preset: " .. presetLabel .. "  Â·  " .. (cfg.fishAutoEquip and "auto-equip rod on" or "auto-equip rod off"), "fish", 4, false)
	end

	stopAutoFish = function(reason)
		local wasRunning = fish.running
		fish.running = false
		cfg.fishEnabled = false
		setToggleProgrammatic("fishEnabled", false)
		if fish.frameConn then
			pcall(function()
				fish.frameConn:Disconnect()
			end)
			fish.frameConn = nil
		end
		local sr = fish.steerRod
		fish.steerRod = nil
		fish.steerReel = nil
		if sr and sr.CurrentInputDirection == 1 then
			pcall(function()
				sr:InputEnded()
			end)
		end
		fish.blatantArmedAt = nil
		fish.blatantDone = nil
		fish.reel = nil
		fish.shakeActive = false
		fish.resultUntil = 0
		fish.status = "Idle"
		fish.detail = reason or "Auto Fish is off"
		fish.tone = "normal"
		if wasRunning then
			notify("Auto Fish stopped", reason or "Auto Fish is off.", "circle-pause", 3, false)
		end
	end

	task.spawn(function()
		while running do
			if not uiWarned then
				local ok, err = pcall(refreshFishUI)
				if not ok then
					uiWarned = true
					fishLog("UI error:", err)
				end
			end
			task.wait(0.25)
		end
	end)
end




do
	local NESSIE_NAME = "New Year Nessie"
	local FINAL_QUEST = "NewYears27_07_MainFuse"
	local BOOMER_FALLBACK = Vector3.new(370.036, 134.55, 217.91)
	local NESSIE_SPOT = {
		pos = Vector3.new(305, 136, 216.5),
		look = Vector3.new(250, 126, 216.5),
	}

	local function nlog(...)
		local parts = {}
		for i = 1, select("#", ...) do
			parts[#parts + 1] = tostring(select(i, ...))
		end
		log("[nessie]", table.concat(parts, " "))
	end

	local function setNessieStatus(status, detail, tone)
		local changed = newYears.nessie.status ~= status or newYears.nessie.detail ~= (detail or "")
		newYears.nessie.status = status
		newYears.nessie.detail = detail or ""
		newYears.nessie.tone = tone or "normal"
		if changed then
			nlog(status, detail and detail ~= "" and ("- " .. detail) or "")
		end
	end

	local qsModule = nil
	local function getQS()
		if qsModule then
			return qsModule
		end
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.shared.modules.QuestShared)
		end)
		if ok and type(mod) == "table" then
			qsModule = mod
			return mod
		end
		return nil
	end

	local function getNessieBestiary()
		local ok, dc = pcall(function()
			return require(ReplicatedStorage.client.legacyControllers.DataController)
		end)
		if not ok or type(dc) ~= "table" then
			return nil
		end
		local br = dc.BestiaryReplicator
		local data = br and br.Data and br.Data.Bestiary
		if type(data) ~= "table" then
			return nil
		end
		return data[NESSIE_NAME]
	end

	local function getBaitFolder()
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.client.modules.legacyLocalPlayerData)
		end)
		if not ok or type(mod) ~= "table" or type(mod.fetch) ~= "function" then
			return nil
		end
		local okF, folder = pcall(function()
			return mod.fetch()
		end)
		if not okF or not folder then
			return nil
		end
		local stats = folder:FindFirstChild("Stats")
		return stats and stats:FindFirstChild("bait") or nil
	end

	local function getEquippedBait()
		local bf = getBaitFolder()
		if not bf then
			return nil
		end
		return tostring(bf.Value)
	end

	local function getBaitCount(name)
		local bf = getBaitFolder()
		if not bf then
			return 0
		end
		local c = bf:FindFirstChild("bait_" .. name)
		return c and tonumber(c.Value) or 0
	end

	local function equipBait(name)
		local pk = ReplicatedStorage:FindFirstChild("packages")
		local net = pk and pk:FindFirstChild("Net")
		local re = net and net:FindFirstChild("RE/Bait/Equip")
		if not re then
			return false, "RE/Bait/Equip not found"
		end
		local ok, err = pcall(function()
			re:FireServer(name)
		end)
		if not ok then
			return false, tostring(err)
		end
		local untilAt = os.clock() + 1.2
		while os.clock() < untilAt do
			if getEquippedBait() == name then
				return true, nil
			end
			task.wait(0.1)
		end
		return getEquippedBait() == name, "bait did not change"
	end

	local function getCelebration()
		local ok, sc = pcall(function()
			return require(ReplicatedStorage.client.legacyControllers.StatusEffectsController)
		end)
		if not ok or type(sc) ~= "table" then
			return nil
		end
		local okS, list = pcall(function()
			return sc:GetStatusesOfType("Celebration")
		end)
		if not okS or type(list) ~= "table" or #list == 0 then
			return nil
		end
		local entry = list[1]
		local data = type(entry) == "table" and (entry.Data or entry.data) or nil
		if type(data) ~= "table" then
			return { stack = 1, luck = 1, nessie = 1, progress = 0 }
		end
		return {
			stack = tonumber(data.Stack) or 1,
			luck = tonumber(data.LuckMultiply) or 1,
			nessie = tonumber(data.NewYearsNessieMult) or 1,
			progress = tonumber(data.ProgressSpeed) or 0,
		}
	end

	local function getTimeInfo()
		local ok, lighting = pcall(function()
			return game:GetService("Lighting")
		end)
		if not ok or not lighting then
			return nil, nil
		end
		local clock = tonumber(lighting.ClockTime) or 12
		return clock >= 18 or clock < 6, clock
	end

	local function eventActive()
		local ok, ev = pcall(function()
			return require(ReplicatedStorage.shared.modules.EventConfig.NewYears27)
		end)
		if not ok or type(ev) ~= "table" or type(ev.IsActive) ~= "function" then
			return true, nil
		end
		local okA, active = pcall(function()
			return ev:IsActive()
		end)
		if okA then
			return active == true, nil
		end
		return true, nil
	end

	local function nyChar()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hum or hum.Health <= 0 or not hrp then
			return nil
		end
		return char, hum, hrp
	end

	local function alive(token)
		return running and newYears.nessie.running and cfg.newYearsNessieAuto and token == newYears.nessie.runToken
	end

	local function waitAlive(token, seconds)
		local untilAt = os.clock() + (seconds or 0.1)
		while os.clock() < untilAt do
			if not alive(token) then
				return false
			end
			task.wait(0.05)
		end
		return alive(token)
	end

	local function hasRod()
		if LocalPlayer:GetAttribute("CurrentRod") ~= nil then
			return true
		end
		local char = LocalPlayer.Character
		if char then
			for _, c in ipairs(char:GetChildren()) do
				if c:IsA("Tool") and c:FindFirstChild("values") then
					return true
				end
			end
		end
		local bp = LocalPlayer:FindFirstChild("Backpack")
		if bp then
			for _, c in ipairs(bp:GetChildren()) do
				if c:IsA("Tool") and c:FindFirstChild("values") then
					return true
				end
			end
		end
		return false
	end

	local function resetRodRemote()
		local pk = ReplicatedStorage:FindFirstChild("packages")
		local net = pk and pk:FindFirstChild("Net")
		local resetRE = net and net:FindFirstChild("RE/FishingRod/Reset")
		if resetRE then
			pcall(function()
				resetRE:FireServer()
			end)
		end
	end

	local function goToSpot(stand, look)
		local char, hum = nyChar()
		if not char then
			return false
		end
		pcall(function()
			if hum.Sit then
				hum.Sit = false
			end
		end)
		local ok = pcall(function()
			char:PivotTo(CFrame.lookAt(stand, Vector3.new(look.X, stand.Y, look.Z)))
		end)
		if not ok then
			return false
		end
		task.wait(0.25)
		local cam = Workspace.CurrentCamera
		if cam then
			pcall(function()
				cam.CFrame = CFrame.lookAt(stand + Vector3.new(0, 3, 0), Vector3.new(look.X, look.Y + 1, look.Z))
			end)
		end
		return true
	end

	local function firePrompt(prompt)
		if not prompt then
			return false, "no prompt"
		end
		if type(fireproximityprompt) ~= "function" then
			return false, "fireproximityprompt is not available"
		end
		local okE, enabled = pcall(function()
			return prompt.Enabled
		end)
		if okE and enabled == false then
			return false, "prompt disabled"
		end
		local ok, err = pcall(fireproximityprompt, prompt)
		if ok then
			return true, nil
		end
		return false, tostring(err)
	end

	local function clickDialogOption()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		if not pg then
			return false, nil
		end
		local optionsGui = pg:FindFirstChild("options")
		if not optionsGui or not optionsGui.Enabled then
			return false, nil
		end
		local list = {}
		for _, d in ipairs(optionsGui:GetDescendants()) do
			if d:IsA("Frame") and d.Name:match("^%d+option$") then
				local lbl = d:FindFirstChild("text", true) or d:FindFirstChildWhichIsA("TextLabel", true)
				local btn = d:FindFirstChild("button", true) or d:FindFirstChildWhichIsA("ImageButton", true) or d:FindFirstChildWhichIsA("TextButton", true)
				if btn then
					list[#list + 1] = { text = lbl and tostring(lbl.Text) or "", btn = btn }
				end
			end
		end
		if #list == 0 then
			return false, nil
		end
		local pick = nil
		for _, o in ipairs(list) do
			local low = o.text:lower()
			local negative = low:find("not yet") or low:find("cancel") or low:find("decline") or low:find("maybe later") or low:find('"no"')
			local positive = low:find("saw it") or low:find("yes") or low:find("ready") or low:find("claim") or low:find("give") or low:find("continue") or low:find("sure") or low:find("here") or low:find("accept") or low:find("done")
			if positive and not negative then
				pick = o
				break
			end
		end
		if not pick then
			for _, o in ipairs(list) do
				local low = o.text:lower()
				if not (low:find("not yet") or low:find("cancel") or low:find("decline") or low:find("maybe later")) then
					pick = o
					break
				end
			end
		end
		if not pick then
			pick = list[1]
		end
		local clean = pick.text:gsub("<.->", ""):gsub("%[", ""):gsub("%]", ""):gsub('"', ""):gsub("\n", " ")
		if type(firesignal) == "function" then
			local ok = pcall(firesignal, pick.btn.MouseButton1Click)
			if ok then
				return true, clean
			end
		end
		if type(getconnections) == "function" then
			local okC, conns = pcall(getconnections, pick.btn.MouseButton1Click)
			if okC and type(conns) == "table" then
				for _, c in ipairs(conns) do
					local fn = c.Function or c.func
					if type(fn) == "function" then
						local okF = pcall(fn)
						if okF then
							return true, clean
						end
					end
				end
			end
		end
		return false, clean
	end

	local function claimFinalQuest(token)
		local qs = getQS()
		if not qs then
			return false, "QuestShared missing"
		end
		local function state()
			local ok, st = pcall(function()
				return qs:GetState(LocalPlayer, FINAL_QUEST)
			end)
			return ok and tonumber(st) or nil
		end
		local function collected()
			local ok, v = pcall(function()
				return qs:IsRewardCollected(LocalPlayer, FINAL_QUEST)
			end)
			return ok and v == true
		end
		local st = state()
		if st == 4 or collected() then
			return true, nil
		end
		if st ~= 3 then
			return false, "Light It Up is not ready to turn in (state " .. tostring(st) .. ")"
		end
		local boomerPos = BOOMER_FALLBACK
		local prompt = nil
		local offsets = {
			Vector3.new(1.5, 1.0, 5.2),
			Vector3.new(-1.5, 1.0, 5.0),
			Vector3.new(0.5, 1.2, 5.4),
		}
		for attempt = 1, 4 do
			if not alive(token) then
				return false, "stopped"
			end
			setNessieStatus("Finishing Boomer's Big Show", string.format("Talking to Boomer to claim Countdown Caster and unlock Nessie (attempt %d/4)", attempt), "normal")
			local offset = offsets[((attempt - 1) % #offsets) + 1]
			local stand = Vector3.new(boomerPos.X + offset.X, boomerPos.Y + offset.Y, boomerPos.Z + offset.Z)
			goToSpot(stand, Vector3.new(boomerPos.X, boomerPos.Y + 1.5, boomerPos.Z))
			waitAlive(token, 0.85)
			if not alive(token) then
				return false, "stopped"
			end
			local untilAt = os.clock() + 2.5
			while alive(token) and os.clock() < untilAt do
				local bm = Workspace:FindFirstChild("Boomer", true)
				if bm then
					local okp, p = pcall(function()
						return bm:GetPivot().Position
					end)
					if okp and p then
						boomerPos = p
					end
					prompt = bm:FindFirstChildOfClass("ProximityPrompt") or bm:FindFirstChildWhichIsA("ProximityPrompt", true)
					if prompt then
						break
					end
				end
				task.wait(0.1)
			end
			if not alive(token) then
				return false, "stopped"
			end
			if prompt then
				local fired, ferr = firePrompt(prompt)
				nlog("boomer prompt", fired and "fired" or "failed", ferr or "", "attempt", attempt)
				if fired then
					local endAt = os.clock() + 4.0
					while alive(token) and os.clock() < endAt do
						if state() == 4 or collected() then
							return true, nil
						end
						local clicked, text = clickDialogOption()
						if clicked then
							nlog("clicked dialog option:", tostring(text or ""))
							task.wait(0.45)
						else
							task.wait(0.12)
						end
					end
				end
			else
				nlog("Boomer prompt not found on attempt", attempt)
			end
			waitAlive(token, 0.25)
		end
		return false, "Boomer turn-in did not complete (state " .. tostring(state()) .. ")"
	end

	local function cleanupNessieFishing(restoreBait)
		if fish.running then
			stopAutoFish("Nessie hunt stopped")
		end
		if newYears.nessie.prevPreset ~= nil then
			setDropdownProgrammatic("fishPreset", newYears.nessie.prevPreset)
			newYears.nessie.prevPreset = nil
		end
		if newYears.nessie.prevCastDelay ~= nil then
			setSliderProgrammatic("fishCastDelay", newYears.nessie.prevCastDelay)
			newYears.nessie.prevCastDelay = nil
		end
		if newYears.nessie.prevAutoEquip ~= nil then
			setToggleProgrammatic("fishAutoEquip", newYears.nessie.prevAutoEquip == true)
			newYears.nessie.prevAutoEquip = nil
		end
		if newYears.nessie.prevAutoShake ~= nil then
			setToggleProgrammatic("fishAutoShake", newYears.nessie.prevAutoShake == true)
			newYears.nessie.prevAutoShake = nil
		end
		if restoreBait and newYears.nessie.baitChanged then
			local prev = newYears.nessie.prevBait
			if prev and prev ~= "" then
				local okB, errB = equipBait(prev)
				nlog("restored bait", prev, okB and "ok" or tostring(errB or "failed"))
			end
		end
		newYears.nessie.baitChanged = false
		newYears.nessie.prevBait = nil
		resetRodRemote()
	end

	local function runNessieHunt(token)
		local active, evErr = eventActive()
		if not active then
			setNessieStatus("Event ended", "The New Years 2027 event is not active right now.", "warn")
			return "event_ended"
		end
		if evErr then
			nlog("event check error:", evErr)
		end
		local qs = getQS()
		if not qs then
			setNessieStatus("Unavailable", "QuestShared not found in this game.", "warn")
			return "error"
		end
		local function fstate()
			local ok, st = pcall(function()
				return qs:GetState(LocalPlayer, FINAL_QUEST)
			end)
			return ok and tonumber(st) or nil
		end
		local function fcollected()
			local ok, v = pcall(function()
				return qs:IsRewardCollected(LocalPlayer, FINAL_QUEST)
			end)
			return ok and v == true
		end
		local st = fstate()
		if st == nil then
			setNessieStatus("Unavailable", "Could not read Boomer's final quest state.", "warn")
			return "error"
		end
		if st == 1 or st == 2 then
			setNessieStatus("Boomer's Big Show not finished", "Finish Light It Up first, then Auto Catch Nessie will turn it in and start fishing.", "warn")
			notify("New Year Nessie locked", "Finish Boomer's Big Show (Light It Up) first. Auto Catch Nessie handles the final turn-in when it is ready.", "triangle-alert", 6, false)
			return "locked"
		end
		if st == 3 and not fcollected() then
			local okC, why = claimFinalQuest(token)
			if not alive(token) then
				return "stopped"
			end
			if not okC then
				setNessieStatus("Boomer turn-in failed", tostring(why), "warn")
				notify("Boomer turn-in needed", "Talk to Boomer in Moosewood to finish Light It Up, then start Auto Catch Nessie again.", "triangle-alert", 6, false)
				return "handin_failed"
			end
			nlog("Boomer's Big Show turned in; Countdown Caster reward claimed")
		end
		if not alive(token) then
			return "stopped"
		end
		if cfg.newYearsNessieTruffle then
			local count = getBaitCount("Truffle Worm")
			if count > 0 then
				local prevBait = getEquippedBait()
				if prevBait ~= "Truffle Worm" then
					setNessieStatus("Equipping bait", "Equipping Truffle Worm (x" .. count .. " owned)", "normal")
					local okB, errB = equipBait("Truffle Worm")
					if okB then
						newYears.nessie.prevBait = prevBait
						newYears.nessie.baitChanged = true
						nlog("equipped Truffle Worm", "previous=" .. tostring(prevBait))
					else
						nlog("Truffle Worm equip failed:", errB or "unknown")
					end
				else
					newYears.nessie.prevBait = nil
					newYears.nessie.baitChanged = false
					nlog("Truffle Worm already equipped")
				end
			else
				nlog("no Truffle Worm bait; fishing with", tostring(getEquippedBait() or "?"))
			end
		else
			nlog("Truffle Worm auto-equip is off")
		end
		if not alive(token) then
			return "stopped"
		end
		if not hasRod() then
			setNessieStatus("No rod found", "Equip a fishing rod or keep one in your backpack.", "warn")
			return "no_rod"
		end
		setNessieStatus("Going to Moosewood Docks", "Preparing the fishing spot and Auto Fish...", "normal")
		goToSpot(NESSIE_SPOT.pos, NESSIE_SPOT.look)
		waitAlive(token, 0.9)
		if not alive(token) then
			return "stopped"
		end
		newYears.nessie.prevPreset = cfg.fishPreset
		newYears.nessie.prevCastDelay = cfg.fishCastDelay
		newYears.nessie.prevAutoEquip = cfg.fishAutoEquip
		newYears.nessie.prevAutoShake = cfg.fishAutoShake
		setDropdownProgrammatic("fishPreset", "Blatant (risky)")
		setSliderProgrammatic("fishCastDelay", 0.3)
		if not cfg.fishAutoEquip then
			setToggleProgrammatic("fishAutoEquip", true)
		end
		if not cfg.fishAutoShake then
			setToggleProgrammatic("fishAutoShake", true)
		end
		resetRodRemote()
		waitAlive(token, 0.6)
		goToSpot(NESSIE_SPOT.pos, NESSIE_SPOT.look)
		waitAlive(token, 0.4)
		if not alive(token) then
			return "stopped"
		end
		local caughtBase = fishStats.caught
		local bestiaryWasNil = getNessieBestiary() == nil
		newYears.nessie.caught = false
		newYears.nessie.castsStart = fishStats.casts
		newYears.nessie.caughtStart = fishStats.caught
		newYears.nessie.sessionStart = os.clock()
		newYears.nessie.phase = "FISHING"
		setNessieStatus("Fishing Moosewood Docks", "Auto Fish Blatant + Auto shake - waiting for New Year Nessie", "normal")
		startAutoFish()
		if not fish.running then
			setNessieStatus("Auto Fish failed to start", fish.detail or "Check rod and settings", "warn")
			return "fish_failed"
		end
		nlog("fishing started at Moosewood Docks", "bait=" .. tostring(getEquippedBait() or "?"))
		local lastBestiaryCheck = 0
		local lastLine = ""
		while alive(token) and fish.running do
			local caughtNow = fishStats.caught
			local lastFish = fishStats.lastFish
			if caughtNow > caughtBase and lastFish and tostring(lastFish):lower() == string.lower(NESSIE_NAME) then
				newYears.nessie.caught = true
				nlog("CAUGHT New Year Nessie!", "session catches=" .. tostring(caughtNow - caughtBase), "session casts=" .. tostring(fishStats.casts - (newYears.nessie.castsStart or fishStats.casts)))
				setNessieStatus("New Year Nessie caught!", "Stopping Auto Fish and restoring your settings.", "good")
				return "caught"
			end
			local now = os.clock()
			if bestiaryWasNil and now - lastBestiaryCheck > 0.8 then
				lastBestiaryCheck = now
				if getNessieBestiary() ~= nil then
					newYears.nessie.caught = true
					nlog("CAUGHT New Year Nessie (Bestiary confirmed)!")
					setNessieStatus("New Year Nessie caught!", "Stopping Auto Fish and restoring your settings.", "good")
					return "caught"
				end
			end
			local fishLine = tostring(fish.status or "Fishing")
			if fish.detail and fish.detail ~= "" then
				fishLine ..= " - " .. tostring(fish.detail)
			end
			if fishLine ~= lastLine then
				lastLine = fishLine
				newYears.nessie.fishLine = fishLine
				if not newYears.nessie.caught then
					newYears.nessie.status = "Fishing for New Year Nessie"
					newYears.nessie.detail = fishLine
					newYears.nessie.tone = "normal"
				end
			end
			task.wait(0.1)
		end
		if not alive(token) then
			return "stopped"
		end
		if not fish.running then
			setNessieStatus("Auto Fish stopped", "Auto Fish was switched off before New Year Nessie was caught.", "warn")
			return "fish_stopped"
		end
		return "stopped"
	end

	newYears.startNessie = function()
		if not running then
			return
		end
		if newYears.nessie.running then
			return
		end
		local function clearToggle()
			cfg.newYearsNessieAuto = false
			setToggleProgrammatic("newYearsNessieAuto", false)
		end
		local active, evErr = eventActive()
		if not active then
			notify("New Years event ended", "The New Years 2027 event is no longer active.", "triangle-alert", 5, false)
			clearToggle()
			return
		end
		if evErr then
			nlog("event check error:", evErr)
		end
		local qs = getQS()
		if not qs then
			notify("New Years unavailable", "Could not load QuestShared in this game.", "triangle-alert", 5, false)
			clearToggle()
			return
		end
		local okS, st = pcall(function()
			return qs:GetState(LocalPlayer, FINAL_QUEST)
		end)
		st = okS and tonumber(st) or nil
		if st == nil then
			notify("Quest state unavailable", "Could not read Boomer's final quest right now. Try again in a moment.", "triangle-alert", 5, false)
			clearToggle()
			return
		end
		if st == 1 or st == 2 then
			notify("Boomer's Big Show not finished", "Finish Boomer's questline through Light It Up first. When Light It Up is ready to turn in, Auto Catch Nessie claims it for you.", "triangle-alert", 6, false)
			clearToggle()
			return
		end
		if not hasRod() then
			notify("No fishing rod", "Equip a rod or keep one in your backpack first.", "triangle-alert", 5, false)
			clearToggle()
			return
		end
		if newYears.running and stopNewYearsTubes then
			stopNewYearsTubes("Stopped for Nessie hunt")
		end
		if fang.running and stopFangAuto then
			stopFangAuto("Stopped for Nessie hunt", true)
		end
		if apollo.running and stopApolloAuto then
			stopApolloAuto("Stopped for Nessie hunt", true)
		end
		if moneyFarm.running and stopMoneyFarm then
			stopMoneyFarm("Stopped for Nessie hunt", true)
		end
		if fish.running then
			stopAutoFish("Restarting for Nessie hunt")
		end
		newYears.nessie.running = true
		newYears.nessie.phase = "STARTING"
		newYears.nessie.runToken += 1
		local token = newYears.nessie.runToken
		newYears.nessie.startedAt = os.clock()
		newYears.nessie.sessionStart = os.clock()
		newYears.nessie.castsStart = fishStats.casts
		newYears.nessie.caughtStart = fishStats.caught
		newYears.nessie.caught = false
		newYears.nessie.status = "Starting New Year Nessie hunt"
		newYears.nessie.detail = "Checking Boomer's Big Show..."
		newYears.nessie.tone = "normal"
		cfg.newYearsNessieAuto = true
		setToggleProgrammatic("newYearsNessieAuto", true)
		notify("New Year Nessie hunt started", "Checks Boomer's Big Show, equips Truffle Worm if owned and fishes at Moosewood Docks.", "trophy", 4, false)
		task.spawn(function()
			local ok, result = pcall(function()
				return runNessieHunt(token)
			end)
			if not ok then
				nlog("error:", result)
				if token == newYears.nessie.runToken then
					setNessieStatus("Error", tostring(result), "warn")
					notify("New Year Nessie hunt error", tostring(result):sub(1, 160), "triangle-alert", 5, false)
				end
			end
			if token == newYears.nessie.runToken then
				local wasCaught = newYears.nessie.caught
				local finalStatus, finalDetail, finalTone = newYears.nessie.status, newYears.nessie.detail, newYears.nessie.tone
				cleanupNessieFishing(true)
				newYears.nessie.running = false
				newYears.nessie.phase = "IDLE"
				cfg.newYearsNessieAuto = false
				setToggleProgrammatic("newYearsNessieAuto", false)
				if wasCaught then
					newYears.nessie.status = "New Year Nessie caught!"
					newYears.nessie.detail = "Added to your Bestiary. Auto Fish stopped and settings restored."
					newYears.nessie.tone = "good"
					notify("New Year Nessie caught!", "Added to your Bestiary! Auto Fish stopped and settings restored.", "trophy", 8, false)
				else
					newYears.nessie.status = finalStatus or "Stopped"
					newYears.nessie.detail = finalDetail or ""
					newYears.nessie.tone = finalTone or "normal"
				end
				nlog("hunt ended:", "result=" .. tostring(result), "caught=" .. tostring(wasCaught), "elapsed=" .. string.format("%.0fs", os.clock() - (newYears.nessie.startedAt or os.clock())))
			end
		end)
	end

	newYears.stopNessie = function(reason)
		if not newYears.nessie.running and not cfg.newYearsNessieAuto then
			setNessieStatus("Idle", "Auto Catch New Year Nessie is off.", "normal")
			return
		end
		newYears.nessie.running = false
		newYears.nessie.phase = "IDLE"
		newYears.nessie.runToken += 1
		cfg.newYearsNessieAuto = false
		setToggleProgrammatic("newYearsNessieAuto", false)
		cleanupNessieFishing(true)
		setNessieStatus("Stopped", reason or "Auto Catch New Year Nessie is off.", "normal")
		nlog("stopped:", tostring(reason or "off"))
	end

	task.spawn(function()
		while running do
			local ok = pcall(function()
				if newYears.nessieStatusPara then
					local line = tostring(newYears.nessie.status or "Idle - Auto Catch New Year Nessie is off.")
					if newYears.nessie.detail and newYears.nessie.detail ~= "" then
						line ..= " - " .. newYears.nessie.detail
					end
					newYears.nessieStatusPara:SetDesc(line)
				end
				if newYears.nessieInfoPara then
					local night, clock = getTimeInfo()
					local timeText = "Time ?"
					if night ~= nil then
						timeText = (night and "Night" or "Day") .. string.format(" (%.1f)", clock or 0)
					end
					local cel = getCelebration()
					local celText = "Celebration off"
					if cel then
						celText = string.format("Celebration x%.2f Nessie / x%.2f Luck (stack %d)", cel.nessie, cel.luck, cel.stack)
					end
					local sessionCatches = math.max(0, fishStats.caught - (newYears.nessie.caughtStart or fishStats.caught))
					local sessionCasts = math.max(0, fishStats.casts - (newYears.nessie.castsStart or fishStats.casts))
					local elapsed = newYears.nessie.running and formatDuration(os.clock() - (newYears.nessie.startedAt or os.clock())) or "0s"
					local best = getNessieBestiary() ~= nil and "Caught" or "Not caught"
					local baitName = getEquippedBait() or "?"
					local truffle = getBaitCount("Truffle Worm")
					newYears.nessieInfoPara:SetDesc(string.format("%s | Bait %s (Truffle x%d) | Session %s, %d catches / %d casts | %s | Bestiary: %s", timeText, baitName, truffle, elapsed, sessionCatches, sessionCasts, celText, best))
				end
			end)
			task.wait(0.4)
		end
	end)
end





do
	local function mlog(...)
		local parts = {}
		for i = 1, select("#", ...) do
			parts[#parts + 1] = tostring(select(i, ...))
		end
		log("[money]", table.concat(parts, " "))
	end

	local METHODS = {
		living = {
			name = "Living Garden",
			flag = "moneyFarmLivingGarden",
			pos = Vector3.new(-2346, -320, -2956),
			look = Vector3.new(-2346, -324.5, -2930),
			totems = { "Northstar Borealis Totem", "Clearcast Totem" },
		},
		castaway = {
			name = "Castaway Cliffs",
			flag = "moneyFarmCastaway",
			pos = Vector3.new(601, 160, -1805),
			look = Vector3.new(601, 155, -1859),
			totems = {},
		},
		depths = {
			name = "The Depths",
			flag = "moneyFarmDepths",
			pos = Vector3.new(958, -739, 1370),
			look = Vector3.new(958, -750, 1442),
			totems = {},
		},
	}
	local METHOD_KEYS = { "living", "castaway", "depths" }

	local function formatMoney(n)
		n = tonumber(n) or 0
		if n >= 1e9 then
			return string.format("%.2fB", n / 1e9)
		elseif n >= 1e6 then
			return string.format("%.2fM", n / 1e6)
		elseif n >= 1e3 then
			return string.format("%.1fK", n / 1e3)
		end
		return tostring(math.floor(n + 0.5))
	end

	local function formatDurationShort(sec)
		sec = math.max(0, math.floor(tonumber(sec) or 0))
		local h = math.floor(sec / 3600)
		local m = math.floor((sec % 3600) / 60)
		local s = sec % 60
		if h > 0 then
			return string.format("%dh %dm", h, m)
		elseif m > 0 then
			return string.format("%dm %ds", m, s)
		end
		return string.format("%ds", s)
	end

	local lpdCache = nil
	local function getLocalDataFolder()
		if not lpdCache then
			local ok, mod = pcall(function()
				return require(ReplicatedStorage.client.modules.legacyLocalPlayerData)
			end)
			if ok and type(mod) == "table" and type(mod.fetch) == "function" then
				lpdCache = mod
			end
		end
		if lpdCache then
			local ok, folder = pcall(function()
				return lpdCache.fetch()
			end)
			if ok and folder then
				return folder
			end
		end
		return nil
	end

	local function readCoins()
		local folder = getLocalDataFolder()
		if folder then
			local stats = folder:FindFirstChild("Stats")
			local c = stats and stats:FindFirstChild("coins")
			if c and c:IsA("ValueBase") then
				return tonumber(c.Value)
			end
		end
		return nil
	end

	local function getSellRemote()
		local ev = ReplicatedStorage:FindFirstChild("events")
		return ev and ev:FindFirstChild("SellAll") or nil
	end

	local function resetFishingRod()
		local packages = ReplicatedStorage:FindFirstChild("packages")
		local net = packages and packages:FindFirstChild("Net")
		local resetRE = net and net:FindFirstChild("RE/FishingRod/Reset")
		if resetRE then
			pcall(function()
				resetRE:FireServer()
			end)
		end
	end

	local function sellAllNow()
		local sellAll = getSellRemote()
		if not sellAll then
			return false, 0
		end
		local before = readCoins()
		local ok, res = pcall(function()
			return sellAll:InvokeServer()
		end)
		if not ok or not res then
			return false, 0
		end
		task.wait(0.3)
		local after = readCoins()
		local delta = before and after and math.max(0, after - before) or 0
		if delta <= 0 then
			
			task.wait(0.35)
			local after2 = readCoins()
			if after2 then
				after = after2
				delta = before and math.max(0, after2 - before) or 0
			end
		end
		return true, delta, after
	end

	local function getInventoryTable()
		local ok, dc = pcall(function()
			return require(ReplicatedStorage.client.legacyControllers.DataController)
		end)
		if ok and type(dc) == "table" and dc.InventoryReplicator and dc.InventoryReplicator.Data then
			return dc.InventoryReplicator.Data.Inventory
		end
		return nil
	end

	local function inventoryKeys()
		local set = {}
		local inv = getInventoryTable()
		if inv then
			for k in pairs(inv) do
				set[k] = true
			end
		end
		return set
	end

	local fishLibCache = nil
	local function isFishName(name)
		if fishLibCache == nil then
			local ok, lib = pcall(function()
				return require(ReplicatedStorage.shared.modules.library)
			end)
			fishLibCache = (ok and type(lib) == "table" and type(lib.fish) == "table") and lib.fish or false
		end
		return fishLibCache and fishLibCache[name] ~= nil or false
	end

	
	
	local function countUnsoldFish()
		local inv = getInventoryTable()
		if not inv then
			return 0
		end
		local n = 0
		for k, v in pairs(inv) do
			if not moneyFarm.knownInv[k] and type(v) == "table" and type(v.name) == "string" then
				local fav = type(v.sub) == "table" and v.sub.Favourited == true
				if not fav and isFishName(v.name) then
					n += 1
				end
			end
		end
		return n
	end

	local function getEquippedRodTool()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		for _, c in ipairs(char:GetChildren()) do
			if c:IsA("Tool") then
				local values = c:FindFirstChild("values")
				if values and values:FindFirstChild("state") then
					return c
				end
			end
		end
		return nil
	end

	local function hasRodInBackpack()
		local bp = LocalPlayer:FindFirstChild("Backpack")
		if not bp then
			return false
		end
		for _, c in ipairs(bp:GetChildren()) do
			if c:IsA("Tool") then
				local values = c:FindFirstChild("values")
				if values and values:FindFirstChild("state") then
					return true
				end
			end
		end
		return false
	end

	local function findToolByName(name)
		local containers = { LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }
		for _, container in ipairs(containers) do
			if container then
				for _, c in ipairs(container:GetChildren()) do
					if c:IsA("Tool") and c.Name == name then
						return c
					end
				end
			end
		end
		return nil
	end

	local function popTotem(name)
		local tool = findToolByName(name)
		if not tool then
			return false, "not in backpack"
		end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then
			return false, "no character"
		end
		if tool.Parent ~= char then
			pcall(function()
				hum:UnequipTools()
			end)
			task.wait(0.25)
			for _ = 1, 3 do
				if tool.Parent == nil then
					break
				end
				pcall(function()
					hum:EquipTool(tool)
				end)
				local waited = 0
				while tool.Parent ~= char and waited < 0.5 and tool.Parent ~= nil do
					task.wait(0.05)
					waited += 0.05
				end
				if tool.Parent == char then
					break
				end
				task.wait(0.2)
			end
		end
		if tool.Parent ~= char then
			return false, "could not equip"
		end
		local vim = nil
		pcall(function()
			vim = game:GetService("VirtualInputManager")
		end)
		for _ = 1, 2 do
			if tool.Parent == nil then
				break
			end
			pcall(function()
				tool:Activate()
			end)
			task.wait(0.25)
			if tool.Parent == nil then
				break
			end
			if vim then
				local okv, vp = pcall(function()
					return Workspace.CurrentCamera.ViewportSize
				end)
				if not okv or not vp then
					vp = Vector2.new(1280, 720)
				end
				local cx, cy = vp.X / 2, vp.Y / 2
				pcall(function()
					vim:SendMouseMoveEvent(cx, cy, game)
					task.wait(0.08)
					vim:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
					task.wait(0.12)
					vim:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
				end)
				task.wait(0.7)
			end
		end
		local consumed = tool.Parent == nil
		if not consumed and tool.Parent == char then
			pcall(function()
				hum:UnequipTools()
			end)
		end
		if consumed then
			return true, "used"
		end
		return false, "not consumed"
	end

	local function refreshMoneyStatsText()
		local elapsed = moneyFarm.running and (os.clock() - moneyFarm.sessionStart) or (moneyFarm.lastElapsed or 0)
		
		local now = os.clock()
		local samples = moneyFarm.samples or {}
		local windowSum = 0
		for i = #samples, 1, -1 do
			if now - samples[i].t > 60 then
				table.remove(samples, i)
			else
				windowSum += samples[i].d
			end
		end
		if elapsed >= 12 then
			moneyFarm.rateNow = windowSum / math.min(elapsed, 60) * 3600
		else
			moneyFarm.rateNow = 0
		end
		moneyFarm.rateLabel = elapsed >= 12 and (formatMoney(moneyFarm.rateNow) .. " C$/hr") or "sampling..."
		local catches = moneyFarm.running and (fishStats.caught - moneyFarm.catchesStart) or moneyFarm.catches
		if catches < 0 then
			catches = 0
		end
		moneyFarm.catches = catches
		moneyFarm.lastElapsed = elapsed
		local avg = catches > 0 and (moneyFarm.earned / catches) or 0
		local coinsText = moneyFarm.coinsNow and (formatMoney(moneyFarm.coinsNow) .. " C$") or "-"
		local lastText = moneyFarm.sales > 0 and ("+" .. formatMoney(moneyFarm.lastSale) .. " C$") or "-"
		moneyFarm.statsText = string.format(
			"Earned: %s C$  |  Rate (60s): %s  |  Sales: %d  |  Catches: %d  |  Avg/catch: %s C$  |  Last sale: %s  |  Session: %s  |  Coins: %s",
			formatMoney(moneyFarm.earned),
			moneyFarm.rateLabel or "...",
			moneyFarm.sales,
			catches,
			formatMoney(avg),
			lastText,
			formatDurationShort(elapsed),
			coinsText
		)
	end

	local function moneySellLoop()
		while running and moneyFarm.running do
			local okLoop, errLoop = pcall(function()
				if not moneyFarm.running then
					return
				end
				if moneyFarm.coinsNow == nil then
					moneyFarm.coinsNow = readCoins()
				end
				local catches = fishStats.caught - moneyFarm.catchesStart
				if catches < 0 then
					catches = 0
				end
				moneyFarm.catches = catches
				
				
				local newFish = countUnsoldFish()
				local now = os.clock()
				if cfg.moneyAutoSell and (newFish > 0 or catches > moneyFarm.soldCatchMark) and now >= (moneyFarm.nextSellAt or 0) then
					local sold, delta, after = sellAllNow()
					if sold then
						if delta > 0 then
							moneyFarm.sales += 1
							moneyFarm.lastSale = delta
							moneyFarm.lastSaleAt = now
							moneyFarm.earned += delta
							moneyFarm.samples[#moneyFarm.samples + 1] = { t = now, d = delta }
							moneyFarm.tone = "good"
							mlog("sold +" .. tostring(delta), "sales=" .. moneyFarm.sales, "earned=" .. moneyFarm.earned, "catches=" .. catches)
						end
						moneyFarm.soldCatchMark = catches
						moneyFarm.knownInv = inventoryKeys()
						moneyFarm.nextSellAt = os.clock() + 0.45
						moneyFarm.coinsNow = after or readCoins()
					else
						moneyFarm.nextSellAt = now + 1.0
					end
				elseif not cfg.moneyAutoSell then
					moneyFarm.coinsNow = moneyFarm.coinsNow or readCoins()
				end
				refreshMoneyStatsText()
				local elapsed = os.clock() - moneyFarm.sessionStart
				moneyFarm.hudDetail = string.format(
					"%s  Â·  %s C$ earned  Â·  %d fish  Â·  %d sales  Â·  %s",
					moneyFarm.rateLabel or "...",
					formatMoney(moneyFarm.earned),
					catches,
					moneyFarm.sales,
					formatDurationShort(elapsed)
				)
				if moneyFarm.sales > 0 then
					moneyFarm.detail = string.format("Auto-selling  Â·  last sale +%s C$  Â·  %d sold", formatMoney(moneyFarm.lastSale), moneyFarm.sales)
				else
					moneyFarm.detail = "Waiting for the first catch"
				end
			end)
			if not okLoop then
				mlog("loop error:", errLoop)
			end
			task.wait(0.18)
		end
	end

	local function stopAllMoneyToggles(exceptKey)
		for _, key in ipairs(METHOD_KEYS) do
			local m = METHODS[key]
			if key ~= exceptKey then
				cfg[m.flag] = false
				setToggleProgrammatic(m.flag, false)
			end
		end
	end

	startMoneyFarm = function(methodKey)
		if not running then
			return
		end
		local method = METHODS[methodKey]
		if not method then
			return
		end
		if moneyFarm.running then
			stopMoneyFarm("Switching method", true)
		end
		if apollo.running and stopApolloAuto then
			stopApolloAuto("Stopped for Money Farm", true)
		end
		if fang.running and stopFangAuto then
			stopFangAuto("Stopped for Money Farm", true)
		end
		if heaven.running and stopHeavenAuto then
			pcall(stopHeavenAuto, true)
		end
		moneyFarm.prevPreset = cfg.fishPreset
		moneyFarm.prevCastDelay = cfg.fishCastDelay
		moneyFarm.prevAutoEquip = cfg.fishAutoEquip
		if fish.running then
			stopAutoFish("Restarting for Money Farm")
		end
		moneyFarm.running = true
		moneyFarm.method = methodKey
		moneyFarm.methodName = method.name
		moneyFarm.flag = method.flag
		moneyFarm.status = "Starting " .. method.name
		moneyFarm.detail = "Preparing the spot"
		moneyFarm.tone = "normal"
		moneyFarm.hudDetail = "Starting..."
		moneyFarm.sessionStart = os.clock()
		moneyFarm.lastElapsed = 0
		moneyFarm.earned = 0
		moneyFarm.lastSale = 0
		moneyFarm.lastSaleAt = 0
		moneyFarm.sales = 0
		moneyFarm.catchesStart = fishStats.caught
		moneyFarm.catches = 0
		moneyFarm.soldCatchMark = 0
		moneyFarm.nextSellAt = 0
		moneyFarm.rateNow = 0
		moneyFarm.selling = false
		moneyFarm.coinsNow = nil
		moneyFarm.samples = {}
		moneyFarm.rateLabel = "..."
		moneyFarm.knownInv = inventoryKeys()
		refreshMoneyStatsText()
		stopAllMoneyToggles(methodKey)
		cfg[method.flag] = true
		setToggleProgrammatic(method.flag, true)
		mlog("start", methodKey, method.name)
		notify("Money Farm", "Starting at " .. method.name .. " - auto-sell " .. (cfg.moneyAutoSell and "on" or "off"), "coins", 4, false)

		task.spawn(function()
			local okSetup, errSetup = pcall(function()
				local function goToSpot()
					local char = LocalPlayer.Character
					if not char then
						return
					end
					local lookAt = Vector3.new(method.look.X, method.pos.Y, method.look.Z)
					pcall(function()
						char:PivotTo(CFrame.lookAt(method.pos, lookAt))
					end)
					task.wait(0.25)
					local cam = Workspace.CurrentCamera
					if cam then
						pcall(function()
							cam.CFrame = CFrame.lookAt(method.pos + Vector3.new(0, 3, 0), Vector3.new(method.look.X, method.look.Y + 1, method.look.Z))
						end)
					end
				end
				goToSpot()
				task.wait(0.9)
				if not (running and moneyFarm.running and moneyFarm.method == methodKey) then
					return
				end
				if cfg.moneyUseTotems then
					for _, totemName in ipairs(method.totems or {}) do
						if not (running and moneyFarm.running and moneyFarm.method == methodKey) then
							return
						end
						if findToolByName(totemName) then
							moneyFarm.status = "Using " .. totemName
							moneyFarm.detail = method.name
							moneyFarm.hudDetail = "Using " .. totemName
							local used, why = popTotem(totemName)
							mlog("totem", totemName, used and "used" or ("not used (" .. tostring(why) .. ")"))
							task.wait(0.6)
						end
					end
				end
				if not (running and moneyFarm.running and moneyFarm.method == methodKey) then
					return
				end
				
				setDropdownProgrammatic("fishPreset", "Blatant (risky)")
				setSliderProgrammatic("fishCastDelay", 0.3)
				if not cfg.fishAutoEquip then
					setToggleProgrammatic("fishAutoEquip", true)
				end
				if not getEquippedRodTool() and not hasRodInBackpack() then
					moneyFarm.status = "No rod found"
					moneyFarm.detail = "Keep a fishing rod in your inventory"
					moneyFarm.tone = "warn"
					moneyFarm.hudDetail = "No fishing rod found in your inventory"
					mlog("no rod found")
					return
				end
				
				do
					local pref = { "Seraphic Rod", "No-Life Rod", "Heaven's Rod", "Zeus Rod", "Poseidon Rod", "Maelstrom", "Rod Of The Depths", "Abyssal Specter Rod", "Miku's Melody", "Fortune Rod", "Avalanche Rod", "Volcanic Rod" }
					local pk = ReplicatedStorage:FindFirstChild("packages")
					local net = pk and pk:FindFirstChild("Net")
					local eqRF = net and net:FindFirstChild("RF/Rod/Equip")
					local curRod = nil
					local okL, lpd = pcall(function()
						return require(ReplicatedStorage.client.modules.legacyLocalPlayerData).fetch()
					end)
					if okL and lpd and lpd:FindFirstChild("Stats") and lpd.Stats:FindFirstChild("rod") then
						curRod = tostring(lpd.Stats.rod.Value)
					end
					local strong = false
					for _, nm in ipairs(pref) do
						if nm == curRod then
							strong = true
							break
						end
					end
					if not strong and eqRF then
						for _, nm in ipairs(pref) do
							if not (running and moneyFarm.running and moneyFarm.method == methodKey) then
								break
							end
							local okEq, resEq = pcall(function()
								return eqRF:InvokeServer(nm)
							end)
							if okEq and resEq then
								moneyFarm.status = "Equipping " .. nm
								moneyFarm.detail = method.name
								moneyFarm.hudDetail = "Equipping " .. nm
								task.wait(0.9)
								pcall(function()
									local bpMod = require(ReplicatedStorage.client.modules.ui.Backpack)
									if bpMod and bpMod.equipRod then
										bpMod.equipRod()
									end
								end)
								task.wait(0.5)
								break
							end
						end
					end
				end
				
				resetFishingRod()
				task.wait(0.6)
				goToSpot()
				task.wait(0.4)
				moneyFarm.status = "Farming " .. method.name
				moneyFarm.detail = "Casting..."
				moneyFarm.tone = "normal"
				startAutoFish()
				moneyFarm.coinsNow = readCoins()
				task.spawn(moneySellLoop)
				mlog("fishing started at", method.name)
			end)
			if not okSetup then
				mlog("setup error:", errSetup)
				moneyFarm.status = "Farm error"
				moneyFarm.detail = tostring(errSetup)
				moneyFarm.tone = "bad"
			end
		end)
	end

	stopMoneyFarm = function(reason, silent)
		local was = moneyFarm.running
		if not was then
			return
		end
		moneyFarm.running = false
		for _, key in ipairs(METHOD_KEYS) do
			local m = METHODS[key]
			cfg[m.flag] = false
			setToggleProgrammatic(m.flag, false)
		end
		if fish.running then
			stopAutoFish(silent and "Money Farm stopped" or (reason or "Money Farm stopped"))
		end
		resetFishingRod()
		
		
		if cfg.moneyAutoSell then
			local unsold = countUnsoldFish()
			if unsold > 0 then
				local sold, delta = sellAllNow()
				if sold and delta > 0 then
					moneyFarm.sales += 1
					moneyFarm.lastSale = delta
					moneyFarm.lastSaleAt = os.clock()
					moneyFarm.earned += delta
					moneyFarm.samples[#moneyFarm.samples + 1] = { t = os.clock(), d = delta }
					moneyFarm.coinsNow = readCoins()
					mlog("final flush sold +" .. tostring(delta), "leftover fish=" .. tostring(unsold))
				end
			end
		end
		moneyFarm.knownInv = inventoryKeys()
		if moneyFarm.prevPreset then
			setDropdownProgrammatic("fishPreset", moneyFarm.prevPreset)
			moneyFarm.prevPreset = nil
		end
		if moneyFarm.prevCastDelay then
			setSliderProgrammatic("fishCastDelay", moneyFarm.prevCastDelay)
			moneyFarm.prevCastDelay = nil
		end
		if moneyFarm.prevAutoEquip ~= nil then
			setToggleProgrammatic("fishAutoEquip", moneyFarm.prevAutoEquip == true)
			moneyFarm.prevAutoEquip = nil
		end
		refreshMoneyStatsText()
		moneyFarm.status = "Stopped"
		moneyFarm.detail = reason or "Money Farm is off"
		moneyFarm.tone = "normal"
		moneyFarm.hudDetail = string.format("Stopped  Â·  %s C$ earned  Â·  %s C$/hr", formatMoney(moneyFarm.earned), formatMoney(moneyFarm.rateNow))
		mlog("stopped", reason or "", "earned=" .. moneyFarm.earned, "sales=" .. moneyFarm.sales)
		if not silent then
			notify("Money Farm", string.format("Stopped. Earned %s C$ this session.", formatMoney(moneyFarm.earned)), "circle-pause", 4, false)
		end
	end

	
	task.spawn(function()
		while running do
			local ok, err = pcall(function()
				if moneyStatusPara then
					local line = tostring(moneyFarm.status or "Idle")
					if moneyFarm.detail and moneyFarm.detail ~= "" then
						line ..= "  -  " .. moneyFarm.detail
					end
					moneyStatusPara:SetDesc(line)
				end
				if moneyStatsPara then
					moneyStatsPara:SetDesc(moneyFarm.statsText or "")
				end
			end)
			if not ok then
				
			end
			task.wait(0.4)
		end
	end)
end





do
	local function flog(...)
		local parts = {}
		for i = 1, select("#", ...) do
			parts[#parts + 1] = tostring(select(i, ...))
		end
		log("[fang]", table.concat(parts, " "))
	end

	local ROD_NAME = "Rod Of The Forgotten Fang"
	local NEED_FANG = 2
	local NEED_SPINE = 2
	local NEED_LUNAR = 1
	local DEFAULT_COST = 500000
	local FISH_SPOT = Vector3.new(5565, 128.5, -195)
	local FISH_FOCUS = Vector3.new(5927, 128.5, 311)
	local ANVIL_POS = Vector3.new(-3158, -741, 1682)
	local ANVIL_LOOK = Vector3.new(-3160, -744, 1679)
	local outward = Vector3.new(FISH_SPOT.X - FISH_FOCUS.X, 0, FISH_SPOT.Z - FISH_FOCUS.Z).Unit

	local function resetFishingRod()
		local packages = ReplicatedStorage:FindFirstChild("packages")
		local net = packages and packages:FindFirstChild("Net")
		local resetRE = net and net:FindFirstChild("RE/FishingRod/Reset")
		if resetRE then
			pcall(function()
				resetRE:FireServer()
			end)
		end
	end

	local function getInventoryTable()
		local ok, dc = pcall(function()
			return require(ReplicatedStorage.client.legacyControllers.DataController)
		end)
		if ok and type(dc) == "table" and dc.InventoryReplicator and dc.InventoryReplicator.Data then
			return dc.InventoryReplicator.Data.Inventory
		end
		return nil
	end

	local function readCoins()
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.client.modules.legacyLocalPlayerData)
		end)
		if ok and type(mod) == "table" and type(mod.fetch) == "function" then
			local okF, folder = pcall(function()
				return mod.fetch()
			end)
			if okF and folder then
				local stats = folder:FindFirstChild("Stats")
				local c = stats and stats:FindFirstChild("coins")
				if c and c:IsA("ValueBase") then
					return tonumber(c.Value)
				end
			end
		end
		return nil
	end

	local function ownsRod()
		local ok, sdh = pcall(function()
			return require(ReplicatedStorage.shared.modules.SharedDataHelper)
		end)
		if ok and type(sdh) == "table" and type(sdh.indexNewFormat) == "function" then
			local ok2, res = pcall(function()
				return sdh.indexNewFormat(LocalPlayer, { "Rods", ROD_NAME })
			end)
			if ok2 and res then
				return true
			end
		end
		return false
	end

	local function getRecipeInfo()
		local cost = DEFAULT_COST
		local level = 450
		local ok, recipes = pcall(function()
			return require(ReplicatedStorage.shared.modules.library.recipes)
		end)
		local rec = ok and type(recipes) == "table" and recipes[ROD_NAME] or nil
		if type(rec) == "table" then
			cost = tonumber(rec.Cost) or cost
			level = tonumber(rec.Level) or level
		end
		return cost, level
	end

	local function refreshCounts()
		local counts = { fang = 0, spine = 0, lunar = 0 }
		local inv = getInventoryTable()
		if inv then
			for _, v in pairs(inv) do
				if type(v) == "table" and type(v.name) == "string" then
					local name = v.name
					if name == "Meg's Fang" or name == "Meg's Spine" or name == "Lunar Thread" then
						local n = tonumber(type(v.sub) == "table" and v.sub.Stack or 1) or 1
						if name == "Meg's Fang" then
							counts.fang += n
						elseif name == "Meg's Spine" then
							counts.spine += n
						else
							counts.lunar += n
						end
					end
				end
			end
		end
		fang.counts = counts
		fang.owned = ownsRod()
		fang.coins = readCoins()
		return counts
	end

	refreshFangProgress = function()
		if not running then
			return
		end
		refreshCounts()
	end

	local function materialsReady(counts)
		return counts.fang >= NEED_FANG and counts.spine >= NEED_SPINE and counts.lunar >= NEED_LUNAR
	end

	local function placeAtFishingSpot()
		local function place()
			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not char or not hrp then
				return false
			end
			local look = Vector3.new(FISH_SPOT.X + outward.X, FISH_SPOT.Y, FISH_SPOT.Z + outward.Z)
			pcall(function()
				char:PivotTo(CFrame.lookAt(FISH_SPOT, look))
			end)
			local cam = Workspace.CurrentCamera
			if cam then
				pcall(function()
					cam.CFrame = CFrame.lookAt(FISH_SPOT + Vector3.new(0, 4, 0), look + Vector3.new(0, 1, 0))
				end)
			end
			return true
		end
		if not place() then
			return false
		end
		task.wait(0.5)
		return place()
	end

	local function getCraftGui()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local hud = pg and pg:FindFirstChild("hud")
		local safe = hud and hud:FindFirstChild("safezone")
		return safe and safe:FindFirstChild("crafting") or nil
	end

	local function findCraftingPrompt()
		local rc = Workspace:FindFirstChild("RodCrafting")
		if not rc then
			return nil
		end
		local ip = rc:FindFirstChild("InteractPart")
		local prompt = ip and ip:FindFirstChild("prompt") or nil
		if not prompt then
			for _, d in ipairs(rc:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					prompt = d
					break
				end
			end
		end
		return prompt
	end

	local function openCraftingAtAnvil()
		local deadline = os.clock() + 7.0
		while running and os.clock() < deadline do
			local craft = getCraftGui()
			if craft and craft.Visible then
				return craft
			end
			local prompt = findCraftingPrompt()
			if prompt and type(fireproximityprompt) == "function" then
				pcall(fireproximityprompt, prompt)
				task.wait(0.6)
			else
				task.wait(0.25)
			end
		end
		local craft = getCraftGui()
		if craft and craft.Visible then
			return craft
		end
		return nil, "Crafting window did not open"
	end

	local function fireUiButton(btn, includePointer)
		if type(firesignal) ~= "function" then
			return
		end
		pcall(firesignal, btn.Activated)
		if includePointer then
			pcall(firesignal, btn.MouseButton1Down)
			pcall(firesignal, btn.MouseButton1Up)
			pcall(firesignal, btn.MouseButton1Click)
		end
	end

	local function selectRecipe(craft)
		local items = craft:FindFirstChild("items")
		local rods = items and items:FindFirstChild("Rods")
		if not rods then
			return false, "Rod recipe list not found"
		end
		local target = nil
		for _, c in ipairs(rods:GetChildren()) do
			if c:IsA("ImageButton") and c.Name == ROD_NAME then
				target = c
				break
			end
		end
		if not target then
			return false, "Recipe not listed"
		end
		if type(firesignal) ~= "function" then
			return false, "firesignal unavailable"
		end
		local prev = craft:FindFirstChild("preview")
		local ip = prev and prev:FindFirstChild("itempreview")
		local title = ip and ip:FindFirstChild("rodtitle")
		local deadline = os.clock() + 2.5
		local tries = 0
		while os.clock() < deadline do
			tries += 1
			fireUiButton(target, tries > 2)
			task.wait(0.28)
			prev = craft:FindFirstChild("preview")
			ip = prev and prev:FindFirstChild("itempreview")
			title = ip and ip:FindFirstChild("rodtitle")
			if title and tostring(title.Text):find(ROD_NAME, 1, true) then
				return true, prev
			end
		end
		return false, "Recipe did not select"
	end

	local function readPreviewMaterials(prev)
		local mats = {}
		local list = prev and prev:FindFirstChild("list")
		if not list then
			return mats
		end
		for _, c in ipairs(list:GetChildren()) do
			if c:IsA("GuiObject") and c.Name ~= "ItemTemplate" then
				local amount = c:FindFirstChild("amount")
				if amount and amount:IsA("TextLabel") then
					local have, need = tostring(amount.Text):match("(%d+)%s*/%s*(%d+)")
					if have and need then
						mats[#mats + 1] = { name = c.Name, have = tonumber(have), need = tonumber(need) }
					end
				end
			end
		end
		return mats
	end

	local function performCraft()
		fang.status = "Crafting at Ancient Archives"
		fang.detail = "Opening Rod Crafting"
		resetFishingRod()
		local char = LocalPlayer.Character
		if not char then
			fang.lastError = "No character"
			return false
		end
		pcall(function()
			char:PivotTo(CFrame.lookAt(ANVIL_POS, Vector3.new(ANVIL_LOOK.X, ANVIL_POS.Y, ANVIL_LOOK.Z)))
		end)
		task.wait(0.7)
		local cam = Workspace.CurrentCamera
		if cam then
			pcall(function()
				cam.CFrame = CFrame.lookAt(ANVIL_POS + Vector3.new(0, 4, 0), ANVIL_LOOK)
			end)
		end
		local craft, why = openCraftingAtAnvil()
		if not craft then
			fang.lastError = why or "Crafting window did not open"
			return false
		end
		fang.detail = "Selecting Rod Of The Forgotten Fang"
		local okSel, prevOrWhy = selectRecipe(craft)
		if not okSel then
			fang.lastError = tostring(prevOrWhy)
			return false
		end
		local prev = prevOrWhy
		local mats = readPreviewMaterials(prev)
		local missing = {}
		for _, m in ipairs(mats) do
			if m.have < m.need then
				missing[#missing + 1] = string.format("%s %d/%d", m.name, m.have, m.need)
			end
		end
		if #missing > 0 then
			fang.lastError = "Missing materials: " .. table.concat(missing, ", ")
			return false
		end
		local craftBtn = prev:FindFirstChild("Craft")
		if not craftBtn then
			fang.lastError = "Craft button missing"
			return false
		end
		fang.detail = "Pressing Craft"
		for attempt = 1, 3 do
			if not (running and fang.running) then
				return false
			end
			fireUiButton(craftBtn, attempt > 1)
			local deadline = os.clock() + 2.2
			while os.clock() < deadline do
				task.wait(0.2)
				if ownsRod() then
					return true
				end
			end
			if ownsRod() then
				return true
			end
		end
		fang.lastError = "Craft click did not complete"
		return false
	end

	local function restoreFishingSettings()
		if fang.prevPreset ~= nil then
			setDropdownProgrammatic("fishPreset", fang.prevPreset)
			fang.prevPreset = nil
		end
		if fang.prevCastDelay ~= nil then
			setSliderProgrammatic("fishCastDelay", fang.prevCastDelay)
			fang.prevCastDelay = nil
		end
		if fang.prevAutoEquip ~= nil then
			setToggleProgrammatic("fishAutoEquip", fang.prevAutoEquip == true)
			fang.prevAutoEquip = nil
		end
	end

	local function finishFangSuccess()
		fang.running = false
		cfg.fangAutoEnabled = false
		setToggleProgrammatic("fangAutoEnabled", false)
		if fish.running then
			stopAutoFish("Forgotten Fang complete")
		end
		resetFishingRod()
		restoreFishingSettings()
		fang.owned = true
		fang.status = "Completed"
		fang.detail = "Rod of the Forgotten Fang is in your inventory"
		fang.phase = "DONE"
		flog("complete - rod in inventory")
		notify("Rod of the Forgotten Fang", "Automation complete - the rod is in your inventory.", "trophy", 6, true)
	end

	local function fangLoop()
		local announced = { fang = 0, spine = 0 }
		local function setPhase(phase, status, detail)
			fang.phase = phase
			fang.status = status
			fang.detail = detail or ""
		end
		while running and fang.running do
			local okLoop, errLoop = pcall(function()
				local counts = refreshCounts()
				local cost = getRecipeInfo()
				for _, key in ipairs({ "fang", "spine" }) do
					local prev = announced[key] or 0
					if counts[key] > prev then
						announced[key] = counts[key]
						local label = key == "fang" and "Meg's Fang" or "Meg's Spine"
						flog("found", label, counts[key] .. "/" .. (key == "fang" and NEED_FANG or NEED_SPINE))
						notify("Forgotten Fang material", string.format("%s %d/%d", label, counts[key], key == "fang" and NEED_FANG or NEED_SPINE), "fish", 3, false)
					end
				end
				if fang.owned then
					finishFangSuccess()
					return
				end
				local ready = materialsReady(counts)
				if ready then
					if (fang.coins or 0) < cost then
						if fish.running then
							stopAutoFish("Forgotten Fang: waiting for coins")
						end
						setPhase("waiting", "Need " .. tostring(cost) .. " C$ to craft", "Coins: " .. tostring(fang.coins or 0))
						task.wait(1.5)
						return
					end
					if fish.running then
						stopAutoFish("Forgotten Fang: crafting")
					end
					setPhase("crafting", "Crafting at Ancient Archives", "Preparing the anvil")
					local attempts = 0
					while running and fang.running and not fang.owned and attempts < 3 do
						attempts += 1
						local okCraft = performCraft()
						refreshCounts()
						if okCraft or fang.owned then
							break
						end
						flog("craft attempt failed:", tostring(fang.lastError))
						setPhase("crafting", "Crafting at Ancient Archives", "Retrying - " .. tostring(fang.lastError or "unknown"))
						task.wait(0.7)
					end
					if fang.running and not fang.owned then
						fang.craftTries += 1
						setPhase("waiting", "Craft did not complete - will retry", tostring(fang.lastError or ""))
						task.wait(2.0)
					end
					return
				end
				if counts.lunar < NEED_LUNAR and counts.fang >= NEED_FANG and counts.spine >= NEED_SPINE then
					if fish.running then
						stopAutoFish("Forgotten Fang: missing Lunar Thread")
					end
					setPhase("waiting", "Missing 1 Lunar Thread", "Lunar Thread comes from treasure chests")
					task.wait(1.5)
					return
				end
				if not fish.running then
					setPhase("travel", "Going to Ancient Isle ocean", "Teleporting to the fishing spot")
					resetFishingRod()
					task.wait(0.3)
					if not (running and fang.running) then
						return
					end
					if placeAtFishingSpot() then
						if not (running and fang.running) then
							return
						end
						resetFishingRod()
						setDropdownProgrammatic("fishPreset", "Blatant (risky)")
						setSliderProgrammatic("fishCastDelay", 0.3)
						if not cfg.fishAutoEquip then
							setToggleProgrammatic("fishAutoEquip", true)
						end
						startAutoFish()
						setPhase("fishing", "Fishing at Ancient Isle ocean", string.format("Meg's Fang %d/%d  |  Meg's Spine %d/%d", counts.fang, NEED_FANG, counts.spine, NEED_SPINE))
					else
						setPhase("waiting", "No character - waiting to respawn", "")
					end
				else
					local caught = math.max(0, fishStats.caught - fang.catchesStart)
					setPhase("fishing", "Fishing at Ancient Isle ocean", string.format("Meg's Fang %d/%d  |  Meg's Spine %d/%d  |  %d catches", counts.fang, NEED_FANG, counts.spine, NEED_SPINE, caught))
				end
			end)
			if not okLoop then
				fang.lastError = tostring(errLoop)
				flog("loop error:", errLoop)
			end
			if fang.running then
				task.wait(0.75)
			end
		end
		flog("loop exit")
	end

	fangTeleportToSpot = function()
		if not running then
			return
		end
		if fish.running then
			stopAutoFish("Moving to Ancient Isle fishing spot")
		end
		resetFishingRod()
		if placeAtFishingSpot() then
			resetFishingRod()
			if not fang.running then
				fang.status = "At Ancient Isle fishing spot"
				fang.detail = "Use Auto-get or Auto Fish to start fishing"
			end
			notify("Ancient Isle", "Teleported to the Ancient Isle ocean fishing spot.", "map-pin", 3, false)
		else
			notify("Teleport failed", "No character to teleport.", "triangle-alert", 3, false)
		end
	end

	openFangCraftBench = function()
		if not running then
			return
		end
		if fang.running and stopFangAuto then
			stopFangAuto("Opening crafting bench", true)
		end
		if fish.running then
			stopAutoFish("Opening crafting bench")
		end
		resetFishingRod()
		local char = LocalPlayer.Character
		if not char then
			fang.status = "No character"
			fang.detail = "Wait to respawn, then try again"
			return
		end
		pcall(function()
			char:PivotTo(CFrame.lookAt(ANVIL_POS, Vector3.new(ANVIL_LOOK.X, ANVIL_POS.Y, ANVIL_LOOK.Z)))
		end)
		task.wait(0.8)
		local cam = Workspace.CurrentCamera
		if cam then
			pcall(function()
				cam.CFrame = CFrame.lookAt(ANVIL_POS + Vector3.new(0, 4, 0), ANVIL_LOOK)
			end)
		end
		local craft, why = openCraftingAtAnvil()
		if not craft then
			fang.status = "Crafting bench unavailable"
			fang.detail = tostring(why or "Open it manually at Ancient Archives")
			notify("Crafting bench", tostring(why or "Could not open the crafting window."), "triangle-alert", 4, false)
			return
		end
		local okSel, prevOrWhy = selectRecipe(craft)
		if not okSel then
			fang.status = "Recipe not selectable"
			fang.detail = tostring(prevOrWhy)
			notify("Crafting bench", "Could not select Rod Of The Forgotten Fang.", "triangle-alert", 4, false)
			return
		end
		fang.status = "Crafting bench open"
		fang.detail = "Rod Of The Forgotten Fang selected"
	end

	startFangAuto = function()
		if not running or fang.running then
			return
		end
		refreshCounts()
		if fang.owned then
			fang.status = "Already owned"
			fang.detail = "You already have Rod Of The Forgotten Fang"
			cfg.fangAutoEnabled = false
			setToggleProgrammatic("fangAutoEnabled", false)
			notify("Rod of the Forgotten Fang", "You already own this rod.", "info", 4, false)
			return
		end
		if moneyFarm.running and stopMoneyFarm then
			stopMoneyFarm("Stopped for Forgotten Fang", true)
		end
		if apollo.running and stopApolloAuto then
			stopApolloAuto("Stopped for Forgotten Fang", true)
		end
		if heaven.running and stopHeavenAuto then
			pcall(stopHeavenAuto, true)
		end
		if fish.running then
			stopAutoFish("Restarting for Forgotten Fang")
		end
		fang.running = true
		cfg.fangAutoEnabled = true
		setToggleProgrammatic("fangAutoEnabled", true)
		fang.sessionStart = os.clock()
		fang.catchesStart = fishStats.caught
		fang.craftTries = 0
		fang.lastError = nil
		fang.prevPreset = cfg.fishPreset
		fang.prevCastDelay = cfg.fishCastDelay
		fang.prevAutoEquip = cfg.fishAutoEquip
		fang.status = "Starting..."
		fang.detail = "Checking materials"
		fang.phase = "START"
		flog("started")
		notify("Forgotten Fang", "Auto-get started - fishing Ancient Isle ocean for Meg's Fang x2 and Meg's Spine x2.", "trophy", 5, false)
		task.spawn(fangLoop)
	end

	stopFangAuto = function(reason, silent)
		local was = fang.running
		fang.running = false
		cfg.fangAutoEnabled = false
		setToggleProgrammatic("fangAutoEnabled", false)
		if not was then
			return
		end
		if fish.running then
			stopAutoFish(silent and "Forgotten Fang stopped" or (reason or "Forgotten Fang stopped"))
		end
		resetFishingRod()
		restoreFishingSettings()
		fang.status = "Stopped"
		fang.detail = reason or "Forgotten Fang automation is off"
		fang.phase = "IDLE"
		flog("stopped", reason or "")
		if not silent then
			notify("Forgotten Fang", "Automation stopped.", "circle-pause", 3, false)
		end
	end

	task.spawn(function()
		while running do
			local ok, err = pcall(function()
				if fangStatusPara then
					local line = tostring(fang.status or "Idle")
					if fang.detail and fang.detail ~= "" then
						line ..= "  -  " .. fang.detail
					end
					fangStatusPara:SetDesc(line)
				end
				if fangMatsPara then
					local c = fang.counts or {}
					local cost = getRecipeInfo()
					local caught = math.max(0, fishStats.caught - (fang.catchesStart or fishStats.caught))
					local elapsed = fang.running and (os.clock() - (fang.sessionStart or os.clock())) or 0
					local matsLine = string.format(
						"Meg's Fang %d/%d  |  Meg's Spine %d/%d  |  Lunar Thread %d/%d  |  Coins %s / %s C$  |  Catches %d  |  Session %s",
						c.fang or 0,
						NEED_FANG,
						c.spine or 0,
						NEED_SPINE,
						c.lunar or 0,
						NEED_LUNAR,
						fang.coins and tostring(fang.coins) or "-",
						tostring(cost),
						caught,
						formatDuration(elapsed)
					)
					fangMatsPara:SetDesc(matsLine)
				end
			end)
			if not ok then
				
			end
			task.wait(0.3)
		end
	end)
end





do
	local function nlog(...)
		local parts = {}
		for i = 1, select("#", ...) do
			parts[#parts + 1] = tostring(select(i, ...))
		end
		log("[nuke]", table.concat(parts, " "))
	end

	local fakeInput = { UserInputType = Enum.UserInputType.MouseButton1 }

	local function pressButton(btn)
		if not btn then
			return false
		end
		if type(getconnections) == "function" then
			local okC, conns = pcall(getconnections, btn.Activated)
			if okC and type(conns) == "table" then
				for _, c in ipairs(conns) do
					local fn = c.Function or c.func
					if type(fn) == "function" then
						local okF = pcall(fn, fakeInput)
						if okF then
							return true
						end
					end
				end
			end
		end
		if type(firesignal) == "function" then
			local okF = pcall(firesignal, btn.Activated, fakeInput)
			return okF
		end
		return false
	end

	local function getParts()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local ng = pg and pg:FindFirstChild("NukeMinigame")
		if not ng then
			return nil
		end
		local center = ng:FindFirstChild("Center")
		local marker = center and center:FindFirstChild("Marker")
		local pointer = marker and marker:FindFirstChild("Pointer")
		local left = center and center:FindFirstChild("Left")
		local right = center and center:FindFirstChild("Right")
		local second = center and center:FindFirstChild("SecondTimer")
		if pointer and left and right then
			return ng, pointer, left, right, second
		end
		return nil
	end

	task.spawn(function()
		while running do
			local okLoop, errLoop = pcall(function()
				local ng, pointer, left, right, second = getParts()
				if not ng then
					if nuke.active then
						nuke.active = false
					end
					task.wait(0.25)
					return
				end
				if ng.Enabled then
					if not nuke.active then
						nuke.active = true
						nuke.startedAt = os.clock()
						nuke.presses = 0
						nuke.maxAbs = 0
						nuke.failed = false
						nuke.status = "Balancing..."
						nlog("minigame started")
					end
					local rot = tonumber(pointer.Rotation) or 0
					local absRot = math.abs(rot)
					if absRot > nuke.maxAbs then
						nuke.maxAbs = absRot
					end
					if rot >= 89 or rot <= -89 then
						nuke.failed = true
					end
					nuke.lastRot = rot
					nuke.lastSeconds = second and tonumber(second.Text) or nil
					if cfg.nukeAutoBalance then
						if rot > 12 then
							if pressButton(left) then
								nuke.presses += 1
							end
						elseif rot < -12 then
							if pressButton(right) then
								nuke.presses += 1
							end
						end
					end
					task.wait(0)
				else
					if nuke.active then
						nuke.active = false
						local secs = os.clock() - (nuke.startedAt or os.clock())
						if nuke.failed then
							nuke.status = "Failed - pointer hit the edge"
							nlog("minigame ended: failed", string.format("after %.1fs", secs), "maxRot=" .. string.format("%.1f", nuke.maxAbs))
						else
							nuke.status = string.format("Balanced! Completed in %.1fs with %d presses", secs, nuke.presses)
							nlog("minigame ended: balanced", string.format("after %.1fs", secs), "presses=" .. nuke.presses, "maxRot=" .. string.format("%.1f", nuke.maxAbs))
						end
					end
					task.wait(0.12)
				end
			end)
			if not okLoop then
				nlog("loop error:", errLoop)
				task.wait(0.3)
			end
		end
	end)

	task.spawn(function()
		while running do
			local ok, err = pcall(function()
				if not nukeStatusPara then
					return
				end
				local line
				if nuke.active then
					if cfg.nukeAutoBalance then
						line = string.format(
							"Balancing - pointer %+d deg  |  %s s left  |  %d presses",
							math.floor((nuke.lastRot or 0) + 0.5),
							tostring(nuke.lastSeconds or "-"),
							nuke.presses
						)
					else
						line = "Minigame active - auto-balance is off"
					end
				else
					line = tostring(nuke.status or "Idle - waiting for a Nuke minigame")
				end
				nukeStatusPara:SetDesc(line)
			end)
			if not ok then
				
			end
			task.wait(0.2)
		end
	end)
end




do
	local TUBE_QUEST = "NewYears27_02_LaunchTubes"
	local BOOMER_FALLBACK = Vector3.new(370.036, 134.55, 217.91)
	local TUBE_FALLBACK = {
		{ id = "1-1", name = "Launch Tube 1", pos = Vector3.new(436.36, 147.6, 204.36) },
		{ id = "1-2", name = "Launch Tube 2", pos = Vector3.new(504.0, 148.4, 290.0) },
		{ id = "1-3", name = "Launch Tube 3", pos = Vector3.new(606.0, 161.4, 257.0) },
		{ id = "1-4", name = "Launch Tube 4", pos = Vector3.new(402.0, 131.8, 332.0) },
		{ id = "1-5", name = "Launch Tube 5", pos = Vector3.new(582.0, 161.2, 206.0) },
		{ id = "1-6", name = "Launch Tube 6", pos = Vector3.new(462.0, 148.7, 254.0) },
	}
	local TUBE_OFFSETS = {
		Vector3.new(0, 2.8, 4.2),
		Vector3.new(3.2, 2.8, 2.6),
		Vector3.new(-3.2, 2.8, 2.6),
		Vector3.new(0, 3.2, -4.0),
		Vector3.new(2.8, 3.2, -2.8),
	}

	local function nylog(...)
		local parts = {}
		for i = 1, select("#", ...) do
			parts[#parts + 1] = tostring(select(i, ...))
		end
		log("[newyears]", table.concat(parts, " "))
	end

	local function setNyStatus(status, detail, tone)
		local changed = newYears.status ~= status or newYears.detail ~= (detail or "")
		newYears.status = status
		newYears.detail = detail or ""
		newYears.tone = tone or "normal"
		if changed then
			nylog(status, detail and detail ~= "" and ("- " .. detail) or "")
		end
	end

	local qsModule = nil
	local function getQuestShared()
		if qsModule then
			return qsModule
		end
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.shared.modules.QuestShared)
		end)
		if ok and type(mod) == "table" then
			qsModule = mod
			return mod
		end
		return nil
	end

	local function getQuestState()
		local qs = getQuestShared()
		if not qs then
			return nil
		end
		local ok, st = pcall(function()
			return qs:GetState(LocalPlayer, TUBE_QUEST)
		end)
		if ok then
			return tonumber(st)
		end
		return nil
	end

	local function normalizeObjective(v)
		if v == true then
			return 1
		end
		if v == false or v == nil then
			return 0
		end
		return tonumber(v) or 0
	end

	local function getObjective(id)
		local qs = getQuestShared()
		if not qs then
			return nil
		end
		local ok, v = pcall(function()
			return qs:GetObjectiveValue(LocalPlayer, TUBE_QUEST, id)
		end)
		if not ok then
			return nil
		end
		return normalizeObjective(v)
	end

	local function getMainObjective()
		local qs = getQuestShared()
		if not qs then
			return nil
		end
		local ok, v = pcall(function()
			return qs:GetObjectiveValue(LocalPlayer, TUBE_QUEST, 1)
		end)
		if not ok then
			return nil
		end
		return normalizeObjective(v)
	end

	local function isRewardCollected()
		local qs = getQuestShared()
		if not qs then
			return false
		end
		local ok, v = pcall(function()
			return qs:IsRewardCollected(LocalPlayer, TUBE_QUEST)
		end)
		return ok and v == true
	end

	local function countFound()
		local st = getQuestState()
		if st == 4 or isRewardCollected() then
			return 6
		end
		local subFound = 0
		for _, fb in ipairs(TUBE_FALLBACK) do
			local v = getObjective(fb.id)
			if v and v > 0 then
				subFound += 1
			end
		end
		local main = getMainObjective() or 0
		local found = math.max(subFound, main)
		if found > 6 then
			found = 6
		end
		if found < 0 then
			found = 0
		end
		return found
	end

	local function nyChar()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hum or hum.Health <= 0 or not hrp then
			return nil
		end
		return char, hum, hrp
	end

	local function alive(token)
		return running and newYears.running and cfg.newYearsAutoTubes and token == newYears.runToken
	end

	local function waitWhile(token, seconds)
		local untilAt = os.clock() + (seconds or 0.1)
		while os.clock() < untilAt do
			if not alive(token) then
				return false
			end
			task.wait(0.05)
		end
		return alive(token)
	end

	local function waitForChar(token, timeout)
		local untilAt = os.clock() + (timeout or 4)
		while alive(token) and os.clock() < untilAt do
			if nyChar() then
				return true
			end
			task.wait(0.1)
		end
		return alive(token) and nyChar() ~= nil
	end

	local function getNewYearsFolder()
		local world = Workspace:FindFirstChild("world")
		local map = world and world:FindFirstChild("map")
		local mw = map and map:FindFirstChild("Moosewood")
		return mw and mw:FindFirstChild("NewYears")
	end

	local function tubeIndexFromId(id)
		return tonumber(tostring(id):match("(%d+)$") or "")
	end

	local function findTubeModel(id)
		local folder = getNewYearsFolder()
		local idx = tubeIndexFromId(id)
		if folder and idx then
			local model = folder:FindFirstChild("launchTube" .. idx)
			if model then
				return model
			end
		end
		local ok, tagged = pcall(function()
			return CollectionService:GetTagged("NewYears27Step")
		end)
		if ok and type(tagged) == "table" then
			for _, d in ipairs(tagged) do
				if d:GetAttribute("Quest") == TUBE_QUEST and tostring(d:GetAttribute("Objective")) == tostring(id) then
					return d
				end
			end
		end
		return nil
	end

	local function findTubeParts(id)
		local model = findTubeModel(id)
		if not model then
			return nil, nil
		end
		local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
		local part = prompt and prompt.Parent
		if not (part and part:IsA("BasePart")) then
			part = model:FindFirstChild("Cube", true) or model:FindFirstChildWhichIsA("BasePart", true)
		end
		return prompt, part
	end

	local function buildTubeList()
		local list = {}
		for _, fb in ipairs(TUBE_FALLBACK) do
			local _, part = findTubeParts(fb.id)
			local pos = fb.pos
			local live = false
			if part and part.Position then
				pos = part.Position
				live = true
			end
			list[#list + 1] = { id = fb.id, name = fb.name, pos = pos, live = live }
		end
		return list
	end

	local function firePrompt(prompt)
		if not prompt then
			return false, "no prompt"
		end
		local okE, enabled = pcall(function()
			return prompt.Enabled
		end)
		if okE and enabled == false then
			return false, "prompt disabled"
		end
		if type(fireproximityprompt) == "function" then
			local ok, err = pcall(fireproximityprompt, prompt)
			if ok then
				return true, nil
			end
			return false, tostring(err)
		end
		return false, "fireproximityprompt is not available in this executor"
	end

	local function teleportTo(standPos, lookAt)
		local char, hum = nyChar()
		if not char then
			return false
		end
		pcall(function()
			if hum.Sit then
				hum.Sit = false
			end
		end)
		local cf = CFrame.new(standPos)
		if lookAt then
			cf = CFrame.lookAt(standPos, lookAt)
		end
		local ok = pcall(function()
			char:PivotTo(cf)
		end)
		return ok
	end

	local function collectTube(token, entry)
		local id = entry.id
		local target = entry.pos
		local lastReason = "unknown"
		for attempt = 1, 5 do
			if not alive(token) then
				return false, "stopped"
			end
			if not waitForChar(token, 4) then
				return false, "character unavailable"
			end
			local offset = TUBE_OFFSETS[((attempt - 1) % #TUBE_OFFSETS) + 1]
			local stand = Vector3.new(target.X + offset.X, target.Y + offset.Y, target.Z + offset.Z)
			teleportTo(stand, Vector3.new(target.X, target.Y + 0.4, target.Z))
			waitWhile(token, 0.55)
			if not alive(token) then
				return false, "stopped"
			end
			local prompt, part
			local waitUntil = os.clock() + 2.8
			while alive(token) and os.clock() < waitUntil do
				prompt, part = findTubeParts(id)
				if prompt and part and part.Position then
					break
				end
				task.wait(0.1)
			end
			if not alive(token) then
				return false, "stopped"
			end
			local livePos = part and part.Position or target
			target = livePos
			local _, _, hrp = nyChar()
			if hrp then
				local dist = (hrp.Position - livePos).Magnitude
				if dist > 6.8 or not prompt then
					local stand2 = Vector3.new(livePos.X + offset.X, livePos.Y + offset.Y, livePos.Z + offset.Z)
					teleportTo(stand2, Vector3.new(livePos.X, livePos.Y + 0.4, livePos.Z))
					waitWhile(token, 0.6)
					if not alive(token) then
						return false, "stopped"
					end
					prompt, part = findTubeParts(id)
				end
			end
			if prompt then
				local before = getObjective(id) or 0
				local fired, ferr = firePrompt(prompt)
				if fired then
					local doneUntil = os.clock() + 2.2
					while alive(token) and os.clock() < doneUntil do
						local v = getObjective(id)
						if v and v > 0 then
							return true, "picked"
						end
						task.wait(0.08)
					end
					lastReason = "prompt fired but objective stayed " .. tostring(before)
				else
					lastReason = "prompt not fired: " .. tostring(ferr)
				end
			else
				lastReason = "prompt not found (not streamed in yet)"
			end
			waitWhile(token, 0.25)
		end
		return false, lastReason
	end

	local function handInTubeHunt(token)
		local st = getQuestState()
		if st == 4 or isRewardCollected() then
			return true, "already done"
		end
		local boomerPos = BOOMER_FALLBACK
		local prompt = nil
		local offsets = {
			Vector3.new(1.5, 1.0, 5.2),
			Vector3.new(-1.5, 1.0, 5.0),
			Vector3.new(0.5, 1.2, 5.4),
		}
		local lastReason = "Boomer not found"
		for attempt = 1, 4 do
			if not alive(token) then
				return false, "stopped"
			end
			if not waitForChar(token, 4) then
				return false, "character unavailable"
			end
			setNyStatus("Returning to Boomer", string.format("Talking to Boomer in Moosewood (attempt %d/4)", attempt), "normal")
			local offset = offsets[((attempt - 1) % #offsets) + 1]
			local stand = Vector3.new(boomerPos.X + offset.X, boomerPos.Y + offset.Y, boomerPos.Z + offset.Z)
			teleportTo(stand, Vector3.new(boomerPos.X, boomerPos.Y + 1.5, boomerPos.Z))
			waitWhile(token, 0.85)
			if not alive(token) then
				return false, "stopped"
			end
			local waitUntil = os.clock() + 2.5
			while alive(token) and os.clock() < waitUntil do
				local bm = Workspace:FindFirstChild("Boomer", true)
				if bm then
					local okp, p = pcall(function()
						return bm:GetPivot().Position
					end)
					if okp and p then
						boomerPos = p
					end
					prompt = bm:FindFirstChildOfClass("ProximityPrompt") or bm:FindFirstChildWhichIsA("ProximityPrompt", true)
					if prompt then
						break
					end
				end
				task.wait(0.1)
			end
			if not alive(token) then
				return false, "stopped"
			end
			if prompt then
				local fired, ferr = firePrompt(prompt)
				nylog("boomer prompt", fired and "fired" or "failed", ferr or "")
				if fired then
					local endAt = os.clock() + 3.0
					while alive(token) and os.clock() < endAt do
						local st2 = getQuestState()
						if st2 == 4 or isRewardCollected() then
							return true, "turned in"
						end
						task.wait(0.1)
					end
					lastReason = "talked to Boomer but the quest is still state " .. tostring(getQuestState())
				else
					lastReason = "prompt not fired: " .. tostring(ferr)
				end
			else
				lastReason = "Boomer prompt not found"
			end
			waitWhile(token, 0.25)
		end
		return false, lastReason
	end

	local function runTubeHunt(token)
		local st = getQuestState()
		if st == nil then
			setNyStatus("Unavailable", "QuestShared not found - this is not the Fisch New Years quest or the game failed to load.", "warn")
			notify("Auto Tube Hunt error", "Could not read the Tube Hunt quest data.", "triangle-alert", 5, false)
			return "error"
		end
		if st == 4 or isRewardCollected() then
			setNyStatus("Already complete", "Tube Hunt is already finished on this account.", "good")
			return "complete"
		end
		if st == 1 then
			setNyStatus("Tube Hunt not active", "Finish The Workshop Accident and accept Tube Hunt from Boomer in Moosewood first.", "warn")
			return "not_started"
		end
		newYears.handedIn = false
		newYears.found = countFound()
		if newYears.found < 6 then
			local entries = buildTubeList()
			local needLoad = false
			for _, e in ipairs(entries) do
				if not e.live then
					needLoad = true
				end
			end
			if needLoad then
				setNyStatus("Loading Moosewood", "Moving to Moosewood so the Launch Tubes stream in...", "normal")
				teleportTo(Vector3.new(371, 137, 226), Vector3.new(370, 135, 218))
				local untilAt = os.clock() + 4.5
				while alive(token) and os.clock() < untilAt do
					local _, part = findTubeParts("1-1")
					if part then
						break
					end
					task.wait(0.12)
				end
				entries = buildTubeList()
			end
			for _, entry in ipairs(entries) do
				if not alive(token) then
					return "stopped"
				end
				local v = getObjective(entry.id)
				if not (v and v > 0) then
					setNyStatus("Finding " .. entry.name, string.format("%d/6 collected - moving to (%d, %d, %d)", newYears.found, math.floor(entry.pos.X), math.floor(entry.pos.Y), math.floor(entry.pos.Z)), "normal")
					local okPick, reason = collectTube(token, entry)
					if not alive(token) then
						return "stopped"
					end
					if okPick then
						newYears.found = countFound()
						nylog("picked", entry.name, newYears.found .. "/6")
						notify("Launch Tube found", string.format("%s picked up (%d/6)", entry.name, newYears.found), "trophy", 3, false)
					else
						setNyStatus("Stuck on " .. entry.name, tostring(reason), "warn")
						notify("Auto Tube Hunt stopped", "Could not pick up " .. entry.name .. ": " .. tostring(reason), "triangle-alert", 6, false)
						return "failed"
					end
				end
			end
		end
		newYears.found = countFound()
		if newYears.found < 6 then
			setNyStatus("Incomplete", string.format("Only %d/6 Launch Tubes collected - stopping.", newYears.found), "warn")
			return "incomplete"
		end
		if not cfg.newYearsAutoHandIn then
			setNyStatus("All 6 found", "All Launch Tubes collected. Hand in to Boomer in Moosewood.", "good")
			notify("All Launch Tubes found!", "6/6 collected. Talk to Boomer in Moosewood to hand in Tube Hunt.", "trophy", 5, false)
			return "collected"
		end
		local okHand, reason = handInTubeHunt(token)
		if not alive(token) then
			return "stopped"
		end
		if okHand then
			newYears.handedIn = true
			setNyStatus("Tube Hunt complete", "All 6 Launch Tubes found and handed in to Boomer.", "good")
			notify("Tube Hunt complete!", "Boomer took the Launch Tubes. Check your quest log for the next quest.", "trophy", 5, false)
			return "complete"
		end
		setNyStatus("6/6 found - talk to Boomer", tostring(reason or "Talk to Boomer in Moosewood to hand in Tube Hunt."), "warn")
		notify("All 6 Launch Tubes found!", "Talk to Boomer in Moosewood to hand in Tube Hunt.", "info", 6, false)
		return "handin"
	end

	startNewYearsTubes = function()
		if not running then
			return
		end
		if newYears.running then
			return
		end
		local function clearToggle()
			cfg.newYearsAutoTubes = false
			setToggleProgrammatic("newYearsAutoTubes", false)
		end
		local qs = getQuestShared()
		if not qs then
			notify("New Years unavailable", "Could not load the game's QuestShared module in this game.", "triangle-alert", 5, false)
			clearToggle()
			return
		end
		local st = getQuestState()
		if st == nil then
			notify("Quest state unavailable", "Could not read the Tube Hunt quest right now. Try again in a moment.", "triangle-alert", 5, false)
			clearToggle()
			return
		end
		if st == 4 or isRewardCollected() then
			notify("Tube Hunt already complete", "This quest is already finished on your account.", "info", 4, false)
			clearToggle()
			return
		end
		if st == 1 then
			notify("Tube Hunt not active", "Finish The Workshop Accident and accept Tube Hunt from Boomer in Moosewood first.", "triangle-alert", 6, false)
			clearToggle()
			return
		end
		newYears.running = true
		newYears.phase = "STARTING"
		newYears.runToken += 1
		local token = newYears.runToken
		newYears.startedAt = os.clock()
		cfg.newYearsAutoTubes = true
		setToggleProgrammatic("newYearsAutoTubes", true)
		setNyStatus("Starting", "Looking for Boomer's Launch Tubes...", "normal")
		notify("Auto Tube Hunt started", "Finding the 6 Launch Tubes around Moosewood.", "trophy", 4, false)
		task.spawn(function()
			local ok, result = pcall(function()
				return runTubeHunt(token)
			end)
			if not ok then
				nylog("error:", result)
				if token == newYears.runToken then
					setNyStatus("Error", tostring(result), "warn")
					notify("Auto Tube Hunt error", tostring(result):sub(1, 160), "triangle-alert", 5, false)
				end
			end
			if token == newYears.runToken then
				newYears.running = false
				newYears.phase = "IDLE"
				cfg.newYearsAutoTubes = false
				setToggleProgrammatic("newYearsAutoTubes", false)
			end
		end)
	end

	stopNewYearsTubes = function(reason)
		if not newYears.running and not cfg.newYearsAutoTubes then
			setNyStatus("Idle", "Auto Tube Hunt is off.", "normal")
			return
		end
		newYears.running = false
		newYears.phase = "IDLE"
		newYears.runToken += 1
		cfg.newYearsAutoTubes = false
		setToggleProgrammatic("newYearsAutoTubes", false)
		setNyStatus("Stopped", reason or "Auto Tube Hunt is off.", "normal")
		nylog("stopped:", tostring(reason or "off"))
	end

	refreshNewYearsStatus = function(showToast)
		local st = getQuestState()
		local found = countFound()
		newYears.found = found
		local names = {
			[1] = "Not started",
			[2] = "In progress",
			[3] = "Finished - talk to Boomer",
			[4] = "Complete",
		}
		local text = string.format("Tube Hunt: %s  |  Launch Tubes: %d/6", names[st] or "Unknown", found)
		nylog("refresh:", "state=" .. tostring(st), "found=" .. found .. "/6", "running=" .. tostring(newYears.running))
		if showToast then
			notify("Tube Hunt status", text, "info", 4, false)
		end
		return st, found
	end

	task.spawn(function()
		while running do
			local ok = pcall(function()
				if newYearsStatusPara then
					local desc = newYears.status or "Idle - Auto Tube Hunt is off."
					if newYears.detail and newYears.detail ~= "" then
						desc ..= " - " .. newYears.detail
					end
					newYearsStatusPara:SetDesc(desc)
				end
				if newYearsInfoPara then
					local st = getQuestState()
					local names = {
						[1] = "Not started",
						[2] = "In progress",
						[3] = "Finished - talk to Boomer",
						[4] = "Complete",
					}
					local found = countFound()
					newYearsInfoPara:SetDesc(string.format("Tube Hunt: %s  |  Launch Tubes: %d/6%s", names[st] or "Unknown", found, newYears.handedIn and "  |  Handed in" or ""))
				end
			end)
			task.wait(0.3)
		end
	end)
end





do
	local FLIMSY_ROD = "Flimsy Rod"
	local TRYHARD_ROD = "Tryhard Rod"
	local TRYHARD_WORM = "Tryhard Worm"
	local ENCHANT_RELIC = "Enchant Relic"
	local COSMIC_RELIC = "Cosmic Relic"
	local RED_FALLBACK = Vector3.new(-1922.05, 259.69, 120.6)
	local ALTAR_FALLBACK = Vector3.new(1263.6, -795.8, -69.2)
	local DEFAULT_SPOT = { pos = Vector3.new(299.185, 135.093, 217.909), look = Vector3.new(-0.072, 0, 0.997) }
	local SPOT_FILE = "lunarium_space_tryhard_spot.json"
	local QUEST_IDS = { "TryhardRod1", "TryhardRod2", "TryhardRod3" }
	local AVOID_WORDS = { "goodbye", "bye", "nevermind", "nah", "not yet", "not ready", "not over", "how much", "why did", "makes it special", "buy it", "just buy", "cancel", "no thanks" }

	local function thlog(...)
		local parts = {}
		for i = 1, select("#", ...) do
			parts[#parts + 1] = tostring(select(i, ...))
		end
		log("[tryhard]", table.concat(parts, " "))
	end

	local function fmtVec(v)
		return string.format("%.3f,%.3f,%.3f", v.X, v.Y, v.Z)
	end

	local function setThStatus(status, detail, tone)
		local changed = tryhard.status ~= status or tryhard.detail ~= (detail or "")
		tryhard.status = status
		tryhard.detail = detail or ""
		tryhard.tone = tone or "normal"
		if changed then
			thlog(status, detail and detail ~= "" and ("- " .. detail) or "")
		end
	end

	local netInstCache = nil
	local function getNetInst()
		if netInstCache then
			return netInstCache
		end
		local pk = ReplicatedStorage:FindFirstChild("packages")
		local net = pk and pk:FindFirstChild("Net")
		if net then
			netInstCache = net
		end
		return netInstCache
	end
	local function getNetChild(name)
		local net = getNetInst()
		if not net then
			return nil
		end
		return net:FindFirstChild(name) or net:FindFirstChild("RF/" .. name) or net:FindFirstChild("RE/" .. name)
	end
	local function getNetRF(name)
		local r = getNetChild(name)
		if r then
			return r
		end
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.packages.Net)
		end)
		if ok and type(mod) == "table" and type(mod.RemoteFunction) == "function" then
			local ok2, r2 = pcall(function()
				return mod:RemoteFunction(name, -1)
			end)
			if ok2 then
				return r2
			end
		end
		return nil
	end
	local function getNetRE(name)
		local r = getNetChild(name)
		if r then
			return r
		end
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.packages.Net)
		end)
		if ok and type(mod) == "table" and type(mod.RemoteEvent) == "function" then
			local ok2, r2 = pcall(function()
				return mod:RemoteEvent(name, -1)
			end)
			if ok2 then
				return r2
			end
		end
		return nil
	end

	local function getLPD()
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.client.modules.legacyLocalPlayerData)
		end)
		if ok and type(mod) == "table" and type(mod.fetch) == "function" then
			local ok2, folder = pcall(function()
				return mod.fetch()
			end)
			if ok2 and folder then
				return folder
			end
		end
		return nil
	end
	local function getStatsFolder()
		local lpd = getLPD()
		return lpd and lpd:FindFirstChild("Stats") or nil
	end
	local function getBaitFolder()
		local stats = getStatsFolder()
		return stats and stats:FindFirstChild("bait") or nil
	end
	local function getEquippedBaitTh()
		local bf = getBaitFolder()
		return bf and tostring(bf.Value) or nil
	end
	local function getBaitCountTh(name)
		local bf = getBaitFolder()
		if not bf then
			return 0
		end
		local c = bf:FindFirstChild("bait_" .. name)
		return c and tonumber(c.Value) or 0
	end
	local function getEquippedRodName()
		local stats = getStatsFolder()
		local r = stats and stats:FindFirstChild("rod")
		return r and tostring(r.Value) or nil
	end
	local function hasRodToolTh(name)
		local char = LocalPlayer.Character
		if char then
			for _, c in ipairs(char:GetChildren()) do
				if c:IsA("Tool") and c.Name == name then
					return true
				end
			end
		end
		local bp = LocalPlayer:FindFirstChild("Backpack")
		if bp then
			for _, c in ipairs(bp:GetChildren()) do
				if c:IsA("Tool") and c.Name == name then
					return true
				end
			end
		end
		return false
	end
	local function equipBaitTh(name)
		local re = getNetChild("RE/Bait/Equip")
		if not re then
			return false, "RE/Bait/Equip not found"
		end
		local ok = pcall(function()
			re:FireServer(name)
		end)
		if not ok then
			return false, "fire failed"
		end
		local untilAt = os.clock() + 1.3
		while os.clock() < untilAt do
			if getEquippedBaitTh() == name then
				return true
			end
			task.wait(0.08)
		end
		return getEquippedBaitTh() == name
	end
	local function equipRodTh(name)
		if getEquippedRodName() == name and hasRodToolTh(name) then
			return true
		end
		local rf = getNetRF("Rod/Equip")
		if not rf then
			return false, "Rod/Equip remote missing"
		end
		local ok, res = pcall(function()
			return rf:InvokeServer(name)
		end)
		if not ok then
			return false, tostring(res)
		end
		local untilAt = os.clock() + 3.0
		while os.clock() < untilAt do
			if getEquippedRodName() == name and hasRodToolTh(name) then
				return true
			end
			task.wait(0.1)
		end
		return getEquippedRodName() == name, tostring(res)
	end

	local sdhCache = nil
	local function getSDH()
		if sdhCache then
			return sdhCache
		end
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.shared.modules.SharedDataHelper)
		end)
		if ok and type(mod) == "table" then
			sdhCache = mod
		end
		return sdhCache
	end
	local function getNewFormat(path)
		local sdh = getSDH()
		if not sdh or type(sdh.indexNewFormat) ~= "function" then
			return nil
		end
		local ok, res = pcall(function()
			return sdh.indexNewFormat(LocalPlayer, path)
		end)
		if ok then
			return res
		end
		return nil
	end
	local function getRodRecord(name)
		local rec = getNewFormat({ "Rods", name })
		return type(rec) == "table" and rec or nil
	end
	local function ownsTryhardRod()
		return getRodRecord(TRYHARD_ROD) ~= nil
	end
	local function getKeeperLevel()
		local lvl = getNewFormat({ "StatuesSecret", "Keeper", "Level" })
		return tonumber(lvl) or 0
	end

	local qsCache = nil
	local function getQS()
		if qsCache then
			return qsCache
		end
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.shared.modules.QuestShared)
		end)
		if ok and type(mod) == "table" then
			qsCache = mod
		end
		return qsCache
	end
	local function questState(id)
		local qs = getQS()
		if not qs then
			return nil
		end
		local ok, st = pcall(function()
			return qs:GetState(LocalPlayer, id)
		end)
		return ok and tonumber(st) or nil
	end
	local function questProgress(id)
		local lpd = getLPD()
		local qa = lpd and lpd:FindFirstChild("QuestActive")
		local folder = qa and qa:FindFirstChild(id)
		if not folder then
			return 0
		end
		local v = folder:FindFirstChild("1")
		if v and v:IsA("ValueBase") then
			return tonumber(v.Value) or 0
		end
		for _, c in ipairs(folder:GetChildren()) do
			if c:IsA("NumberValue") then
				return tonumber(c.Value) or 0
			end
		end
		return 0
	end
	local function questStates()
		return questState(QUEST_IDS[1]), questState(QUEST_IDS[2]), questState(QUEST_IDS[3])
	end

	local function getInventory()
		local ok, dc = pcall(function()
			return require(ReplicatedStorage.client.legacyControllers.DataController)
		end)
		if ok and type(dc) == "table" and dc.InventoryReplicator and dc.InventoryReplicator.Data then
			return dc.InventoryReplicator.Data.Inventory
		end
		return nil
	end
	local function countItem(name)
		local inv = getInventory()
		if not inv then
			return 0
		end
		local n = 0
		for _, v in pairs(inv) do
			if type(v) == "table" and v.name == name then
				local sub = v.sub
				n += (type(sub) == "table" and tonumber(sub.Stack)) or 1
			end
		end
		return n
	end

	local function thChar()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hum or hum.Health <= 0 or not hrp then
			return nil
		end
		return char, hum, hrp
	end

	local function alive(token)
		return running and tryhard.running and cfg.tryhardAutoEnabled and token == tryhard.runToken
	end
	local function waitAlive(token, seconds)
		local untilAt = os.clock() + (seconds or 0.1)
		while os.clock() < untilAt do
			if not alive(token) then
				return false
			end
			task.wait(0.05)
		end
		return alive(token)
	end

	local function gotoPoint(pos, lookPoint)
		local char, hum = thChar()
		if not char then
			return false
		end
		pcall(function()
			if hum.Sit then
				hum.Sit = false
			end
		end)
		local ok = pcall(function()
			char:PivotTo(CFrame.lookAt(pos, lookPoint))
		end)
		if not ok then
			return false
		end
		task.wait(0.2)
		local cam = Workspace.CurrentCamera
		if cam then
			pcall(function()
				cam.CFrame = CFrame.lookAt(pos + Vector3.new(0, 3, 0), Vector3.new(lookPoint.X, lookPoint.Y + 1, lookPoint.Z))
			end)
		end
		return true
	end
	local function gotoSpotObj(spot)
		if not spot then
			return false
		end
		return gotoPoint(spot.pos, spot.pos + spot.look * 10)
	end

	local function updateSpotPara()
		if not tryhard.spotPara then
			return
		end
		local s = tryhard.spot or DEFAULT_SPOT
		local h = tryhard.huntSpot
		local text = string.format("Fishing spot: %s  |  Megalodon spot: %s", fmtVec(s.pos), h and fmtVec(h.pos) or "not set (stand at Ancient Isle and press the Megalodon spot button)")
		tryhard.spotPara:SetDesc(text)
	end
	local function parseSpotFile()
		if type(readfile) ~= "function" or type(isfile) ~= "function" then
			return nil
		end
		local okExists, exists = pcall(isfile, SPOT_FILE)
		if not okExists or not exists then
			return nil
		end
		local ok, raw = pcall(readfile, SPOT_FILE)
		if not ok or type(raw) ~= "string" then
			return nil
		end
		local function num(key)
			local m = raw:match('"' .. key .. '"%s*:%s*(-?[%d%.]+)')
			return m and tonumber(m) or nil
		end
		local res = {}
		local x, y, z, lx, ly, lz = num("x"), num("y"), num("z"), num("lx"), num("ly"), num("lz")
		if x and y and z and lx and ly and lz then
			res.spot = { pos = Vector3.new(x, y, z), look = Vector3.new(lx, ly, lz) }
		end
		local hx, hy, hz, hlx, hly, hlz = num("hx"), num("hy"), num("hz"), num("hlx"), num("hly"), num("hlz")
		if hx and hy and hz and hlx and hly and hlz then
			res.hunt = { pos = Vector3.new(hx, hy, hz), look = Vector3.new(hlx, hly, hlz) }
		end
		return res
	end
	local function writeSpotFile()
		if type(writefile) ~= "function" then
			return false
		end
		local s = tryhard.spot or DEFAULT_SPOT
		local h = tryhard.huntSpot
		local parts = {
			string.format('"x":%.3f,"y":%.3f,"z":%.3f,"lx":%.3f,"ly":%.3f,"lz":%.3f', s.pos.X, s.pos.Y, s.pos.Z, s.look.X, s.look.Y, s.look.Z),
		}
		if h then
			parts[#parts + 1] = string.format('"hx":%.3f,"hy":%.3f,"hz":%.3f,"hlx":%.3f,"hly":%.3f,"hlz":%.3f', h.pos.X, h.pos.Y, h.pos.Z, h.look.X, h.look.Y, h.look.Z)
		end
		return pcall(writefile, SPOT_FILE, "{" .. table.concat(parts, ",") .. "}")
	end
	tryhard.captureSpot = function(announce)
		local char = thChar()
		if not char then
			if announce then
				notify("No character", "Wait until you spawn and try again.", "triangle-alert", 4, false)
			end
			return false
		end
		local p = char:GetPivot()
		local look = p.LookVector
		look = Vector3.new(look.X, 0, look.Z)
		if look.Magnitude < 0.05 then
			look = Vector3.new(0, 0, 1)
		end
		look = look.Unit
		tryhard.spot = { pos = p.Position, look = look }
		writeSpotFile()
		updateSpotPara()
		thlog("saved fishing spot", fmtVec(p.Position), "look", fmtVec(look))
		if announce then
			notify("Fishing spot saved", string.format("Position %.1f, %.1f, %.1f - facing %.2f, %.2f", p.Position.X, p.Position.Y, p.Position.Z, look.X, look.Z), "map-pin", 4, false)
		end
		return true
	end
	tryhard.captureHuntSpot = function(announce)
		local char = thChar()
		if not char then
			if announce then
				notify("No character", "Wait until you spawn and try again.", "triangle-alert", 4, false)
			end
			return false
		end
		local p = char:GetPivot()
		local look = p.LookVector
		look = Vector3.new(look.X, 0, look.Z)
		if look.Magnitude < 0.05 then
			look = Vector3.new(0, 0, 1)
		end
		look = look.Unit
		tryhard.huntSpot = { pos = p.Position, look = look }
		writeSpotFile()
		updateSpotPara()
		thlog("saved megalodon spot", fmtVec(p.Position), "look", fmtVec(look))
		if announce then
			notify("Megalodon spot saved", string.format("Position %.1f, %.1f, %.1f - facing %.2f, %.2f", p.Position.X, p.Position.Y, p.Position.Z, look.X, look.Z), "map-pin", 4, false)
		end
		return true
	end

	do
		local saved = parseSpotFile()
		if saved and saved.spot then
			tryhard.spot = saved.spot
		end
		if saved and saved.hunt then
			tryhard.huntSpot = saved.hunt
		end
		if not tryhard.spot then
			tryhard.spot = { pos = DEFAULT_SPOT.pos, look = DEFAULT_SPOT.look }
		end
		updateSpotPara()
	end

	local function getVim()
		local ok, vim = pcall(function()
			return game:GetService("VirtualInputManager")
		end)
		if ok and vim then
			return vim
		end
		return nil
	end
	local function pressETh()
		local vim = getVim()
		if not vim then
			return false
		end
		pcall(function()
			vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
			task.wait(0.08)
			vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
		end)
		return true
	end
	local function getRealOptions()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local out = {}
		local o = pg and pg:FindFirstChild("options")
		if not o then
			return out
		end
		for _, d in ipairs(o:GetDescendants()) do
			if d:IsA("Frame") and d.Name:match("^%d+option$") then
				local lbl = d:FindFirstChild("text", true)
				local btn = d:FindFirstChild("button", true) or d:FindFirstChildWhichIsA("ImageButton", true) or d:FindFirstChildWhichIsA("TextButton", true)
				if btn and (lbl == nil or tostring(lbl.Text) ~= "") then
					out[#out + 1] = { name = d.Name, text = lbl and tostring(lbl.Text) or "", btn = btn }
				end
			end
		end
		table.sort(out, function(a, b)
			return a.name < b.name
		end)
		return out
	end
	local function isAvoidText(text)
		local low = tostring(text):lower()
		for _, w in ipairs(AVOID_WORDS) do
			if low:find(w, 1, true) then
				return true
			end
		end
		return false
	end
	local function clickOption(btn)
		if type(firesignal) == "function" then
			local ok = pcall(firesignal, btn.MouseButton1Click)
			if ok then
				return true
			end
		end
		if type(getconnections) == "function" then
			local okC, conns = pcall(getconnections, btn.MouseButton1Click)
			if okC and type(conns) == "table" then
				for _, c in ipairs(conns) do
					local fn = c.Function or c.func
					if type(fn) == "function" then
						if pcall(fn) then
							return true
						end
					end
				end
			end
		end
		return false
	end
	local function ensureRoRed()
		local red = Workspace:FindFirstChild("RoRed", true)
		if red then
			return red
		end
		local char = thChar()
		if char then
			local base = RED_FALLBACK + Vector3.new(0, 3, 0)
			gotoPoint(base, base + Vector3.new(0, 0, -2))
			task.wait(0.9)
		end
		return Workspace:FindFirstChild("RoRed", true)
	end
	local function talkToRed(token, goalFn, budgetSeconds)
		local t0 = os.clock()
		local budget = budgetSeconds or 70
		local lastSig, sameCount = nil, 0
		local clicks = 0
		while alive(token) and os.clock() - t0 < budget do
			if goalFn and goalFn() then
				return true
			end
			local char = thChar()
			local red = ensureRoRed()
			if not (char and red) then
				task.wait(0.3)
				continue
			end
			local np = red:GetPivot().Position
			pcall(function()
				char:PivotTo(CFrame.lookAt(np + Vector3.new(-1.5, 2.5, 1.5), np))
			end)
			task.wait(0.15)
			pressETh()
			local opts = {}
			local waitUntil = os.clock() + 2.2
			while os.clock() < waitUntil and alive(token) do
				task.wait(0.12)
				opts = getRealOptions()
				if #opts > 0 then
					break
				end
			end
			if #opts > 0 then
				local texts = {}
				for i, o in ipairs(opts) do
					texts[i] = o.name .. ":" .. o.text:gsub("\n", " ")
				end
				local sig = table.concat(texts, "|")
				if sig == lastSig then
					sameCount += 1
				else
					lastSig = sig
					sameCount = 0
				end
				if sameCount >= 4 then
					thlog("dialog stuck, leaving", sig:sub(1, 120))
					break
				end
				local pick = nil
				for _, o in ipairs(opts) do
					if not isAvoidText(o.text) then
						pick = o
						break
					end
				end
				if pick then
					clickOption(pick.btn)
					clicks += 1
					tryhard.lastTalkOption = pick.text:gsub("\n", " "):sub(1, 80)
					thlog("dialog click", clicks, pick.name, tryhard.lastTalkOption)
					task.wait(1.25)
				else
					thlog("dialog has no positive option; stopping", sig:sub(1, 120))
					break
				end
			else
				task.wait(0.15)
			end
		end
		return goalFn and goalFn() or false
	end

	tryhard.keeperHardAvoid = { "goodbye", "bye", "leave", "later", "nevermind", "not yet", "not ready", "need a minute", "maybe later" }
	tryhard.keeperSoftAvoid = { "lantern keeper", "oscar", "why did you appear" }
	tryhard.miners = { "Evelyn", "Harper", "Colton", "Asher", "Caleb" }

	tryhard.findNpcModel = function(name)
		local world = Workspace:FindFirstChild("world")
		local npcs = world and world:FindFirstChild("npcs")
		if npcs then
			for _, n in ipairs(npcs:GetDescendants()) do
				if n:IsA("Model") and n.Name == name then
					return n
				end
			end
		end
		return Workspace:FindFirstChild(name, true)
	end
	tryhard.standNearNpc = function(npc)
		if not npc then
			return false
		end
		local ok, np = pcall(function()
			return npc:GetPivot().Position
		end)
		if not ok or not np then
			return false
		end
		local char = thChar()
		if not char then
			return false
		end
		local stand = Vector3.new(np.X - 2, np.Y + 1.5, np.Z + 2)
		local look = Vector3.new(np.X, np.Y + 1, np.Z)
		pcall(function()
			char:PivotTo(CFrame.lookAt(stand, look))
		end)
		task.wait(0.45)
		return true
	end
	tryhard.minerFlag = function(name)
		local lpd = getLPD()
		local c = lpd and lpd:FindFirstChild("Cache")
		local f = c and c:FindFirstChild("MinerWake_" .. name)
		return f ~= nil and f.Value == true
	end
	tryhard.allMinersChecked = function()
		for _, m in ipairs(tryhard.miners) do
			if not tryhard.minerFlag(m) then
				return false
			end
		end
		return true
	end
	tryhard.pickKeeperOption = function(opts)
		for _, o in ipairs(opts) do
			local t = o.text:lower()
			local bad = false
			for _, w in ipairs(tryhard.keeperHardAvoid) do
				if t:find(w, 1, true) then
					bad = true
					break
				end
			end
			if not bad then
				for _, w in ipairs(tryhard.keeperSoftAvoid) do
					if t:find(w, 1, true) then
						bad = true
						break
					end
				end
			end
			if not bad and not isAvoidText(o.text) then
				return o
			end
		end
		return nil
	end
	tryhard.talkWarden = function(token, goalFn, budget)
		local t0 = os.clock()
		local lastSig, same = nil, 0
		while alive(token) and os.clock() - t0 < (budget or 45) do
			if goalFn and goalFn() then
				return true
			end
			local npc = tryhard.findNpcModel("Keeper Warden")
			if not npc then
				task.wait(0.3)
				continue
			end
			tryhard.standNearNpc(npc)
			pressETh()
			local opts = {}
			local untilAt = os.clock() + 2.2
			while os.clock() < untilAt and alive(token) do
				task.wait(0.12)
				opts = getRealOptions()
				if #opts > 0 then
					break
				end
			end
			if #opts > 0 then
				local texts = {}
				for i, o in ipairs(opts) do
					texts[i] = o.name .. ":" .. o.text:gsub("\n", " "):sub(1, 50)
				end
				local sig = table.concat(texts, "|")
				if sig == lastSig then
					same += 1
				else
					lastSig = sig
					same = 0
				end
				if same >= 4 then
					thlog("warden dialog stuck", sig:sub(1, 120))
					break
				end
				local pick = tryhard.pickKeeperOption(opts)
				if not pick then
					break
				end
				clickOption(pick.btn)
				tryhard.lastTalkOption = pick.text:gsub("\n", " "):sub(1, 80)
				thlog("warden dialog", pick.text:gsub("\n", " "):sub(1, 60))
				task.wait(1.15)
			else
				task.wait(0.15)
			end
		end
		return goalFn and goalFn() or false
	end
	tryhard.talkMiner = function(token, name, budget)
		local t0 = os.clock()
		local lastSig, same = nil, 0
		while alive(token) and os.clock() - t0 < (budget or 45) do
			if tryhard.minerFlag(name) then
				return true
			end
			local npc = tryhard.findNpcModel(name)
			if not npc then
				task.wait(0.3)
				continue
			end
			tryhard.standNearNpc(npc)
			local prompt = npc:FindFirstChildWhichIsA("ProximityPrompt", true)
			if prompt and type(fireproximityprompt) == "function" then
				pcall(function()
					fireproximityprompt(prompt)
				end)
			end
			local t1 = os.clock()
			local nextE = 3.6
			while alive(token) and os.clock() - t1 < 16 do
				task.wait(0.25)
				local opts = getRealOptions()
				if #opts > 0 then
					local texts = {}
					for i, o in ipairs(opts) do
						texts[i] = o.name .. ":" .. o.text:gsub("\n", " "):sub(1, 40)
					end
					local sig = table.concat(texts, "|")
					if sig == lastSig then
						same += 1
					else
						lastSig = sig
						same = 0
					end
					if same >= 6 then
						return tryhard.minerFlag(name)
					end
					local pick = tryhard.pickKeeperOption(opts)
					if pick then
						clickOption(pick.btn)
						task.wait(1.0)
					end
				elseif os.clock() - t1 >= nextE then
					nextE += 3.2
					pressETh()
				end
				if tryhard.minerFlag(name) then
					return true
				end
			end
			if tryhard.minerFlag(name) then
				return true
			end
		end
		return tryhard.minerFlag(name)
	end

	local function saveFishSettings()
		if tryhard.prevPreset ~= nil then
			return
		end
		tryhard.prevPreset = cfg.fishPreset
		tryhard.prevCastDelay = cfg.fishCastDelay
		tryhard.prevCastPower = cfg.fishCastPower
		tryhard.prevAutoEquip = cfg.fishAutoEquip
		tryhard.prevAutoShake = cfg.fishAutoShake
		tryhard.prevBait = getEquippedBaitTh()
		tryhard.baitChanged = false
	end
	local function restoreFishSettings(restoreBait)
		if tryhard.prevPreset ~= nil then
			setDropdownProgrammatic("fishPreset", tryhard.prevPreset)
		end
		if tryhard.prevCastDelay ~= nil then
			setSliderProgrammatic("fishCastDelay", tryhard.prevCastDelay)
		end
		if tryhard.prevCastPower ~= nil then
			setSliderProgrammatic("fishCastPower", tryhard.prevCastPower)
		end
		if tryhard.prevAutoEquip ~= nil then
			setToggleProgrammatic("fishAutoEquip", tryhard.prevAutoEquip)
		end
		if tryhard.prevAutoShake ~= nil then
			setToggleProgrammatic("fishAutoShake", tryhard.prevAutoShake)
		end
		if restoreBait and tryhard.baitChanged and tryhard.prevBait and tryhard.prevBait ~= "" then
			local okB, errB = equipBaitTh(tryhard.prevBait)
			thlog("restored bait", tryhard.prevBait, okB and "ok" or tostring(errB or "failed"))
		end
		tryhard.baitChanged = false
		tryhard.prevBait = nil
		tryhard.prevPreset = nil
		tryhard.prevCastDelay = nil
		tryhard.prevCastPower = nil
		tryhard.prevAutoEquip = nil
		tryhard.prevAutoShake = nil
		local resetRE = getNetChild("RE/FishingRod/Reset")
		if resetRE then
			pcall(function()
				resetRE:FireServer()
			end)
		end
	end
	local function ensureFlimsyBait()
		local cur = getEquippedBaitTh()
		if cur and cur ~= "" and getBaitCountTh(cur) > 0 then
			return true
		end
		for _, b in ipairs({ "Garbage", "Insect", "Worm", "Minnow", "Shrimp", "Maggot", "Bagel" }) do
			if getBaitCountTh(b) > 0 then
				local okB = equipBaitTh(b)
				thlog("equipped fallback bait", b, okB)
				if okB then
					return true
				end
			end
		end
		return false
	end
	local function applyBlatantFishSettings()
		setDropdownProgrammatic("fishPreset", "Blatant (risky)")
		setSliderProgrammatic("fishCastDelay", 0.35)
		setSliderProgrammatic("fishCastPower", 95)
		if not cfg.fishAutoEquip then
			setToggleProgrammatic("fishAutoEquip", true)
		end
		if not cfg.fishAutoShake then
			setToggleProgrammatic("fishAutoShake", true)
		end
	end

	local function runStreakQuest(token, questId, target, label)
		if not getRodRecord(FLIMSY_ROD) then
			setThStatus("Flimsy Rod missing", "You need the starter Flimsy Rod in your inventory.", "warn")
			return false, "no_rod"
		end
		local okRod, rodErr = equipRodTh(FLIMSY_ROD)
		if not okRod then
			setThStatus("Could not equip Flimsy Rod", tostring(rodErr or "Rod/Equip failed"), "warn")
			return false, "equip_failed"
		end
		waitAlive(token, 0.5)
		if not alive(token) then
			return false, "stopped"
		end
		saveFishSettings()
		ensureFlimsyBait()
		applyBlatantFishSettings()
		local spot = tryhard.spot or DEFAULT_SPOT
		local useSpot = cfg.tryhardUseSpot ~= false
		local resetRE = getNetChild("RE/FishingRod/Reset")
		if useSpot then
			gotoSpotObj(spot)
			waitAlive(token, 0.8)
			if not alive(token) then
				return false, "stopped"
			end
		end
		if resetRE then
			pcall(function()
				resetRE:FireServer()
			end)
		end
		waitAlive(token, 0.5)
		if useSpot then
			gotoSpotObj(spot)
			waitAlive(token, 0.4)
		end
		if not alive(token) then
			return false, "stopped"
		end
		startAutoFish()
		if not fish.running then
			setThStatus("Auto Fish failed to start", fish.detail or "Check rod and settings", "warn")
			return false, "fish_failed"
		end
		thlog("fishing started", questId, "target", target, "spot", fmtVec(spot.pos))
		local lastLine = ""
		local lastMoveCheck = 0
		while alive(token) do
			local st = questState(questId)
			local prog = questProgress(questId)
			tryhard.quest = tonumber(questId:sub(-1)) or 0
			tryhard.progress = prog
			tryhard.target = target
			tryhard.stage = label
			if st ~= 2 or prog >= target then
				stopAutoFish("Tryhard step complete")
				return true, "done"
			end
			if not fish.running then
				startAutoFish()
			end
			local fishLine = tostring(fish.status or "Fishing")
			if fish.detail and fish.detail ~= "" then
				fishLine ..= " - " .. tostring(fish.detail)
			end
			if fishLine ~= lastLine then
				lastLine = fishLine
				tryhard.fishLine = fishLine
				tryhard.status = string.format("%s: %d/%d", label, prog, target)
				tryhard.detail = fishLine
				tryhard.tone = "normal"
			end
			local now = os.clock()
			if useSpot and now >= lastMoveCheck then
				lastMoveCheck = now + 1.0
				local char, _, hrp = thChar()
				if char and hrp and (hrp.Position - spot.pos).Magnitude > 9 then
					thlog("moved away from spot, teleporting back", fmtVec(hrp.Position))
					gotoSpotObj(spot)
				end
			end
			task.wait(0.3)
		end
		stopAutoFish("Tryhard automation stopped")
		return false, "stopped"
	end

	local popTotemTh
	local keCache = nil
	local function getKeeperEnchant()
		if keCache then
			return keCache
		end
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.shared.modules.SharedKeeperEnchant)
		end)
		if ok and type(mod) == "table" then
			keCache = mod
		end
		return keCache
	end
	local function pillarUsable(pillar)
		if not pillar then
			return false
		end
		local parent = pillar.Parent
		if parent and parent:GetAttribute("Active") == true then
			return true
		end
		local ke = getKeeperEnchant()
		if ke and type(ke.IsPillarActive) == "function" and parent then
			local ok, res = pcall(function()
				return ke.IsPillarActive(LocalPlayer, parent)
			end)
			if ok and res then
				return true
			end
		end
		return false
	end
	local function getPillarByType(relicType)
		for _, inst in ipairs(CollectionService:GetTagged("AltarRelicInput")) do
			if inst:GetAttribute("RelicType") == relicType and pillarUsable(inst) then
				return inst
			end
		end
		return nil
	end
	local function findOfferRelicId(relicType)
		local ke = getKeeperEnchant()
		if ke and type(ke.FindOfferRelic) == "function" then
			local ok, res = pcall(function()
				return ke.FindOfferRelic(LocalPlayer, relicType)
			end)
			if ok and type(res) == "string" and res ~= "" then
				return res
			end
		end
		return nil
	end
	local function altarHasRelic(relicType)
		local st = getNewFormat({ "StatuesSecret", "AltarState" })
		if type(st) == "table" and st[relicType] ~= nil then
			return true
		end
		return false
	end
	local function holdRelic(name)
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.client.modules.ui.Backpack)
		end)
		if not ok or type(mod) ~= "table" or type(mod.equipItemByName) ~= "function" then
			return false, nil
		end
		local okI, inv = pcall(function()
			return require(ReplicatedStorage.client.legacyControllers.InventoryController)
		end)
		for _ = 1, 5 do
			if okI and type(inv) == "table" and type(inv.EquippedItem) == "table" and tostring(inv.EquippedItem.name or "") == name then
				return true, name
			end
			pcall(function()
				mod.equipItemByName(name)
			end)
			task.wait(0.35)
		end
		if okI and type(inv) == "table" and type(inv.EquippedItem) == "table" then
			local heldName = tostring(inv.EquippedItem.name or "")
			if heldName == name then
				return true, heldName
			end
		end
		return false, nil
	end
	local function findAltarStand()
		local zp = Workspace:FindFirstChild("zones")
		local zpFolder = zp and zp:FindFirstChild("player")
		if zpFolder then
			for _, z in ipairs(zpFolder:GetChildren()) do
				if z:IsA("BasePart") then
					local nm = tostring(z:FindFirstChild("zonename") and z.zonename.Value or z.Name)
					if nm == "Keepers Altar" then
						return z.Position + Vector3.new(0, 6, 0)
					end
				end
			end
		end
		return ALTAR_FALLBACK + Vector3.new(0, 6, 0)
	end
	local function standNearPillar(pillar)
		if not pillar then
			return
		end
		local ok, p = pcall(function()
			return pillar:IsA("Model") and pillar:GetPivot().Position or pillar.Position
		end)
		if not ok or not p then
			return
		end
		local char, _, hrp = thChar()
		if not char or not hrp then
			return
		end
		local floorY = findAltarStand().Y
		local flat = Vector3.new(p.X, floorY, p.Z)
		local dir = Vector3.new(1296, floorY, -70) - flat
		if dir.Magnitude < 1 then
			dir = Vector3.new(0, 0, 1)
		end
		local stand = flat + dir.Unit * 7
		if (hrp.Position - stand).Magnitude <= 10 then
			return
		end
		gotoPoint(stand, flat)
		task.wait(0.25)
	end

	tryhard.creviceSpot = { pos = Vector3.new(807, -756.5, -466), lookPoint = Vector3.new(775, -770, -437) }
	tryhard.keeperGoCrevice = function()
		local char = thChar()
		if not char then
			return false
		end
		local p = char:GetPivot().Position
		if math.abs(p.X - 807) < 130 and math.abs(p.Z + 466) < 150 and p.Y < -600 then
			return true
		end
		gotoPoint(tryhard.creviceSpot.pos, tryhard.creviceSpot.lookPoint)
		task.wait(0.5)
		return true
	end
	tryhard.keeperLeaveCrevice = function()
		local stand = findAltarStand()
		gotoPoint(stand, stand + Vector3.new(0, 0, -8))
		task.wait(0.3)
	end
	tryhard.runCreviceFishing = function(token)
		if not getRodRecord(FLIMSY_ROD) then
			setThStatus("Flimsy Rod missing", "You need the starter Flimsy Rod in your inventory.", "warn")
			return false
		end
		equipRodTh(FLIMSY_ROD)
		waitAlive(token, 0.4)
		if not alive(token) then
			return false
		end
		saveFishSettings()
		ensureFlimsyBait()
		applyBlatantFishSettings()
		local resetRE = getNetChild("RE/FishingRod/Reset")
		tryhard.keeperGoCrevice()
		waitAlive(token, 0.9)
		if resetRE then
			pcall(function()
				resetRE:FireServer()
			end)
		end
		waitAlive(token, 0.45)
		tryhard.keeperGoCrevice()
		waitAlive(token, 0.45)
		if not alive(token) then
			return false
		end
		startAutoFish()
		if not fish.running then
			setThStatus("Auto Fish failed to start", fish.detail or "Check rod and settings", "warn")
			return false
		end
		thlog("crevice fishing started")
		local lastLine = ""
		while alive(token) do
			local st = questState("Keeper_CrevicePower")
			local prog = questProgress("Keeper_CrevicePower")
			tryhard.stage = "Keeper: Enchanted Crevice"
			tryhard.progress = prog
			tryhard.target = 5
			if st ~= 2 or prog >= 5 then
				stopAutoFish("Crevice fish done")
				return true
			end
			if not fish.running then
				startAutoFish()
			end
			local fishLine = tostring(fish.status or "Fishing")
			if fish.detail and fish.detail ~= "" then
				fishLine ..= " - " .. tostring(fish.detail)
			end
			if fishLine ~= lastLine then
				lastLine = fishLine
				tryhard.fishLine = fishLine
				tryhard.status = string.format("Keepers Guidance: Enchanted Crevice %d/5", prog)
				tryhard.detail = fishLine
				tryhard.tone = "normal"
			end
			local char, _, hrp = thChar()
			if char and hrp and (hrp.Position - tryhard.creviceSpot.pos).Magnitude > 14 then
				tryhard.keeperGoCrevice()
			end
			task.wait(0.3)
		end
		stopAutoFish("Tryhard automation stopped")
		return false
	end
	tryhard.runKeeperQuests = function(token)
		if getKeeperLevel() >= 2 then
			return true
		end
		thlog("keeper quests: start", "level", getKeeperLevel(), "check", tostring(questState("Keeper_CheckOnMiners")), "crevice", tostring(questState("Keeper_CrevicePower")), "ritual", tostring(questState("Keeper_FirstRitual")))
		tryhard.keeperGoCrevice()
		waitAlive(token, 1.5)
		if not alive(token) then
			return false
		end
		local s1 = questState("Keeper_CheckOnMiners")
		if s1 == 1 then
			setThStatus("Keeper Warden: Check On Miners", "Accepting Keepers Guidance: Check On Miners", "normal")
			tryhard.talkWarden(token, function()
				return questState("Keeper_CheckOnMiners") == 2
			end, 40)
			if not alive(token) then
				return false
			end
			s1 = questState("Keeper_CheckOnMiners")
		end
		if s1 == 2 then
			for _, m in ipairs(tryhard.miners) do
				if not alive(token) then
					return false
				end
				if not tryhard.minerFlag(m) and questState("Keeper_CheckOnMiners") == 2 then
					setThStatus("Keeper Warden: checking on " .. m, "Talking to the miners in the Enchanted Crevice", "normal")
					tryhard.keeperGoCrevice()
					waitAlive(token, 0.6)
					tryhard.talkMiner(token, m, 45)
					thlog("miner", m, "flag", tostring(tryhard.minerFlag(m)))
				end
			end
			s1 = questState("Keeper_CheckOnMiners")
		end
		if s1 == 3 or (s1 == 2 and tryhard.allMinersChecked()) then
			setThStatus("Keeper Warden: handing in Check On Miners", "Talking to the Keeper Warden", "normal")
			tryhard.keeperGoCrevice()
			waitAlive(token, 0.8)
			tryhard.talkWarden(token, function()
				local a = questState("Keeper_CheckOnMiners")
				local b = questState("Keeper_CrevicePower")
				return b == 2 or b == 3 or b == 4 or (a == 4 and b ~= 1)
			end, 45)
			if not alive(token) then
				return false
			end
		end
		local cp = questState("Keeper_CrevicePower")
		if cp == 1 then
			setThStatus("Keeper Warden: Power Burst quest", "Accepting Keepers Guidance: Power Burst", "normal")
			tryhard.talkWarden(token, function()
				return questState("Keeper_CrevicePower") == 2
			end, 40)
			if not alive(token) then
				return false
			end
			cp = questState("Keeper_CrevicePower")
		end
		if cp == 2 then
			tryhard.runCreviceFishing(token)
			if not alive(token) then
				return false
			end
			cp = questState("Keeper_CrevicePower")
		end
		if cp == 3 then
			setThStatus("Keeper Warden: handing in Power Burst", "Talking to the Keeper Warden", "normal")
			tryhard.keeperGoCrevice()
			waitAlive(token, 0.8)
			tryhard.talkWarden(token, function()
				return questState("Keeper_CrevicePower") == 4
			end, 45)
			if not alive(token) then
				return false
			end
			cp = questState("Keeper_CrevicePower")
		end
		if cp == 4 then
			local fr = questState("Keeper_FirstRitual")
			if fr == 1 then
				setThStatus("Keeper Warden: First Ritual", "Accepting Keepers Guidance: First Ritual", "normal")
				tryhard.talkWarden(token, function()
					local f = questState("Keeper_FirstRitual")
					return f == 2 or f == 3 or getKeeperLevel() >= 2
				end, 40)
			end
		end
		if not alive(token) then
			return false
		end
		tryhard.keeperLeaveCrevice()
		thlog("keeper quests: step done", "level", getKeeperLevel(), "crevice", tostring(questState("Keeper_CrevicePower")), "ritual", tostring(questState("Keeper_FirstRitual")))
		return true
	end

	local function runAltarEnchant(token)
		local offerRF = getNetRF("EnchantAltar/OfferRelic")
		local interactRF = getNetRF("EnchantAltar/Interact")
		if not (offerRF and interactRF) then
			setThStatus("Enchanting unavailable", "EnchantAltar remotes not found in this game.", "warn")
			return false, "no_remote"
		end
		local prevRod = getEquippedRodName()
		if prevRod and prevRod ~= FLIMSY_ROD and prevRod ~= "Tryhard Rod" then
			tryhard.burstRod = prevRod
		end
		local equipOk = false
		for _ = 1, 4 do
			if equipRodTh(FLIMSY_ROD) then
				equipOk = true
				break
			end
			task.wait(0.8)
		end
		if not equipOk then
			setThStatus("Could not equip Flimsy Rod", "The altar enchants your equipped rod.", "warn")
			return false, "equip_failed"
		end
	local function fireGuiButton(btn)
		if not btn then
			return
		end
		if type(firesignal) == "function" then
			local ok = pcall(firesignal, btn.Activated)
			if ok then
				return
			end
		end
		if type(getconnections) == "function" then
			local okC, conns = pcall(getconnections, btn.Activated)
			if okC and type(conns) == "table" then
				for _, c in ipairs(conns) do
					local fn = c.Function or c.func
					if type(fn) == "function" then
						pcall(fn)
					end
				end
			end
		end
	end
	local function resolveFirstEnchantPrompt()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local pc = pg and pg:FindFirstChild("PromptConfirmation")
		if not (pc and pc.Enabled) then
			return false
		end
		local frame = pc:FindFirstChild("Frame")
		if not frame then
			return false
		end
		local opts = frame:FindFirstChild("Options")
		local pick
		if opts then
			for _, c in ipairs(opts:GetChildren()) do
				if c:IsA("GuiButton") then
					local lbl = c:FindFirstChild("Label")
					local txt = lbl and tostring(lbl.Text) or ""
					if txt:find("Enchant") then
						pick = c
						break
					end
				end
			end
		end
		if not pick then
			return false
		end
		local cbx = frame:FindFirstChild("Checkboxes")
		if cbx then
			for _, c in ipairs(cbx:GetChildren()) do
				if c:IsA("GuiButton") then
					fireGuiButton(c)
					task.wait(0.15)
					break
				end
			end
		end
		fireGuiButton(pick)
		return true
	end
	local function invokeInteractPrompted(interactRF, relicName, timeout)
		local done = false
		local r1, r2, r3
		task.spawn(function()
			r1, r2, r3 = pcall(function()
				return interactRF:InvokeServer(relicName)
			end)
			done = true
		end)
		local untilAt = os.clock() + (timeout or 10)
		while not done and os.clock() < untilAt do
			resolveFirstEnchantPrompt()
			task.wait(0.12)
		end
		return done, r1, r2, r3
	end
	local function equipAnyRod(name)
		if getEquippedRodName() == name and hasRodToolTh(name) then
			return true
		end
		for _ = 1, 3 do
			pcall(equipRodTh, name)
			local untilAt = os.clock() + 2.5
			while os.clock() < untilAt do
				if getEquippedRodName() == name then
					pcall(function()
						local bpMod = require(ReplicatedStorage.client.modules.ui.Backpack)
						if bpMod and type(bpMod.equipRod) == "function" then
							bpMod.equipRod()
						end
					end)
					task.wait(0.4)
					if getEquippedRodName() == name then
						return true
					end
				end
				task.wait(0.15)
			end
		end
		return getEquippedRodName() == name
	end
	local function pickRitualRod()
		local owned = getNewFormat({ "Rods" })
		if type(owned) ~= "table" then
			return nil
		end
		for _, cand in ipairs({ "Carbon Rod", "Plastic Rod", "Stone Rod", "Rapid Rod", "Steady Rod", "Lucky Rod", "Training Rod" }) do
			if owned[cand] ~= nil and cand ~= FLIMSY_ROD then
				return cand
			end
		end
		local names = {}
		for k in pairs(owned) do
			if k ~= FLIMSY_ROD and k ~= "Tryhard Rod" then
				names[#names + 1] = k
			end
		end
		table.sort(names)
		return names[1]
	end
	local function pickBurstRod()
		local owned = getNewFormat({ "Rods" })
		if type(owned) ~= "table" then
			return nil
		end
		if tryhard.burstRod and tryhard.burstRod ~= FLIMSY_ROD and owned[tryhard.burstRod] ~= nil then
			return tryhard.burstRod
		end
		for _, cand in ipairs({ "Seraphic Rod", "No-Life Rod", "Heaven's Rod", "Zeus Rod", "Poseidon Rod", "Maelstrom", "Rod Of The Depths", "Abyssal Specter Rod", "Miku's Melody", "Fortune Rod", "Avalanche Rod", "Volcanic Rod" }) do
			if owned[cand] ~= nil and cand ~= FLIMSY_ROD then
				return cand
			end
		end
		return nil
	end
		setThStatus("Going to Keeper's Altar", "Enchanting the Flimsy Rod needs a Power Burst at Night", "normal")
		local stand = findAltarStand()
		gotoPoint(stand, stand + Vector3.new(0, 0, -8))
		waitAlive(token, 1.5)
		if not alive(token) then
			return false, "stopped"
		end
		local lastNotice = 0
		local lastOfferAt = 0
		while alive(token) do
			do
				local bRaw = Workspace:GetAttribute("PowerBurstActive")
				local bOn = bRaw ~= nil and bRaw ~= false
				if bOn and fish.running then
					stopAutoFish("Power Burst started")
					stand = findAltarStand()
					gotoPoint(stand, stand + Vector3.new(0, 0, -8))
					waitAlive(token, 0.7)
					if not alive(token) then
						return false, "stopped"
					end
				end
				if bOn and getEquippedRodName() ~= FLIMSY_ROD then
					equipAnyRod(FLIMSY_ROD)
				end
			end
			local ritualState = questState("Keeper_FirstRitual")
			if ritualState == 3 then
				setThStatus("Keeper Warden: First Ritual done", "Turning in the First Ritual (+150 Keeper XP) to unlock the Cosmic pillar", "normal")
				tryhard.keeperGoCrevice()
				waitAlive(token, 1.0)
				if not alive(token) then
					return false, "stopped"
				end
				tryhard.talkWarden(token, function()
					return questState("Keeper_FirstRitual") == 4
				end, 45)
				if not alive(token) then
					return false, "stopped"
				end
				thlog("First Ritual turned in", "keeper level", getKeeperLevel())
				tryhard.keeperLeaveCrevice()
				stand = findAltarStand()
				gotoPoint(stand, stand + Vector3.new(0, 0, -8))
				waitAlive(token, 1.2)
				if not alive(token) then
					return false, "stopped"
				end
				lastNotice = 0
			end
			local rec = getRodRecord(FLIMSY_ROD) or {}
			local primary = tostring(rec.enchant or "none")
			local secondary = tostring(rec.secondaryEnchant or "none")
			local keeperLevelNow = getKeeperLevel()
			local needRitual = ritualState == 2 and keeperLevelNow < 2
			local needPrimary = primary ~= "Hasty"
			local needSecondary = secondary ~= "Tryhard"
			tryhard.quest = 3
			tryhard.stage = "Enchant"
			if not needPrimary and not needSecondary then
				setThStatus("Flimsy Rod enchanted", "Hasty + Tryhard are on the Flimsy Rod", "good")
				return true, "done"
			end
			local w = ReplicatedStorage:FindFirstChild("world")
			local burstRaw = Workspace:GetAttribute("PowerBurstActive")
			local burst = burstRaw ~= nil and burstRaw ~= false
			local cycle = w and w.cycle and tostring(w.cycle.Value) or ""
			local timeshift = w and w.cycle_timeshift and tonumber(w.cycle_timeshift.Value) or 0.04
			local isNight = cycle == "Night" or timeshift ~= 0.04
			if isNight and not needRitual and fish.running then
				stopAutoFish("Night - enchanting at Keepers Altar")
				stand = findAltarStand()
				gotoPoint(stand, stand + Vector3.new(0, 0, -8))
				waitAlive(token, 0.7)
				if not alive(token) then
					return false, "stopped"
				end
			end
			local keeperLevel = getKeeperLevel()
			tryhard.keeperLevel = keeperLevel
			tryhard.powerBurst = burst
			tryhard.progress = (needPrimary and 0 or 1)
			tryhard.target = 2
			local now = os.clock()
			if not burst and needRitual then
				if cfg.tryhardFishForBurst ~= false then
					local c2, _, h2 = thChar()
					if c2 and h2 then
						local burstRod = pickBurstRod()
						if not fish.running then
							saveFishSettings()
							ensureFlimsyBait()
							applyBlatantFishSettings()
							if burstRod and getEquippedRodName() ~= burstRod then
								equipAnyRod(burstRod)
							end
							local inCrevice = math.abs(h2.Position.X - 807) < 130 and math.abs(h2.Position.Z + 466) < 150 and h2.Position.Y < -600
							if not inCrevice then
								tryhard.keeperGoCrevice()
								waitAlive(token, 0.8)
								if not alive(token) then
									return false, "stopped"
								end
							end
							startAutoFish()
							thlog("burst fishing: started at Enchanted Crevice", tostring(fish.running), "rod", tostring(burstRod or getEquippedRodName()))
						end
						if fish.running then
							if burstRod and getEquippedRodName() ~= burstRod then
								equipAnyRod(burstRod)
							end
							if now - lastNotice >= 4 then
								lastNotice = now
								setThStatus("Building Power Burst at Enchanted Crevice", "Fishing Enchanted Crevice builds Power Burst chance (+0.25% per catch) with " .. tostring(burstRod or getEquippedRodName() or "your rod") .. " - " .. tostring(fish.status or ""), "normal")
							end
							if (h2.Position - tryhard.creviceSpot.pos).Magnitude > 14 then
								tryhard.keeperGoCrevice()
							end
							task.wait(0.4)
							continue
						end
					end
				end
				if now - lastNotice >= 4 then
					lastNotice = now
					local extra = ""
					if not needPrimary and needSecondary and keeperLevel < 2 then
						extra = "  |  Cosmic pillar needs Keeper Level 2 (yours is " .. tostring(keeperLevel) .. ")"
					end
					setThStatus("Waiting for Power Burst", "Keeper's Altar pillars are down - Power Bursts are random (5 min window)" .. extra, "normal")
				end
				task.wait(1.0)
				continue
			end
			local charA, _, hrpA = thChar()
			if charA and hrpA and (hrpA.Position - stand).Magnitude > 150 then
				gotoPoint(stand, stand + Vector3.new(0, 0, -8))
				waitAlive(token, 0.5)
				if not alive(token) then
					return false, "stopped"
				end
			end
			if not isNight then
				if now - lastNotice >= 3 then
					lastNotice = now
					setThStatus("Waiting for Night", "Power Burst is up but the Altar only enchants at Night", "normal")
				end
				if (not tryhard.sundialUsedAt) or now - tryhard.sundialUsedAt > 8 then
					tryhard.sundialUsedAt = now
					local okS, whyS = popTotemTh("Sundial Totem")
					thlog("sundial totem", tostring(okS), tostring(whyS))
				end
				task.wait(0.8)
				continue
			end
			if needRitual then
				local SOVEREIGN_RELIC = "Sovereign Relic"
				if countItem(SOVEREIGN_RELIC) < 1 then
					setThStatus("First Ritual needs a Sovereign Relic", "First Ritual: offer a relic on a pillar, then hold a Sovereign Relic and interact at the altar during a Power Burst at Night. You have no Sovereign Relic.", "warn")
					return false, "no_sovereign"
				end
				local pillarR = getPillarByType("Enchant")
				if not pillarR then
					if now - lastNotice >= 3 then
						lastNotice = now
						setThStatus("Waiting for the Enchant pillar", "Power Burst is active but the Enchant pillar is not raised", "normal")
					end
					task.wait(0.4)
					continue
				end
				if now - lastOfferAt < 1.5 then
					task.wait(0.2)
					continue
				end
				local spare = pickRitualRod()
				if not spare then
					setThStatus("First Ritual needs a spare rod", "The First Ritual turns the equipped rod Keeperbound, so the auto uses a spare rod instead of the Flimsy Rod. No spare rod found.", "warn")
					return false, "no_spare_rod"
				end
				lastOfferAt = now
				standNearPillar(pillarR)
				if not equipAnyRod(spare) then
					thlog("ritual: could not equip spare rod", tostring(spare), "equipped=" .. tostring(getEquippedRodName()))
					task.wait(1.0)
					continue
				end
				local offerIdR = findOfferRelicId("Enchant")
				local offerROk = false
				if offerIdR then
					local okOR, resOR, msgOR = pcall(function()
						return offerRF:InvokeServer(pillarR, offerIdR)
					end)
					if okOR and resOR ~= false then
						offerROk = true
					else
						thlog("ritual offer enchant relic", tostring(resOR), tostring(msgOR))
					end
					task.wait(0.5)
				end
				if not offerROk and not altarHasRelic("Enchant") then
					setThStatus("First Ritual needs an Enchant Relic", "Offer an Enchant Relic with a Sovereign Relic held in hand to complete the First Ritual.", "warn")
					equipAnyRod(FLIMSY_ROD)
					task.wait(1.0)
					continue
				end
				local heldR, heldNameR = holdRelic(SOVEREIGN_RELIC)
				if not heldR then
					thlog("ritual: could not hold Sovereign Relic")
					equipAnyRod(FLIMSY_ROD)
					task.wait(1.0)
					continue
				end
				setThStatus("First Ritual: Sovereign Relic", "Holding a " .. spare .. " with the Sovereign Relic - completing the ritual", "normal")
				local doneR, okR, resR, msgR = invokeInteractPrompted(interactRF, heldNameR or SOVEREIGN_RELIC, 10)
				thlog("first ritual interact", "done=" .. tostring(doneR), "ok=" .. tostring(okR), tostring(resR), tostring(msgR))
				waitAlive(token, 1.2)
				if not alive(token) then
					return false, "stopped"
				end
				local ritualAfter = questState("Keeper_FirstRitual")
				thlog("first ritual state", tostring(ritualAfter), "spare rod", tostring(spare), "flimsy", tostring((getRodRecord(FLIMSY_ROD) or {}).enchant))
				equipAnyRod(FLIMSY_ROD)
				if ritualAfter == 2 then
					task.wait(0.8)
				end
				continue
			end
			if needPrimary then
				local pillar = getPillarByType("Enchant")
				if not pillar then
					if now - lastNotice >= 3 then
						lastNotice = now
						setThStatus("Waiting for the Enchant pillar", "Power Burst is active but the Enchant pillar is not raised", "normal")
					end
					task.wait(0.4)
					continue
				end
				if countItem(ENCHANT_RELIC) < 2 then
					setThStatus("Not enough Enchant Relics", string.format("Rolling a primary enchant needs 2 Enchant Relics per try (one offered, one held). You have %d.", countItem(ENCHANT_RELIC)), "warn")
					return false, "no_relics"
				end
				if now - lastOfferAt < 1.5 then
					task.wait(0.2)
					continue
				end
				lastOfferAt = now
				standNearPillar(pillar)
				local offerId = findOfferRelicId("Enchant")
				local offerOk = false
				if offerId then
					local okO, resO, msgO = pcall(function()
						return offerRF:InvokeServer(pillar, offerId)
					end)
					if okO and resO ~= false then
						offerOk = true
					else
						thlog("offer enchant relic", tostring(resO), tostring(msgO))
					end
				end
				if not offerOk and not altarHasRelic("Enchant") then
					if not offerId then
						setThStatus("No Enchant Relic to offer", "Need an Enchant Relic in your inventory for the Enchant pillar.", "warn")
					end
					task.wait(1.0)
					continue
				end
				local held, heldName = holdRelic(ENCHANT_RELIC)
				if not held then
					thlog("could not hold Enchant Relic")
				end
				local doneI, okI, resI, msgI = invokeInteractPrompted(interactRF, heldName or ENCHANT_RELIC, 10)
				tryhard.enchantTries += 1
				thlog("enchant roll", tryhard.enchantTries, "done=" .. tostring(doneI), "ok=" .. tostring(okI), tostring(resI), tostring(msgI))
				waitAlive(token, 1.4)
				if not alive(token) then
					return false, "stopped"
				end
				local rec2 = getRodRecord(FLIMSY_ROD) or {}
				tryhard.lastRollResult = tostring(rec2.enchant or "none")
				setThStatus("Primary enchant: " .. tostring(rec2.enchant or "none"), string.format("Enchant Relic rolls: %d (need Hasty) | Cosmic rolls: %d (need Tryhard)", tryhard.enchantTries, tryhard.cosmicTries), "normal")
				task.wait(0.3)
			elseif needSecondary then
				if countItem(COSMIC_RELIC) < 1 then
					setThStatus("No Cosmic Relics", "Adding a secondary enchant needs 1 Cosmic Relic held in hand. You have 0 Cosmic Relics - get more from Fallen Stars during Starfall, Black Market, Kaito weekly or trading.", "warn")
					return false, "no_relics"
				end
				local st = findAltarStand()
				local altar = Workspace:FindFirstChild("EnchantAltar", true)
				local core = altar and altar:FindFirstChild("Core")
				if core and core:IsA("BasePart") then
					gotoPoint(Vector3.new(core.Position.X, st.Y, core.Position.Z + 5), core.Position)
				else
					gotoPoint(st, st + Vector3.new(0, 0, -8))
				end
				task.wait(0.2)
				local heldC, heldNameC = holdRelic(COSMIC_RELIC)
				if not heldC then
					thlog("could not hold Cosmic Relic")
				end
				local doneC, okI, resI, msgI = invokeInteractPrompted(interactRF, heldNameC or COSMIC_RELIC, 10)
				tryhard.cosmicTries += 1
				thlog("cosmic roll", tryhard.cosmicTries, "done=" .. tostring(doneC), "ok=" .. tostring(okI), tostring(resI), tostring(msgI))
				waitAlive(token, 1.8)
				if not alive(token) then
					return false, "stopped"
				end
				local rec2 = getRodRecord(FLIMSY_ROD) or {}
				if tostring(rec2.enchant or "") ~= "Hasty" then
					thlog("ALERT primary changed after cosmic roll", tostring(rec2.enchant))
					return false, "primary_changed"
				end
				setThStatus("Secondary enchant: " .. tostring(rec2.secondaryEnchant or "none"), string.format("Primary: %s | Cosmic rolls: %d (need Tryhard)", tostring(rec2.enchant or "none"), tryhard.cosmicTries), "normal")
				task.wait(0.6)
			end
			task.wait(0.25)
		end
		return false, "stopped"
	end

	local function findToolTh(name)
		local char = LocalPlayer.Character
		if char then
			for _, c in ipairs(char:GetChildren()) do
				if c:IsA("Tool") and c.Name == name then
					return c
				end
			end
		end
		local bp = LocalPlayer:FindFirstChild("Backpack")
		if bp then
			for _, c in ipairs(bp:GetChildren()) do
				if c:IsA("Tool") and c.Name == name then
					return c
				end
			end
		end
		return nil
	end
	popTotemTh = function(name)
		local tool = findToolTh(name)
		if not tool then
			return false, "not in backpack"
		end
		local char, hum = thChar()
		if not char then
			return false, "no character"
		end
		if tool.Parent ~= char then
			pcall(function()
				hum:UnequipTools()
			end)
			task.wait(0.25)
			for _ = 1, 3 do
				if tool.Parent == nil then
					break
				end
				pcall(function()
					hum:EquipTool(tool)
				end)
				local waited = 0
				while tool.Parent ~= char and waited < 0.5 and tool.Parent ~= nil do
					task.wait(0.05)
					waited += 0.05
				end
				if tool.Parent == char then
					break
				end
				task.wait(0.2)
			end
		end
		if tool.Parent ~= char then
			return false, "could not equip"
		end
		local vim = getVim()
		for _ = 1, 2 do
			if tool.Parent == nil then
				break
			end
			pcall(function()
				tool:Activate()
			end)
			task.wait(0.25)
			if tool.Parent == nil then
				break
			end
			if vim then
				local okv, vp = pcall(function()
					return Workspace.CurrentCamera.ViewportSize
				end)
				if not okv or not vp then
					vp = Vector2.new(1280, 720)
				end
				local cx, cy = vp.X / 2, vp.Y / 2
				pcall(function()
					vim:SendMouseMoveEvent(cx, cy, game)
					task.wait(0.08)
					vim:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
					task.wait(0.12)
					vim:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
				end)
				task.wait(0.7)
			end
		end
		local consumed = tool.Parent == nil
		if not consumed and tool.Parent == char then
			pcall(function()
				hum:UnequipTools()
			end)
		end
		if consumed then
			return true, "used"
		end
		return false, "not consumed"
	end

	tryhard.relic = {
		running = false,
		token = 0,
		target = 0,
		startCosmic = 0,
		looted = 0,
		bought = 0,
		status = "Idle - Relic Farm is off.",
		detail = "",
		tone = "normal",
	}

	tryhard.relicSetStatus = function(status, detail, tone)
		local r = tryhard.relic
		if status then
			r.status = status
		end
		if detail ~= nil then
			r.detail = detail
		end
		r.tone = tone or "normal"
		if tryhard.relicStatusPara then
			local line = tostring(r.status)
			if r.detail and r.detail ~= "" then
				line ..= " - " .. tostring(r.detail)
			end
			pcall(function()
				tryhard.relicStatusPara:SetDesc(line)
			end)
		end
		if tryhard.relicInfoPara then
			local w = ReplicatedStorage:FindFirstChild("world")
			local weather = w and w:FindFirstChild("weather") and w.weather:FindFirstChild("meteorological") and tostring(w.weather.meteorological.Value) or "?"
			local coins = "?"
			pcall(function()
				local lpd = require(ReplicatedStorage.client.modules.legacyLocalPlayerData).fetch()
				coins = tostring(lpd.Stats.coins.Value)
			end)
			pcall(function()
				tryhard.relicInfoPara:SetDesc(string.format("Cosmic Relics: %d (target %d) | Enchant: %d | Exalted: %d | C$: %s | Weather: %s", countItem("Cosmic Relic"), tonumber(r.target) or 0, countItem("Enchant Relic"), countItem("Exalted Relic"), coins, weather))
			end)
		end
	end

	tryhard.buyCosmicRelics = function(verbose)
		local bought = 0
		local notes = {}
		local pk = ReplicatedStorage:FindFirstChild("packages")
		local net = pk and pk:FindFirstChild("Net")
		if not net then
			return 0, "no net"
		end
		local function readCoins()
			local ok, lpd = pcall(function()
				return require(ReplicatedStorage.client.modules.legacyLocalPlayerData).fetch()
			end)
			if not ok or not lpd then
				return 0, 0
			end
			local c = lpd:FindFirstChild("Stats") and lpd.Stats:FindFirstChild("coins")
			local lc = lpd:FindFirstChild("LocalCurrencies")
			local s = lc and lc:FindFirstChild("Shady Scrip")
			return c and tonumber(c.Value) or 0, s and tonumber(s.Value) or 0
		end
		local getK = net:FindFirstChild("RF/KaitosShop/GetState")
		local buyK = net:FindFirstChild("RF/KaitosShop/Purchase")
		if getK and buyK then
			local okS, st = pcall(function()
				return getK:InvokeServer()
			end)
			if okS and type(st) == "table" and type(st.Items) == "table" then
				for key, it in pairs(st.Items) do
					if type(it) == "table" and (it.id == "Cosmic Relic" or it.name == "Cosmic Relic") then
						local rem = tonumber(it.remaining) or 0
						if rem > 0 then
							local okB, res = pcall(function()
								return buyK:InvokeServer(key, rem)
							end)
							if okB and type(res) == "table" then
								bought += rem
								notes[#notes + 1] = "Kaito x" .. tostring(rem)
							end
						end
					end
				end
			end
		end
		local getD = net:FindFirstChild("RF/Dealer/GetState")
		local buyD = net:FindFirstChild("RF/Dealer/Purchase")
		local exRF = net:FindFirstChild("RF/ScripVendor/Exchange")
		if getD and buyD then
			local okD, dst = pcall(function()
				return getD:InvokeServer("Rare Goods Dealer")
			end)
			if okD and type(dst) == "table" and type(dst.Items) == "table" then
				local itemKey, item
				for k, it in pairs(dst.Items) do
					if type(it) == "table" and (k == "Cosmic Relic" or it.Name == "Cosmic Relic" or it.name == "Cosmic Relic" or it.Id == "Cosmic Relic" or it.id == "Cosmic Relic") then
						itemKey, item = k, it
						break
					end
				end
				if item then
					local remaining = tonumber(item.Remaining or item.remaining or item.Stock or item.stock) or 0
					local priceS = tonumber(item.Price or item.price) or 125
					local guard = 0
					while remaining > 0 and guard < 10 do
						guard += 1
						local coins, scrip = readCoins()
						local needS = math.max(0, priceS - scrip)
						local needC = needS * 100000
						if coins < needC then
							break
						end
						if needS > 0 then
							if not exRF then
								break
							end
							local okE, resE = pcall(function()
								return exRF:InvokeServer(needC)
							end)
							if not (okE and resE) then
								break
							end
							task.wait(0.6)
							coins, scrip = readCoins()
						end
						if scrip < priceS then
							break
						end
						local okP, resP = pcall(function()
							return buyD:InvokeServer("Rare Goods Dealer", itemKey, 1)
						end)
						if not (okP and type(resP) == "table") then
							break
						end
						bought += 1
						notes[#notes + 1] = "Rare Goods x1"
						local it2 = type(resP.Items) == "table" and resP.Items[itemKey] or nil
						remaining = tonumber(it2 and (it2.Remaining or it2.remaining or it2.Stock or it2.stock)) or (remaining - 1)
						task.wait(0.4)
					end
				end
			end
		end
		if verbose then
			if #notes > 0 then
				notify("Relic Farm", "Bought " .. tostring(bought) .. " Cosmic Relic(s): " .. table.concat(notes, ", "), "coins", 6, false)
			else
				notify("Relic Farm", "No Cosmic Relics bought - not in stock or not enough C$ (Rare Goods Dealer is 12.5M C$ each, Kaito 50k C$).", "coins", 5, false)
			end
		end
		return bought, table.concat(notes, ", ")
	end

	tryhard.relicLootStarfall = function(token, r)
		local looted = 0
		local touched = {}
		local idleSince = os.clock()
		local function reachablePos(inst)
			if not inst or not inst.Parent then
				return nil
			end
			local ok, p = pcall(function()
				if inst:IsA("BasePart") then
					return inst.Position
				end
				if inst:IsA("Model") then
					return inst:GetPivot().Position
				end
				if inst:IsA("Attachment") then
					return inst.WorldPosition
				end
				local d = inst:FindFirstChildWhichIsA("BasePart", true)
				return d and d.Position or nil
			end)
			return ok and p or nil
		end
		while running and tryhard.relic.running and tryhard.relic.token == token do
			local w = ReplicatedStorage:FindFirstChild("world")
			local weather = w and w:FindFirstChild("weather") and w.weather:FindFirstChild("meteorological") and tostring(w.weather.meteorological.Value) or ""
			if weather ~= "Starfall" then
				break
			end
			local targets = {}
			for _, inst in ipairs(CollectionService:GetTagged("MeteorItem")) do
				if inst and inst.Parent then
					targets[#targets + 1] = inst
				end
			end
			if #targets == 0 then
				for _, inst in ipairs(CollectionService:GetTagged("MeteorCrater")) do
					if inst and inst.Parent then
						targets[#targets + 1] = inst
					end
				end
			end
			if #targets == 0 then
				if os.clock() - idleSince > 1.5 then
					break
				end
				task.wait(0.25)
				continue
			end
			idleSince = os.clock()
			local now = os.clock()
			local inst = targets[1]
			for _, t in ipairs(targets) do
				local last = touched[t]
				if not last or now - last > 2.5 then
					inst = t
					break
				end
			end
			touched[inst] = now
			local pos = reachablePos(inst)
			local char, hum, hrp = thChar()
			if pos and char and hrp and (hrp.Position - pos).Magnitude > 6 then
				local dest = pos + Vector3.new(0, 4, 0)
				pcall(function()
					char:PivotTo(CFrame.lookAt(dest, pos))
				end)
				task.wait(0.15)
			end
			local fired = false
			local prompts = {}
			if inst:IsA("ProximityPrompt") then
				prompts[#prompts + 1] = inst
			end
			for _, d in ipairs(inst:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					prompts[#prompts + 1] = d
				elseif d:IsA("ClickDetector") then
					pcall(function()
						fireclickdetector(d)
					end)
					fired = true
				end
			end
			for _, pr in ipairs(prompts) do
				if pr.Enabled ~= false then
					pcall(function()
						fireproximityprompt(pr)
					end)
					fired = true
				end
			end
			if not fired and inst:IsA("BasePart") and hrp then
				pcall(function()
					firetouchinterest(hrp, inst, 0)
					task.wait(0.05)
					firetouchinterest(hrp, inst, 1)
				end)
			end
			local parentBefore = inst.Parent
			task.wait(0.35)
			if not parentBefore or inst.Parent ~= parentBefore then
				looted += 1
				r.looted = (r.looted or 0) + 1
			end
			tryhard.relicSetStatus("Looting Fallen Stars during Starfall", string.format("Cosmic Relics: %d (target %d) | Stars looted: %d", countItem("Cosmic Relic"), r.target or 0, r.looted or 0), "normal")
			task.wait(0.12)
		end
		return looted
	end

	tryhard.relicStop = function(reason, silent)
		local r = tryhard.relic
		if not r.running then
			return
		end
		r.running = false
		r.token = (r.token or 0) + 1
		if fish.running then
			pcall(stopAutoFish, "Relic Farm stopped")
		end
		if moneyFarm.running and stopMoneyFarm then
			pcall(stopMoneyFarm, "Relic Farm stopped", true)
		end
		cfg.relicAutoEnabled = false
		setToggleProgrammatic("relicAutoEnabled", false)
		tryhard.relicSetStatus("Idle - Relic Farm is off.", reason or "", "normal")
		if not silent then
			notify("Relic Farm", "Stopped", "coins", 4, false)
		end
	end

	tryhard.relicStart = function()
		if not running or tryhard.relic.running then
			return
		end
		local r = tryhard.relic
		if tryhard.running and tryhard.stop then
			pcall(tryhard.stop, "Stopped for Relic Farm", true)
		end
		if fish.running then
			pcall(stopAutoFish, "Relic Farm start")
		end
		r.token = (r.token or 0) + 1
		local token = r.token
		r.running = true
		r.looted = 0
		r.bought = 0
		r.startCosmic = countItem("Cosmic Relic")
		r.target = r.startCosmic + math.max(1, math.floor(tonumber(cfg.relicStopAfter) or 1))
		cfg.relicAutoEnabled = true
		setToggleProgrammatic("relicAutoEnabled", true)
		thlog("relic farm start", "target", r.target, "cosmic", r.startCosmic)
		tryhard.relicSetStatus("Starting Relic Farm", "Target " .. tostring(r.target) .. " Cosmic Relic(s)", "normal")
		notify("Relic Farm", "Started - target " .. tostring(r.target) .. " Cosmic Relic(s)", "coins", 4, false)
		task.spawn(function()
			local lastBuyAt = 0
			while running and r.running and r.token == token do
				local cosmic = countItem("Cosmic Relic")
				if cosmic >= r.target then
					r.running = false
					cfg.relicAutoEnabled = false
					setToggleProgrammatic("relicAutoEnabled", false)
					if fish.running then
						pcall(stopAutoFish, "Relic Farm done")
					end
					if moneyFarm.running and stopMoneyFarm then
						pcall(stopMoneyFarm, "Relic Farm done", true)
					end
					tryhard.relicSetStatus("Done - Cosmic Relics: " .. tostring(cosmic), "Target reached", "good")
					thlog("relic farm done", "cosmic", cosmic)
					notify("Relic Farm", "Done! Cosmic Relics: " .. tostring(cosmic), "coins", 6, false)
					break
				end
				if cfg.relicAutoBuy ~= false and (os.clock() - lastBuyAt >= 5) then
					lastBuyAt = os.clock()
					local okB, bought, note = pcall(tryhard.buyCosmicRelics, false)
					if okB and (tonumber(bought) or 0) > 0 then
						r.bought = (r.bought or 0) + (tonumber(bought) or 0)
						thlog("relic farm bought", bought, note)
						tryhard.relicSetStatus("Bought Cosmic Relic(s)", tostring(bought) .. " (" .. tostring(note) .. ") | Cosmic Relics: " .. tostring(countItem("Cosmic Relic")), "good")
						task.wait(0.4)
						continue
					end
				end
				local w = ReplicatedStorage:FindFirstChild("world")
				local weather = w and w:FindFirstChild("weather") and w.weather:FindFirstChild("meteorological") and tostring(w.weather.meteorological.Value) or ""
				if weather == "Starfall" then
					if moneyFarm.running and stopMoneyFarm then
						pcall(stopMoneyFarm, "Starfall started", true)
					end
					if fish.running then
						pcall(stopAutoFish, "Starfall started")
					end
					tryhard.relicSetStatus("Starfall active - looting Fallen Stars", string.format("Cosmic Relics: %d (target %d) | Stars looted: %d", countItem("Cosmic Relic"), r.target, r.looted or 0), "normal")
					tryhard.relicLootStarfall(token, r)
					task.wait(0.2)
				else
					local usedTotem = false
					if cfg.relicUseTotem ~= false and findToolTh("Starfall Totem") then
						tryhard.relicSetStatus("Using Starfall Totem", "Summoning Starfall", "normal")
						local okT, whyT = popTotemTh("Starfall Totem")
						thlog("relic farm starfall totem", tostring(okT), tostring(whyT))
						if okT then
							usedTotem = true
							task.wait(1.5)
						end
					end
					if not usedTotem then
						if cfg.relicMoneyWhileWaiting ~= false and startMoneyFarm then
							if not moneyFarm.running then
								pcall(startMoneyFarm, "living")
								task.wait(1.0)
							end
							tryhard.relicSetStatus("Waiting for Starfall - Money Farm (Living Garden)", string.format("Cosmic Relics: %d (target %d) | earning C$ for Cosmic Relics", countItem("Cosmic Relic"), r.target), "normal")
						else
							tryhard.relicSetStatus("Waiting for Starfall", string.format("Cosmic Relics: %d (target %d) | Weather: %s", countItem("Cosmic Relic"), r.target, weather), "normal")
						end
					end
					task.wait(0.8)
				end
			end
		end)
	end

	tryhard.relicBuyNow = function()
		local bought, note = tryhard.buyCosmicRelics(true)
		tryhard.relicSetStatus(bought > 0 and ("Bought " .. tostring(bought) .. " Cosmic Relic(s)") or "No Cosmic Relics bought", note ~= "" and note or "not in stock or not enough C$", bought > 0 and "good" or "warn")
		return bought
	end

	tryhard.relicLootNow = function()
		local r = tryhard.relic
		local w = ReplicatedStorage:FindFirstChild("world")
		local weather = w and w:FindFirstChild("weather") and w.weather:FindFirstChild("meteorological") and tostring(w.weather.meteorological.Value) or ""
		if weather ~= "Starfall" then
			notify("Relic Farm", "Fallen Stars only appear during Starfall weather.", "coins", 4, false)
			return 0
		end
		local oldRunning = r.running
		local oldToken = r.token
		r.running = true
		r.token = (r.token or 0) + 1
		local n = tryhard.relicLootStarfall(r.token, r)
		r.running = oldRunning
		r.token = oldToken
		notify("Relic Farm", "Looted " .. tostring(n) .. " Fallen Star(s)", "coins", 4, false)
		return n
	end

	local function findMegalodonHuntPool()
		local zones = Workspace:FindFirstChild("zones")
		local f = zones and zones:FindFirstChild("fishing")
		if not f then
			return nil
		end
		for _, z in ipairs(f:GetChildren()) do
			if z:IsA("BasePart") then
				local nm = z.Name:lower()
				if nm:find("megalodon") then
					return z
				end
			end
		end
		return nil
	end

	local function runMegalodon(token)
		local rec = getRodRecord(FLIMSY_ROD) or {}
		if tostring(rec.enchant or "none") ~= "Hasty" or tostring(rec.secondaryEnchant or "none") ~= "Tryhard" then
			return false, "not_enchanted"
		end
		local okRod, rodErr = equipRodTh(FLIMSY_ROD)
		if not okRod then
			setThStatus("Could not equip Flimsy Rod", tostring(rodErr or ""), "warn")
			return false, "equip_failed"
		end
		if getBaitCountTh(TRYHARD_WORM) <= 0 then
			talkToRed(token, function()
				return getBaitCountTh(TRYHARD_WORM) > 0
			end, 25)
		end
		if getBaitCountTh(TRYHARD_WORM) <= 0 then
			setThStatus("No Tryhard Worm bait", "Talk to RoRed for more Tryhard Worms (Part 3 gives 100) or buy them from the Black Market, then start again.", "warn")
			return false, "no_worms"
		end
		local prevBait = getEquippedBaitTh()
		if prevBait ~= TRYHARD_WORM then
			local okB = equipBaitTh(TRYHARD_WORM)
			if okB then
				if tryhard.prevBait == nil then
					tryhard.prevBait = prevBait
				end
				tryhard.baitChanged = true
			end
			thlog("equipped tryhard worm", okB)
		end
		waitAlive(token, 0.5)
		if not alive(token) then
			return false, "stopped"
		end
		local pool = findMegalodonHuntPool()
		if not pool and cfg.tryhardUseHuntTotem then
			local tool = findToolTh("Megalodon Hunt Totem")
			if not tool then
				setThStatus("No Megalodon Hunt active", "You have no Megalodon Hunt Totem. Wait for a natural Megalodon Hunt at Ancient Isle or get a totem, then start again.", "warn")
				return false, "no_totem"
			end
			local hspot = tryhard.huntSpot
			if not hspot then
				setThStatus("Megalodon spot not set", "Stand on the Ancient Isle shore where you will fish the red hunt pool behind the island, face the water and press 'Set Megalodon spot to my current position', then start again.", "warn")
				return false, "no_hunt_spot"
			end
			saveFishSettings()
			applyBlatantFishSettings()
			gotoSpotObj(hspot)
			waitAlive(token, 1.0)
			if not alive(token) then
				return false, "stopped"
			end
			setThStatus("Using Megalodon Hunt Totem", "Summoning a Megalodon Hunt...", "normal")
			local okT, whyT = popTotemTh("Megalodon Hunt Totem")
			thlog("megalodon hunt totem", tostring(okT), tostring(whyT))
			tryhard.huntsUsed += 1
			local untilAt = os.clock() + 10
			while os.clock() < untilAt and alive(token) do
				pool = findMegalodonHuntPool()
				if pool then
					break
				end
				task.wait(0.5)
			end
		end
		if not pool then
			local lastNotice = 0
			while alive(token) do
				pool = findMegalodonHuntPool()
				if pool then
					break
				end
				local now = os.clock()
				if now - lastNotice > 4 then
					lastNotice = now
					setThStatus("Waiting for a Megalodon Hunt", "No Megalodon Hunt is active. Hunts are random at Ancient Isle or can be started with a Megalodon Hunt Totem.", "normal")
				end
				task.wait(1.0)
			end
			if not alive(token) then
				return false, "stopped"
			end
		end
		local hspot = tryhard.huntSpot
		if not hspot then
			local main = tryhard.spot or DEFAULT_SPOT
			if pool and (main.pos - pool.Position).Magnitude < 600 then
				hspot = main
			else
				setThStatus("Megalodon spot not set", "Stand on the Ancient Isle shore facing the red hunt pool and press 'Set Megalodon spot to my current position', then start again.", "warn")
				return false, "no_hunt_spot"
			end
		end
		saveFishSettings()
		applyBlatantFishSettings()
		local resetRE = getNetChild("RE/FishingRod/Reset")
		gotoSpotObj(hspot)
		waitAlive(token, 0.8)
		if resetRE then
			pcall(function()
				resetRE:FireServer()
			end)
		end
		waitAlive(token, 0.5)
		gotoSpotObj(hspot)
		waitAlive(token, 0.4)
		if not alive(token) then
			return false, "stopped"
		end
		startAutoFish()
		if not fish.running then
			setThStatus("Auto Fish failed to start", fish.detail or "", "warn")
			return false, "fish_failed"
		end
		thlog("fishing megalodon hunt", pool and fmtVec(pool.Position) or "?", "spot", fmtVec(hspot.pos))
		local lastLine = ""
		local lastMoveCheck = 0
		while alive(token) do
			local st = questState("TryhardRod3")
			local prog = questProgress("TryhardRod3")
			tryhard.quest = 3
			tryhard.progress = prog
			tryhard.target = 1
			tryhard.stage = "Megalodon Hunt"
			if st ~= 2 or prog >= 1 then
				stopAutoFish("Megalodon caught")
				return true, "done"
			end
			if not fish.running then
				startAutoFish()
			end
			local fishLine = tostring(fish.status or "Fishing")
			if fish.detail and fish.detail ~= "" then
				fishLine ..= " - " .. tostring(fish.detail)
			end
			if fishLine ~= lastLine then
				lastLine = fishLine
				tryhard.fishLine = fishLine
				tryhard.status = string.format("Megalodon Hunt: %d/1", prog)
				tryhard.detail = fishLine .. "  |  Flimsy Rod (Hasty + Tryhard) + Tryhard Worm"
				tryhard.tone = "normal"
			end
			local now = os.clock()
			if now >= lastMoveCheck then
				lastMoveCheck = now + 1.0
				local char, _, hrp = thChar()
				if char and hrp and (hrp.Position - hspot.pos).Magnitude > 9 then
					gotoSpotObj(hspot)
				end
			end
			task.wait(0.3)
		end
		stopAutoFish("Tryhard automation stopped")
		return false, "stopped"
	end

	local function runTryhard(token)
		while alive(token) do
			local s1, s2, s3 = questStates()
			tryhard.qStates = { s1, s2, s3 }
			if s1 == nil then
				setThStatus("Quest data unavailable", "Could not read RoRed's quests. Try again in a moment.", "warn")
				return "error"
			end
			if ownsTryhardRod() then
				setThStatus("Tryhard Rod obtained!", "The True Tryhard is complete.", "good")
				return "done"
			end
			if s1 < 4 then
				tryhard.quest = 1
				if s1 == 1 then
					tryhard.stage = "Talk to RoRed"
					setThStatus("Asking RoRed for Part 1", "Talking to RoRed at Roslit Volcano", "normal")
					local ok = talkToRed(token, function()
						return questState(QUEST_IDS[1]) == 2
					end, 70)
					if not alive(token) then
						return "stopped"
					end
					if not ok then
						setThStatus("Could not start Part 1", "Talk to RoRed at the Roslit Volcano exit (-1922, 260, 121) - he needs Level 999.", "warn")
						return "talk_failed"
					end
				elseif s1 == 2 then
					tryhard.stage = "Part 1 fishing"
					local ok, why = runStreakQuest(token, QUEST_IDS[1], 10, "The True Tryhard [Part 1]")
					if not alive(token) then
						return "stopped"
					end
					if not ok then
						return why
					end
				elseif s1 == 3 then
					tryhard.stage = "Hand in Part 1"
					setThStatus("Handing in Part 1", "Talking to RoRed", "normal")
					local ok = talkToRed(token, function()
						return questState(QUEST_IDS[1]) == 4
					end, 70)
					if not alive(token) then
						return "stopped"
					end
					if not ok then
						setThStatus("Could not hand in Part 1", "Talk to RoRed to finish The True Tryhard [Part 1].", "warn")
						return "talk_failed"
					end
				end
				task.wait(0.4)
				continue
			end
			if s2 < 4 then
				tryhard.quest = 2
				if s2 == 1 then
					tryhard.stage = "Talk to RoRed"
					setThStatus("Asking RoRed for Part 2", "Talking to RoRed at Roslit Volcano", "normal")
					local ok = talkToRed(token, function()
						return questState(QUEST_IDS[2]) == 2
					end, 70)
					if not alive(token) then
						return "stopped"
					end
					if not ok then
						setThStatus("Could not start Part 2", "Talk to RoRed to accept The True Tryhard [Part 2].", "warn")
						return "talk_failed"
					end
				elseif s2 == 2 then
					tryhard.stage = "Part 2 fishing"
					local ok, why = runStreakQuest(token, QUEST_IDS[2], 25, "The True Tryhard [Part 2]")
					if not alive(token) then
						return "stopped"
					end
					if not ok then
						return why
					end
				elseif s2 == 3 then
					tryhard.stage = "Hand in Part 2"
					setThStatus("Handing in Part 2", "Talking to RoRed", "normal")
					local ok = talkToRed(token, function()
						return questState(QUEST_IDS[2]) == 4
					end, 70)
					if not alive(token) then
						return "stopped"
					end
					if not ok then
						setThStatus("Could not hand in Part 2", "Talk to RoRed to finish The True Tryhard [Part 2].", "warn")
						return "talk_failed"
					end
				end
				task.wait(0.4)
				continue
			end
			if s3 < 4 then
				tryhard.quest = 3
				if s3 == 1 then
					tryhard.stage = "Talk to RoRed"
					setThStatus("Asking RoRed for Part 3", "Talking to RoRed at Roslit Volcano", "normal")
					local ok = talkToRed(token, function()
						return questState(QUEST_IDS[3]) == 2
					end, 70)
					if not alive(token) then
						return "stopped"
					end
					if not ok then
						setThStatus("Could not start Part 3", "Talk to RoRed to accept The True Tryhard [Part 3].", "warn")
						return "talk_failed"
					end
					task.wait(0.4)
					continue
				end
				if s3 == 2 then
					local rec = getRodRecord(FLIMSY_ROD) or {}
					local primary = tostring(rec.enchant or "none")
					local secondary = tostring(rec.secondaryEnchant or "none")
					if primary ~= "Hasty" or secondary ~= "Tryhard" then
						if not cfg.tryhardAutoEnchant then
							setThStatus("Flimsy Rod needs enchants", string.format("Current: %s / %s. Turn on Auto enchant or apply Hasty (primary) + Tryhard (Cosmic secondary) at the Keeper's Altar.", primary, secondary), "warn")
							return "needs_enchant"
						end
						if getKeeperLevel() < 2 then
							tryhard.runKeeperQuests(token)
							if not alive(token) then
								return "stopped"
							end
						end
						local ok, why = runAltarEnchant(token)
						if not alive(token) then
							return "stopped"
						end
						if not ok then
							return why
						end
					end
					local rec2 = getRodRecord(FLIMSY_ROD) or {}
					if tostring(rec2.enchant or "none") == "Hasty" and tostring(rec2.secondaryEnchant or "none") == "Tryhard" then
						local ok, why = runMegalodon(token)
						if not alive(token) then
							return "stopped"
						end
						if not ok then
							return why
						end
					end
					task.wait(0.4)
					continue
				end
				if s3 == 3 then
					tryhard.stage = "Hand in Part 3"
					setThStatus("Handing in Part 3", "Talking to RoRed to claim the Tryhard Rod", "normal")
					local ok = talkToRed(token, function()
						return questState(QUEST_IDS[3]) == 4 or ownsTryhardRod()
					end, 70)
					if not alive(token) then
						return "stopped"
					end
					if not ok then
						setThStatus("Could not hand in Part 3", "Talk to RoRed to claim the Tryhard Rod.", "warn")
						return "talk_failed"
					end
					task.wait(0.6)
					if ownsTryhardRod() then
						setThStatus("Tryhard Rod obtained!", "The True Tryhard is complete. Rewards: Tryhard Rod, Elite Chair, Tryhard title and Tryhard Chroma skin.", "good")
						return "done"
					end
				end
			end
			if ownsTryhardRod() or questState(QUEST_IDS[3]) == 4 then
				setThStatus("Tryhard Rod obtained!", "The True Tryhard is complete.", "good")
				return "done"
			end
			task.wait(0.5)
		end
		return "stopped"
	end

	local function buildTryhardInfo()
		local s1, s2, s3 = questStates()
		local names = { [1] = "not started", [2] = "in progress", [3] = "ready to hand in", [4] = "complete" }
		local rec = getRodRecord(FLIMSY_ROD) or {}
		local parts = {}
		parts[#parts + 1] = ownsTryhardRod() and "Tryhard Rod: OWNED" or "Tryhard Rod: not owned yet"
		parts[#parts + 1] = string.format("Part 1: %s (%d/10)", names[s1 or 0] or "?", s1 == 2 and questProgress(QUEST_IDS[1]) or ((s1 or 0) >= 3 and 10 or 0))
		parts[#parts + 1] = string.format("Part 2: %s (%d/25)", names[s2 or 0] or "?", s2 == 2 and questProgress(QUEST_IDS[2]) or ((s2 or 0) >= 3 and 25 or 0))
		parts[#parts + 1] = string.format("Part 3: %s (%d/1)", names[s3 or 0] or "?", s3 == 2 and questProgress(QUEST_IDS[3]) or 0)
		parts[#parts + 1] = string.format("Flimsy Rod: %s / %s", tostring(rec.enchant or "none"), tostring(rec.secondaryEnchant or "none"))
		parts[#parts + 1] = string.format("Tryhard Worms x%d | Keeper Lv %d", getBaitCountTh(TRYHARD_WORM), getKeeperLevel())
		return table.concat(parts, "  |  ")
	end

	tryhard.refresh = function(showToast)
		local s1, s2, s3 = questStates()
		tryhard.qStates = { s1, s2, s3 }
		if tryhard.infoPara then
			tryhard.infoPara:SetDesc(buildTryhardInfo())
		end
		if tryhard.statusPara then
			local line = tostring(tryhard.status or "Idle - Auto Tryhard Rod is off.")
			if tryhard.detail and tryhard.detail ~= "" then
				line ..= " - " .. tostring(tryhard.detail)
			end
			tryhard.statusPara:SetDesc(line)
		end
		updateSpotPara()
		if showToast then
			notify("Tryhard progress refreshed", "RoRed's quests, Flimsy Rod enchants and saved spots re-read.", "refresh-cw", 3, false)
		end
		return tryhard.qStates
	end

	tryhard.start = function()
		if not running then
			return
		end
		if tryhard.running then
			return
		end
		local function clearToggle()
			cfg.tryhardAutoEnabled = false
			setToggleProgrammatic("tryhardAutoEnabled", false)
		end
		local qs = getQS()
		if not qs then
			notify("Tryhard automation unavailable", "Could not load QuestShared in this game.", "triangle-alert", 5, false)
			clearToggle()
			return
		end
		local s1 = questState(QUEST_IDS[1])
		if s1 == nil then
			notify("Quest state unavailable", "Could not read RoRed's quests right now. Try again in a moment.", "triangle-alert", 5, false)
			clearToggle()
			return
		end
		if newYears.running and stopNewYearsTubes then
			stopNewYearsTubes("Stopped for Tryhard Rod")
		end
		if newYears.nessie.running and newYears.stopNessie then
			newYears.stopNessie("Stopped for Tryhard Rod")
		end
		if fang.running and stopFangAuto then
			stopFangAuto("Stopped for Tryhard Rod", true)
		end
		if apollo.running and stopApolloAuto then
			stopApolloAuto("Stopped for Tryhard Rod", true)
		end
		if moneyFarm.running and stopMoneyFarm then
			stopMoneyFarm("Stopped for Tryhard Rod", true)
		end
		if fish.running then
			stopAutoFish("Restarting for Tryhard Rod")
		end
		tryhard.running = true
		tryhard.phase = "STARTING"
		tryhard.runToken += 1
		local token = tryhard.runToken
		tryhard.startedAt = os.clock()
		tryhard.enchantTries = 0
		tryhard.cosmicTries = 0
		tryhard.huntsUsed = 0
		tryhard.lastTalkOption = nil
		tryhard.prevPreset = nil
		tryhard.prevCastDelay = nil
		tryhard.prevCastPower = nil
		tryhard.prevAutoEquip = nil
		tryhard.prevAutoShake = nil
		tryhard.prevBait = nil
		tryhard.baitChanged = false
		tryhard.status = "Starting Auto Tryhard Rod"
		tryhard.detail = "Reading RoRed's quests..."
		tryhard.tone = "normal"
		cfg.tryhardAutoEnabled = true
		setToggleProgrammatic("tryhardAutoEnabled", true)
		notify("Auto Tryhard Rod started", "RoRed's 3 quests: Flimsy Rod perfect streaks, Hasty + Tryhard enchanting and a Megalodon Hunt.", "trophy", 4, false)
		task.spawn(function()
			local ok, result = pcall(function()
				return runTryhard(token)
			end)
			if not ok then
				thlog("error:", result)
				if token == tryhard.runToken then
					setThStatus("Error", tostring(result):sub(1, 180), "warn")
					notify("Tryhard automation error", tostring(result):sub(1, 160), "triangle-alert", 5, false)
				end
			end
			if token == tryhard.runToken then
				local finalStatus, finalDetail, finalTone = tryhard.status, tryhard.detail, tryhard.tone
				if fish.running then
					stopAutoFish("Tryhard automation ended")
				end
				restoreFishSettings(true)
				tryhard.running = false
				tryhard.phase = "IDLE"
				tryhard.stage = "Idle"
				cfg.tryhardAutoEnabled = false
				setToggleProgrammatic("tryhardAutoEnabled", false)
				if finalStatus and finalStatus ~= "" then
					tryhard.status = finalStatus
					tryhard.detail = finalDetail or ""
					tryhard.tone = finalTone or "normal"
				end
				thlog("run ended:", "result=" .. tostring(result), "elapsed=" .. string.format("%.0fs", os.clock() - (tryhard.startedAt or os.clock())))
				if result == "done" or result == "owned" then
					notify("Tryhard Rod", tostring(finalStatus or "Finished"), "trophy", 8, false)
				end
			end
		end)
	end

	tryhard.stop = function(reason)
		if not tryhard.running and not cfg.tryhardAutoEnabled then
			cfg.tryhardAutoEnabled = false
			setToggleProgrammatic("tryhardAutoEnabled", false)
			return
		end
		tryhard.running = false
		tryhard.phase = "IDLE"
		tryhard.stage = "Idle"
		tryhard.runToken += 1
		cfg.tryhardAutoEnabled = false
		setToggleProgrammatic("tryhardAutoEnabled", false)
		if fish.running then
			stopAutoFish("Tryhard automation stopped")
		end
		restoreFishSettings(true)
		tryhard.status = "Stopped"
		tryhard.detail = reason or "Auto Tryhard Rod is off."
		tryhard.tone = "normal"
		thlog("stopped:", tostring(reason or "off"))
	end

	task.spawn(function()
		while running do
			pcall(function()
				if tryhard.infoPara then
					tryhard.infoPara:SetDesc(buildTryhardInfo())
				end
				if tryhard.statusPara then
					local line = tostring(tryhard.status or "Idle - Auto Tryhard Rod is off.")
					if tryhard.detail and tryhard.detail ~= "" then
						line ..= " - " .. tostring(tryhard.detail)
					end
					tryhard.statusPara:SetDesc(line)
				end
			end)
			task.wait(0.5)
		end
	end)
end





do
	local function alog(...)
		local parts = {}
		for i = 1, select("#", ...) do
			parts[#parts + 1] = tostring(select(i, ...))
		end
		log("[apollo]", table.concat(parts, " "))
	end

	local POOL_CENTER = Vector3.new(-8813, -2925, 736)
	local CENTER_STAND = Vector3.new(-8789, -2903, 731)
	local APOLLO_CENTER = Vector3.new(-8802, -2898, 741)
	local INSTRUMENT_ORDER = { 3, 1, 5, 2, 4 }
	local SUNSHOT_PRICE = 17500000
	local APOLLO_LAYER = "Apollo's Song of Light"

	local function apolloChar()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hum or hum.Health <= 0 or not hrp then
			return nil
		end
		return char, hum, hrp
	end

	local function apolloNet(name)
		local pk = ReplicatedStorage:FindFirstChild("packages")
		local net = pk and pk:FindFirstChild("Net")
		return net and net:FindFirstChild(name) or nil
	end

	local function getApolloDC()
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.client.legacyControllers.DataController)
		end)
		if ok and type(mod) == "table" then
			return mod
		end
		return nil
	end

	local function apolloProgressData()
		local dc = getApolloDC()
		if dc then
			local ok, res = pcall(function()
				return dc.PlayerDataReplicator:Index({ "WrathOfOlympus", "Apollo" })
			end)
			if ok and type(res) == "table" then
				return res
			end
		end
		return {}
	end

	local function sealBroken()
		local dc = getApolloDC()
		if dc then
			local ok, res = pcall(function()
				return dc.PlayerDataReplicator:Index({ "DivineSealsBroken", "Apollo" })
			end)
			if ok then
				return res == true
			end
		end
		return false
	end

	local function ownsSunshot()
		local ok, sdh = pcall(function()
			return require(ReplicatedStorage.shared.modules.SharedDataHelper)
		end)
		if ok and type(sdh) == "table" and type(sdh.indexNewFormat) == "function" then
			local ok2, res = pcall(function()
				return sdh.indexNewFormat(LocalPlayer, { "Rods", "Apollo's Sunshot" })
			end)
			if ok2 and res ~= nil and res ~= false then
				return true
			end
		end
		return false
	end

	local function apolloCoins()
		local ok, lpd = pcall(function()
			return require(ReplicatedStorage.client.modules.legacyLocalPlayerData)
		end)
		if ok and type(lpd) == "table" and type(lpd.fetch) == "function" then
			local ok2, folder = pcall(function()
				return lpd.fetch()
			end)
			if ok2 and folder then
				local stats = folder:FindFirstChild("Stats")
				local c = stats and stats:FindFirstChild("coins")
				if c and c:IsA("ValueBase") then
					return tonumber(c.Value)
				end
			end
		end
		return nil
	end

	local function apolloBestiaryPercent()
		local okL, lib = pcall(function()
			return require(ReplicatedStorage.shared.modules.library)
		end)
		local dc = getApolloDC()
		if not (okL and type(lib) == "table" and dc) then
			return 0, 0, 0
		end
		local okBest, best = pcall(function()
			return dc.BestiaryReplicator.Data.Bestiary
		end)
		if not okBest or type(best) ~= "table" then
			return 0, 0, 0
		end
		local total, caught = 0, 0
		for name, entry in pairs(lib.fish or {}) do
			if type(entry) == "table" and tostring(entry.From or "") == APOLLO_LAYER then
				total += 1
				if best[name] ~= nil then
					caught += 1
				end
			end
		end
		local pct = total > 0 and math.floor(caught / total * 100 + 0.5) or 0
		return pct, caught, total
	end

	local function attrActive(v)
		if v == nil or v == false then
			return false
		end
		if type(v) == "number" then
			if v > 1000000000 then
				return v > tick()
			end
			return v > 0
		end
		if type(v) == "string" then
			return v ~= "" and v ~= "false"
		end
		return v == true
	end

	local function solarChorusActive()
		return attrActive(Workspace:GetAttribute("SolarChorusActive"))
	end

	local function findHeliosHunt()
		for k, v in pairs(Workspace:GetAttributes()) do
			local lk = tostring(k):lower()
			if (lk:find("helios") or lk:find("sunray")) and attrActive(v) then
				return true, nil, tostring(k)
			end
		end
		local zones = Workspace:FindFirstChild("zones")
		local zf = zones and zones:FindFirstChild("fishing")
		if zf then
			for _, z in ipairs(zf:GetChildren()) do
				local n = z.Name:lower()
				if (n:find("helios") or n:find("sunray")) and z:IsA("BasePart") then
					return true, z.Position, z.Name
				end
			end
		end
		local world = Workspace:FindFirstChild("world")
		local map = world and world:FindFirstChild("map")
		local wrath = map and map:FindFirstChild("WrathOfOlympus")
		local folder = wrath and wrath:FindFirstChild("Apollo")
		if folder then
			for _, c in ipairs(folder:GetChildren()) do
				local n = c.Name:lower()
				if n:find("helios") or n:find("sunray") then
					local okp, pos = pcall(function()
						return c:GetPivot().Position
					end)
					return true, okp and pos or nil, c.Name
				end
			end
		end
		return false, nil, nil
	end

	local fishSettings = { saved = false }

	local function saveFishSettings()
		if not fishSettings.saved then
			fishSettings.saved = true
			fishSettings.prevPreset = cfg.fishPreset
			fishSettings.prevDelay = cfg.fishCastDelay
			fishSettings.prevAutoEquip = cfg.fishAutoEquip
		end
	end

	local function restoreFishSettingsApollo()
		if fishSettings.saved then
			fishSettings.saved = false
			if fishSettings.prevPreset then
				setDropdownProgrammatic("fishPreset", fishSettings.prevPreset)
			end
			if fishSettings.prevDelay then
				setSliderProgrammatic("fishCastDelay", fishSettings.prevDelay)
			end
			if fishSettings.prevAutoEquip ~= nil then
				setToggleProgrammatic("fishAutoEquip", fishSettings.prevAutoEquip == true)
			end
		end
	end

	local function resetRodApollo()
		local resetRE = apolloNet("RE/FishingRod/Reset")
		if resetRE then
			pcall(function()
				resetRE:FireServer()
			end)
		end
	end

	local function stopFishingApollo()
		if fish.running then
			stopAutoFish("Apollo automation")
		end
		resetRodApollo()
	end

	local function startFishingApollo()
		saveFishSettings()
		setDropdownProgrammatic("fishPreset", "Blatant (risky)")
		setSliderProgrammatic("fishCastDelay", 0.3)
		if not cfg.fishAutoEquip then
			setToggleProgrammatic("fishAutoEquip", true)
		end
		if not fish.running then
			startAutoFish()
		end
	end

	local function goTo(standPos, lookPos)
		local char = apolloChar()
		if not char then
			return false
		end
		local look = lookPos or POOL_CENTER
		local lookAt = Vector3.new(look.X, standPos.Y, look.Z)
		pcall(function()
			char:PivotTo(CFrame.lookAt(standPos, lookAt))
		end)
		task.wait(0.25)
		local cam = Workspace.CurrentCamera
		if cam then
			pcall(function()
				cam.CFrame = CFrame.lookAt(standPos + Vector3.new(0, 3, 0), Vector3.new(look.X, look.Y, look.Z))
			end)
		end
		return true
	end

	local function apolloSleep(sec)
		local t = os.clock() + (sec or 0.2)
		while running and apollo.running and os.clock() < t do
			task.wait(0.05)
		end
		return running and apollo.running
	end

	local function setApolloStatus(status, detail, tone)
		local changed = apollo.status ~= status or apollo.detail ~= (detail or "")
		apollo.status = status
		apollo.detail = detail or ""
		apollo.tone = tone or "normal"
		if changed then
			alog(status, detail or "")
		end
	end

	local function solveInstruments()
		local d = apolloProgressData()
		if d.InstrumentPuzzleCompleted == true then
			return true, "already solved"
		end
		local rf = apolloNet("RF/Apollo/Instrument")
		if not rf then
			return false, "instrument remote missing"
		end
		for attempt = 1, 2 do
			if not (running and apollo.running) then
				return false, "Stopped"
			end
			
			pcall(function() rf:InvokeServer(2) end)
			task.wait(0.5)
			pcall(function() rf:InvokeServer(2) end)
			task.wait(0.7)
			local allOk = true
			for _, id in ipairs(INSTRUMENT_ORDER) do
				if not (running and apollo.running) then
					return false, "Stopped"
				end
				local ok, res = pcall(function()
					return rf:InvokeServer(id)
				end)
				alog("instrument", id, ok and tostring(res) or ("ERR " .. tostring(res)))
				if not ok or (res ~= "correct" and res ~= "complete") then
					allOk = false
					break
				end
				task.wait(0.75)
			end
			task.wait(0.6)
			d = apolloProgressData()
			if d.InstrumentPuzzleCompleted == true then
				return true, "solved"
			end
			alog("instrument attempt", attempt, "failed", allOk and "no flag" or "wrong response")
			task.wait(1.0)
		end
		return false, "instrument order was rejected"
	end

	local function alignMirrors()
		local rf = apolloNet("RF/Apollo/Mirror")
		if not rf then
			return false, "mirror remote missing"
		end
		local cs = CollectionService
		local mirrors = cs:GetTagged("ApolloMirror")
		local waitStart = os.clock()
		while #mirrors == 0 and running and apollo.running and os.clock() - waitStart < 6 do
			task.wait(0.3)
			mirrors = cs:GetTagged("ApolloMirror")
		end
		if #mirrors == 0 then
			return false, "mirrors not found"
		end
		local allDone = false
		for pass = 1, 2 do
			if not (running and apollo.running) then
				return false, "Stopped"
			end
			local results = {}
			for _, m in ipairs(mirrors) do
				local id = m:GetAttribute("MirrorId")
				if id ~= nil then
					local ok, res = pcall(function()
						return rf:InvokeServer(id, true)
					end)
					local s = ok and tostring(res) or ("ERR " .. tostring(res))
					results[#results + 1] = tostring(id) .. ":" .. s
					if s:find("all_aligned") or s:find("already_aligned") then
						allDone = true
					end
					task.wait(0.12)
				end
			end
			alog("mirrors pass", pass, table.concat(results, " "))
			if allDone then
				break
			end
			task.wait(0.3)
		end
		return allDone, allDone and "all aligned" or "not all aligned"
	end

	local function getTablets()
		local list = {}
		for _, m in ipairs(CollectionService:GetTagged("ApolloSolarTablet")) do
			local okp, pos = pcall(function()
				return m:GetPivot().Position
			end)
			list[#list + 1] = {
				model = m,
				id = m:GetAttribute("TabletId"),
				pos = okp and pos or POOL_CENTER,
			}
		end
		table.sort(list, function(a, b)
			return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
		end)
		return list
	end

	local function tabletState(model)
		local ok, st = pcall(function()
			return tonumber(model:GetAttribute("State")) or 0
		end)
		return ok and st or 0
	end

	local function getDisplayPrompt(displayName)
		local world = Workspace:FindFirstChild("world")
		local inter = world and world:FindFirstChild("interactables")
		local disp = inter and inter:FindFirstChild(displayName)
		if disp then
			local prompt = disp:FindFirstChildWhichIsA("ProximityPrompt", true)
			if prompt then
				return prompt, disp
			end
		end
		return nil, nil
	end

	local function confirmPurchaseApollo(timeout)
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		if not pg then
			return false
		end
		local t = os.clock() + (timeout or 3.0)
		while running and apollo.running and os.clock() < t do
			local over = pg:FindFirstChild("over")
			local pui = over and over:FindFirstChild("prompt")
			if pui then
				local confirm = pui:FindFirstChild("confirm")
				if confirm then
					pcall(function()
						firesignal(confirm.Activated)
					end)
					return true
				end
			end
			task.wait(0.1)
		end
		return false
	end

	local function tryBuySunshot()
		if not cfg.apolloAutoBuy or ownsSunshot() then
			return false
		end
		local prompt, disp = getDisplayPrompt("Apollo's Sunshot")
		if not prompt then
			return false
		end
		local pct, caught, total = apolloBestiaryPercent()
		if pct < 100 then
			alog("sunshot is spawned but bestiary is", caught .. "/" .. total)
			return false
		end
		local c = apolloCoins()
		if not c or c < SUNSHOT_PRICE then
			alog("sunshot is spawned but coins are", tostring(c))
			return false
		end
		setApolloStatus("Apollo's Sunshot", "Buying the rod (17,500,000 C$)")
		local okp, piv = pcall(function()
			return disp:GetPivot().Position
		end)
		local pos = okp and piv or Vector3.new(-8840, -2900, 501)
		goTo(pos + Vector3.new(0, 3, 3), pos)
		apolloSleep(0.9)
		pcall(fireproximityprompt, prompt)
		confirmPurchaseApollo(3.5)
		apolloSleep(1.0)
		if ownsSunshot() then
			alog("Apollo's Sunshot bought")
			return true
		end
		return false
	end

	refreshApolloProgress = function()
		if not running then
			return
		end
		task.spawn(function()
			local d = apolloProgressData()
			local tablets = getTablets()
			local active = 0
			for _, t in ipairs(tablets) do
				if tabletState(t.model) >= 2 then
					active += 1
				end
			end
			local pct, caught, total = apolloBestiaryPercent()
			apollo.progressText = string.format(
				"Instruments: %s  |  Tablets: %d/%d  |  Seal: %s  |  Sunshot: %s  |  Bestiary: %d%% (%d/%d)",
				d.InstrumentPuzzleCompleted and "done" or "pending",
				active,
				#tablets,
				sealBroken() and "broken" or "locked",
				ownsSunshot() and "owned" or "no",
				pct,
				caught,
				total
			)
		end)
	end

	local function finishApollo(status, detail, tone)
		apollo.running = false
		cfg.apolloAutoEnabled = false
		setToggleProgrammatic("apolloAutoEnabled", false)
		if fish.running then
			stopAutoFish("Apollo automation")
		end
		resetRodApollo()
		restoreFishSettingsApollo()
		apollo.status = status
		apollo.detail = detail or ""
		apollo.tone = tone or "normal"
		alog("FINISH", status, detail or "")
		hudSetMessage(status, detail, tone, 5)
		notify("Apollo", status .. ((detail and detail ~= "") and (" - " .. detail) or ""), tone == "good" and "sun" or "triangle-alert", 5, false)
	end

	local function apolloLoop()
		if sealBroken() then
			finishApollo("Already complete", "Apollo's Divine Seal is already broken", "good")
			return
		end
		setApolloStatus("Apollo's Song of Light", "Heading to the second floor")
		goTo(CENTER_STAND, POOL_CENTER)
		apolloSleep(1.4)
		if not (running and apollo.running) then
			return
		end
		
		local d = apolloProgressData()
		if d.InstrumentPuzzleCompleted ~= true then
			setApolloStatus("Instruments", "Playing the five instruments in order")
			local ok, err = solveInstruments()
			if not (running and apollo.running) then
				return
			end
			if not ok then
				finishApollo("Stopped", "Instrument puzzle: " .. tostring(err), "bad")
				return
			end
		end
		
		setApolloStatus("Mirrors", "Aligning the five mirrors at the seal")
		local okM, errM = alignMirrors()
		if not (running and apollo.running) then
			return
		end
		if not okM then
			finishApollo("Stopped", "Mirrors: " .. tostring(errM or "could not align"), "bad")
			return
		end
		refreshApolloProgress()
		
		while running and apollo.running do
			if sealBroken() then
				stopFishingApollo()
				finishApollo("Apollo floor complete!", "The Divine Seal is broken - Poseidon's layer is open", "good")
				return
			end
			local huntActive, huntPos, huntName = findHeliosHunt()
			local solar = solarChorusActive()
			if huntActive then
				setApolloStatus("Helios Sunray hunt", "Fishing for the Helios Sunray" .. (huntName and (" - " .. tostring(huntName)) or ""))
				local stand, look = CENTER_STAND, POOL_CENTER
				if huntPos then
					local dir = POOL_CENTER - huntPos
					dir = Vector3.new(dir.X, 0, dir.Z)
					if dir.Magnitude < 1 then
						dir = Vector3.new(0, 0, 1)
					end
					stand = huntPos + Vector3.new(0, 3.5, 0) + dir.Unit * 8
					look = huntPos
				end
				goTo(stand, look)
				apolloSleep(0.6)
				resetRodApollo()
				apolloSleep(0.5)
				startFishingApollo()
				local t0 = os.clock()
				while running and apollo.running and not sealBroken() do
					if not findHeliosHunt() then
						break
					end
					if os.clock() - t0 > 180 then
						break
					end
					task.wait(0.5)
				end
				stopFishingApollo()
				apolloSleep(0.4)
				tryBuySunshot()
				if sealBroken() then
					finishApollo("Apollo floor complete!", "Survived the Apollo boss fight - Poseidon's layer is open", "good")
					return
				end
			elseif solar then
				local tablets = getTablets()
				local doneCount = 0
				for _, t in ipairs(tablets) do
					if tabletState(t.model) >= 2 then
						doneCount += 1
					end
				end
				setApolloStatus("Solar Chorus", string.format("Activating Solar Tablets %d/%d", doneCount, #tablets))
				if doneCount < #tablets then
					for _, t in ipairs(tablets) do
						if not (running and apollo.running) then
							return
						end
						if tabletState(t.model) < 2 then
							if not solarChorusActive() or findHeliosHunt() then
								break
							end
							setApolloStatus("Solar Chorus", string.format("Tablet %s - fishing next to it", tostring(t.id)))
							goTo(t.pos + Vector3.new(0, 2.5, 0), POOL_CENTER)
							apolloSleep(0.5)
							resetRodApollo()
							apolloSleep(0.45)
							local before = fishStats.caught
							startFishingApollo()
							local t0 = os.clock()
							while running and apollo.running and os.clock() - t0 < 20 do
								if tabletState(t.model) >= 2 then
									break
								end
								if not solarChorusActive() or findHeliosHunt() then
									break
								end
								task.wait(0.35)
							end
							stopFishingApollo()
							apolloSleep(0.35)
							alog("tablet", tostring(t.id), tabletState(t.model) >= 2 and "activated" or "not activated", "catches+" .. tostring(fishStats.caught - before))
						end
					end
				else
					setApolloStatus("Solar Chorus", "All tablets active - fishing for the Helios Sunray hunt")
					goTo(CENTER_STAND, POOL_CENTER)
					apolloSleep(0.5)
					resetRodApollo()
					apolloSleep(0.45)
					startFishingApollo()
					local t0 = os.clock()
					while running and apollo.running and os.clock() - t0 < 40 do
						if findHeliosHunt() or not solarChorusActive() or sealBroken() then
							break
						end
						task.wait(0.5)
					end
					stopFishingApollo()
					apolloSleep(0.35)
				end
				tryBuySunshot()
			else
				setApolloStatus("Waiting for Solar Chorus", "Waiting for the Solar Chorus event or a Helios Sunray hunt")
				local t0 = os.clock()
				while running and apollo.running and os.clock() - t0 < 2 do
					if solarChorusActive() or findHeliosHunt() or sealBroken() then
						break
					end
					task.wait(0.4)
				end
				tryBuySunshot()
			end
		end
	end

	startApolloAuto = function()
		if not running or apollo.running then
			return
		end
		if moneyFarm.running and stopMoneyFarm then
			stopMoneyFarm("Stopped for Apollo automation", true)
		end
		if fang.running and stopFangAuto then
			stopFangAuto("Stopped for Apollo automation", true)
		end
		if heaven.running and stopHeavenAuto then
			stopHeavenAuto(true)
		end
		if fish.running then
			stopAutoFish("Restarting for Apollo automation")
		end
		apollo.running = true
		cfg.apolloAutoEnabled = true
		setToggleProgrammatic("apolloAutoEnabled", true)
		setApolloStatus("Starting...", "Apollo's Song of Light (2nd floor)")
		task.spawn(apolloLoop)
		notify("Apollo", "Automation started - watch the on-screen status.", "sun", 4, false)
	end

	stopApolloAuto = function(reason, silent)
		local was = apollo.running
		apollo.running = false
		cfg.apolloAutoEnabled = false
		setToggleProgrammatic("apolloAutoEnabled", false)
		if was then
			if fish.running then
				stopAutoFish("Apollo automation stopped")
			end
			resetRodApollo()
			restoreFishSettingsApollo()
			apollo.status = "Stopped"
			apollo.detail = reason or "Apollo automation is off"
			apollo.tone = "normal"
			if not silent then
				notify("Apollo", "Automation stopped.", "circle-pause", 3, false)
			end
		end
	end

	
	task.spawn(function()
		while running do
			local ok, err = pcall(function()
				if apolloStatusPara then
					local line = tostring(apollo.status or "Idle")
					if apollo.detail and apollo.detail ~= "" then
						line ..= "  -  " .. apollo.detail
					end
					if apollo.progressText and apollo.progressText ~= "" then
						line ..= "\n" .. apollo.progressText
					end
					apolloStatusPara:SetDesc(line)
				end
			end)
			if not ok then
				
			end
			task.wait(0.4)
		end
	end)
end





do
	
	task.spawn(function()
		while running do
			local now = os.clock()
			if now >= pdataCache.nextTry then
				pdataCache.nextTry = now + 1.0
				if not pdataCache.mod then
					local ok, mod = pcall(function()
						return require(ReplicatedStorage.client.modules.legacyLocalPlayerData)
					end)
					if ok and type(mod) == "table" and type(mod.fetch) == "function" then
						pdataCache.mod = mod
					end
				end
				if pdataCache.mod then
					local ok, data = pcall(function()
						return pdataCache.mod.fetch()
					end)
					if ok and data then
						local stats = data:FindFirstChild("Stats")
						pdataCache.discovered = stats and stats:FindFirstChild("tracker_locationsdiscovered") or nil
						pdataCache.aq = data:FindFirstChild("AtlantisQuest")
						pdataCache.ready = true
					end
				end
			end
			task.wait(0.25)
		end
	end)

	local function getDiscoveredFolder()
		return pdataCache.discovered
	end

	local function getZonesPlayerFolder()
		local zones = Workspace:FindFirstChild("zones")
		return zones and zones:FindFirstChild("player")
	end

	local function resolveZone(character, pos)
		if character then
			local zoneVal = character:FindFirstChild("zone")
			if zoneVal and zoneVal:IsA("ObjectValue") and zoneVal.Value then
				return zoneVal.Value
			end
		end
		local folder = getZonesPlayerFolder()
		if not folder or not pos then
			return nil
		end
		local best, bestPri = nil, nil
		for _, z in ipairs(folder:GetChildren()) do
			if z:IsA("BasePart") then
				local ok, cp = pcall(function()
					return z:GetClosestPointOnSurface(pos)
				end)
				if ok and cp and (cp - pos).Magnitude <= 0.6 then
					local priVal = z:FindFirstChild("priority")
					local pri = priVal and tonumber(priVal.Value) or 0
					if not best or pri > bestPri then
						best, bestPri = z, pri
					end
				end
			end
		end
		return best
	end

	local function zoneDetails(zoneInst)
		if not zoneInst then
			return { name = "Ocean", discoverKey = nil, locked = false }
		end
		local nameVal = zoneInst:FindFirstChild("zonename")
		local name = nameVal and tostring(nameVal.Value) or zoneInst.Name
		if name == "" or name == "???" then
			name = zoneInst.Name
		end
		local discVal = zoneInst:FindFirstChild("discover")
		local key = discVal and tostring(discVal.Value) or nil
		if key == "" then
			key = nil
		end
		local locked = false
		if cfg.tpCheckUnlock and key then
			local tld = getDiscoveredFolder()
			if tld then
				locked = tld:FindFirstChild(key .. "Discovered") == nil
			end
		end
		return { name = name, discoverKey = key, locked = locked, instance = zoneInst }
	end

	local function setTpStatus(main, detail)
		if tpStatusPara then
			tpStatusPara:SetDesc(detail and (main .. " - " .. detail) or main)
		end
	end

	local function playerZoneInfo(player)
		local char = player.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (char and hrp and hrp:IsA("BasePart") and hum and hum.Health > 0) then
			return nil, "not spawned", char, nil
		end
		local zoneInst = resolveZone(char, hrp.Position)
		return zoneDetails(zoneInst), nil, char, hrp
	end

	local function rebuildPlayerButtons(entries)
		for _, el in ipairs(tpState.buttons) do
			pcall(function()
				if type(el.Destroy) == "function" then
					el:Destroy()
				end
			end)
		end
		tpState.buttons = {}
		if not tpSection then
			return
		end
		for _, e in ipairs(entries) do
			local plr = e.player
			local title = plr.DisplayName ~= plr.Name and (plr.Name .. " (" .. plr.DisplayName .. ")") or plr.Name
			local desc = string.format("Zone: %s  Â·  %s", e.zoneName, formatDistance(e.dist))
			if e.locked then
				desc ..= "  Â·  LOCKED (antizone)"
			end
			local okBtn, btn = pcall(function()
				return tpSection:Button({
					Title = title,
					Desc = desc,
					Icon = e.locked and "triangle-alert" or "move",
					IconColor = e.locked and Color3.fromHex("#f87171") or nil,
					Callback = function()
						teleportToPlayer(plr)
					end,
				})
			end)
			if okBtn and btn then
				tpState.buttons[#tpState.buttons + 1] = btn
			end
		end
	end

	refreshPlayerList = function(force)
		if not running then
			return
		end
		local entries = {}
		local char = LocalPlayer.Character
		local myHrp = char and char:FindFirstChild("HumanoidRootPart")
		local myPos = myHrp and myHrp.Position or (Workspace.CurrentCamera and Workspace.CurrentCamera.CFrame.Position)
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				local info, why, tChar, hrp = playerZoneInfo(plr)
				local dist = math.huge
				if info and myPos and hrp then
					dist = (hrp.Position - myPos).Magnitude
				end
				entries[#entries + 1] = {
					player = plr,
					zoneName = info and info.name or ("unknown - " .. tostring(why)),
					locked = info and info.locked or false,
					dist = dist,
					ready = info ~= nil,
				}
			end
		end
		table.sort(entries, function(a, b)
			if a.ready ~= b.ready then
				return a.ready
			end
			return a.dist < b.dist
		end)
		local keyParts = {}
		for _, e in ipairs(entries) do
			keyParts[#keyParts + 1] = string.format("%d:%s:%s", e.player.UserId, e.zoneName, e.locked and "1" or "0")
		end
		local key = table.concat(keyParts, "|")
		if force or key ~= tpState.key then
			tpState.key = key
			rebuildPlayerButtons(entries)
		end
		local lockedCount = 0
		for _, e in ipairs(entries) do
			if e.locked then
				lockedCount += 1
			end
		end
		local nearestText = "-"
		if #entries > 0 then
			nearestText = string.format("%s (%s, %s)", entries[1].player.Name, formatDistance(entries[1].dist), entries[1].zoneName)
		end
		tpState.count = #entries
		tpState.lockedCount = lockedCount
		if tpPlayersPara then
			if #entries == 0 then
				tpPlayersPara:SetDesc("No other players in the server right now.")
			else
				tpPlayersPara:SetDesc(string.format("%d player%s  Â·  nearest: %s  Â·  %d locked", #entries, #entries == 1 and "" or "s", nearestText, lockedCount))
			end
		end
		return entries
	end

	teleportToPlayer = function(player)
		if not running or not player or player == LocalPlayer or tpState.busy then
			return
		end
		local info, why, tChar, tHrp = playerZoneInfo(player)
		if not info or not tHrp then
			setTpStatus("Target not ready", player.Name .. " is " .. tostring(why) .. " right now.")
			hudSetMessage("Target not ready", player.Name .. " is not spawned", "warn", 3)
			notify("Teleport failed", player.Name .. " is not spawned right now.", "triangle-alert", 4, false)
			return
		end
		if info.locked then
			local zoneName = info.name
			setTpStatus("antizone", "You don't have the " .. zoneName .. " zone unlocked yet.")
			hudSetMessage("antizone", "You don't have the " .. zoneName .. " zone unlocked yet", "bad", 4.5)
			notify("antizone", "You don't have the " .. zoneName .. " zone unlocked yet. Teleport blocked.", "triangle-alert", 5, false)
			return
		end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local myHrp = char and char:FindFirstChild("HumanoidRootPart")
		if not (char and hum and hum.Health > 0 and myHrp) then
			setTpStatus("No character", "Wait for your character to respawn.")
			return
		end
		tpState.busy = true
		local ok, err = pcall(function()
			local hrpNow = (tChar.Parent and tChar:FindFirstChild("HumanoidRootPart")) or tHrp
			local dest = hrpNow.CFrame * CFrame.new(0, 0, 4)
			char:PivotTo(dest)
		end)
		tpState.busy = false
		if not ok then
			setTpStatus("Teleport failed", tostring(err))
			notify("Teleport failed", tostring(err), "triangle-alert", 4, false)
			return
		end
		local msg = "next to " .. player.Name .. " in " .. info.name
		setTpStatus("Teleported", msg)
		hudSetMessage("Teleported", msg, "good", 3.5)
		notify("Teleport", "Teleported to " .. player.Name .. " (" .. info.name .. ")", "move", 3, false)
	end

	tpState.aurora = { running = false, token = 0, target = 0, startCount = 0, bought = 0, status = "Idle - Aurora Totem Hunter is off.", detail = "", tone = "normal" }

	tpState.auroraSetStatus = function(status, detail, tone)
		local a = tpState.aurora
		if status then a.status = status end
		if detail ~= nil then a.detail = detail end
		a.tone = tone or "normal"
		if tpState.auroraStatusPara then
			local line = tostring(a.status)
			if a.detail and a.detail ~= "" then line ..= " - " .. tostring(a.detail) end
			pcall(function() tpState.auroraStatusPara:SetDesc(line) end)
		end
		if tpState.auroraInfoPara then
			local auroraCount, coins = 0, "?"
			pcall(function()
				local dc = require(ReplicatedStorage.client.legacyControllers.DataController)
				for _, v in pairs(dc.InventoryReplicator.Data.Inventory) do
					if type(v) == "table" and v.name == "Aurora Totem" then
						auroraCount += (type(v.sub) == "table" and tonumber(v.sub.Stack)) or 1
					end
				end
				local lpd = require(ReplicatedStorage.client.modules.legacyLocalPlayerData).fetch()
				coins = tostring(lpd.Stats.coins.Value)
			end)
			pcall(function()
				tpState.auroraInfoPara:SetDesc(string.format("Aurora Totems: %d (target %d) | Bought this run: %d | C$: %s", auroraCount, tonumber(a.target) or 0, tonumber(a.bought) or 0, coins))
			end)
		end
	end

	tpState.auroraZoneAt = function(pos)
		local folder = getZonesPlayerFolder()
		if not folder then return { name = "Ocean", locked = false, key = nil } end
		local best, bestPri = nil, nil
		for _, z in ipairs(folder:GetChildren()) do
			if z:IsA("BasePart") then
				local ok, cp = pcall(function() return z:GetClosestPointOnSurface(pos) end)
				if ok and cp and (cp - pos).Magnitude <= 0.8 then
					local priVal = z:FindFirstChild("priority")
					local pri = priVal and tonumber(priVal.Value) or 0
					if not best or pri > bestPri then
						best, bestPri = z, pri
					end
				end
			end
		end
		if not best then return { name = "Ocean", locked = false, key = nil } end
		local nameVal = best:FindFirstChild("zonename")
		local nm = tostring(nameVal and nameVal.Value or best.Name)
		if nm == "" or nm == "???" then nm = best.Name end
		local discVal = best:FindFirstChild("discover")
		local key = discVal and tostring(discVal.Value) or nil
		if key == "" then key = nil end
		local locked = false
		if cfg.tpCheckUnlock and key then
			local tld = getDiscoveredFolder()
			if tld then locked = tld:FindFirstChild(key .. "Discovered") == nil end
		end
		return { name = nm, locked = locked, key = key }
	end

	tpState.auroraFind = function()
		local w = Workspace:FindFirstChild("world")
		local it = w and w:FindFirstChild("interactables")
		if not it then return nil end
		for _, c in ipairs(it:GetChildren()) do
			local match = c.Name:lower():find("aurora") ~= nil
			local prompt
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					local txt = (tostring(d.ObjectText) .. " " .. tostring(d.ActionText) .. " " .. tostring(d.Name)):lower()
					if txt:find("aurora") then match = true end
					prompt = prompt or d
				end
			end
			if match and prompt then
				local okP, pos = pcall(function() return c:GetPivot().Position end)
				if okP and pos then return c, prompt, pos end
			end
		end
		return nil
	end

	tpState.clickGuiButton = function(btn)
		if not btn then return false end
		if type(firesignal) == "function" then
			local ok = pcall(firesignal, btn.Activated)
			if ok then return true end
		end
		if type(getconnections) == "function" then
			local okC, conns = pcall(getconnections, btn.Activated)
			if okC and type(conns) == "table" then
				local any = false
				for _, c in ipairs(conns) do
					local fn = c.Function or c.func
					if type(fn) == "function" then
						pcall(fn)
						any = true
					end
				end
				return any
			end
		end
		return false
	end

	tpState.auroraBuyKaitoNow = function(maxBuy)
		local bought = 0
		local left = tonumber(maxBuy) or 1000000
		if left <= 0 then return 0 end
		local pk = ReplicatedStorage:FindFirstChild("packages")
		local net = pk and pk:FindFirstChild("Net")
		local getK = net and net:FindFirstChild("RF/KaitosShop/GetState")
		local buyK = net and net:FindFirstChild("RF/KaitosShop/Purchase")
		if not (getK and buyK) then return 0 end
		local okS, st = pcall(function() return getK:InvokeServer() end)
		if not (okS and type(st) == "table" and type(st.Items) == "table") then return 0 end
		local coins = 0
		pcall(function()
			local lpd = require(ReplicatedStorage.client.modules.legacyLocalPlayerData).fetch()
			coins = tonumber(lpd.Stats.coins.Value) or 0
		end)
		for key, it in pairs(st.Items) do
			if left <= 0 then break end
			if type(it) == "table" and (it.id == "Aurora Totem" or it.name == "Aurora Totem") then
				local rem = tonumber(it.remaining) or 0
				local price = tonumber(it.price) or 150000
				local can = math.min(rem, left, math.floor(coins / math.max(1, price)))
				if can > 0 then
					local okB, res = pcall(function() return buyK:InvokeServer(key, can) end)
					if okB and type(res) == "table" then
						bought += can
						left -= can
						coins -= can * price
					end
				end
			end
		end
		return bought
	end

	tpState.auroraBuyOne = function(verbose)
		local model, prompt, pos = tpState.auroraFind()
		if not (model and prompt and pos) then
			return false, "no_model", "No Aurora Totem purchase spot is in the world right now."
		end
		local zin = tpState.auroraZoneAt(pos)
		if zin.locked then
			return false, "antizone", "antizone: " .. tostring(zin.name) .. " zone is locked"
		end
		local function countAuroraLocal()
			local n = 0
			pcall(function()
				local dc = require(ReplicatedStorage.client.legacyControllers.DataController)
				for _, v in pairs(dc.InventoryReplicator.Data.Inventory) do
					if type(v) == "table" and v.name == "Aurora Totem" then
						n += (type(v.sub) == "table" and tonumber(v.sub.Stack)) or 1
					end
				end
			end)
			return n
		end
		local beforeCount = countAuroraLocal()
		local price = 500000
		local pm = tostring(prompt.ActionText):match("([%d,]+)%s*C%$")
		if pm then price = tonumber((pm:gsub(",", ""))) or 500000 end
		local coins = 0
		pcall(function()
			local lpd = require(ReplicatedStorage.client.modules.legacyLocalPlayerData).fetch()
			coins = tonumber(lpd.Stats.coins.Value) or 0
		end)
		if coins < price then
			return false, "no_coins", string.format("Not enough C$: need %d, have %d", price, coins)
		end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (char and hum and hum.Health > 0) then
			return false, "no_char", "Wait for your character to respawn."
		end
		local it = Workspace.world and Workspace.world:FindFirstChild("interactables")
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = { char, it }
		local okR, res = pcall(function() return Workspace:Raycast(pos + Vector3.new(0, 30, 0), Vector3.new(0, -200, 0), params) end)
		local ground = (okR and res and res.Position) or pos
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local dir = Vector3.new(2.5, 0, 0)
		if hrp then
			local flat = Vector3.new(hrp.Position.X - pos.X, 0, hrp.Position.Z - pos.Z)
			if flat.Magnitude > 0.5 then dir = -flat.Unit * 2.5 end
		end
		local dest = ground + dir + Vector3.new(0, 3, 0)
		for _ = 1, 3 do
			pcall(function() char:PivotTo(CFrame.lookAt(dest, pos)) end)
			local cam = Workspace.CurrentCamera
			if cam then pcall(function() cam.CFrame = CFrame.lookAt(dest + Vector3.new(0, 3, 0), pos) end) end
			task.wait(0.45)
			char = LocalPlayer.Character
			hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp and (hrp.Position - pos).Magnitude <= 16 then break end
		end
		char = LocalPlayer.Character
		hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return false, "no_char", "Character lost" end
		if (hrp.Position - pos).Magnitude > 16 then
			return false, "too_far", "Teleport did not land close enough to the Aurora Totem"
		end
		pcall(function() fireproximityprompt(prompt) end)
		local pr
		local untilAt = os.clock() + 2.5
		while os.clock() < untilAt do
			task.wait(0.12)
			local pg = LocalPlayer:FindFirstChild("PlayerGui")
			local over = pg and pg:FindFirstChild("over")
			pr = over and over:FindFirstChild("prompt")
			if pr then break end
		end
		if not pr then
			local pk = ReplicatedStorage:FindFirstChild("packages")
			local net = pk and pk:FindFirstChild("Net")
			local rf = net and net:FindFirstChild("RF/AuroraTotem/Purchase")
			if rf then
				local okP, okRes, errRes = pcall(function() return rf:InvokeServer(1) end)
				if okP and okRes then
					task.wait(1.0)
					return true, "bought", "Bought Aurora Totem (direct)"
				end
				return false, "purchase_failed", tostring(errRes or okRes)
			end
			return false, "no_prompt", "Purchase prompt did not open"
		end
		local q = pr:FindFirstChild("question")
		local qText = q and tostring(q.Text) or ""
		if not qText:lower():find("aurora") then
			return false, "wrong_prompt", "Unexpected prompt: " .. qText:sub(1, 80)
		end
		local confirm = pr:FindFirstChild("confirm")
		if confirm and confirm:IsA("GuiButton") then
			tpState.clickGuiButton(confirm)
		end
		local untilC = os.clock() + 2.8
		local afterCount = beforeCount
		while os.clock() < untilC do
			task.wait(0.15)
			afterCount = countAuroraLocal()
			if afterCount > beforeCount then break end
		end
		if afterCount > beforeCount then
			return true, "bought", "Bought Aurora Totem for " .. tostring(price) .. " C$"
		end
		return false, "purchase_failed", "Purchase did not complete (not enough C$ or the prompt was rejected)"
	end

	tpState.auroraStop = function(reason, silent)
		local a = tpState.aurora
		local was = a.running
		a.running = false
		a.token = (a.token or 0) + 1
		cfg.auroraAutoEnabled = false
		setToggleProgrammatic("auroraAutoEnabled", false)
		tpState.auroraSetStatus("Idle - Aurora Totem Hunter is off.", reason or "", "normal")
		if was and not silent then
			notify("Aurora Totem Hunter", "Stopped", "moon-star", 4, false)
		end
	end

	tpState.auroraBuyNow = function()
		local ok, why, note = tpState.auroraBuyOne(true)
		tpState.auroraSetStatus(ok and "Bought Aurora Totem" or ("Aurora: " .. tostring(why)), tostring(note or ""), ok and "good" or "warn")
		notify("Aurora Totem Hunter", tostring(note or why), ok and "moon-star" or "triangle-alert", 5, false)
		return ok
	end

	tpState.auroraStart = function()
		if not running or tpState.aurora.running then return end
		local a = tpState.aurora
		local function countAurora()
			local n = 0
			pcall(function()
				local dc = require(ReplicatedStorage.client.legacyControllers.DataController)
				for _, v in pairs(dc.InventoryReplicator.Data.Inventory) do
					if type(v) == "table" and v.name == "Aurora Totem" then
						n += (type(v.sub) == "table" and tonumber(v.sub.Stack)) or 1
					end
				end
			end)
			return n
		end
		a.token = (a.token or 0) + 1
		local token = a.token
		a.running = true
		a.bought = 0
		a.startCount = countAurora()
		a.target = a.startCount + math.max(1, math.floor(tonumber(cfg.auroraStopAfter) or 1))
		cfg.auroraAutoEnabled = true
		setToggleProgrammatic("auroraAutoEnabled", true)
		tpState.auroraSetStatus("Starting Aurora Totem Hunter", "Target " .. tostring(a.target) .. " Aurora Totems", "normal")
		notify("Aurora Totem Hunter", "Started - target " .. tostring(a.target) .. " Aurora Totem(s)", "moon-star", 4, false)
		task.spawn(function()
			local lastKaitoAt = 0
			local noModelSince = 0
			while running and a.running and a.token == token do
				local cur = countAurora()
				if cur >= a.target then
					a.running = false
					cfg.auroraAutoEnabled = false
					setToggleProgrammatic("auroraAutoEnabled", false)
					tpState.auroraSetStatus("Done - Aurora Totems: " .. tostring(cur), "Target reached", "good")
					notify("Aurora Totem Hunter", "Done! Aurora Totems: " .. tostring(cur), "moon-star", 6, false)
					break
				end
				if cfg.auroraBuyKaito ~= false and os.clock() - lastKaitoAt >= 10 then
					lastKaitoAt = os.clock()
					local kb = tpState.auroraBuyKaitoNow(math.max(0, a.target - cur))
					if kb > 0 then
						a.bought += kb
						tpState.auroraSetStatus("Bought from Kaito", tostring(kb) .. " x Aurora Totem | Aurora Totems: " .. tostring(countAurora()), "good")
						task.wait(0.5)
						continue
					end
				end
				local model, prompt, pos = tpState.auroraFind()
				if not model then
					if noModelSince == 0 then noModelSince = os.clock() end
					tpState.auroraSetStatus("Waiting for the Aurora Totem to appear", "Scanning world interactables...", "normal")
					if os.clock() - noModelSince > 8 then
						a.running = false
						cfg.auroraAutoEnabled = false
						setToggleProgrammatic("auroraAutoEnabled", false)
						tpState.auroraSetStatus("No Aurora Totem found", "No scatter Aurora Totem in the world right now", "warn")
						break
					end
					task.wait(1.0)
					continue
				end
				noModelSince = 0
				local zin = tpState.auroraZoneAt(pos)
				if zin.locked then
					a.running = false
					cfg.auroraAutoEnabled = false
					setToggleProgrammatic("auroraAutoEnabled", false)
					setTpStatus("antizone", "You don't have the " .. tostring(zin.name) .. " zone unlocked yet.")
					hudSetMessage("antizone", "You don't have the " .. tostring(zin.name) .. " zone unlocked yet", "bad", 4.5)
					notify("antizone", "Aurora Totem is in the " .. tostring(zin.name) .. " zone, which you have not unlocked. Teleport blocked.", "triangle-alert", 5, false)
					tpState.auroraSetStatus("antizone - " .. tostring(zin.name) .. " zone locked", "The Aurora Totem is in a zone you have not discovered yet", "warn")
					break
				end
				tpState.auroraSetStatus("Found Aurora Totem in " .. tostring(zin.name), "Teleporting and buying...", "normal")
				local ok, why, note = tpState.auroraBuyOne(false)
				if ok then
					tpState.auroraSetStatus("Bought Aurora Totem (" .. tostring(countAurora()) .. ")", tostring(note) .. " | waiting for it to relocate", "good")
					task.wait(1.0)
				elseif why == "antizone" then
					a.running = false
					cfg.auroraAutoEnabled = false
					setToggleProgrammatic("auroraAutoEnabled", false)
					notify("antizone", tostring(note), "triangle-alert", 5, false)
					tpState.auroraSetStatus("antizone", tostring(note), "warn")
					break
				else
					tpState.auroraSetStatus("Aurora purchase failed", tostring(why) .. ": " .. tostring(note), "warn")
					if why == "no_coins" or why == "too_far" or why == "no_prompt" or why == "purchase_failed" then
						a.running = false
						cfg.auroraAutoEnabled = false
						setToggleProgrammatic("auroraAutoEnabled", false)
						break
					end
					task.wait(0.8)
				end
			end
		end)
	end

	tpState.tpSafeGo = function(x, y, z, label)
		if tpState.busy then
			return false
		end
		local pos = Vector3.new(x, y, z)
		local zin = tpState.auroraZoneAt(pos)
		if zin.locked then
			setTpStatus("antizone", "You don't have the " .. tostring(zin.name) .. " zone unlocked yet.")
			hudSetMessage("antizone", "You don't have the " .. tostring(zin.name) .. " zone unlocked yet", "bad", 4.5)
			notify("antizone", "You don't have the " .. tostring(zin.name) .. " zone unlocked yet. Teleport blocked.", "triangle-alert", 5, false)
			return false
		end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (char and hum and hum.Health > 0) then
			setTpStatus("No character", "Wait for your character to respawn.")
			return false
		end
		tpState.busy = true
		local w = Workspace:FindFirstChild("world")
		local excl = { char }
		local it = w and w:FindFirstChild("interactables")
		if it then excl[#excl + 1] = it end
		local npcs = w and w:FindFirstChild("npcs")
		if npcs then excl[#excl + 1] = npcs end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = excl
		local function castDown(xx, yy, zz, dist, up)
			local ok, res = pcall(function()
				return Workspace:Raycast(Vector3.new(xx, yy + (up or 6), zz), Vector3.new(0, -(dist or 120), 0), params)
			end)
			if ok and res and res.Position and res.Material ~= Enum.Material.Water then
				return res.Position
			end
			return nil
		end
		local ground = castDown(pos.X, pos.Y, pos.Z, 120, 6)
		if not ground then
			local offs = { 8, 16, 24, 36, 48, 64, 80, 100 }
			for _, r in ipairs(offs) do
				for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 }, { 1, 1 }, { -1, -1 }, { 1, -1 }, { -1, 1 } }) do
					ground = castDown(pos.X + d[1] * r, pos.Y, pos.Z + d[2] * r, 140, 10)
					if ground then break end
				end
				if ground then break end
			end
		end
		if not ground then
			ground = pos
		end
		local dest = ground + Vector3.new(0, 3.2, 0)
		local look = pos + Vector3.new(0, 1.5, 0)
		local okP, errP = pcall(function()
			char:PivotTo(CFrame.lookAt(dest + Vector3.new(1.5, 0, 1.5), look))
		end)
		local cam = Workspace.CurrentCamera
		if cam then
			pcall(function()
				cam.CFrame = CFrame.lookAt(dest + Vector3.new(0, 3, 0), look)
			end)
		end
		task.wait(0.7)
		tpState.busy = false
		if not okP then
			setTpStatus("Teleport failed", tostring(errP))
			return false
		end
		local msg = tostring(label) .. " (" .. tostring(zin.name) .. ")"
		setTpStatus("Teleported", msg)
		hudSetMessage("Teleported", msg, "good", 3.5)
		notify("Teleport", "Teleported to " .. msg, "map-pin", 4, false)
		return true
	end

	tpState.tpLocationGo = function()
		local target = cfg.tpLocTarget
		for _, e in ipairs(tpState.locationData) do
			if e.name == target then
				return tpState.tpSafeGo(e.x, e.y, e.z, e.name)
			end
		end
		setTpStatus("Location not found", tostring(target))
		return false
	end

	tpState.tpNpcGo = function()
		local target = cfg.tpNpcTarget
		for _, e in ipairs(tpState.npcData) do
			if e.label == target then
				return tpState.tpSafeGo(e.x, e.y, e.z, e.label)
			end
		end
		setTpStatus("NPC not found", tostring(target))
		return false
	end
end





do
	local function getAtlantisQuest()
		return pdataCache.aq
	end

	local function readFlag(aq, name)
		if not aq then
			return nil
		end
		local c = aq:FindFirstChild(name)
		if c and c:IsA("ValueBase") then
			return c.Value == true
		end
		return nil
	end

	local function getFsActives()
		local world = Workspace:FindFirstChild("world")
		local map = world and world:FindFirstChild("map")
		local fs = map and map:FindFirstChild("Forsaken Shores")
		local actives = fs and fs:FindFirstChild("Actives")
		if not actives and map then
			for _, c in ipairs(map:GetChildren()) do
				local a = c:FindFirstChild("Actives")
				if a and a:FindFirstChild("Levers") then
					actives = a
					break
				end
			end
		end
		return actives
	end

	local function leverPrompt(lever)
		local p = lever:FindFirstChild("ProximityPrompt")
		if p and p:IsA("ProximityPrompt") then
			return p
		end
		for _, d in ipairs(lever:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				return d
			end
		end
		return nil
	end

	local function leverCenter(lever)
		local sum, n = Vector3.new(0, 0, 0), 0
		for _, d in ipairs(lever:GetDescendants()) do
			if d:IsA("BasePart") then
				sum += d.Position
				n += 1
			end
		end
		if n == 0 then
			return nil
		end
		return sum / n
	end

	refreshLeverTargets = function(force)
		local now = os.clock()
		if not force and now < (leverEspState.refreshAt or 0) then
			return leverEspState.list, leverEspState.actives
		end
		leverEspState.refreshAt = now + 1.5
		local actives = getFsActives()
		local leversFolder = actives and actives:FindFirstChild("Levers")
		local aq = getAtlantisQuest()
		local list = {}
		local completed, total = 0, 0
		if leversFolder then
			for _, c in ipairs(leversFolder:GetChildren()) do
				if c:IsA("Model") or c:IsA("Folder") or c:IsA("BasePart") then
					local prompt = nil
					if not c:IsA("BasePart") then
						prompt = leverPrompt(c)
					end
					local center = c:IsA("BasePart") and c.Position or leverCenter(c)
					if center and (prompt or c:IsA("BasePart")) then
						total += 1
						local idx = tonumber(c.Name) or total
						local doneFlag = readFlag(aq, "Lever " .. tostring(idx))
						local activatedAttr = c:GetAttribute("Activated") == true
						local done = doneFlag == true or (doneFlag == nil and activatedAttr)
						if done then
							completed += 1
						end
						list[#list + 1] = {
							model = c,
							prompt = prompt,
							center = center,
							index = idx,
							name = c.Name,
							done = done,
						}
					end
				end
			end
		end
		table.sort(list, function(a, b)
			if a.index ~= b.index then
				return a.index < b.index
			end
			return tostring(a.model.Name) < tostring(b.model.Name)
		end)
		leverEspState.list = list
		leverEspState.actives = actives
		leverState.completed = completed
		leverState.total = total
		return list, actives
	end

	local function findTntModel(actives)
		local function firstPrompt(model)
			local p = model:FindFirstChild("ProximityPrompt")
			if p and p:IsA("ProximityPrompt") then
				return p
			end
			for _, x in ipairs(model:GetDescendants()) do
				if x:IsA("ProximityPrompt") then
					return x
				end
			end
			return nil
		end
		if actives then
			for _, d in ipairs(actives:GetDescendants()) do
				if d:IsA("Model") and d.Name == "TNT" then
					local p = firstPrompt(d)
					if p then
						return d, p
					end
				end
			end
			local fs = actives.Parent
			if fs then
				for _, d in ipairs(fs:GetDescendants()) do
					if d:IsA("Model") and d.Name == "TNT" then
						local p = firstPrompt(d)
						if p and (tostring(p.ActionText):lower():find("grab") or tostring(p.ObjectText):lower():find("tnt")) then
							return d, p
						end
					end
				end
			end
		end
		return nil, nil
	end

	local function pivotNear(char, pos, up, side)
		local offsets = {
			Vector3.new(0, up, side),
			Vector3.new(0, up, -side),
			Vector3.new(side, up, 0),
			Vector3.new(-side, up, 0),
			Vector3.new(side * 0.8, up, side * 0.8),
		}
		for _, off in ipairs(offsets) do
			if not (running and leverState.running) or not char.Parent then
				return false
			end
			local okP = pcall(function()
				char:PivotTo(CFrame.new(pos + off))
			end)
			if okP then
				task.wait(0.3)
				local hrpNow = char:FindFirstChild("HumanoidRootPart")
				if hrpNow and (hrpNow.Position - pos).Magnitude <= 11 then
					return true
				end
			end
		end
		return false
	end

	local function setLeverStatus(status, detail, tone)
		leverState.status = status
		leverState.detail = detail or ""
		leverState.tone = tone or "normal"
	end

	local function restoreSavedCF()
		if leverState.moved and leverState.savedCF then
			local char = LocalPlayer.Character
			if char and char.Parent then
				pcall(function()
					char:PivotTo(leverState.savedCF)
				end)
			end
		end
		leverState.moved = false
	end

	local function finishLeverAuto(status, detail, tone)
		leverState.running = false
		cfg.leverAutoEnabled = false
		setToggleProgrammatic("leverAutoEnabled", false)
		setLeverStatus(status, detail, tone)
		hudSetMessage(status, detail, tone == "bad" and "warn" or tone, 4.5)
		notify("Forsaken Shores", status .. " - " .. detail, tone == "good" and "zap" or "triangle-alert", 5, false)
		refreshLeverTargets(true)
	end

	local function leverLoop()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not (char and hum and hum.Health > 0 and hrp) then
			finishLeverAuto("No character", "Wait for your character to respawn", "warn")
			return
		end
		local list, actives = refreshLeverTargets(true)
		if not actives or not actives:FindFirstChild("Levers") then
			finishLeverAuto("Forsaken Shores not found", "The lever room is not loaded right now", "warn")
			return
		end
		local aq = getAtlantisQuest()
		local total = #list
		local missing = {}
		for _, lv in ipairs(list) do
			if not lv.done then
				missing[#missing + 1] = lv
			end
		end
		leverState.total = total
		leverState.completed = total - #missing
		local tnt, tntPrompt = findTntModel(actives)
		local grabbed = readFlag(aq, "TNT Grabbed") == true
		if #missing == 0 then
			if grabbed or (not tnt and not actives:FindFirstChild("DoorPart")) then
				finishLeverAuto("Already complete", "All levers are pulled and the TNT is collected", "good")
				return
			end
		end
		leverState.savedCF = hrp.CFrame
		leverState.moved = false
		setLeverStatus("Pulling levers", string.format("%d/%d done", leverState.completed, total))
		for _, lv in ipairs(missing) do
			if not (running and leverState.running) then
				break
			end
			if lv.prompt and lv.model.Parent then
				aq = getAtlantisQuest()
				local already = readFlag(aq, "Lever " .. tostring(lv.index)) == true
				if already then
					lv.done = true
					leverState.completed = math.min(total, leverState.completed + 1)
				else
					setLeverStatus("Pulling lever " .. tostring(lv.index), string.format("%d/%d done", leverState.completed, total))
					local reached = pivotNear(char, lv.center, 4.5, 5.5)
					if reached then
						leverState.moved = true
						task.wait(0.2)
						pcall(fireproximityprompt, lv.prompt)
						local firedAt = os.clock()
						local changed = false
						while running and leverState.running and os.clock() - firedAt < 1.8 do
							aq = getAtlantisQuest()
							if readFlag(aq, "Lever " .. tostring(lv.index)) == true or lv.model:GetAttribute("Activated") == true then
								changed = true
								break
							end
							if not actives:FindFirstChild("DoorPart") then
								changed = true
								break
							end
							task.wait(0.08)
						end
						if not changed and running and leverState.running and lv.prompt.Parent then
							pcall(fireproximityprompt, lv.prompt)
							task.wait(0.5)
							aq = getAtlantisQuest()
							changed = readFlag(aq, "Lever " .. tostring(lv.index)) == true or lv.model:GetAttribute("Activated") == true
						end
						if changed then
							lv.done = true
							leverState.completed = math.min(total, leverState.completed + 1)
							log("Lever " .. tostring(lv.index) .. " pulled")
						else
							log("Lever " .. tostring(lv.index) .. " did not confirm")
						end
					end
				end
			end
			task.wait(0.25)
		end
		if running and leverState.running then
			setLeverStatus("Checking vault", "Waiting for the TNT")
			actives = getFsActives() or actives
			local waitStart = os.clock()
			while running and leverState.running and os.clock() - waitStart < 3.0 do
				actives = getFsActives() or actives
				tnt, tntPrompt = findTntModel(actives)
				if tnt or (actives and not actives:FindFirstChild("DoorPart")) then
					break
				end
				task.wait(0.15)
			end
			aq = getAtlantisQuest()
			grabbed = readFlag(aq, "TNT Grabbed") == true
			if not tnt then
				task.wait(0.6)
				tnt, tntPrompt = findTntModel(actives)
			end
			if tnt and tntPrompt and not grabbed then
				setLeverStatus("Grabbing TNT", "Opening the vault reward")
				local tntPos = tnt:GetPivot().Position
				if pivotNear(char, tntPos, 4.0, 5.0) then
					leverState.moved = true
					task.wait(0.2)
					pcall(fireproximityprompt, tntPrompt)
					local firedAt = os.clock()
					while running and leverState.running and os.clock() - firedAt < 2.0 do
						aq = getAtlantisQuest()
						if readFlag(aq, "TNT Grabbed") == true or not tnt:FindFirstChild("ProximityPrompt") then
							grabbed = true
							break
						end
						task.wait(0.08)
					end
					if not grabbed and tntPrompt.Parent then
						pcall(fireproximityprompt, tntPrompt)
						task.wait(0.4)
						aq = getAtlantisQuest()
						grabbed = readFlag(aq, "TNT Grabbed") == true
					end
				end
			end
		end
		restoreSavedCF()
		if not leverState.running then
			return
		end
		refreshLeverTargets(true)
		local doneCount = leverState.completed
		local totalCount = leverState.total
		if doneCount >= totalCount and grabbed then
			finishLeverAuto("TNT collected", "All levers pulled and the TNT is in your inventory", "good")
		elseif doneCount >= totalCount then
			finishLeverAuto("Levers complete", "All levers pulled - TNT was not grabbed, try again near the vault", "warn")
		else
			finishLeverAuto("Levers incomplete", string.format("%d/%d levers pulled", doneCount, totalCount), "warn")
		end
	end

	startLeverAuto = function()
		if not running or leverState.running then
			return
		end
		if type(fireproximityprompt) ~= "function" then
			notify("Lever automation unavailable", "This executor cannot trigger proximity prompts.", "triangle-alert", 5, false)
			cfg.leverAutoEnabled = false
			setToggleProgrammatic("leverAutoEnabled", false)
			return
		end
		local _, actives = refreshLeverTargets(true)
		if not actives or not actives:FindFirstChild("Levers") then
			notify("Forsaken Shores not found", "The lever room is not loaded right now.", "triangle-alert", 4, false)
			cfg.leverAutoEnabled = false
			setToggleProgrammatic("leverAutoEnabled", false)
			return
		end
		leverState.running = true
		cfg.leverAutoEnabled = true
		setToggleProgrammatic("leverAutoEnabled", true)
		leverState.moved = false
		leverState.savedCF = nil
		setLeverStatus("Starting...", "Checking levers")
		task.spawn(leverLoop)
	end

	stopLeverAuto = function()
		local was = leverState.running
		leverState.running = false
		cfg.leverAutoEnabled = false
		setToggleProgrammatic("leverAutoEnabled", false)
		if was then
			restoreSavedCF()
			setLeverStatus("Stopped", "Lever automation is off")
			notify("Lever automation stopped", "No more levers will be pulled.", "circle-pause", 3, false)
		end
	end

	task.spawn(function()
		local warned = false
		while running do
			local ok, err = pcall(function()
				refreshLeverTargets(false)
				if leverStatusPara then
					local text = string.format("%s  |  Levers %d/%d", tostring(leverState.status), leverState.completed or 0, leverState.total or 0)
					if leverState.detail and leverState.detail ~= "" then
						text ..= "  -  " .. leverState.detail
					end
					leverStatusPara:SetDesc(text)
				end
			end)
			if not ok and not warned then
				warned = true
				log("[levers] status error:", err)
			end
			task.wait(0.4)
		end
	end)
end





do
	local COLORS_ORDER = { "Blue", "Green", "Yellow", "Red" }
	local BUTTON_NAMES = { "MoosewoodButton", "RoslitButton", "ForsakenButton", "SnowcapButton", "AncientIslesButton" }
	local BUTTON_COORDS = {
		MoosewoodButton = Vector3.new(400, 137, 265),
		RoslitButton = Vector3.new(-1715, 150, 732),
		ForsakenButton = Vector3.new(-2566, 182, 1353),
		SnowcapButton = Vector3.new(2930, 282, 2594),
		AncientIslesButton = Vector3.new(5507, 149, -315),
	}
	local RED_PRICE = 250000
	local ROD_PRICE = 800000

	local netFolder = nil
	local function getNet(name)
		if not netFolder then
			local pk = ReplicatedStorage:FindFirstChild("packages")
			netFolder = pk and pk:FindFirstChild("Net")
		end
		return netFolder and netFolder:FindFirstChild(name) or nil
	end

	local dcMod = nil
	local dcTried = false
	local dcNextTry = 0
	local function getDataController()
		if dcMod then
			return dcMod
		end
		local now = os.clock()
		if dcTried and now < dcNextTry then
			return nil
		end
		dcTried = true
		dcNextTry = now + 3
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.client.legacyControllers.DataController)
		end)
		if ok and type(mod) == "table" then
			dcMod = mod
		end
		return dcMod
	end

	local function countItem(name)
		local dc = getDataController()
		if dc and type(dc.CountItem) == "function" then
			local ok, n = pcall(function()
				return dc.CountItem(name, nil, 10)
			end)
			if ok and type(n) == "number" then
				return n
			end
		end
		return 0
	end

	local function getLocalData()
		local ok, lpd = pcall(function()
			return require(ReplicatedStorage.client.modules.legacyLocalPlayerData)
		end)
		if ok and type(lpd) == "table" and type(lpd.fetch) == "function" then
			local ok2, data = pcall(function()
				return lpd.fetch()
			end)
			if ok2 then
				return data
			end
		end
		return nil
	end

	local function getCoins()
		local data = getLocalData()
		if data then
			local ok, stats = pcall(function()
				return data:FindFirstChild("Stats")
			end)
			if ok and stats then
				local c = stats:FindFirstChild("coins")
				if c and c:IsA("ValueBase") then
					return tonumber(c.Value)
				end
			end
		end
		return nil
	end

	local function readPuzzleFinished()
		local data = getLocalData()
		if data then
			local ok, cache = pcall(function()
				return data:FindFirstChild("Cache")
			end)
			local flag = ok and cache and cache:FindFirstChild("NorthFinalPuzzleFinished")
			if flag and flag:IsA("ValueBase") then
				return flag.Value == true
			end
		end
		return false
	end

	local function hasTool(toolName)
		local char = LocalPlayer.Character
		if char then
			for _, c in ipairs(char:GetChildren()) do
				if c:IsA("Tool") and c.Name == toolName then
					return true, c
				end
			end
		end
		local bp = LocalPlayer:FindFirstChild("Backpack")
		if bp then
			for _, c in ipairs(bp:GetChildren()) do
				if c:IsA("Tool") and c.Name == toolName then
					return true, c
				end
			end
		end
		return false, nil
	end

	local sharedHelperMod = nil
	local sharedHelperTried = false

	local function getSharedDataHelper()
		if sharedHelperMod then
			return sharedHelperMod
		end
		if sharedHelperTried then
			return nil
		end
		sharedHelperTried = true
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.shared.modules.SharedDataHelper)
		end)
		if ok and type(mod) == "table" then
			sharedHelperMod = mod
		end
		return sharedHelperMod
	end

	
	
	local function ownsRodInData(rodName)
		local sdh = getSharedDataHelper()
		if sdh and type(sdh.indexNewFormat) == "function" then
			local ok, res = pcall(function()
				return sdh.indexNewFormat(LocalPlayer, { "Rods", rodName })
			end)
			if ok and res ~= nil and res ~= false then
				return true
			end
		end
		local okL, lpd = pcall(function()
			return require(ReplicatedStorage.client.modules.legacyLocalPlayerData)
		end)
		if okL and type(lpd) == "table" then
			local data = lpd.data
			local newFormat = type(data) == "table" and data.NewFormat
			local rods = type(newFormat) == "table" and newFormat.Rods
			if type(rods) == "table" and rods[rodName] ~= nil and rods[rodName] ~= false then
				return true
			end
		end
		return false
	end

	local function ownsHeavenRod()
		if hasTool("Heaven's Rod") then
			return true
		end
		return ownsRodInData("Heaven's Rod")
	end

	local function getChar()
		local char = LocalPlayer.Character
		if not char then
			return nil
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hum or hum.Health <= 0 or not hrp then
			return nil
		end
		return char, hum, hrp
	end

	local function teleportTo(pos, offset)
		local char = getChar()
		if not char then
			return false
		end
		local ok = pcall(function()
			char:PivotTo(CFrame.new(pos + (offset or Vector3.new(0, 3, 0))))
		end)
		return ok
	end

	local function sleep(sec)
		local t = os.clock() + (sec or 0.2)
		while running and heaven.running and os.clock() < t do
			task.wait(0.05)
		end
		return running and heaven.running
	end

	local function setHeavenStatus(status, detail, tone)
		local changed = heaven.status ~= status or heaven.detail ~= (detail or "")
		heaven.status = status
		heaven.detail = detail or ""
		heaven.tone = tone or "normal"
		if changed then
			log("[heaven]", status, detail and detail ~= "" and ("- " .. detail) or "")
		end
	end

	local function getVim()
		local ok, vim = pcall(function()
			return game:GetService("VirtualInputManager")
		end)
		if ok and vim then
			return vim
		end
		return nil
	end

	local function clickAt(ax, ay)
		local vim = getVim()
		if not vim then
			return false
		end
		pcall(function()
			vim:SendMouseMoveEvent(ax, ay, game)
			task.wait(0.04)
			vim:SendMouseButtonEvent(ax, ay, 0, true, game, 1)
			task.wait(0.08)
			vim:SendMouseButtonEvent(ax, ay, 0, false, game, 1)
		end)
		return true
	end

	local function pressE()
		local vim = getVim()
		if not vim then
			return
		end
		pcall(function()
			vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
			task.wait(0.06)
			vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
		end)
	end

	
	local function holdE(seconds)
		local vim = getVim()
		if not vim then
			return
		end
		pcall(function()
			vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
		end)
		local t = os.clock() + (seconds or 1.5)
		while os.clock() < t do
			task.wait(0.05)
		end
		pcall(function()
			vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
		end)
	end

	
	
	

	local ercMod = nil
	local ercTried = false
	local ercNextTry = 0

	local function getResourceController()
		if ercMod then
			return ercMod
		end
		local now = os.clock()
		if ercTried and now < ercNextTry then
			return nil
		end
		ercTried = true
		ercNextTry = now + 3
		local ok, mod = pcall(function()
			return require(ReplicatedStorage.client.legacyControllers.EnvironmentResourceController)
		end)
		if ok and type(mod) == "table" then
			ercMod = mod
		end
		return ercMod
	end

	
	local function getOxygen()
		local mod = getResourceController()
		if mod and type(mod.GetResource) == "function" then
			local ok, res = pcall(function()
				return mod:GetResource("OxygenPeaks")
			end)
			if ok and type(res) == "table" then
				return tonumber(res.Value), tonumber(res.Max) or 100
			end
		end
		return nil, nil
	end

	local function findNearestStation(pos)
		local world = Workspace:FindFirstChild("world")
		local inter = world and world:FindFirstChild("interactables")
		if not inter then
			return nil
		end
		local best, bestD = nil, math.huge
		for _, c in ipairs(inter:GetChildren()) do
			if c.Name == "Refill Station" then
				local ok, p = pcall(function()
					return c:GetPivot().Position
				end)
				if ok and p then
					local d = (p - pos).Magnitude
					if d < bestD then
						bestD = d
						best = c
					end
				end
			end
		end
		return best
	end

	local function refillOxygen()
		local _, _, hrp = getChar()
		local basePos = hrp and hrp.Position or Vector3.new(0, 0, 0)
		local station = findNearestStation(basePos)
		if not station then
			return false
		end
		local okP, sp = pcall(function()
			return station:GetPivot().Position
		end)
		if not okP or not sp then
			return false
		end
		local prompt = station:FindFirstChildWhichIsA("ProximityPrompt", true)
		if not prompt then
			return false
		end
		teleportTo(sp, Vector3.new(0, 3, 3))
		task.wait(0.9)
		pcall(fireproximityprompt, prompt)
		task.wait(1.0)
		local ox = getOxygen()
		if ox and ox < 80 then
			pressE()
			task.wait(0.8)
			pcall(fireproximityprompt, prompt)
			task.wait(0.8)
		end
		ox = getOxygen()
		return ox ~= nil and ox >= 60
	end

	
	local function ensureOxygen(threshold)
		threshold = threshold or 35
		local ox = getOxygen()
		if ox == nil then
			return true
		end
		if ox >= threshold then
			return true
		end
		setHeavenStatus("Refilling oxygen", string.format("Oxygen %.0f%% - visiting a Refill Station", ox))
		refillOxygen()
		local ox2 = getOxygen()
		return ox2 == nil or ox2 >= threshold
	end

	
	
	local function leaveSafeOxygen()
		local _, _, hrp = getChar()
		if not hrp or hrp.Position.Y < 0 then
			return
		end
		local ox = getOxygen()
		if ox == nil or ox >= 65 then
			return
		end
		ensureOxygen(65)
	end

	local function confirmPurchase(timeout)
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		if not pg then
			return false
		end
		local t = os.clock() + (timeout or 2.5)
		while running and heaven.running and os.clock() < t do
			local over = pg:FindFirstChild("over")
			local promptUi = over and over:FindFirstChild("prompt")
			if promptUi then
				local confirm = promptUi:FindFirstChild("confirm")
				if confirm then
					local ok = pcall(function()
						firesignal(confirm.Activated)
					end)
					if not ok then
						local okPos, ap = pcall(function()
							return confirm.AbsolutePosition
						end)
						if okPos and ap then
							local sz = confirm.AbsoluteSize
							clickAt(ap.X + sz.X / 2, ap.Y + sz.Y / 2)
						end
					end
					return true
				end
			end
			task.wait(0.1)
		end
		return false
	end

	local function buyWithPrompt(prompt, timeout)
		if not prompt or not prompt.Parent then
			return false
		end
		local ok = pcall(fireproximityprompt, prompt)
		if not ok then
			return false
		end
		return confirmPurchase(timeout)
	end

	local function getNorthMap()
		local world = Workspace:FindFirstChild("world")
		local map = world and world:FindFirstChild("map")
		return map and map:FindFirstChild("Northern Summit")
	end

	local function findItemSpawn(itemName)
		local north = getNorthMap()
		if not north then
			return nil, nil
		end
		for _, d in ipairs(north:GetDescendants()) do
			if d:IsA("Model") and d:GetAttribute("ItemName") == itemName then
				local root = d:FindFirstChild("Root")
				local prompt = root and root:FindFirstChild("Prompt")
				if prompt and prompt:IsA("ProximityPrompt") then
					return d, prompt
				end
			end
		end
		return nil, nil
	end

	local function getShardState()
		local rf = getNet("RF/NorthFinalPuzzleService/RequestState")
		if not rf then
			return nil
		end
		local ok, state = pcall(function()
			return rf:InvokeServer()
		end)
		if ok and type(state) == "table" then
			local out = {}
			for k, v in pairs(state) do
				out[tostring(k)] = v == true
			end
			return out
		end
		return nil
	end

	local function getButtonState(name)
		local rf = getNet("RF/PuzzleButtonService/RequestState")
		if not rf then
			return nil
		end
		local ok, res = pcall(function()
			return rf:InvokeServer(name)
		end)
		if ok then
			return res == true
		end
		return nil
	end

	local function getButtonParts(name)
		local north = getNorthMap()
		local puzzles = north and north:FindFirstChild("Puzzles")
		local hard = puzzles and puzzles:FindFirstChild("HardPuzzle")
		local buttons = hard and hard:FindFirstChild("Buttons")
		local btn = buttons and buttons:FindFirstChild(name)
		if not btn then
			return nil, nil, nil
		end
		local button = btn:FindFirstChild("Button")
		local prompt = button and button:FindFirstChild("Prompt")
		if prompt and prompt:IsA("ProximityPrompt") then
			return btn, prompt, button
		end
		return btn, nil, button
	end

	
	
	

	local function ensurePickaxe()
		local owned = hasTool("Pickaxe")
		if owned then
			return true
		end
		
		teleportTo(Vector3.new(19783, 418, 5395))
		sleep(0.8)
		local world, inter, disp, prompt
		local waitStart = os.clock()
		while running and heaven.running and os.clock() - waitStart < 7 do
			world = Workspace:FindFirstChild("world")
			inter = world and world:FindFirstChild("interactables")
			disp = inter and inter:FindFirstChild("Pickaxe")
			prompt = disp and disp:FindFirstChildWhichIsA("ProximityPrompt", true)
			if prompt then
				break
			end
			sleep(0.3)
		end
		if not (running and heaven.running) then
			return false, "Stopped"
		end
		if not prompt then
			return false, "Pickaxe shop not found"
		end
		local pos = Vector3.new(19783, 415, 5392)
		if disp then
			local okP, piv = pcall(function()
				return disp:GetPivot().Position
			end)
			if okP and piv then
				pos = piv
			end
		end
		setHeavenStatus("Blue Crystal", "Buying a Pickaxe (5,000 C$)")
		teleportTo(pos, Vector3.new(0, 3, 4))
		sleep(1.0)
		if not buyWithPrompt(prompt) then
			return false, "Pickaxe purchase failed"
		end
		sleep(0.8)
		local tEnd = os.clock() + 4
		while running and heaven.running and os.clock() < tEnd do
			if hasTool("Pickaxe") then
				return true
			end
			sleep(0.25)
		end
		if hasTool("Pickaxe") then
			return true
		end
		return false, "Pickaxe missing after purchase"
	end

	local function acquireBlue()
		setHeavenStatus("Blue Crystal", "Checking the frozen cave")
		ensureOxygen(35)
		local okP, errP = ensurePickaxe()
		if not okP then
			return false, errP or "Pickaxe missing"
		end
		
		teleportTo(Vector3.new(20125, 213, 5450))
		sleep(0.8)
		local north, ice, ore, hitbox
		local waitStart = os.clock()
		while running and heaven.running and os.clock() - waitStart < 8 do
			north = getNorthMap()
			ice = north and north:FindFirstChild("Ice")
			ore = ice and ice:FindFirstChild("Blue Energy Crystal")
			hitbox = nil
			if ore then
				for _, d in ipairs(ore:GetDescendants()) do
					local isHit = false
					for _, tag in ipairs(CollectionService:GetTags(d)) do
						if tag == "OreHitBox" then
							isHit = true
							break
						end
					end
					if isHit then
						hitbox = d
						break
					end
				end
			end
			if ore and hitbox then
				break
			end
			sleep(0.3)
		end
		local spawnModel, spawnPrompt = findItemSpawn("Blue Energy Crystal")
		if ore and hitbox then
			local char, hum = getChar()
			if not char then
				return false, "No character"
			end
			teleportTo(hitbox.Position, Vector3.new(0, 2, 3))
			sleep(0.8)
			local _, pick = hasTool("Pickaxe")
			if pick and hum then
				pcall(function()
					hum:EquipTool(pick)
				end)
			end
			sleep(0.6)
			setHeavenStatus("Blue Crystal", "Mining the ice with the Pickaxe")
			local cam = Workspace.CurrentCamera
			for tick = 1, 70 do
				if not (running and heaven.running) then
					return false, "Stopped"
				end
				if tick % 8 == 0 then
					local ox = getOxygen()
					if ox and ox < 35 then
						refillOxygen()
						if hitbox and hitbox.Parent then
							teleportTo(hitbox.Position, Vector3.new(0, 2, 3))
							sleep(0.6)
							local _, pick2 = hasTool("Pickaxe")
							if pick2 and hum then
								pcall(function()
									hum:EquipTool(pick2)
								end)
							end
							sleep(0.5)
						end
						setHeavenStatus("Blue Crystal", "Mining the ice with the Pickaxe")
					end
				end
				north = getNorthMap()
				ice = north and north:FindFirstChild("Ice")
				ore = ice and ice:FindFirstChild("Blue Energy Crystal")
				if not ore or not ore.Parent then
					break
				end
				if spawnPrompt == nil then
					spawnModel, spawnPrompt = findItemSpawn("Blue Energy Crystal")
				end
				if spawnPrompt and spawnPrompt.Enabled then
					break
				end
				if not hitbox or not hitbox.Parent then
					for _, d in ipairs(ore:GetDescendants()) do
						for _, tag in ipairs(CollectionService:GetTags(d)) do
							if tag == "OreHitBox" then
								hitbox = d
								break
							end
						end
						if hitbox and hitbox.Parent then
							break
						end
					end
				end
				if hitbox and cam then
					pcall(function()
						cam.CFrame = CFrame.lookAt(cam.CFrame.Position, hitbox.Position)
					end)
				end
				local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
				clickAt(vp.X * 0.5, vp.Y * 0.5)
				sleep(0.3)
			end
			setHeavenStatus("Blue Crystal", "Collecting the crystal")
			spawnModel, spawnPrompt = findItemSpawn("Blue Energy Crystal")
			if spawnPrompt and spawnModel then
				local root = spawnModel:FindFirstChild("Root")
				local pos = hitbox and hitbox.Position or Vector3.new(20125, 211, 5449)
				if root and root:IsA("BasePart") then
					pos = root.Position
				end
				teleportTo(pos, Vector3.new(0, 3, 2))
				sleep(0.6)
				pcall(fireproximityprompt, spawnPrompt)
				sleep(0.9)
			end
			if countItem("Blue Energy Crystal") < 1 then
				local rf = getNet("RF/ItemSpawnCollect")
				if not spawnModel then
					spawnModel = findItemSpawn("Blue Energy Crystal")
				end
				if rf and spawnModel then
					pcall(function()
						rf:InvokeServer(spawnModel.Name)
					end)
					sleep(0.8)
				end
			end
		elseif spawnPrompt then
			local root = spawnModel:FindFirstChild("Root")
			local pos = root and root:IsA("BasePart") and root.Position or Vector3.new(20125, 211, 5449)
			teleportTo(pos, Vector3.new(0, 3, 2))
			sleep(0.6)
			pcall(fireproximityprompt, spawnPrompt)
			sleep(0.8)
		end
		if countItem("Blue Energy Crystal") >= 1 then
			return true
		end
		return false, "Blue crystal not collected (mine the ice first)"
	end

	local function findGreenNpc()
		local world = Workspace:FindFirstChild("world")
		local npcs = world and world:FindFirstChild("npcs")
		if not npcs then
			return nil
		end
		for _, c in ipairs(npcs:GetChildren()) do
			if c:GetAttribute("Nav/Tag") == "Green Energy Crystal Guy" then
				return c
			end
		end
		for _, c in ipairs(npcs:GetChildren()) do
			if c.Name == "???" then
				local ok, pv = pcall(function()
					return c:GetPivot().Position
				end)
				if ok and pv and (pv - Vector3.new(19870, 452, 5555)).Magnitude < 40 then
					return c
				end
			end
		end
		return nil
	end

	local function dialogTextFor(npc)
		local head = npc:FindFirstChild("Head")
		local dl = head and head:FindFirstChild("dialogline")
		local title = dl and dl:FindFirstChild("title")
		return title and tostring(title.Text) or ""
	end

	local function dialogOptions()
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local opts = pg and pg:FindFirstChild("options")
		if not opts or not opts.Parent then
			return {}
		end
		local sz = opts:FindFirstChild("safezone")
		if not sz then
			return {}
		end
		local out = {}
		for _, c in ipairs(sz:GetChildren()) do
			if c.Name:match("^%d+option$") and c.Visible then
				local textLbl = c:FindFirstChild("text")
				local btn = c:FindFirstChild("button")
				if btn then
					out[#out + 1] = { name = c.Name, text = textLbl and tostring(textLbl.Text) or "", btn = btn }
				end
			end
		end
		return out
	end

	local function runDialog(npc, deadline)
		local closed = 0
		while running and heaven.running and os.clock() < deadline do
			local list = dialogOptions()
			local text = dialogTextFor(npc)
			if #list > 0 then
				local pick = nil
				for _, o in ipairs(list) do
					local t = o.text:lower()
					if t:find("crystal") or t:find("take") or t:find("yes") or t:find("sure") or t:find("thank") or t:find("right") or t:find("freez") or t:find("please") or t:find("great") then
						pick = o
						break
					end
				end
				if not pick then
					for _, o in ipairs(list) do
						local t = o.text:lower()
						if not (t:find("no") or t:find("leave") or t:find("goodbye") or t == '["..."]' or t:find("bye")) then
							pick = o
							break
						end
					end
				end
				pick = pick or list[1]
				pcall(function()
					firesignal(pick.btn.MouseButton1Click)
				end)
				closed = 0
				sleep(0.7)
			elseif text ~= "" then
				pressE()
				closed = 0
				sleep(0.4)
			else
				local char = LocalPlayer.Character
				local dlink = char and char:FindFirstChild("dialoglink")
				if not dlink then
					closed += 1
					if closed >= 2 then
						break
					end
				end
				sleep(0.4)
			end
		end
	end

	local function acquireGreen()
		setHeavenStatus("Green Crystal", "Talking to the stranger in the cavern")
		
		teleportTo(Vector3.new(19870, 451, 5554))
		sleep(0.8)
		local npc
		local waitStart = os.clock()
		while running and heaven.running and os.clock() - waitStart < 8 do
			npc = findGreenNpc()
			if npc then
				break
			end
			sleep(0.3)
		end
		if not (running and heaven.running) then
			return false, "Stopped"
		end
		if not npc then
			return false, "Green crystal NPC not found"
		end
		local ok, pv = pcall(function()
			return npc:GetPivot().Position
		end)
		if not ok or not pv then
			return false, "NPC position unknown"
		end
		teleportTo(pv, Vector3.new(0, 3, 4))
		sleep(0.9)
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local char = LocalPlayer.Character
		local function isOpen()
			return (pg and pg:FindFirstChild("options")) or (char and char:FindFirstChild("dialoglink"))
		end
		if not isOpen() then
			pressE()
			sleep(1.2)
		end
		if not isOpen() then
			local prompt = npc:FindFirstChild("dialogprompt")
			if prompt and prompt:IsA("ProximityPrompt") then
				pcall(fireproximityprompt, prompt)
				sleep(0.8)
			end
			if not isOpen() then
				pressE()
				sleep(1.0)
			end
		end
		runDialog(npc, os.clock() + 45)
		sleep(0.5)
		if countItem("Green Energy Crystal") >= 1 then
			return true
		end
		return false, "Green crystal not received (dialogue unfinished)"
	end

	local YELLOW_SPAWN_POS = Vector3.new(19500, 337, 5549)
	local AVALANCHE_TOTEM_PRICE = 150000

	local function findTotemTool()
		local bp = LocalPlayer:FindFirstChild("Backpack")
		if bp then
			local t = bp:FindFirstChild("Avalanche Totem")
			if t and t:IsA("Tool") then
				return t
			end
		end
		local char = LocalPlayer.Character
		local t = char and char:FindFirstChild("Avalanche Totem")
		if t and t:IsA("Tool") then
			return t
		end
		return nil
	end

	local function buyAvalancheTotem()
		setHeavenStatus("Yellow Crystal", "Buying an Avalanche Totem (150,000 C$)")
		teleportTo(Vector3.new(19708, 467, 6060))
		sleep(1.0)
		local prompt, disp
		local waitStart = os.clock()
		while running and heaven.running and os.clock() - waitStart < 7 do
			local world = Workspace:FindFirstChild("world")
			local inter = world and world:FindFirstChild("interactables")
			disp = inter and inter:FindFirstChild("Avalanche Totem")
			prompt = disp and disp:FindFirstChildWhichIsA("ProximityPrompt", true)
			if prompt then
				break
			end
			sleep(0.3)
		end
		if not prompt then
			return false
		end
		local pos = Vector3.new(19708, 465, 6057)
		if disp then
			local okP, piv = pcall(function()
				return disp:GetPivot().Position
			end)
			if okP and piv then
				pos = piv
			end
		end
		teleportTo(pos, Vector3.new(0, 3, 4))
		sleep(0.9)
		buyWithPrompt(prompt, 3.0)
		sleep(0.8)
		return findTotemTool() ~= nil
	end

	local function useAvalancheTotem()
		local totem = findTotemTool()
		if not totem then
			return false
		end
		local _, hum = getChar()
		if not hum then
			return false
		end
		pcall(function()
			hum:EquipTool(totem)
		end)
		sleep(0.8)
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		clickAt(vp.X / 2, vp.Y / 2)
		local waitStart = os.clock()
		while running and heaven.running and os.clock() - waitStart < 5 do
			if Workspace:GetAttribute("Avalanche") then
				return true
			end
			task.wait(0.25)
		end
		return Workspace:GetAttribute("Avalanche") == true
	end

	local function acquireYellow()
		setHeavenStatus("Yellow Crystal", "Heading to the crystal ledge")
		teleportTo(YELLOW_SPAWN_POS)
		sleep(0.8)
		local spawnModel, spawnPrompt
		local waitStart = os.clock()
		while running and heaven.running and os.clock() - waitStart < 10 do
			spawnModel, spawnPrompt = findItemSpawn("Yellow Energy Crystal")
			if spawnModel then
				break
			end
			sleep(0.3)
		end
		if not spawnModel then
			return false, "Yellow crystal spawn not found"
		end
		if not Workspace:GetAttribute("Avalanche") then
			if not findTotemTool() and cfg.heavenAutoBuy then
				local coins = getCoins()
				if coins == nil or coins >= AVALANCHE_TOTEM_PRICE then
					buyAvalancheTotem()
				end
			end
			if findTotemTool() then
				setHeavenStatus("Yellow Crystal", "Using an Avalanche Totem")
				useAvalancheTotem()
			end
		end
		if not Workspace:GetAttribute("Avalanche") then
			setHeavenStatus("Yellow Crystal", "Waiting for an Avalanche")
			local started = os.clock()
			while running and heaven.running and not Workspace:GetAttribute("Avalanche") and os.clock() - started < 180 do
				task.wait(0.5)
			end
		end
		if not (running and heaven.running) then
			return false, "Stopped"
		end
		if not Workspace:GetAttribute("Avalanche") then
			return false, "No Avalanche started (not enough C$ for an Avalanche Totem?)"
		end
		setHeavenStatus("Yellow Crystal", "Avalanche! Collecting the crystal")
		
		spawnModel, spawnPrompt = findItemSpawn("Yellow Energy Crystal")
		if not spawnModel then
			return false, "Yellow crystal spawn missing during the Avalanche"
		end
		local root = spawnModel:FindFirstChild("Root")
		local pos = root and root:IsA("BasePart") and root.Position or Vector3.new(19500, 333, 5549)
		teleportTo(pos, Vector3.new(0, 3, 2))
		local t0 = os.clock()
		while running and heaven.running and os.clock() - t0 < 6 do
			if spawnPrompt and spawnPrompt.Enabled then
				break
			end
			task.wait(0.2)
		end
		if spawnPrompt and spawnPrompt.Enabled then
			pcall(fireproximityprompt, spawnPrompt)
		end
		sleep(0.8)
		if countItem("Yellow Energy Crystal") < 1 then
			local rf = getNet("RF/ItemSpawnCollect")
			if rf and spawnModel then
				pcall(function()
					rf:InvokeServer(spawnModel.Name)
				end)
				sleep(0.8)
			end
		end
		if countItem("Yellow Energy Crystal") >= 1 then
			return true
		end
		return false, "Yellow crystal not collected (Avalanche ended?)"
	end

	local BUTTON_OFFSETS = {
		Vector3.new(0, 1.6, 2.0),
		Vector3.new(2.0, 1.6, 0),
		Vector3.new(-2.0, 1.6, 0),
		Vector3.new(0, 1.6, -2.0),
		Vector3.new(1.6, 1.6, 1.6),
		Vector3.new(-1.6, 1.6, 1.6),
		Vector3.new(1.6, 1.6, -1.6),
		Vector3.new(-1.6, 1.6, -1.6),
	}

	local function arriveAtButton(name)
		
		
		
		local pos = BUTTON_COORDS[name] or Vector3.new(0, 0, 0)
		local _, _, button0 = getButtonParts(name)
		if button0 and button0:IsA("BasePart") then
			pos = button0.Position
		end
		teleportTo(pos, Vector3.new(0, 3, 3))
		sleep(0.6)
		local waitStart = os.clock()
		local stepped = false
		while running and heaven.running and os.clock() - waitStart < 8 do
			local _, prompt, button = getButtonParts(name)
			if button and button:IsA("BasePart") then
				local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				local d = hrp and (hrp.Position - button.Position).Magnitude or 999
				if d > 3.2 and not stepped then
					stepped = true
					for _, off in ipairs(BUTTON_OFFSETS) do
						if not (running and heaven.running) then
							return nil, nil
						end
						teleportTo(button.Position, off)
						sleep(0.75)
						hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
						if hrp and (hrp.Position - button.Position).Magnitude <= 3.2 then
							break
						end
					end
				end
				if prompt and prompt.Parent and prompt.Enabled then
					hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
					d = hrp and (hrp.Position - button.Position).Magnitude or 999
					if d <= 3.4 then
						return prompt, button
					end
				end
			end
			sleep(0.25)
		end
		local _, prompt2, button2 = getButtonParts(name)
		return prompt2, button2
	end

	local function acquireRed()
		for _, name in ipairs(BUTTON_NAMES) do
			if not (running and heaven.running) then
				return false, "Stopped"
			end
			if getButtonState(name) ~= true then
				setHeavenStatus("Red Crystal", "Pressing the " .. name:gsub("Button$", "") .. " button")
				local prompt, button = arriveAtButton(name)
				if not prompt then
					return false, "The " .. name .. " did not appear (streaming?)"
				end
				local pressed = false
				for attempt = 1, 4 do
					if not (running and heaven.running) then
						return false, "Stopped"
					end
					if getButtonState(name) == true then
						pressed = true
						break
					end
					local _, p2, b2 = getButtonParts(name)
					if p2 and p2.Parent then
						prompt = p2
					end
					if b2 and b2:IsA("BasePart") then
						button = b2
					end
					
					if button and button:IsA("BasePart") then
						local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
						if hrp and (hrp.Position - button.Position).Magnitude > 3.3 then
							for _, off in ipairs(BUTTON_OFFSETS) do
								teleportTo(button.Position, off)
								sleep(0.7)
								hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
								if hrp and (hrp.Position - button.Position).Magnitude <= 3.2 then
									break
								end
							end
						end
					end
					if prompt and prompt.Parent then
						pcall(fireproximityprompt, prompt)
					end
					sleep(0.7)
					if getButtonState(name) == true then
						pressed = true
						break
					end
					
					local vim = getVim()
					if vim then
						pcall(function()
							vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
						end)
						sleep(1.4)
						pcall(function()
							vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
						end)
						sleep(0.7)
					end
					if getButtonState(name) == true then
						pressed = true
						break
					end
					sleep(0.3)
				end
				if not pressed then
					return false, "Could not press the " .. name
				end
				sleep(0.3)
			end
		end
		if not cfg.heavenAutoBuy then
			return false, "Red crystal needs buying (auto-buy is off)"
		end
		ensureOxygen(35)
		local coins = getCoins()
		if coins and coins < RED_PRICE then
			return false, string.format("Need %d C$ for the Red crystal (you have %d)", RED_PRICE, math.floor(coins))
		end
		
		
		
		setHeavenStatus("Red Crystal", "Talking to Hiker #12 at the summit (250,000 C$)")
		teleportTo(Vector3.new(19922, 1143, 5354))
		sleep(1.2)
		local world = Workspace:FindFirstChild("world")
		local npcs = world and world:FindFirstChild("npcs")
		local hiker
		if npcs then
			for _, c in ipairs(npcs:GetChildren()) do
				if c.Name == "Hiker #12" then
					local okp, pv = pcall(function()
						return c:GetPivot().Position
					end)
					if okp and pv and (pv - Vector3.new(19922, 1138, 5357)).Magnitude < 35 then
						hiker = c
						break
					end
				end
			end
		end
		if not hiker then
			return false, "Hiker #12 not found at the summit"
		end
		local okH, hpv = pcall(function()
			return hiker:GetPivot().Position
		end)
		if not okH or not hpv then
			return false, "Hiker #12 position unknown"
		end
		teleportTo(hpv, Vector3.new(0, 3, 3.5))
		sleep(1.0)
		local pg = LocalPlayer:FindFirstChild("PlayerGui")
		local char = LocalPlayer.Character
		local function isDialogOpen()
			return (pg and pg:FindFirstChild("options")) or (char and char:FindFirstChild("dialoglink"))
		end
		if not isDialogOpen() then
			pressE()
			sleep(1.2)
		end
		if not isDialogOpen() then
			local dp = hiker:FindFirstChild("dialogprompt")
			if dp and dp:IsA("ProximityPrompt") then
				pcall(fireproximityprompt, dp)
				sleep(0.8)
			end
			if not isDialogOpen() then
				pressE()
				sleep(1.0)
			end
		end
		if isDialogOpen() then
			local deadline = os.clock() + 40
			local closed = 0
			while running and heaven.running and os.clock() < deadline do
				if countItem("Red Energy Crystal") >= 1 then
					break
				end
				local list = dialogOptions()
				local text = dialogTextFor(hiker)
				if #list > 0 then
					local pick = nil
					local closePick = nil
					local cont = nil
					for _, o in ipairs(list) do
						local t = o.text:lower()
						if (t:find("pay") or t:find("buy") or t:find("purchase") or t:find("250")) and not t:find("steal") and not t:find("run") and not t:find("take") then
							pick = o
							break
						end
						if t:find("goodbye") or t:find("bye") or t:find("talked enough") or t:find("close") then
							closePick = o
						end
						if o.text == '["..."]' or o.text == "..." then
							cont = o
						end
					end
					if pick then
						pcall(function()
							firesignal(pick.btn.MouseButton1Click)
						end)
						sleep(0.8)
					elseif closePick then
						pcall(function()
							firesignal(closePick.btn.MouseButton1Click)
						end)
						sleep(0.6)
					elseif cont then
						pcall(function()
							firesignal(cont.btn.MouseButton1Click)
						end)
						sleep(0.6)
					else
						break
					end
					closed = 0
				elseif text ~= "" then
					pressE()
					sleep(0.4)
					closed = 0
				else
					local dlink = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("dialoglink")
					if not dlink then
						closed += 1
						if closed >= 3 then
							break
						end
					end
					sleep(0.45)
				end
			end
		end
		
		do
			local list = dialogOptions()
			for _, o in ipairs(list) do
				local t = o.text:lower()
				if o.text == '["..."]' or o.text == "..." or t:find("say goodbye") or t:find("talked enough") then
					pcall(function()
						firesignal(o.btn.MouseButton1Click)
					end)
					break
				end
			end
		end
		sleep(0.8)
		if countItem("Red Energy Crystal") >= 1 then
			return true
		end
		
		
		setHeavenStatus("Red Crystal", "Trying the crystal display (250,000 C$)")
		local inter = world and world:FindFirstChild("interactables")
		local disp = inter and inter:FindFirstChild("Red Energy Crystal")
		local prompt
		if disp then
			for _, d in ipairs(disp:GetDescendants()) do
				if d:IsA("ProximityPrompt") then
					prompt = d
					break
				end
			end
		end
		if not prompt then
			for _, d in ipairs(Workspace:GetDescendants()) do
				if d:IsA("ProximityPrompt") and tostring(d.ObjectText):lower():find("red energy crystal") then
					prompt = d
					break
				end
			end
		end
		if not prompt then
			return false, "Red crystal not received (dialog purchase failed)"
		end
		local pos = Vector3.new(19922, 1141, 5351)
		if disp then
			local okP, piv = pcall(function()
				return disp:GetPivot().Position
			end)
			if okP and piv then
				pos = piv
			end
		elseif prompt.Parent and prompt.Parent:IsA("BasePart") then
			pos = prompt.Parent.Position
		end
		teleportTo(pos, Vector3.new(0, 3, 3))
		sleep(1.0)
		if not buyWithPrompt(prompt) then
			return false, "Red crystal purchase failed (needs the 3 other crystals, the 5 buttons and 250,000 C$)"
		end
		sleep(1.0)
		if countItem("Red Energy Crystal") >= 1 then
			return true
		end
		return false, "Red crystal not received"
	end

	local function acquireCrystal(color)
		if color == "Blue" then
			return acquireBlue()
		elseif color == "Green" then
			return acquireGreen()
		elseif color == "Yellow" then
			return acquireYellow()
		elseif color == "Red" then
			return acquireRed()
		end
		return false, "Unknown crystal " .. tostring(color)
	end

	
	
	

	local function placeAllShards()
		ensureOxygen(35)
		teleportTo(Vector3.new(19960, 1144, 5350))
		sleep(1.2)
		
		local nfp, shards
		local waitStart = os.clock()
		while running and heaven.running and os.clock() - waitStart < 7 do
			local north = getNorthMap()
			nfp = north and north:FindFirstChild("NorthFinalPuzzle")
			shards = nfp and nfp:FindFirstChild("Shards")
			if shards then
				break
			end
			
			teleportTo(Vector3.new(19960, 1140, 5350))
			sleep(0.4)
		end
		if not nfp then
			return false, "North Final Puzzle not found at the peak"
		end
		if not shards then
			return false, "Shards folder missing"
		end
		local state = getShardState() or {}
		local placeRE = getNet("RE/NorthFinalPuzzleService/Place")
		local center = Vector3.new(19960, 1137.5, 5350)
		for _, color in ipairs(COLORS_ORDER) do
			if not (running and heaven.running) then
				return false, "Stopped"
			end
			if state[color] ~= true then
				setHeavenStatus("Placing " .. color .. " shard", "Peak shrine")
				local shard = shards:FindFirstChild(color)
				local handle = shard and shard:FindFirstChild("handle")
				local prompt = handle and handle:FindFirstChild("Prompt")
				if handle and handle:IsA("BasePart") then
					local dir = center - handle.Position
					dir = Vector3.new(dir.X, 0, dir.Z)
					if dir.Magnitude < 0.5 then
						dir = Vector3.new(0, 0, 1)
					end
					local stand = handle.Position + dir.Unit * 4.5
					teleportTo(stand, Vector3.new(0, 2.5, 0))
					sleep(0.6)
					if prompt and prompt.Parent then
						pcall(fireproximityprompt, prompt)
						sleep(0.7)
					end
					state = getShardState() or state
					if state[color] ~= true and placeRE then
						pcall(function()
							placeRE:FireServer(color)
						end)
						sleep(0.7)
						state = getShardState() or state
					end
					if state[color] ~= true then
						return false, "Could not place the " .. color .. " shard (do you own the crystal?)"
					end
				end
			end
		end
		return true
	end

	local function getHeavenRodDisplay()
		local world = Workspace:FindFirstChild("world")
		local inter = world and world:FindFirstChild("interactables")
		local disp = inter and inter:FindFirstChild("Heaven's Rod")
		if disp then
			local prompt = disp:FindFirstChildWhichIsA("ProximityPrompt", true)
			if prompt then
				return prompt, disp
			end
		end
		return nil, nil
	end

	local function findHeavenPrompt()
		local prompt, disp = getHeavenRodDisplay()
		if prompt then
			return prompt, disp
		end
		for _, d in ipairs(Workspace:GetDescendants()) do
			if d:IsA("ProximityPrompt") then
				local s = (tostring(d.ObjectText) .. " " .. tostring(d.ActionText) .. " " .. d:GetFullName()):lower()
				if s:find("heaven") then
					return d, d.Parent
				end
			end
		end
		return nil, nil
	end

	local function isDoorOpen(doorName)
		local rf = getNet("RF/GetDoorState")
		if not rf then
			return nil
		end
		local ok, res = pcall(function()
			return rf:InvokeServer(doorName)
		end)
		if ok then
			return res == true
		end
		return nil
	end

	
	
	local function useRopeToHeaven()
		setHeavenStatus("Heaven's Path", "Climbing the rope at the peak")
		teleportTo(Vector3.new(19990, 932, 5472))
		sleep(1.0)
		local rope
		local waitStart = os.clock()
		while running and heaven.running and not rope and os.clock() - waitStart < 6 do
			local north = getNorthMap()
			rope = north and north:FindFirstChild("RopeToFinalPuzzleRod")
			if not rope then
				sleep(0.3)
			end
		end
		local ropePos = Vector3.new(19996.5, 905.2, 5496.9)
		local prompt = nil
		if rope and rope:IsA("BasePart") then
			ropePos = rope.Position
			prompt = rope:FindFirstChild("Prompt")
		end
		for _ = 1, 3 do
			if not (running and heaven.running) then
				return false
			end
			teleportTo(ropePos, Vector3.new(1, 0.5, 3))
			sleep(0.9)
			local _, _, hrp = getChar()
			if hrp and (hrp.Position - ropePos).Magnitude > 7 then
				teleportTo(ropePos, Vector3.new(1, 0.5, 3))
				sleep(0.5)
			end
			if prompt and prompt.Parent then
				pcall(fireproximityprompt, prompt)
				sleep(0.9)
			end
			holdE(1.7)
			sleep(1.6)
			_, _, hrp = getChar()
			if hrp and hrp.Position.Y < 100 then
				return true
			end
			
			holdE(1.7)
			sleep(1.4)
			_, _, hrp = getChar()
			if hrp and hrp.Position.Y < 100 then
				return true
			end
		end
		return false
	end

	local function buyHeavenRod()
		
		setHeavenStatus("Heaven's Gate", "Waiting for the door to open")
		local gateStart = os.clock()
		while running and heaven.running and os.clock() - gateStart < 45 do
			local open = isDoorOpen("NorthFinalPuzzleDoor")
			if open == true then
				break
			end
			if open == nil then
				
				sleep(10)
				break
			end
			sleep(0.5)
		end
		if not (running and heaven.running) then
			return false, "Stopped"
		end
		
		local reached = useRopeToHeaven()
		if not (running and heaven.running) then
			return false, "Stopped"
		end
		if not reached then
			setHeavenStatus("Heaven's Rod", "Heading up to the shop")
			teleportTo(Vector3.new(20024, -466, 7144))
			sleep(1.6)
		end
		
		setHeavenStatus("Heaven's Rod", "Looking for the rod display")
		local prompt, disp
		local waitStart = os.clock()
		while running and heaven.running and os.clock() - waitStart < 8 do
			prompt, disp = findHeavenPrompt()
			if prompt then
				break
			end
			sleep(0.4)
		end
		if not prompt then
			
			teleportTo(Vector3.new(20024, -468, 7145))
			sleep(1.5)
			prompt, disp = findHeavenPrompt()
		end
		if not prompt then
			return false, "Heaven's Rod shop not found"
		end
		local coins = getCoins()
		if coins and coins < ROD_PRICE then
			return false, string.format("Need %d C$ for the Heaven's Rod (you have %d)", ROD_PRICE, math.floor(coins))
		end
		
		local pos = Vector3.new(20024, -468, 7145)
		local parent = prompt.Parent
		if disp then
			local okP, piv = pcall(function()
				return disp:GetPivot().Position
			end)
			if okP and piv then
				pos = piv
			end
		end
		if parent and parent:IsA("BasePart") then
			pos = parent.Position
		elseif parent then
			local okP, piv = pcall(function()
				return parent:GetPivot().Position
			end)
			if okP and piv then
				pos = piv
			end
		end
		teleportTo(pos, Vector3.new(0, 3, 3))
		sleep(1.2)
		
		local prompt2, disp2 = findHeavenPrompt()
		if prompt2 then
			prompt = prompt2
			disp = disp2 or disp
		end
		setHeavenStatus("Heaven's Rod", "Confirming purchase (800,000 C$)")
		if not buyWithPrompt(prompt, 4.0) then
			return false, "Purchase prompt did not open"
		end
		
		
		local tEnd = os.clock() + 8
		while running and heaven.running and os.clock() < tEnd do
			if ownsHeavenRod() then
				return true
			end
			sleep(0.35)
		end
		if ownsHeavenRod() then
			return true
		end
		return false, "Purchase not completed (check your C$ and level)"
	end

	
	
	

	refreshHeavenProgress = function()
		if not running then
			return
		end
		task.spawn(function()
			local owned = ownsHeavenRod()
			local finished = readPuzzleFinished()
			local st = getShardState() or {}
			local crystalParts = {}
			for _, color in ipairs(COLORS_ORDER) do
				local got = countItem(color .. " Energy Crystal") >= 1
				local placed = st[color] == true
				local mark = placed and "placed" or (got and "owned" or "-")
				crystalParts[#crystalParts + 1] = color .. ":" .. mark
			end
			local on = 0
			for _, name in ipairs(BUTTON_NAMES) do
				if getButtonState(name) == true then
					on += 1
				end
			end
			heaven.progress = { owned = owned, finished = finished }
			heaven.progressText = string.format(
				"Rod: %s  |  Gate: %s  |  %s  |  Buttons %d/5",
				owned and "owned" or "no",
				finished and "open" or "closed",
				table.concat(crystalParts, "  "),
				on
			)
			if not heaven.running then
				heaven.status = "Idle"
				heaven.detail = heaven.progressText
				heaven.tone = "normal"
			end
		end)
	end

	local function finishHeaven(status, detail, tone)
		heaven.running = false
		cfg.heavenAutoEnabled = false
		setToggleProgrammatic("heavenAutoEnabled", false)
		heaven.status = status
		heaven.detail = detail or ""
		heaven.tone = tone or "normal"
		log("[heaven] FINISH", status, detail or "")
		hudSetMessage(status, detail, tone, 5)
		notify("Heaven's Rod", status .. ((detail and detail ~= "") and (" - " .. detail) or ""), tone == "good" and "coins" or "triangle-alert", 5, false)
	end

	local function heavenLoop()
		heaven.progress.owned = ownsHeavenRod()
		if heaven.progress.owned then
			finishHeaven("Already owned", "Heaven's Rod is already in your inventory", "good")
			return
		end
		local finished = readPuzzleFinished()
		local shardState = getShardState() or {}
		if not finished then
			for _, color in ipairs(COLORS_ORDER) do
				if not (running and heaven.running) then
					return
				end
				if shardState[color] ~= true and countItem(color .. " Energy Crystal") < 1 then
					ensureOxygen(35)
					if not (running and heaven.running) then
						return
					end
					local okA, errA = acquireCrystal(color)
					if not (running and heaven.running) then
						return
					end
					if not okA then
						leaveSafeOxygen()
						if not (running and heaven.running) then
							return
						end
						finishHeaven("Stopped", tostring(errA or ("Could not get the " .. color .. " crystal")), "bad")
						return
					end
				end
			end
			local okPlace, errPlace = placeAllShards()
			if not (running and heaven.running) then
				return
			end
			if not okPlace then
				leaveSafeOxygen()
				if not (running and heaven.running) then
					return
				end
				finishHeaven("Stopped", tostring(errPlace or "Could not place the shards"), "bad")
				return
			end
			setHeavenStatus("Puzzle complete", "Gate opening - waiting for the door")
			local t0 = os.clock()
			while running and heaven.running and os.clock() - t0 < 16 do
				if readPuzzleFinished() then
					break
				end
				sleep(0.4)
			end
			sleep(1.0)
		end
		if not (running and heaven.running) then
			return
		end
		if not cfg.heavenAutoBuy then
			leaveSafeOxygen()
			if not (running and heaven.running) then
				return
			end
			finishHeaven("Puzzle done", "Auto-buy is off - climb the rope at the peak and buy the rod (800,000 C$)", "good")
			return
		end
		local okBuy, errBuy = buyHeavenRod()
		if not (running and heaven.running) then
			return
		end
		if okBuy then
			finishHeaven("Heaven's Rod bought!", "It is in your inventory - enjoy!", "good")
		else
			leaveSafeOxygen()
			if not (running and heaven.running) then
				return
			end
			finishHeaven("Rod not bought", tostring(errBuy or "unknown error"), "bad")
		end
	end

	startHeavenAuto = function()
		if not running or heaven.running then
			return
		end
		if moneyFarm.running and stopMoneyFarm then
			stopMoneyFarm("Stopped for Heaven's Rod automation", true)
		end
		if apollo.running and stopApolloAuto then
			stopApolloAuto("Stopped for Heaven's Rod automation", true)
		end
		if fang.running and stopFangAuto then
			stopFangAuto("Stopped for Heaven's Rod automation", true)
		end
		if fish.running then
			stopAutoFish("Auto Fish stopped for Heaven's Rod automation")
		end
		if leverState.running then
			stopLeverAuto()
		end
		heaven.running = true
		cfg.heavenAutoEnabled = true
		heaven.progressText = heaven.progressText or ""
		setToggleProgrammatic("heavenAutoEnabled", true)
		setHeavenStatus("Starting...", "Checking crystals and buttons")
		task.spawn(heavenLoop)
		notify("Heaven's Rod", "Automation started - watch the on-screen status.", "coins", 4, false)
	end

	stopHeavenAuto = function(silent)
		local was = heaven.running
		heaven.running = false
		cfg.heavenAutoEnabled = false
		setToggleProgrammatic("heavenAutoEnabled", false)
		if was then
			heaven.status = "Stopped"
			heaven.detail = "Heaven's Rod automation is off"
			heaven.tone = "normal"
			if not silent then
				
				task.spawn(function()
					local _, _, hrp = getChar()
					if hrp and hrp.Position.Y > 0 then
						local ox = getOxygen()
						if ox and ox < 60 then
							refillOxygen()
						end
					end
				end)
				notify("Heaven's Rod", "Automation stopped.", "circle-pause", 3, false)
			end
		end
	end

	
	task.spawn(function()
		local warned = false
		while running do
			local ok, err = pcall(function()
				if heavenStatusPara then
					local line = tostring(heaven.status or "Idle")
					if heaven.detail and heaven.detail ~= "" then
						line ..= "  -  " .. heaven.detail
					end
					if heaven.progressText and heaven.progressText ~= "" then
						line ..= "\n" .. heaven.progressText
					end
					heavenStatusPara:SetDesc(line)
				end
			end)
			if not ok and not warned then
				warned = true
				log("[heaven] status error:", err)
			end
			task.wait(0.4)
		end
	end)
end






do
	local function ensureGuns()
		if moduleState.guns then
			return moduleState.guns
		end
		local shared = ReplicatedStorage:FindFirstChild("shared")
		local modules = shared and shared:FindFirstChild("modules")
		local library = modules and modules:FindFirstChild("library")
		local module = library and library:FindFirstChild("harpoonGuns")
		if not module then
			return nil
		end
		local ok, guns = pcall(require, module)
		if ok and type(guns) == "table" then
			moduleState.guns = guns
			return guns
		end
		return nil
	end

	local function detectOwnedHarpoons()
		local guns = ensureGuns()
		local list = {}
		if not guns then
			harpoonState.list = list
			harpoonState.best = nil
			harpoonState.equipped = nil
			return list
		end

		local function scan(container, equipped)
			if not container then
				return
			end
			for _, tool in ipairs(container:GetChildren()) do
				if tool:IsA("Tool") then
					local data = guns[tool.Name]
					if type(data) == "table" and type(data.Range) == "number" then
						list[#list + 1] = {
							tool = tool,
							name = tool.Name,
							range = data.Range,
							power = tonumber(data.Power) or 0,
							reload = tonumber(data.Reload) or 0,
							equipped = equipped,
						}
					end
				end
			end
		end

		scan(LocalPlayer.Character, true)
		scan(LocalPlayer:FindFirstChildOfClass("Backpack"), false)

		local best, equippedEntry
		for _, entry in ipairs(list) do
			if entry.equipped and not equippedEntry then
				equippedEntry = entry
			end
			local better = false
			if not best then
				better = true
			elseif entry.range ~= best.range then
				better = entry.range > best.range
			elseif entry.equipped ~= best.equipped then
				better = entry.equipped
			elseif entry.reload ~= best.reload then
				better = entry.reload < best.reload
			elseif entry.power ~= best.power then
				better = entry.power > best.power
			else
				better = entry.name < best.name
			end
			if better then
				best = entry
			end
		end

		harpoonState.list = list
		harpoonState.best = best
		harpoonState.equipped = equippedEntry
		return list
	end

	updateHarpoonUI = function()
		local best = harpoonState.best
		if not best then
			local desc = "No owned harpoon gun found. Equip one or keep it in your backpack, then press Refresh."
			if harpoonInfoEsp then
				harpoonInfoEsp:SetDesc(desc)
			end
			if harpoonInfoTab then
				harpoonInfoTab:SetTitle("Best owned harpoon")
				harpoonInfoTab:SetDesc(desc)
			end
			return
		end
		local rangeMode = cfg.espRangeAuto and "ESP range auto-follows this harpoon" or string.format("ESP range is manual (%dm)", cfg.espRangeDist)
		local equipMode = cfg.autoUseBestHarpoon and "auto-catch equips highest range" or "auto-catch keeps your equipped harpoon"
		local title = string.format("%s  -  range %s  |  power %s  |  reload %.2fs", best.name, tostring(best.range), tostring(best.power), best.reload)
		local desc = string.format("%s  |  %s  |  %s", rangeMode, best.equipped and "currently equipped" or "in backpack", equipMode)
		if harpoonInfoEsp then
			harpoonInfoEsp:SetDesc(desc)
		end
		if harpoonInfoTab then
			harpoonInfoTab:SetTitle(title)
			harpoonInfoTab:SetDesc(desc)
		end
	end

	syncHarpoonRange = function(force, quiet)
		local previousBest = harpoonState.best
		detectOwnedHarpoons()
		updateHarpoonUI()
		local best = harpoonState.best
		if not best then
			if force and not quiet then
				notify("No harpoon found", "Equip a harpoon gun or keep one in your backpack.", "triangle-alert", 4, false)
			end
			return false
		end
		local changed = not previousBest or previousBest.name ~= best.name or previousBest.range ~= best.range
		if force or cfg.espRangeAuto then
			local clamped = math.clamp(math.floor(best.range + 0.5), 20, 500)
			if cfg.espRangeDist ~= clamped then
				cfg.espRangeDist = clamped
				setSliderProgrammatic("espRangeDist", clamped)
				scheduleSave()
				if not quiet then
					log(string.format("Harpoon range set to %dm (%s).", clamped, best.name))
				end
			elseif changed and not quiet then
				log(string.format("Harpoon detected: %s (range %dm).", best.name, clamped))
			end
		end
		return true
	end

	harpoonState.chooseForAutomation = function()
		detectOwnedHarpoons()
		updateHarpoonUI()
		if cfg.autoUseBestHarpoon then
			return harpoonState.best
		end
		return harpoonState.equipped or harpoonState.best
	end
end





do
	local function randRange(a, b)
		if b < a then
			a, b = b, a
		end
		return a + math.random() * (b - a)
	end

	local function ensureModules()
		if not moduleState.net then
			local packages = ReplicatedStorage:FindFirstChild("packages")
			local netModule = packages and packages:FindFirstChild("Net")
			if netModule then
				local ok, net = pcall(require, netModule)
				if ok and type(net) == "table" then
					moduleState.net = net
				end
			end
		end
		if not moduleState.mgc then
			local client = ReplicatedStorage:FindFirstChild("client")
			local legacy = client and client:FindFirstChild("legacyControllers")
			local mgModule = legacy and legacy:FindFirstChild("HarpoonMinigameController")
			if mgModule then
				local ok, mgc = pcall(require, mgModule)
				if ok and type(mgc) == "table" then
					moduleState.mgc = mgc
				end
			end
		end
		return moduleState.net ~= nil and moduleState.mgc ~= nil
	end
	moduleState.ensure = ensureModules

	local function getFireRemote()
		if moduleState.fireRemote then
			return moduleState.fireRemote
		end
		if not moduleState.net then
			return nil
		end
		local ok, rf = pcall(function()
			return moduleState.net:RemoteFunction("HarpoonGun/Fire", -1)
		end)
		if ok and rf then
			moduleState.fireRemote = rf
			return rf
		end
		return nil
	end

	local function isAutoActive()
		return running and auto.running and cfg.autoEnabled and cfg.autoClickEnabled
	end

	local function setAutoState(state, status)
		if auto.state == state and auto.status == status then
			return
		end
		auto.state = state
		auto.status = status
		if refreshStatusUI then
			pcall(refreshStatusUI)
		end
	end

	local function waitWhileAuto(seconds)
		local started = os.clock()
		while running and auto.running and os.clock() - started < seconds do
			task.wait(0.05)
		end
	end

	local function watchStatus()
		if cfg.autoTargetRegular then
			return "Watching for Grandpa + regular Horseshoe Crabs..."
		end
		return "Watching for Grandpa Horseshoe Crab..."
	end

	local function cooldownKey(hb, uid)
		return uid or tostring(hb)
	end

	local function selectTarget()
		if refreshESP then
			refreshESP()
		end
		local char, _, hrp = getCharacterParts()
		if not char then
			return nil
		end
		local now = os.clock()
		local best, bestEntry, bestUid, bestDist, bestPriority
		for hb, e in pairs(tracked) do
			if hb.Parent and hb:IsDescendantOf(Workspace) then
				local eligible = e.isGrandpa or (cfg.autoTargetRegular and e.fishName == REGULAR_NAME)
				if eligible then
					local uid = getUid(hb)
					local key = cooldownKey(hb, uid)
					local untilTime = auto.cooldowns[key]
					if untilTime and now >= untilTime then
						auto.cooldowns[key] = nil
						untilTime = nil
					end
					if not untilTime then
						local dist = (hb.Position - hrp.Position).Magnitude
						if dist <= cfg.autoMaxDistance then
							local priority = e.isGrandpa and 0 or 1
							if not best or priority < bestPriority or (priority == bestPriority and dist < bestDist) then
								best, bestEntry, bestUid, bestDist, bestPriority = hb, e, uid, dist, priority
							end
						end
					end
				end
			end
		end
		if best then
			return { hb = best, entry = bestEntry, uid = bestUid, dist = bestDist }
		end
		return nil
	end

	local function isHarpoonBusy(char)
		local mgc = moduleState.mgc
		if mgc and mgc.ActiveMinigame then
			return true
		end
		if not char then
			return true
		end
		if char:GetAttribute("HarpoonMinigame") or char:GetAttribute("HarpoonMinigameActive") or char:GetAttribute("HarpoonHooked") then
			return true
		end
		return false
	end

	local function waitUntilHarpoonIdle(timeout, shouldContinue)
		local started = os.clock()
		while running and shouldContinue() do
			local char = LocalPlayer.Character
			if char and not isHarpoonBusy(char) then
				return true
			end
			if os.clock() - started >= timeout then
				return false
			end
			task.wait(0.08)
		end
		return false
	end

	local function waitForReload(char, timeout, shouldContinue)
		local started = os.clock()
		while running and shouldContinue() do
			local reloadUntil = char:GetAttribute("HarpoonReloadUntil")
			if type(reloadUntil) ~= "number" or Workspace:GetServerTimeNow() >= reloadUntil + 0.05 then
				return true
			end
			if os.clock() - started >= timeout then
				return false
			end
			task.wait(0.05)
		end
		return false
	end

	local function makeRayParams()
		local rp = RaycastParams.new()
		rp.IgnoreWater = true
		rp.ExcludeInstances = { LocalPlayer.Character }
		return rp
	end

	local function findStandPosition(hb, range, humanize)
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			return nil
		end
		local fishPos = hb.Position
		local dirToPlayer = hrp.Position - fishPos
		dirToPlayer = Vector3.new(dirToPlayer.X, 0, dirToPlayer.Z)
		if dirToPlayer.Magnitude < 1 then
			dirToPlayer = Vector3.new(1, 0, 0)
		end
		dirToPlayer = dirToPlayer.Unit

		local baseDist = math.clamp(range * 0.45, 8, 36)
		local distances = {
			baseDist,
			math.clamp(baseDist * 0.8, 6, 30),
			math.clamp(baseDist * 0.6, 5, 24),
			math.clamp(baseDist * 0.42, 5, 18),
			math.clamp(baseDist * 1.15, 8, 40),
		}
		local angles = { 0, 30, -30, 60, -60, 90, -90, 120, -120, 150, -150, 180 }
		local yOffsets = { 2, 1, 3, 4 }
		local candidates = {}
		local rp = makeRayParams()

		for _, yBase in ipairs(yOffsets) do
			for _, d in ipairs(distances) do
				for _, ang in ipairs(angles) do
					local jitter = humanize and math.random(-8, 8) or 0
					local off = CFrame.Angles(0, math.rad(ang + jitter), 0) * dirToPlayer * d
					local yOff = yBase + (humanize and (math.random() * 0.6 - 0.3) or 0)
					local cand = Vector3.new(fishPos.X + off.X, fishPos.Y + yOff, fishPos.Z + off.Z)

					local hit = Workspace:Raycast(cand, fishPos - cand, rp)
					if hit and hit.Instance == hb then
						local up = Workspace:Raycast(cand, Vector3.new(0, 8, 0), rp)
						if not up then
							if not humanize then
								return cand
							end
							candidates[#candidates + 1] = cand
						end
					end
				end
			end
		end

		if #candidates == 0 then
			return nil
		end
		return candidates[math.random(1, #candidates)]
	end

	local function moveCharacterTo(char, standPos, lookAt, instant, shouldContinue)
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if not hrp or not hrp:IsA("BasePart") then
			return false
		end
		local targetCF = CFrame.lookAt(standPos, lookAt)
		if instant or cfg.autoTeleportMode == "Instant" then
			hrp.AssemblyLinearVelocity = Vector3.zero
			char:PivotTo(targetCF)
			return true
		end

		local startCF = hrp.CFrame
		local duration = cfg.autoHumanize and (0.16 + math.random() * 0.10) or 0.08
		local steps = cfg.autoHumanize and 5 or 3
		for i = 1, steps do
			if not running or not shouldContinue() then
				return false
			end
			local alpha = i / steps
			local hrpNow = char:FindFirstChild("HumanoidRootPart")
			if hrpNow then
				hrpNow.AssemblyLinearVelocity = Vector3.zero
			end
			char:PivotTo(startCF:Lerp(targetCF, alpha))
			task.wait(duration / steps)
		end
		local hrpNow = char:FindFirstChild("HumanoidRootPart")
		if hrpNow then
			hrpNow.AssemblyLinearVelocity = Vector3.zero
		end
		char:PivotTo(targetCF)
		return true
	end

	local function castCursorRay(origin, dirUnit, maxDist, char)
		local rp = RaycastParams.new()
		rp.IgnoreWater = true
		local exclude = { char }
		local target = origin + dirUnit * maxDist
		local result
		for _ = 1, 4 do
			rp.ExcludeInstances = exclude
			local hit = Workspace:Raycast(origin, target - origin, rp)
			if not hit then
				result = nil
				break
			end
			if hit.Instance:IsA("BasePart") and hit.Instance.CanCollide then
				result = hit
				break
			end
			if hit.Instance:HasTag("RoamingFishHitbox") or hit.Instance:HasTag("HarpoonTargetHitbox") then
				result = hit
				break
			end
			exclude[#exclude + 1] = hit.Instance
		end
		return result
	end

	local function restoreAfterAttempt(force)
		if not auto.hasSaved then
			return
		end
		local savedCF = auto.savedCF
		local savedTool = auto.savedTool
		local savedChar = auto.savedChar
		auto.hasSaved = false
		auto.savedCF = nil
		auto.savedTool = nil
		auto.savedChar = nil
		if not (force or cfg.autoRestore) then
			return
		end
		local char = savedChar
		if not char or not char.Parent then
			char = LocalPlayer.Character
		end
		if not char then
			return
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if savedCF and hrp and hrp:IsA("BasePart") then
			pcall(function()
				hrp.AssemblyLinearVelocity = Vector3.zero
				char:PivotTo(savedCF)
			end)
			task.wait(0.1)
		end
		if hum and hum.Health > 0 then
			if savedTool and savedTool.Parent and savedTool:IsDescendantOf(LocalPlayer) then
				local equipped = char:FindFirstChildOfClass("Tool")
				if equipped ~= savedTool then
					pcall(function()
						hum:EquipTool(savedTool)
					end)
				end
			elseif not savedTool then
				pcall(function()
					hum:UnequipTools()
				end)
			end
		end
	end

	auto.restoreAfterAttempt = restoreAfterAttempt

	local function failAttempt(reason, hb, uid)
		stats.failed += 1
		stats.lastFailReason = reason
		auto.cooldowns[cooldownKey(hb, uid)] = os.clock() + cfg.autoFailCooldown
		if refreshStatsUI then
			pcall(refreshStatsUI)
		end
		restoreAfterAttempt(false)
		setAutoState("COOLDOWN", string.format("%s - next attempt in %.1fs", reason, cfg.autoBetweenDelay))
		log("Attempt failed:", reason)
		waitWhileAuto(cfg.autoBetweenDelay)
	end

	local function waitForFight(hb, timeout)
		local started = os.clock()
		local seen = false
		local sawActive = false
		local lastProgress = 0
		local lastMg = nil

		while running and os.clock() - started < timeout do
			local mgc = moduleState.mgc
			local mg = mgc and mgc.ActiveMinigame
			if mg then
				seen = true
				lastMg = mg
				if mg.active then
					sawActive = true
				end
				if type(mg.progress) == "number" and mg.progress > lastProgress then
					lastProgress = mg.progress
				end
				if sawActive and not mg.active then
					if type(mg.progress) == "number" then
						lastProgress = math.max(lastProgress, mg.progress)
					end
					break
				end
			elseif seen then
				break
			else
				
				local char = LocalPlayer.Character
				local hooked = char and char:GetAttribute("HarpoonHooked")
				local mini = char and (char:GetAttribute("HarpoonMinigame") or char:GetAttribute("HarpoonMinigameActive"))
				if os.clock() - started > 8 and not hooked and not mini then
					break
				end
			end
			task.wait(0.025)
		end

		local mgc = moduleState.mgc
		local mg = mgc and mgc.ActiveMinigame
		if mg and type(mg.progress) == "number" then
			lastProgress = math.max(lastProgress, mg.progress)
		end
		if lastMg and type(lastMg.progress) == "number" then
			lastProgress = math.max(lastProgress, lastMg.progress)
		end

		if lastProgress >= 99.5 then
			task.wait(0.1)
			return "won", lastProgress
		end
		if running and os.clock() - started >= timeout then
			return "timeout", lastProgress
		end
		return "lost", lastProgress
	end

	local function runAttempt()
		if not isAutoActive() then
			return
		end

		local target = selectTarget()
		if not target then
			setAutoState("WAIT", watchStatus())
			task.wait(0.15)
			return
		end

		local hb, entry, uid = target.hb, target.entry, target.uid
		stats.attempts += 1
		if refreshStatsUI then
			pcall(refreshStatsUI)
		end
		auto.targetName = entry.fishName
		auto.targetUid = uid

		
		if not waitUntilHarpoonIdle(12, isAutoActive) then
			if isAutoActive() then
				setAutoState("WAIT", "Waiting for the current harpoon minigame to finish...")
			end
			task.wait(0.2)
			return
		end
		if not isAutoActive() then
			return
		end

		local char, hum, hrp = getCharacterParts()
		if not char then
			setAutoState("WAIT", "Character not ready...")
			task.wait(0.3)
			return
		end
		if not hb.Parent or not hb:IsDescendantOf(Workspace) then
			return
		end

		local harpoon = harpoonState.chooseForAutomation()
		if not harpoon then
			notify("Auto-catch stopped", "No harpoon gun found in your character or backpack.", "triangle-alert", 5, false)
			stopAutomation("No harpoon gun owned.")
			return
		end
		auto.targetUid = getUid(hb) or uid
		setAutoState("PREPARE", string.format("Equipping %s for %s", harpoon.name, entry.shortName))

		
		auto.savedCF = hrp.CFrame
		auto.savedTool = char:FindFirstChildOfClass("Tool")
		auto.savedChar = char
		auto.hasSaved = true

		local function abortAndRestore()
			restoreAfterAttempt(false)
		end

		if harpoon.tool.Parent ~= char then
			pcall(function()
				hum:EquipTool(harpoon.tool)
			end)
		end
		local equipDeadline = os.clock() + 4
		local equippedOk = false
		while os.clock() < equipDeadline do
			if not isAutoActive() then
				break
			end
			local handle = harpoon.tool.Parent == char and harpoon.tool:FindFirstChild("handle")
			local muzzle = handle and handle:FindFirstChild("muzzle")
			if muzzle and muzzle:IsA("Attachment") then
				equippedOk = true
				break
			end
			task.wait(0.05)
		end
		if not equippedOk then
			if isAutoActive() then
				failAttempt("Could not equip " .. harpoon.name, hb, auto.targetUid)
			else
				abortAndRestore()
			end
			return
		end
		if not isAutoActive() then
			abortAndRestore()
			return
		end

		if not waitForReload(char, 10, isAutoActive) then
			if isAutoActive() then
				failAttempt("Harpoon reload timed out", hb, auto.targetUid)
			else
				abortAndRestore()
			end
			return
		end
		if not isAutoActive() then
			abortAndRestore()
			return
		end

		local fired = false
		local fireInfo = nil
		local lastReason = "Target unavailable"
		local targetUid = auto.targetUid

		for moveTry = 1, 3 do
			if not isAutoActive() then
				break
			end
			if not hb.Parent or not hb:IsDescendantOf(Workspace) then
				lastReason = "Target vanished"
				break
			end
			targetUid = getUid(hb) or targetUid
			if not targetUid then
				lastReason = "Target has no UID"
				break
			end
			auto.targetUid = targetUid

			setAutoState("TELEPORT", string.format("Moving into range of %s (try %d/3)", entry.shortName, moveTry))
			local standPos = findStandPosition(hb, harpoon.range, cfg.autoHumanize)
			if not standPos then
				lastReason = "No clear stand position"
				continue
			end
			local moved = moveCharacterTo(char, standPos, hb.Position, cfg.autoTeleportMode == "Instant", isAutoActive)
			if not moved then
				break
			end

			if cfg.autoHumanize then
				task.wait(0.05 + math.random() * 0.06)
			else
				task.wait(0.03)
			end
			if not isAutoActive() then
				break
			end
			if not hb.Parent or not hb:IsDescendantOf(Workspace) then
				lastReason = "Target vanished"
				break
			end

			local handle = harpoon.tool.Parent == char and harpoon.tool:FindFirstChild("handle")
			local muzzle = handle and handle:FindFirstChild("muzzle")
			if not muzzle then
				lastReason = "Harpoon muzzle missing"
				break
			end

			
			local fishPos = hb.Position
			local hrpNow = char:FindFirstChild("HumanoidRootPart")
			if hrpNow then
				local look = Vector3.new(fishPos.X, hrpNow.Position.Y, fishPos.Z)
				if (look - hrpNow.Position).Magnitude > 0.1 then
					pcall(function()
						hrpNow.CFrame = CFrame.lookAt(hrpNow.Position, look)
					end)
				end
			end

			local function computeAim()
				local h = harpoon.tool.Parent == char and harpoon.tool:FindFirstChild("handle")
				local m = h and h:FindFirstChild("muzzle")
				if not m or not m:IsA("Attachment") then
					return nil
				end
				local origin = m.WorldPosition
				local targetPoint = hb:GetClosestPointOnSurface(origin)
				local delta = targetPoint - origin
				local rawDist = delta.Magnitude
				if rawDist < 0.1 then
					return nil
				end
				return origin, delta.Unit, rawDist + 0.5, rawDist
			end

			local origin, dir, dist, rawDist = computeAim()
			if not origin then
				lastReason = "Could not compute aim"
				break
			end
			if rawDist > harpoon.range then
				lastReason = "Target moved out of range"
				continue
			end

			setAutoState("AIM", string.format("Lining up %s on %s", harpoon.name, entry.shortName))
			local hitRes = castCursorRay(origin, dir, math.min(dist + 5, harpoon.range + 5), char)
			if not hitRes or hitRes.Instance ~= hb then
				lastReason = "Aim ray blocked or target moved"
				continue
			end

			
			local reaction = cfg.autoHumanize and randRange(cfg.autoReactionMin, cfg.autoReactionMax) or 0.02
			local reactStart = os.clock()
			while os.clock() - reactStart < reaction do
				if not isAutoActive() then
					break
				end
				task.wait(0.015)
			end
			if not isAutoActive() then
				break
			end
			if not hb.Parent or not hb:IsDescendantOf(Workspace) then
				lastReason = "Target vanished"
				break
			end

			
			if moduleState.mgc.ActiveMinigame or char:GetAttribute("HarpoonMinigame") or char:GetAttribute("HarpoonMinigameActive") or char:GetAttribute("HarpoonHooked") then
				lastReason = "Harpoon busy"
				break
			end
			local reloadUntil = char:GetAttribute("HarpoonReloadUntil")
			if type(reloadUntil) == "number" and Workspace:GetServerTimeNow() < reloadUntil then
				lastReason = "Still reloading"
				break
			end

			
			origin, dir, dist, rawDist = computeAim()
			if not origin then
				lastReason = "Harpoon muzzle missing"
				break
			end
			if rawDist > harpoon.range then
				lastReason = "Target moved out of range"
				continue
			end
			hitRes = castCursorRay(origin, dir, math.min(dist + 5, harpoon.range + 5), char)
			if not hitRes or hitRes.Instance ~= hb then
				lastReason = "Aim ray blocked or target moved"
				continue
			end

			local fireRemote = getFireRemote()
			if not fireRemote then
				lastReason = "HarpoonGun/Fire remote unavailable"
				break
			end

			auto.lastFireAt = os.clock()
			local tFire = os.clock()
			local ok, res = pcall(function()
				return fireRemote:InvokeServer(origin, dir, Workspace:GetServerTimeNow(), math.min(dist, harpoon.range), true, targetUid)
			end)
			log(string.format("Fire ok=%s res=%s in %.2fs (%s uid=%s)", tostring(ok), tostring(res), os.clock() - tFire, harpoon.name, tostring(targetUid)))
			if ok and res == true then
				fired = true
				fireInfo = { at = tFire, harpoonName = harpoon.name }
				break
			else
				lastReason = ok and ("Fire rejected (" .. tostring(res) .. ")") or ("Fire error: " .. tostring(res))
				break
			end
		end

		if not fired then
			if not isAutoActive() then
				abortAndRestore()
				return
			end
			failAttempt(lastReason, hb, targetUid)
			return
		end

		
		setAutoState("FIGHT", string.format("Fighting %s with %s...", entry.shortName, harpoon.name))
		local outcome, finalProgress = waitForFight(hb, 60)
		log(string.format("Fight outcome=%s progress=%.1f", tostring(outcome), finalProgress or -1))

		if not running then
			return 
		end

		if outcome == "won" then
			stats.caught += 1
			stats.lastCatch = { name = entry.fishName, at = os.clock() }
			if refreshStatsUI then
				pcall(refreshStatsUI)
			end
			local seconds = os.clock() - ((fireInfo and fireInfo.at) or auto.lastFireAt)
			notify(
				"Caught " .. entry.fishName .. "!",
				string.format("Landed in %.1fs with %s", seconds, (fireInfo and fireInfo.harpoonName) or harpoon.name),
				"circle-check",
				5,
				false
			)
			if hb:IsDescendantOf(Workspace) then
				auto.cooldowns[cooldownKey(hb, targetUid)] = os.clock() + cfg.autoFailCooldown
			end
			restoreAfterAttempt(false)
			if isAutoActive() then
				setAutoState("COOLDOWN", string.format("Caught %s! Looking for the next target...", entry.fishName))
				waitWhileAuto(0.45)
			end
		else
			stats.failed += 1
			stats.lastFailReason = outcome == "timeout" and "Minigame timed out" or "Minigame lost"
			if refreshStatsUI then
				pcall(refreshStatsUI)
			end
			auto.cooldowns[cooldownKey(hb, targetUid)] = os.clock() + cfg.autoFailCooldown
			restoreAfterAttempt(false)
			if isAutoActive() then
				setAutoState("COOLDOWN", string.format("Minigame %s - retrying other targets in %.1fs", outcome == "timeout" and "timed out" or "lost", cfg.autoBetweenDelay))
				waitWhileAuto(cfg.autoBetweenDelay)
			end
		end
	end

	
	task.spawn(function()
		local clickAt = setmetatable({}, { __mode = "k" })
		local lastMg = nil
		while running do
			local ok, err = pcall(function()
				if not moduleState.mgc and moduleState.ensure then
					moduleState.ensure()
				end
				local mgc = moduleState.mgc
				local mg = mgc and mgc.ActiveMinigame
				if mg ~= lastMg then
					for k in pairs(clickAt) do
						clickAt[k] = nil
					end
					lastMg = mg
				end
				if not cfg.autoClickEnabled or not mg or not mg.active then
					return
				end
				local now = os.clock()
				local buttons = mg.activeButtons
				if type(buttons) ~= "table" then
					return
				end
				for _, btn in ipairs(buttons) do
					if type(btn) == "table" and not btn.removing and not btn.destroyed and (tonumber(btn.clicksRemaining) or 0) > 0 then
						local nextAt = clickAt[btn]
						if not nextAt then
							local delay = cfg.autoHumanize and randRange(cfg.autoClickMin, cfg.autoClickMax) or 0.02
							clickAt[btn] = now + delay
						elseif now >= nextAt then
							if moduleState.mgc.ActiveMinigame == mg and mg.active and not btn.removing and (tonumber(btn.clicksRemaining) or 0) > 0 then
								local okClick = pcall(function()
									btn:Click("player", "pointer")
								end)
								if okClick then
									local minDelay = math.max(0.04, cfg.autoClickMin - 0.02)
									local maxDelay = math.max(minDelay + 0.02, cfg.autoClickMax - 0.05)
									clickAt[btn] = now + (cfg.autoHumanize and randRange(minDelay, maxDelay) or 0.02)
								else
									clickAt[btn] = now + 0.05
								end
							end
						end
					end
				end
			end)
			if not ok then
				log("Clicker error:", err)
			end
			task.wait(0.025)
		end
	end)

	startAutomation = function()
		if not running then
			return
		end
		if not cfg.autoClickEnabled then
			notify("Enable minigame auto-play first", "Auto-catch needs minigame auto-play to land fish.", "triangle-alert", 5, false)
			setToggleProgrammatic("autoEnabled", false)
			return
		end
		if not ensureModules() then
			notify("Harpoon modules unavailable", "Could not load the game's harpoon Net / minigame controller.", "triangle-alert", 5, false)
			setToggleProgrammatic("autoEnabled", false)
			return
		end
		if auto.running then
			return
		end
		auto.running = true
		cfg.autoEnabled = true
		setToggleProgrammatic("autoEnabled", true)
		if refreshESP then
			refreshESP()
		end
		local watch = cfg.autoTargetRegular and "Grandpa + regular Horseshoe Crabs" or "Grandpa Horseshoe Crab only"
		notify("Auto-catch started", "Watching for " .. watch .. ".", "crosshair", 4, false)
		if refreshStatusUI then
			pcall(refreshStatusUI)
		end
		scheduleSave()
	end

	stopAutomation = function(reason)
		auto.running = false
		cfg.autoEnabled = false
		setToggleProgrammatic("autoEnabled", false)
		if auto.state == "FIGHT" then
			setAutoState("FIGHT", "Stopping - finishing the current minigame...")
		else
			setAutoState("IDLE", reason or "Idle - automation is off.")
		end
		if refreshStatusUI then
			pcall(refreshStatusUI)
		end
		scheduleSave()
	end

	
	
	task.spawn(function()
		while running do
			local ok, err = pcall(function()
				if not auto.running or not cfg.autoEnabled then
					if auto.state ~= "IDLE" then
						setAutoState("IDLE", "Idle - automation is off.")
					end
					return
				end
				if not isAutoActive() then
					stopAutomation("Minigame auto-play is required for auto-catch.")
					return
				end
				if not ensureModules() then
					setAutoState("WAIT", "Waiting for game harpoon modules...")
					task.wait(0.5)
					return
				end
				runAttempt()
			end)
			if not ok then
				log("Automation loop error:", err)
				pcall(restoreAfterAttempt, false)
				setAutoState("COOLDOWN", "Recovered from an error - retrying...")
				task.wait(0.5)
			end
			task.wait(0.05)
		end
	end)
end





do
	
	local stateLabels = {
		WAIT = "Waiting",
		PREPARE = "Preparing",
		TELEPORT = "Moving",
		AIM = "Aiming",
		FIGHT = "Fighting",
		COOLDOWN = "Cooldown",
	}

	refreshStatusUI = function()
		if not running then
			return
		end
		local text = auto.status or "Idle - automation is off."
		local label = stateLabels[auto.state]
		if label and string.sub(text, 1, #label) ~= label then
			text = label .. " - " .. text
		end
		if overviewStatus then
			overviewStatus:SetDesc(text)
		end
		if autoStatus then
			autoStatus:SetDesc(text)
		end
	end

	refreshStatsUI = function()
		if not running then
			return
		end
		local elapsed = formatDuration(os.clock() - stats.sessionStart)
		local rate = stats.attempts > 0 and math.floor((stats.caught / stats.attempts) * 100 + 0.5) or 0
		local text = string.format("Caught %d  |  Failed %d  |  Attempts %d  |  Success %d%%  |  Session %s", stats.caught, stats.failed, stats.attempts, rate, elapsed)
		if stats.lastCatch then
			text ..= "  |  Last catch: " .. tostring(stats.lastCatch.name)
		end
		if overviewStats then
			overviewStats:SetDesc(text)
		end
		if autoStats then
			autoStats:SetDesc(text)
		end
	end

	refreshDetectedUI = function()
		if not running then
			return
		end
		local grandpas, regulars = 0, 0
		local nearest = math.huge
		local origin
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local cam = Workspace.CurrentCamera
		if hrp then
			origin = hrp.Position
		elseif cam then
			origin = cam.CFrame.Position
		end
		for _, e in pairs(tracked) do
			if e.hitbox and e.hitbox.Parent then
				if e.isGrandpa then
					grandpas += 1
				else
					regulars += 1
				end
				if origin then
					local d = (e.hitbox.Position - origin).Magnitude
					if d < nearest then
						nearest = d
					end
				end
			end
		end
		local nearestText = nearest < math.huge and formatDistance(nearest) or "-"
		local espRegulars = cfg.espIncludeRegular and regulars or 0
		local text = string.format("Grandpa %d  |  Regular tracked %d  |  In ESP %d  |  Nearest %s", grandpas, regulars, grandpas + espRegulars, nearestText)
		if overviewDetected then
			overviewDetected:SetDesc(text)
		end
		if espTracked then
			espTracked:SetDesc(text)
		end
	end

	
	applyMenuKey = function()
		local name = cfg.menuKey
		local ok, keyCode = pcall(function()
			return Enum.KeyCode[name]
		end)
		if not ok or typeof(keyCode) ~= "EnumItem" then
			name = "RightShift"
			keyCode = Enum.KeyCode.RightShift
			cfg.menuKey = name
		end
		if Window then
			pcall(function()
				Window:SetToggleKey(keyCode)
			end)
		end
		if heroPara then
			heroPara:SetDesc("Auto Fish, teleport to players, Forsaken Shores levers, Grandpa Crab ESP + harpoon automation.\nPress " .. name .. " to open or close this menu. Unload lives in Settings.")
		end
		if controlsPara then
			controlsPara:SetDesc(name .. " opens and closes the window. Drag the title bar to move it. The close (x) button only closes the window; use Unload below to stop the script cleanly.")
		end
	end

	
	local function readElementValue(info)
		local ok, value = pcall(function()
			return info.el.Value
		end)
		if not ok then
			return nil
		end
		if info.kind == "slider" then
			if type(value) == "table" then
				return tonumber(value.Default)
			end
			return tonumber(value)
		end
		return value
	end

	local function syncConfigFromElements()
		suppress += 1
		for flag, info in pairs(elements) do
			local value = readElementValue(info)
			local default = DEFAULTS[flag]
			if value ~= nil then
				if info.kind == "slider" then
					value = tonumber(value) or default
					value = math.clamp(value, info.min, info.max)
					cfg[flag] = value
				elseif type(value) == type(default) then
					cfg[flag] = value
				end
			end
		end
		suppress -= 1

		
		if not COLOR_BY_NAME[cfg.espColor] then
			cfg.espColor = DEFAULTS.espColor
		end
		if cfg.autoTeleportMode ~= "Instant" and cfg.autoTeleportMode ~= "Smooth" then
			cfg.autoTeleportMode = DEFAULTS.autoTeleportMode
		end
		cfg.espRangeDist = math.clamp(tonumber(cfg.espRangeDist) or DEFAULTS.espRangeDist, 20, 500)
		cfg.espMaxDist = math.clamp(tonumber(cfg.espMaxDist) or DEFAULTS.espMaxDist, 100, 5000)
		cfg.espTextSize = math.clamp(tonumber(cfg.espTextSize) or DEFAULTS.espTextSize, 10, 28)
		cfg.autoMaxDistance = math.clamp(tonumber(cfg.autoMaxDistance) or DEFAULTS.autoMaxDistance, 50, 1000)
		cfg.autoReactionMin = math.clamp(tonumber(cfg.autoReactionMin) or DEFAULTS.autoReactionMin, 0.04, 0.60)
		cfg.autoReactionMax = math.clamp(tonumber(cfg.autoReactionMax) or DEFAULTS.autoReactionMax, cfg.autoReactionMin, 0.90)
		cfg.autoClickMin = math.clamp(tonumber(cfg.autoClickMin) or DEFAULTS.autoClickMin, 0.04, 0.40)
		cfg.autoClickMax = math.clamp(tonumber(cfg.autoClickMax) or DEFAULTS.autoClickMax, cfg.autoClickMin, 0.60)
		cfg.autoBetweenDelay = math.clamp(tonumber(cfg.autoBetweenDelay) or DEFAULTS.autoBetweenDelay, 0.2, 3.0)
		cfg.autoFailCooldown = math.clamp(tonumber(cfg.autoFailCooldown) or DEFAULTS.autoFailCooldown, 2, 30)
		if cfg.fishPreset ~= "Legit" and cfg.fishPreset ~= "Blatant (risky)" then
			cfg.fishPreset = DEFAULTS.fishPreset
		end
		cfg.fishCastPower = math.clamp(tonumber(cfg.fishCastPower) or DEFAULTS.fishCastPower, 40, 100)
		cfg.fishCastDelay = math.clamp(tonumber(cfg.fishCastDelay) or DEFAULTS.fishCastDelay, 0.3, 5.0)
		if type(cfg.menuKey) ~= "string" then
			cfg.menuKey = DEFAULTS.menuKey
		end

		
		for flag, info in pairs(elements) do
			if flag ~= "autoEnabled" then
				if info.kind == "slider" then
					local v = cfg[flag]
					if type(v) == "number" and readElementValue(info) ~= v then
						setSliderProgrammatic(flag, v)
					end
				elseif info.kind == "toggle" then
					if info.el.Value ~= cfg[flag] then
						setToggleProgrammatic(flag, cfg[flag])
					end
				elseif info.kind == "dropdown" then
					if info.el.Value ~= cfg[flag] then
						suppress += 1
						pcall(function()
							info.el:Select(cfg[flag])
						end)
						suppress -= 1
					end
				elseif info.kind == "keybind" then
					if info.el.Value ~= cfg[flag] then
						pcall(function()
							info.el:Set(cfg[flag])
						end)
					end
				end
			end
		end
	end

	local function applyRuntimeFromConfig()
		grandpaColor = COLOR_BY_NAME[cfg.espColor] or COLOR_PRESETS[1].color
		applyMenuKey()
		if elements.menuKey then
			elements.menuKey.lastValue = cfg.menuKey
		end
		if auto.running and not cfg.autoClickEnabled then
			stopAutomation("Idle - automation is off.")
		elseif not auto.running and cfg.autoEnabled then
			cfg.autoEnabled = false
			setToggleProgrammatic("autoEnabled", false)
		end
		
		if not fish.running and cfg.fishEnabled then
			cfg.fishEnabled = false
			setToggleProgrammatic("fishEnabled", false)
		end
		if not leverState.running and cfg.leverAutoEnabled then
			cfg.leverAutoEnabled = false
			setToggleProgrammatic("leverAutoEnabled", false)
		end
		if not heaven.running and cfg.heavenAutoEnabled then
			cfg.heavenAutoEnabled = false
			setToggleProgrammatic("heavenAutoEnabled", false)
		end
		if not moneyFarm.running then
			for _, flag in ipairs({ "moneyFarmDepths", "moneyFarmLivingGarden", "moneyFarmCastaway" }) do
				if cfg[flag] then
					cfg[flag] = false
					setToggleProgrammatic(flag, false)
				end
			end
		end
		if not apollo.running and cfg.apolloAutoEnabled then
			cfg.apolloAutoEnabled = false
			setToggleProgrammatic("apolloAutoEnabled", false)
		end
		if not fang.running and cfg.fangAutoEnabled then
			cfg.fangAutoEnabled = false
			setToggleProgrammatic("fangAutoEnabled", false)
		end
		if not newYears.running and cfg.newYearsAutoTubes then
			cfg.newYearsAutoTubes = false
			setToggleProgrammatic("newYearsAutoTubes", false)
		end
		if not newYears.nessie.running and cfg.newYearsNessieAuto then
			cfg.newYearsNessieAuto = false
			setToggleProgrammatic("newYearsNessieAuto", false)
		end
		if not tryhard.running and cfg.tryhardAutoEnabled then
			cfg.tryhardAutoEnabled = false
			setToggleProgrammatic("tryhardAutoEnabled", false)
		end
		if refreshESP then
			refreshESP()
		end
		syncHarpoonRange(cfg.espRangeAuto == true, false)
		if refreshStatsUI then
			refreshStatsUI()
		end
		if refreshDetectedUI then
			refreshDetectedUI()
		end
		if refreshStatusUI then
			refreshStatusUI()
		end
	end

	local saveToken = 0

	saveConfigNow = function()
		if not configObj then
			return false
		end
		local ok, err = pcall(function()
			configObj:Save()
		end)
		if not ok then
			log("Config save failed:", err)
			return false
		end
		return true
	end

	scheduleSave = function()
		if not running or not configObj then
			return
		end
		saveToken += 1
		local token = saveToken
		task.delay(0.6, function()
			if not running or token ~= saveToken then
				return
			end
			saveConfigNow()
		end)
	end

	reloadConfigFromDisk = function()
		if not configObj then
			notify("Config unavailable", "Config manager is not available in this environment.", "triangle-alert", 4, false)
			return
		end
		if type(isfile) == "function" and not isfile(configObj.Path) then
			notify("No saved config", "Press Save config now first to create the file.", "triangle-alert", 4, false)
			return
		end
		configLoading = true
		local ok, result, err = pcall(function()
			return configObj:Load()
		end)
		task.wait(0.25)
		configLoading = false
		if not ok or result == false then
			local msg = tostring(ok and (err or result) or result)
			notify("Load failed", msg, "triangle-alert", 5, false)
			return
		end
		syncConfigFromElements()
		applyRuntimeFromConfig()
		notify("Config loaded", "Saved settings were applied.", "folder-open", 3, false)
	end

	resetConfigDefaults = function()
		if auto.running or cfg.autoEnabled then
			stopAutomation("Idle - automation is off.")
		end
		if fish.running then
			stopAutoFish("Auto Fish is off.")
		end
		if leverState.running then
			stopLeverAuto()
		end
		if heaven.running and stopHeavenAuto then
			stopHeavenAuto(true)
		end
		if moneyFarm.running and stopMoneyFarm then
			stopMoneyFarm("Defaults restored", true)
		end
		if apollo.running and stopApolloAuto then
			stopApolloAuto("Defaults restored", true)
		end
		if fang.running and stopFangAuto then
			stopFangAuto("Defaults restored", true)
		end
		if tryhard.running and tryhard.stop then
			tryhard.stop("Defaults restored")
		end
		suppress += 1
		for flag, info in pairs(elements) do
			local default = DEFAULTS[flag]
			cfg[flag] = default
			if info.kind == "slider" then
				setSliderProgrammatic(flag, default)
			elseif info.kind == "dropdown" then
				pcall(function()
					info.el:Select(default)
				end)
			elseif info.kind == "keybind" then
				pcall(function()
					info.el:Set(default)
				end)
			elseif info.kind == "toggle" then
				setToggleProgrammatic(flag, default)
			end
		end
		suppress -= 1
		applyRuntimeFromConfig()
		saveConfigNow()
		notify("Defaults restored", "Every setting is back to its default value.", "rotate-ccw", 3, false)
	end

	
	
	
	configLoading = true
	if Window.ConfigManager then
		local okCfg, cfgResult = pcall(function()
			return Window.ConfigManager:CreateConfig(CONFIG_NAME, true)
		end)
		if okCfg and cfgResult then
			configObj = cfgResult
			if configInfo then
				configInfo:SetDesc("Auto-save: on  |  File: " .. tostring(configObj.Path))
			end
		else
			configLoading = false
			if configInfo then
				configInfo:SetDesc("Config manager unavailable: " .. tostring(cfgResult))
			end
		end
	else
		configLoading = false
		if configInfo then
			configInfo:SetDesc("Config manager unavailable (executor lacks file access).")
		end
	end

	
	api.Unload = function()
		if not running then
			return
		end
		running = false
		auto.running = false
		cfg.autoEnabled = false
		
		if configObj then
			pcall(function()
				configObj:Save()
			end)
		end
		
		if fang.running and stopFangAuto then
			pcall(stopFangAuto, "Unloaded", true)
		end
		if apollo.running and stopApolloAuto then
			pcall(stopApolloAuto, "Unloaded", true)
		end
		if newYears.running and stopNewYearsTubes then
			pcall(stopNewYearsTubes, "Unloaded")
		end
		if newYears.nessie.running and newYears.stopNessie then
			pcall(newYears.stopNessie, "Unloaded")
		end
		if tryhard.running and tryhard.stop then
			pcall(tryhard.stop, "Unloaded")
		end
		if moneyFarm.running and stopMoneyFarm then
			pcall(stopMoneyFarm, "Unloaded", true)
		end
		if fish.running and stopAutoFish then
			pcall(stopAutoFish, "Unloaded")
		end
		if leverState.running and stopLeverAuto then
			pcall(stopLeverAuto)
		end
		if heaven.running and stopHeavenAuto then
			pcall(stopHeavenAuto, true)
		end
		if leverState.moved and leverState.savedCF then
			local char = LocalPlayer.Character
			if char and char.Parent then
				pcall(function()
					char:PivotTo(leverState.savedCF)
				end)
			end
			leverState.moved = false
		end
		if hudDestroy then
			pcall(hudDestroy)
		end
		
		if auto.restoreAfterAttempt then
			pcall(auto.restoreAfterAttempt, true)
		end
		
		if moduleState.cleanupESP then
			pcall(moduleState.cleanupESP)
		end
		
		for _, conn in ipairs(connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(connections)
		table.clear(auto.cooldowns)
		
		local win = Window
		Window = nil
		if win then
			pcall(function()
				win:Destroy()
			end)
		end
		if loader then
			local ld = loader
			loader = nil
			pcall(function()
				ld:Destroy()
			end)
		end
		if genv[SCRIPT_KEY] == api then
			genv[SCRIPT_KEY] = nil
		end
		log("Unloaded.")
	end

	api.Refresh = function()
		if refreshESP then
			refreshESP()
		end
		if refreshDetectedUI then
			refreshDetectedUI()
		end
	end
	api.Start = function()
		startAutomation()
	end
	api.Stop = function()
		stopAutomation()
	end
	api.Toggle = function()
		if auto.running then
			stopAutomation()
		else
			startAutomation()
		end
	end
	api.StartFish = function()
		if fang.running and stopFangAuto then
			stopFangAuto("Auto Fish started manually", true)
		end
		if moneyFarm.running and stopMoneyFarm then
			stopMoneyFarm("Auto Fish started manually", true)
		end
		if apollo.running and stopApolloAuto then
			stopApolloAuto("Auto Fish started manually", true)
		end
		startAutoFish()
	end
	api.StopFish = function()
		if fang.running and stopFangAuto then
			stopFangAuto("Auto Fish stopped")
		elseif moneyFarm.running and stopMoneyFarm then
			stopMoneyFarm("Auto Fish stopped")
		elseif apollo.running and stopApolloAuto then
			stopApolloAuto("Auto Fish stopped")
		else
			stopAutoFish()
		end
	end
	api.ToggleFish = function()
		if fang.running and stopFangAuto then
			stopFangAuto("Auto Fish stopped")
		elseif moneyFarm.running and stopMoneyFarm then
			stopMoneyFarm("Auto Fish stopped")
		elseif apollo.running and stopApolloAuto then
			stopApolloAuto("Auto Fish stopped")
		elseif fish.running then
			stopAutoFish()
		else
			startAutoFish()
		end
	end
	api.StartLevers = function()
		startLeverAuto()
	end
	api.StopLevers = function()
		stopLeverAuto()
	end
	api.TeleportTo = function(player)
		teleportToPlayer(player)
	end
	api.StartAuroraHunt = function()
		if tpState.auroraStart then
			tpState.auroraStart()
		end
	end
	api.StopAuroraHunt = function()
		if tpState.auroraStop then
			tpState.auroraStop("Stopped")
		end
	end
	api.BuyAuroraTotemNow = function()
		if tpState.auroraBuyNow then
			return tpState.auroraBuyNow()
		end
	end
	api.Aurora = tpState.aurora
	api.TeleportToLocation = function(name)
		local target = tostring(name or "")
		for _, e in ipairs(tpState.locationData or {}) do
			if e.name == target or e.name:lower() == target:lower() then
				if tpState.tpSafeGo then
					return tpState.tpSafeGo(e.x, e.y, e.z, e.name)
				end
			end
		end
		return false
	end
	api.TeleportToNpc = function(name)
		local target = tostring(name or "")
		local tl = target:lower()
		for _, e in ipairs(tpState.npcData or {}) do
			if e.label == target or e.label:lower() == tl or e.label:lower():find("^" .. tl:gsub("([^%w])", "%%%1") .. " %(") then
				if tpState.tpSafeGo then
					return tpState.tpSafeGo(e.x, e.y, e.z, e.label)
				end
			end
		end
		return false
	end
	api.Locations = tpState.locationData
	api.Npcs = tpState.npcData
	api.StartHeaven = function()
		startHeavenAuto()
	end
	api.StopHeaven = function()
		stopHeavenAuto()
	end
	api.RefreshHeaven = function()
		refreshHeavenProgress()
	end
	api.StartMoneyFarm = function(method)
		startMoneyFarm(method or "living")
	end
	api.StopMoneyFarm = function()
		stopMoneyFarm()
	end
	api.StartApollo = function()
		startApolloAuto()
	end
	api.StopApollo = function()
		stopApolloAuto()
	end
	api.RefreshApollo = function()
		refreshApolloProgress()
	end
	api.StartForgottenFang = function()
		startFangAuto()
	end
	api.StopForgottenFang = function()
		stopFangAuto()
	end
	api.RefreshForgottenFang = function()
		refreshFangProgress()
	end
	api.OpenForgottenFangBench = function()
		return openFangCraftBench()
	end
	api.TeleportToForgottenFangSpot = function()
		return fangTeleportToSpot()
	end
	api.StartTubeHunt = function()
		startNewYearsTubes()
	end
	api.StopTubeHunt = function()
		stopNewYearsTubes("Stopped")
	end
	api.RefreshTubeHunt = function()
		return refreshNewYearsStatus(true)
	end
	api.StartNessieHunt = function()
		newYears.startNessie()
	end
	api.StopNessieHunt = function()
		newYears.stopNessie("Stopped")
	end
	api.StartTryhard = function()
		if tryhard.start then
			tryhard.start()
		end
	end
	api.StopTryhard = function()
		if tryhard.stop then
			tryhard.stop("Stopped")
		end
	end
	api.RefreshTryhard = function()
		if tryhard.refresh then
			return tryhard.refresh(true)
		end
	end
	api.SetTryhardSpot = function()
		if tryhard.captureSpot then
			return tryhard.captureSpot(true)
		end
	end
	api.SetTryhardHuntSpot = function()
		if tryhard.captureHuntSpot then
			return tryhard.captureHuntSpot(true)
		end
	end
	api.StartRelicFarm = function()
		if tryhard.relicStart then
			tryhard.relicStart()
		end
	end
	api.StopRelicFarm = function()
		if tryhard.relicStop then
			tryhard.relicStop("Stopped")
		end
	end
	api.BuyCosmicRelics = function()
		if tryhard.relicBuyNow then
			return tryhard.relicBuyNow()
		end
	end
	api.LootFallenStars = function()
		if tryhard.relicLootNow then
			return tryhard.relicLootNow()
		end
	end
	api.RelicFarm = tryhard.relic
	api.LeverTargets = function()
		return leverEspState.list
	end
	api.SaveConfig = function()
		return saveConfigNow()
	end
	api.LoadConfig = reloadConfigFromDisk
	api.ResetConfig = resetConfigDefaults
	api.Config = cfg
	api.State = auto
	api.Stats = stats
	api.Fish = fish
	api.FishStats = fishStats
	api.Heaven = heaven
	api.MoneyFarm = moneyFarm
	api.Apollo = apollo
	api.Fang = fang
	api.Nuke = nuke
	api.NewYears = newYears
	api.Nessie = newYears.nessie
	api.Tryhard = tryhard
	api.Elements = elements
	api.Window = Window
	api.Version = "1.9.0"
	genv[SCRIPT_KEY] = api

	
	applyMenuKey()
	if elements.menuKey then
		elements.menuKey.lastValue = cfg.menuKey
	end
	refreshESP()
	initialScanDone = true
	syncHarpoonRange(false, true)
	updateHarpoonUI()
	refreshDetectedUI()
	refreshStatusUI()
	refreshStatsUI()
	if createHUD then
		pcall(createHUD)
	end
	if refreshPlayerList then
		pcall(refreshPlayerList, true)
	end
	if refreshLeverTargets then
		pcall(refreshLeverTargets, true)
	end

	
	task.spawn(function()
		if moduleState.ensure then
			moduleState.ensure()
		end
	end)

	
	connections[#connections + 1] = LocalPlayer.CharacterAdded:Connect(function()
		task.delay(0.75, function()
			if not running then
				return
			end
			refreshESP()
			syncHarpoonRange(false, true)
			updateHarpoonUI()
			refreshDetectedUI()
		end)
	end)

	
	if configObj then
		task.delay(0.9, function()
			if not running then
				configLoading = false
				return
			end
			syncConfigFromElements()
			configLoading = false
			applyRuntimeFromConfig()
			log("Config ready:", tostring(configObj.Path))
		end)
	else
		configLoading = false
	end

	
	task.spawn(function()
		local lastStatus = 0
		local lastDetected = 0
		local lastHarpoon = 0
		local lastPlayers = os.clock()
		local lastLevers = 0
		local lastRescan = os.clock()
		while running do
			task.wait(0.5)
			if running then
				local now = os.clock()

				
				local info = elements.menuKey
				if info and info.kind == "keybind" then
					local value = info.el.Value
					if type(value) == "string" and value ~= info.lastValue then
						local okK, keyCode = pcall(function()
							return Enum.KeyCode[value]
						end)
						if okK and typeof(keyCode) == "EnumItem" then
							info.lastValue = value
							cfg.menuKey = value
							applyMenuKey()
							scheduleSave()
						else
							pcall(function()
								info.el:Set(info.lastValue)
							end)
							notify("Key not supported", "Choose a keyboard key for the menu toggle.", "triangle-alert", 4, false)
						end
					end
				end

				if now - lastStatus >= 0.5 then
					lastStatus = now
					refreshStatusUI()
					refreshStatsUI()
				end
				if now - lastDetected >= 1.0 then
					lastDetected = now
					refreshDetectedUI()
				end
				if now - lastHarpoon >= 1.0 then
					lastHarpoon = now
					syncHarpoonRange(false, true)
					updateHarpoonUI()
				end
				if now - lastRescan >= 4.0 then
					lastRescan = now
					refreshESP()
				end
				if now - lastLevers >= 1.5 then
					lastLevers = now
					if refreshLeverTargets then
						pcall(refreshLeverTargets, false)
					end
				end
				if now - lastPlayers >= 4.0 then
					lastPlayers = now
					if refreshPlayerList then
						pcall(refreshPlayerList, false)
					end
				end
			end
		end
	end)

	
	if loader then
		loader:SetStage(0.97, "Ready")
		local waitStart = os.clock()
		while loader and loader.alive and loader:GetProgress() < 0.95 and os.clock() - waitStart < 0.9 do
			task.wait(0.03)
		end
		if loader then
			loader:SetStage(1.0, "Loaded  Â·  enjoy!")
		end
		task.wait(0.25)
		local ld = loader
		loader = nil
		if ld then
			ld:FadeOut(0.45)
		end
	end

	log("Loaded. Press RightShift to toggle the menu; Unload is in Settings.")
end
