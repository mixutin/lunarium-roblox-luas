local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[tnt4]", table.concat(parts, " "))
end
log("fireproximityprompt", type(fireproximityprompt), "firesignal", type(firesignal), "fireclickdetector", type(fireclickdetector), "firetouchinterest", type(firetouchinterest))
local rs = game.ReplicatedStorage
for _, path in ipairs({
	{ "client.legacyControllers.ProximityPromptController", "tnt_ProximityPromptController" },
	{ "client.components.ActivatorClient", "tnt_ActivatorClient" },
}) do
	local node = rs
	for part in string.gmatch(path[1], "[^%.]+") do
		node = node and node:FindFirstChild(part)
	end
	if node then
		local ok, src = pcall(decompile, node)
		if ok and type(src) == "string" then
			writefile("fisch_ref/" .. path[2] .. ".lua", src)
			log("decompiled", path[2], #src)
		else
			log("decompile fail", path[2], tostring(src))
		end
	else
		log("missing", path[1])
	end
end
log("done")
