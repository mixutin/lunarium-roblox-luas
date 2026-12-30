local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[tnt9]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local ws = workspace
local lp = game.Players.LocalPlayer

-- 1) AtlantisQuest folder in local player data (DataStore-backed mirror)
local ok, lpd = pcall(require, rs.client.modules.legacyLocalPlayerData)
if ok and lpd then
	local data = lpd.fetch()
	local aq = data and data:FindFirstChild("AtlantisQuest")
	log("AtlantisQuest", tostring(aq), aq and aq.ClassName or "")
	if aq then
		for _, c in ipairs(aq:GetChildren()) do
			local v = "?"
			if c:IsA("ValueBase") then
				v = tostring(c.Value)
			end
			local extra = ""
			if c:IsA("Folder") or c:IsA("Model") or c:IsA("Configuration") then
				local sub = {}
				for _, cc in ipairs(c:GetChildren()) do
					sub[#sub + 1] = cc.Name .. ":" .. cc.ClassName .. "=" .. tostring(cc:IsA("ValueBase") and cc.Value or "?")
				end
				extra = " sub{" .. table.concat(sub, ", ") .. "}"
			end
			log("  AQ child", c.Name, "[" .. c.ClassName .. "] =", v, extra)
		end
	end
	-- Quests folder for active Dead Mans Tale
	local quests = data and data:FindFirstChild("Quests")
	if quests then
		for _, q in ipairs(quests:GetChildren()) do
			local n = q.Name:lower()
			if n:find("dead") or n:find("tale") or n:find("lever") or n:find("tnt") then
				local sub = {}
				for _, cc in ipairs(q:GetChildren()) do
					sub[#sub + 1] = cc.Name .. "=" .. tostring(cc:IsA("ValueBase") and cc.Value or cc.ClassName)
				end
				log("  Quest", q.Name, table.concat(sub, ", "))
			end
		end
	end
end

-- 2) TNT template inside AtlantisClientSide
local acs = rs.client.content.firstsea.legacyScripts:FindFirstChild("AtlantisClientSide")
local tpl = acs and acs:FindFirstChild("TNT")
log("TNT template", tostring(tpl), tpl and tpl.ClassName or "")
if tpl then
	for _, d in ipairs(tpl:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			log("  tpl prompt", d:GetFullName(), "action=" .. tostring(d.ActionText), "obj=" .. tostring(d.ObjectText), "enabled=" .. tostring(d.Enabled), "hold=" .. tostring(d.HoldDuration))
		elseif d:IsA("BasePart") then
			log("  tpl part", d:GetFullName(), "pos=" .. tostring(d.Position), "size=" .. tostring(d.Size))
		end
	end
end

-- 3) folders with Lever in name in ReplicatedStorage / client
for _, d in ipairs(rs:GetDescendants()) do
	if d:IsA("LuaSourceContainer") and d.Name:lower():find("lever") then
		log("  rs script", d:GetFullName(), d.ClassName)
	end
end

-- 4) decompile DeadMansTale quest if exists
local q = rs.shared.modules:FindFirstChild("Quests")
local dmt = q and q:FindFirstChild("DeadMansTale")
if dmt then
	local okD, src = pcall(decompile, dmt)
	if okD and type(src) == "string" then
		writefile("fisch_ref/quest_DeadMansTale.lua", src)
		log("decompiled DeadMansTale", #src)
	end
end
log("done")
