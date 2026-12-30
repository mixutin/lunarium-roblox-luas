local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do parts[#parts + 1] = tostring(select(i, ...)) end
	print("[fgo]", table.concat(parts, " "))
end
local RS = game:GetService("ReplicatedStorage")
local net = RS:FindFirstChild("packages") and RS.packages:FindFirstChild("Net")
if net then
	local names = {}
	for _, c in ipairs(net:GetChildren()) do
		local n = c.Name:lower()
		if n:find("rod") or n:find("craft") then names[#names + 1] = c.Name .. ":" .. c.ClassName:sub(1, 6) end
	end
	table.sort(names)
	log("net rod/craft remotes(" .. #names .. "): " .. table.concat(names, ", "):sub(1, 1600))
end
local LP = game:GetService("Players").LocalPlayer
local pg = LP:FindFirstChild("PlayerGui")
local craft = pg.hud and pg.hud.safezone and pg.hud.safezone.crafting
if craft then
	local mod = craft:FindFirstChild("craftingclient") and craft.craftingclient:FindFirstChild("CraftingController")
	log("controller module:", tostring(mod))
	if mod then
		local ok, m = pcall(require, mod)
		log("require ok=", ok, type(m))
		if ok and type(m) == "table" then
			local keys = {}
			for k, v in pairs(m) do keys[#keys + 1] = tostring(k) .. ":" .. type(v) end
			table.sort(keys)
			log("controller keys:", table.concat(keys, ", "):sub(1, 500))
		end
	end
	local target
	for _, c in ipairs(craft.items.Rods:GetChildren()) do
		if c:IsA("ImageButton") and c.Name == "Rod Of The Forgotten Fang" then target = c break end
	end
	local function conns(obj, sig)
		if type(getconnections) ~= "function" then return "no getconnections" end
		local ok, cs = pcall(getconnections, obj[sig])
		if not ok then return "err" end
		return tostring(#cs)
	end
	if target then
		log("target conns Activated=", conns(target, "Activated"), "MouseButton1Click=", conns(target, "MouseButton1Click"), "MouseButton1Down=", conns(target, "MouseButton1Down"))
	end
	if craft.preview and craft.preview.Craft then
		local b = craft.preview.Craft
		log("craft conns Activated=", conns(b, "Activated"), "MouseButton1Click=", conns(b, "MouseButton1Click"), "MouseButton1Down=", conns(b, "MouseButton1Down"))
	end
end
