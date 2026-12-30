local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fpw]", table.concat(parts, " "))
end
log("writefile", type(writefile), "makefolder", type(makefolder), "isfolder", type(isfolder), "listfiles", type(listfiles), "delfile", type(delfile))
log("workspace", tostring(workspace and workspace.Name))
for _, p in ipairs({ "fisch_ref_test.txt", "fisch_ref/test.txt", "./fisch_ref/test.txt" }) do
	local ok, err = pcall(writefile, p, "hello")
	log("write", p, tostring(ok), tostring(err))
end
local ok, err = pcall(makefolder, "fisch_ref")
log("makefolder rel", tostring(ok), tostring(err))
local ok2, err2 = pcall(writefile, "fisch_ref/test2.txt", "hello2")
log("write after mk", tostring(ok2), tostring(err2))
if type(isfolder) == "function" then
	log("isfolder fisch_ref", tostring(isfolder("fisch_ref")))
end
if type(listfiles) == "function" then
	local ok3, files = pcall(listfiles, "fisch_ref")
	log("listfiles", tostring(ok3), type(files) == "table" and table.concat(files, ",") or tostring(files))
end
