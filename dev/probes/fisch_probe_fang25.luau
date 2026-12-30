local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgp]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local net = RS:FindFirstChild("packages") and RS.packages:FindFirstChild("Net")
if net then
	local names = {}
	for _, c in ipairs(net:GetChildren()) do
		local n = c.Name:lower()
		if n:find("craft") or n:find("recipe") or n:find("rod") then
			if not n:find("fishingrod") then names[#names + 1] = c.Name .. ":" .. c.ClassName:sub(1, 6) end
		end
	end
	table.sort(names)
	log("remotes craft/recipe/rod(" .. #names .. "): " .. table.concat(names, " | "))
end
