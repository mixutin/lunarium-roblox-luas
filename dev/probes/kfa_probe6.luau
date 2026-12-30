local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[kf6]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local okW, errW = pcall(writefile, "kfa_probe_test.txt", "hello from kfa " .. os.time())
log("writefile ok=", okW, "err=", tostring(errW))
local okG, code = pcall(getscriptbytecode, RS.Shared.Game.KnifeCatalog)
log("getscriptbytecode KnifeCatalog ok=", okG, "type=", type(code), "len=", okG and type(code) == "string" and #code or tostring(code))
if okG and type(code) == "string" then
	local okB, b64 = pcall(function() return base64.encode(code) end)
	log("base64 encode ok=", okB, "len=", okB and #b64 or tostring(b64))
	local okW2, errW2 = pcall(writefile, "kfa_KnifeCatalog.b64", b64 or "")
	log("write base64 ok=", okW2, tostring(errW2))
end
log("getscriptbytecode type=", type(getscriptbytecode), "writefile type=", type(writefile))
-- where might files go? try listing via listfiles if exists
log("listfiles=", type(listfiles), "isfile=", type(isfile), "isfolder=", type(isfolder))
if type(listfiles) == "function" then
	local okL, files = pcall(listfiles)
	if okL and type(files) == "table" then log("listfiles count=", #files, "first=", table.concat(files, ", "):sub(1, 300)) end
end
