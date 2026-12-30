local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local roots = {
	{ "RS", game:GetService("ReplicatedStorage") },
	{ "RF", game:GetService("ReplicatedFirst") },
	{ "SP", game:GetService("StarterPlayer") },
	{ "PS", LP:FindFirstChild("PlayerScripts") },
	{ "PG", LP:FindFirstChild("PlayerGui") },
	{ "WS", workspace },
}
local seen = {}
local lines = {}
local function add(d, rootName)
	if not d:IsA("LuaSourceContainer") then return end
	local ok, code = pcall(getscriptbytecode, d)
	local len = (ok and type(code) == "string") and #code or -1
	lines[#lines + 1] = string.format("%s\t%d\t%s", d.ClassName, len, d:GetFullName())
end
for _, pair in ipairs(roots) do
	local root = pair[2]
	if root then
		add(root, pair[1])
		for _, d in ipairs(root:GetDescendants()) do
			add(d, pair[1])
		end
	end
end
table.sort(lines)
local ok, err = pcall(writefile, "kfa_scripts.txt", table.concat(lines, "\n"))
print("[kf7] wrote lines=", #lines, "ok=", ok, tostring(err))
