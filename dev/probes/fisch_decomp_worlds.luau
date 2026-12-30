local rs = game:GetService("ReplicatedStorage")
local targets = {
	{ "ReplicatedStorage.shared.modules.Worlds", "zone_Worlds" },
}
for _, t in ipairs(targets) do
	local node = rs
	local okPath = true
	for part in string.gmatch(t[1], "[^%.]+") do
		if part ~= "ReplicatedStorage" then
			node = node and node:FindFirstChild(part)
			if not node then
				okPath = false
				break
			end
		end
	end
	if okPath and node then
		local ok, src = pcall(decompile, node)
		if ok and type(src) == "string" and #src > 0 then
			writefile("fisch_ref/" .. t[2] .. ".lua", src)
			print("[dw]", t[2], #src)
		else
			print("[dw]", t[2], "decompile fail", tostring(src))
		end
	else
		print("[dw]", t[2], "missing")
	end
end
-- inspect player data folder (Stats, ZonesExplored, etc.)
local lp = game.Players.LocalPlayer
local function dumpChildren(inst, label, depth)
	depth = depth or 0
	if depth > 1 or not inst then
		return
	end
	local out = {}
	for _, c in ipairs(inst:GetChildren()) do
		if c:IsA("ValueBase") then
			out[#out + 1] = c.Name .. "=" .. tostring(c.Value)
		else
			out[#out + 1] = c.Name .. "(" .. c.ClassName .. ")"
		end
	end
	print("[dw] " .. label .. ": " .. table.concat(out, ", "))
end
for _, c in ipairs(lp:GetChildren()) do
	if c:IsA("Folder") or c:IsA("Configuration") or c.ClassName == "Folder" then
		dumpChildren(c, "lp." .. c.Name, 0)
	end
end
local legacy = rs:FindFirstChild("client")
local mod = legacy and legacy:FindFirstChild("modules")
local lpd = mod and mod:FindFirstChild("legacyLocalPlayerData")
print("[dw] legacyLocalPlayerData", tostring(lpd))
if lpd then
	local ok, res = pcall(require, lpd)
	print("[dw] require lpd ok=", ok, type(res))
	if ok and type(res) == "table" then
		local names = {}
		for k in pairs(res) do
			names[#names + 1] = tostring(k)
		end
		print("[dw] lpd keys: " .. table.concat(names, ", "))
		local okF, fetched = pcall(function()
			return res.fetch()
		end)
		print("[dw] lpd.fetch ok=", okF, tostring(fetched))
		if okF and fetched then
			local names2 = {}
			for _, c in ipairs(fetched:GetChildren()) do
				names2[#names2 + 1] = c.Name .. "(" .. c.ClassName .. ")"
			end
			print("[dw] lpd data children: " .. table.concat(names2, ", "))
			local stats = fetched:FindFirstChild("Stats")
			if stats then
				local st = {}
				for _, c in ipairs(stats:GetChildren()) do
					if c:IsA("ValueBase") then
						st[#st + 1] = c.Name .. "=" .. tostring(c.Value)
					else
						st[#st + 1] = c.Name .. "(" .. c.ClassName .. ")"
					end
				end
				print("[dw] Stats: " .. table.concat(st, ", "))
			end
		end
	end
end
print("[dw] done")
