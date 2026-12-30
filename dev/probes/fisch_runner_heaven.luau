local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[run]", table.concat(parts, " "))
end
local api = getgenv().LunariumSpace
log("api", type(api), api and api.Version)
if type(api) == "table" then
	local ok, err = pcall(function()
		api.RefreshHeaven()
	end)
	log("refresh", ok, tostring(err))
	task.wait(1.5)
end
if type(api) == "table" and api.StartHeaven then
	local ok, err = pcall(api.StartHeaven)
	log("StartHeaven", ok, tostring(err))
else
	log("StartHeaven missing")
end
