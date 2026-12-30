local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[fshake]", table.concat(parts, " "))
end

local rs = game:GetService("ReplicatedStorage")
local lp = game.Players.LocalPlayer
local ctrlScript = rs.client.legacyControllers.LureShakeController
local kids = {}
for _, c in ipairs(ctrlScript:GetChildren()) do
	kids[#kids + 1] = c.Name .. ":" .. c.ClassName
end
log("ctrl children", table.concat(kids, ", "))
local ok, ctrl = pcall(require, ctrlScript)
log("require", tostring(ok), type(ctrl))

local okStart, errStart = pcall(function()
	ctrl:StartMinigame({ seed = 777, initialTimer = 8, ShakePower = 1, ShakeScale = 1 })
end)
log("StartMinigame", tostring(okStart), tostring(errStart))
task.wait(0.2)

local function dumpGui(tag)
	local pg = lp.PlayerGui
	local su = pg:FindFirstChild("shakeui")
	if not su then
		log(tag, "no shakeui")
		return nil
	end
	local sz = su:FindFirstChild("safezone")
	local list = {}
	for _, c in ipairs(sz:GetChildren()) do
		list[#list + 1] = string.format("%s[%s] pos=%s abs=(%.0f,%.0f) size=(%.0f,%.0f) vis=%s", c.Name, c.ClassName, tostring(c.Position), c.AbsolutePosition.X, c.AbsolutePosition.Y, c.AbsoluteSize.X, c.AbsoluteSize.Y, tostring(c.Visible))
	end
	log(tag, "safezone:", table.concat(list, " | "))
	return su
end

local su = dumpGui("after-start")
local sz = su and su:FindFirstChild("safezone")
local btn = nil
if sz then
	for _, c in ipairs(sz:GetChildren()) do
		if c:IsA("GuiButton") then
			btn = c
			break
		end
	end
	if not btn then
		for _, c in ipairs(sz:GetChildren()) do
			if c.Name ~= "shakeProgress" then
				btn = c
				break
			end
		end
	end
end
if not btn then
	log("no button found")
	return
end
log("button", btn.Name, btn.ClassName, "ancestry", btn:GetFullName())
local firstPos = tostring(btn.Position)
local firstAbs = btn.AbsolutePosition
local changes = 0
local actCount = 0
local conn
-- can't intercept game's connection; just fire and watch position
for i = 1, 8 do
	local okF, errF = pcall(firesignal, btn.Activated)
	task.wait(0.32)
	local pos = tostring(btn.Position)
	local abs = btn.AbsolutePosition
	local moved = pos ~= firstPos or abs ~= firstAbs
	if i == 1 then
		log("fire1", tostring(okF), tostring(errF), "pos", pos, "abs", string.format("(%.0f,%.0f)", abs.X, abs.Y), "moved", tostring(moved))
	end
	if moved then
		changes += 1
		firstPos = tostring(btn.Position)
		firstAbs = abs
		log("fire" .. i, "moved ->", pos, string.format("(%.0f,%.0f)", abs.X, abs.Y))
	end
	if not btn.Parent then
		log("button destroyed at", i)
		break
	end
end
log("changes", changes)
-- Also test firing the safest: direct remote FireServer? skip; just cleanup locally
pcall(function()
	ctrl.Trove:Clean()
end)
task.wait(0.1)
log("after clean shakeui", tostring(lp.PlayerGui:FindFirstChild("shakeui") ~= nil))
