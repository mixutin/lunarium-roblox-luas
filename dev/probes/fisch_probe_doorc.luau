local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[dc]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	for _, path in ipairs({
		{"client.components.Door", "fisch_ref/DoorComponent.lua"},
		{"client.initClient.Door", "fisch_ref/DoorInit.lua"},
		{"client.initClient.PuzzleButton", "fisch_ref/PuzzleButtonInit.lua"},
		{"client.components.NorthFinalPuzzle", "fisch_ref/NorthFinalPuzzleComponent.lua"},
	}) do
		local node = rs
		for _, part in ipairs(string.split(path[1], ".")) do
			node = node:FindFirstChild(part)
		end
		if node then
			local ok, src = pcall(decompile, node)
			if ok and type(src) == "string" then
				writefile(path[2], src)
				log("decompiled", path[1], #src)
			else
				log("failled", path[1], tostring(src))
			end
		else
			log("missing", path[1])
		end
	end
end)
log("done ok=", okAll, tostring(errAll))
