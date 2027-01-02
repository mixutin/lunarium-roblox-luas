local genv = (type(getgenv) == "function" and getgenv()) or _G





local HUB_NAME = "lunarium"
local HUB_VERSION = "1.13.0"
local HUB_KEY = "LunariumHub"
local BASE_URL = "https://raw.githubusercontent.com/mixutin/lunarium-roblox-luas/main"
local HOST = string.match(BASE_URL, "^https?://(.+)$") or BASE_URL


local GAMES = {
	[3823781113] = { Name = "Saber Simulator", Path = "/games/sabersim.lua" },
	[138485390344924] = { Name = "Killstreak", Path = "/games/killstreak.lua" },
	[17625359962] = { Name = "Rivals", Path = "/games/rivals.lua" },
	[117398147513099] = { Name = "Rivals", Path = "/games/rivals.lua" },
	[128736949265057] = { Name = "Gakuran", Path = "/games/gakuran.lua" },
	[16732694052] = { Name = "Fisch", Path = "/games/fisch.lua" },
	[103535523451445] = { Name = "Knife For Animals", Path = "/games/knifeforanimals.lua" },
	[107778070777162] = { Name = "Steal An Egg", Path = "/games/stealanegg.lua" },
	[119411665146303] = { Name = "Snipe For Anime", Path = "/games/snipeforanime.lua" },
	[122446657157717] = { Name = "Sniper Arena", Path = "/games/sniperarena.lua" },
	[119259569670784] = { Name = "Sniper Arena", Path = "/games/sniperarena.lua" },
	[110301899020581] = { Name = "Drag a Zombie Home", Path = "/games/dragazombie.lua" },
	[132370404543881] = { Name = "Counter Duels", Path = "/games/counterduels.lua" },
	[99739404483021] = { Name = "Ascendia Online", Path = "/games/ascendia.lua" },
	[13796645198] = { Name = "Flashpoint", Path = "/games/flashpoint.lua" },
	[1537690962] = { Name = "Bee Swarm Simulator", Path = "/games/beeswarm.lua" },
}

local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print(string.format("[%s.hub] %s", HUB_NAME, table.concat(parts, " ")))
end


local previous = genv[HUB_KEY]
if type(previous) == "table" and type(previous.Destroy) == "function" then
	pcall(previous.Destroy)
end

local placeId = game.PlaceId
local gameInfo = GAMES[placeId]

genv[HUB_KEY] = {
	Version = HUB_VERSION,
	PlaceId = placeId,
	Game = gameInfo and gameInfo.Name or nil,
	Supported = gameInfo ~= nil,
	
	NoLoader = true,
	Destroy = function() end,
}

log(string.format("v%s starting for place %d (%s)", HUB_VERSION, placeId, gameInfo and gameInfo.Name or "unsupported"))

if not gameInfo then
	warn(string.format("[%s.hub] This game is not supported yet - PlaceId %d", HUB_NAME, placeId))
	return
end

local okFetch, source = pcall(function()
	return game:HttpGet(BASE_URL .. gameInfo.Path .. "?v=" .. os.time())
end)
if not okFetch or type(source) ~= "string" or #source < 32 then
	local reason = okFetch and "empty or short response" or tostring(source)
	log("Download failed:", reason)
	warn(string.format("[%s.hub] Download failed: %s%s (%s)", HUB_NAME, HOST, gameInfo.Path, reason))
	return
end

local compile = loadstring or load
local okCompile, chunk, compileErr = pcall(compile, source, "=" .. HUB_NAME .. "." .. gameInfo.Path)
if not okCompile or type(chunk) ~= "function" then
	local reason = okCompile and tostring(compileErr) or tostring(chunk)
	log("Compile failed:", reason)
	warn(string.format("[%s.hub] Compile error: %s", HUB_NAME, reason))
	return
end

local okRun, runErr = pcall(chunk)
if not okRun then
	log("Script error:", runErr)
	warn(string.format("[%s.hub] Script error: %s", HUB_NAME, tostring(runErr)))
	return
end

log(string.format("%s loaded successfully.", gameInfo.Name))
