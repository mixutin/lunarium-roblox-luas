local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fp1]", table.concat(parts, " "))
end

log("place", game.PlaceId, "job", game.JobId)
local lp = game.Players.LocalPlayer
log("char", lp.Character and lp.Character.Name)
local char = lp.Character
if char then
	local tool = char:FindFirstChildOfClass("Tool")
	log("equipped tool", tool and tool.Name, tool and tool:GetAttribute("RodName"), tool and tool:GetAttribute("Type"))
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		log("humanoid pos", tostring(char:FindFirstChild("HumanoidRootPart") and char.HumanoidRootPart.Position))
	end
end
for _, t in ipairs(lp.Backpack:GetChildren()) do
	if t:IsA("Tool") then
		log("backpack tool", t.Name, "attrs:", (function()
			local p = {}
			for k, v in pairs(t:GetAttributes()) do
				p[#p + 1] = k .. "=" .. tostring(v)
			end
			return table.concat(p, ",")
		end)())
	end
end

local rs = game:GetService("ReplicatedStorage")
local net = rs:FindFirstChild("packages") and rs.packages:FindFirstChild("Net")
log("Net", net and net.ClassName)
if net then
	for _, c in ipairs(net:GetChildren()) do
		if c:IsA("Folder") then
			local names = {}
			for _, r in ipairs(c:GetChildren()) do
				if r.Name:match("FishingRod") or r.Name:match("Reel") or r.Name:match("Bobber") or r.Name:match("Fish") or r.Name:match("Rod") then
					names[#names + 1] = r.Name
				end
			end
			log("Net." .. c.Name .. " count", #c:GetChildren(), "matched", table.concat(names, ", "))
		end
	end
end

-- probe client modules
local client = rs:FindFirstChild("client")
local legacy = client and client:FindFirstChild("legacyControllers")
log("client", client and client.ClassName, "legacy", legacy and legacy.ClassName)
if legacy then
	for _, n in ipairs({ "ReelController", "FishingRodController", "RodController", "FishingController" }) do
		local m = legacy:FindFirstChild(n)
		log("legacy." .. n, m and m.ClassName)
	end
end
local init = client and client:FindFirstChild("initClient")
if init then
	for _, n in ipairs({ "ReelController", "FishingRodController", "RodController" }) do
		local m = init:FindFirstChild(n)
		log("initClient." .. n, m and m.ClassName)
	end
end

log("decompile", type(decompile), "writefile", type(writefile), "makefolder", type(makefolder))
