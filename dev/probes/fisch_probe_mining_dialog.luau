local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[md]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local lp = game.Players.LocalPlayer
-- pickaxe anywhere in RS
local hits = {}
for _, d in ipairs(rs:GetDescendants()) do
	if d.Name == "Pickaxe" and #hits < 12 then
		hits[#hits + 1] = d:GetFullName() .. " [" .. d.ClassName .. "]"
	end
end
log("RS Pickaxe-named:", #hits, table.concat(hits, " | "))
-- player's backpack Pickaxe
local pk = lp:FindFirstChild("Backpack") and lp.Backpack:FindFirstChild("Pickaxe")
if pk then
	log("bp Pickaxe", pk.ClassName, "#desc=" .. #pk:GetDescendants())
	local list = {}
	for _, d in ipairs(pk:GetDescendants()) do
		if d:IsA("LuaSourceContainer") then
			list[#list + 1] = d:GetFullName() .. " [" .. d.ClassName .. "]"
		elseif d:IsA("StringValue") or d:IsA("NumberValue") or d:IsA("BoolValue") then
			list[#list + 1] = d.Name .. "=" .. tostring(d.Value)
		end
		if #list > 20 then break end
	end
	log("Pickaxe contents:", table.concat(list, " | "))
	local attrs = {}
	for k, v in pairs(pk:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
	log("Pickaxe attrs:", table.concat(attrs, ","))
	for _, d in ipairs(pk:GetDescendants()) do
		if d:IsA("LuaSourceContainer") then
			local ok, src = pcall(decompile, d)
			if ok and type(src) == "string" then
				writefile("fisch_ref/Pickaxe_" .. d.Name .. ".lua", src)
				log("decompiled", d.Name, #src)
			end
		end
	end
end
-- dialog script
local dlg = rs.client.legacy.StarterPlayerScripts:FindFirstChild("Dialog")
if dlg then
	local ok, src = pcall(decompile, dlg)
	if ok and type(src) == "string" then
		writefile("fisch_ref/legacy_Dialog.lua", src)
		log("decompiled Dialog", #src)
	end
end
-- bytecode hits for DialogInteract / MiningService
local needles = { "DialogInteract", "MiningService", "NorthExp", "OreHitBox" }
local bh = {}
for _, root in ipairs({ rs:FindFirstChild("client"), rs:FindFirstChild("shared"), lp:FindFirstChild("PlayerScripts"), workspace }) do
	if root then
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("LuaSourceContainer") then
				local ok, bc = pcall(getscriptbytecode, d)
				if ok and type(bc) == "string" then
					for _, n in ipairs(needles) do
						if string.find(bc, n, 1, true) then
							bh[d] = (bh[d] or "") .. n .. ","
						end
					end
				end
			end
		end
	end
end
for d, n in pairs(bh) do
	log("HIT", d:GetFullName(), "->", n)
end
log("done")
