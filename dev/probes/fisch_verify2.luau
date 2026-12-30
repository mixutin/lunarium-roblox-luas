local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fv2]", table.concat(parts, " "))
end
local api = getgenv().LunariumSpace
local c = api and api.Config
log("preset=" .. tostring(c and c.fishPreset), "autoEquip=" .. tostring(c and c.fishAutoEquip), "autoShake=" .. tostring(c and c.fishAutoShake), "hud=" .. tostring(c and c.hudEnabled), "tpCheck=" .. tostring(c and c.tpCheckUnlock), "leverEsp=" .. tostring(c and c.leverEspEnabled))
local lp = game.Players.LocalPlayer
local char = lp.Character
local zoneVal = char and char:FindFirstChild("zone")
log("char", char and tostring(char:GetAttribute("CharacterState")) or "nil", "zone=" .. tostring(zoneVal and zoneVal.Value and zoneVal.Value.Name))
local raw = true
local hud = gethui() and gethui():FindFirstChild("LunariumStatusHUD")
if hud then
	local root = hud:FindFirstChild("Root")
	log("hud root visible=" .. tostring(root and root.Visible))
end
log("done")
