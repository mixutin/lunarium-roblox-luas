local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[pb]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local pb = rs.client.components.PuzzleButton
	local ok, src = pcall(decompile, pb)
	if ok and type(src) == "string" then
		writefile("fisch_ref/PuzzleButtonComponent.lua", src)
		log("decompiled PuzzleButton component", #src)
	else
		log("decompile failed", tostring(src))
	end
	-- full Red Energy Crystal requirements
	local lib = require(rs.shared.modules.library)
	local e = lib.fish["Red Energy Crystal"]
	local req = e and e.Requirements
	if type(req) == "table" then
		local function dump(t, prefix, depth)
			depth = depth or 0
			for k, v in pairs(t) do
				if type(v) == "table" then
					log(prefix .. tostring(k) .. " = {table}")
					if depth < 4 then dump(v, prefix .. "  ", depth + 1) end
				elseif type(v) == "function" then
					log(prefix .. tostring(k) .. " = function")
				else
					log(prefix .. tostring(k) .. " = " .. tostring(v))
				end
			end
		end
		dump(req, "  ")
	end
	-- check world for door/gates attributes
	local ws = workspace
	local north = ws.world and ws.world.map and ws.world.map:FindFirstChild("Northern Summit")
	if north then
		local function scan(inst, pfx, depth)
			for _, c in ipairs(inst:GetChildren()) do
				if c.Name:lower():find("shard") or c.Name:lower():find("door") or c.Name:lower():find("gate") then
					local attrs = {}
					for k, v in pairs(c:GetAttributes()) do attrs[#attrs + 1] = tostring(k) .. "=" .. tostring(v) end
					log(pfx .. c.Name, c.ClassName, table.concat(attrs, ","))
				end
				if depth < 3 then scan(c, pfx .. c.Name .. ".", depth + 1) end
			end
		end
		local puzzles = north:FindFirstChild("Puzzles")
		if puzzles then scan(puzzles, "Puzzles.", 0) end
	end
end)
log("done ok=", okAll, tostring(errAll))
