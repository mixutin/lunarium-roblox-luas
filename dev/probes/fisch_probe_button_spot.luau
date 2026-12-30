local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[bs]", table.concat(parts, " "))
end
local rs = game.ReplicatedStorage
local ws = workspace
local lp = game.Players.LocalPlayer
local char = lp.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local function dump(inst, file)
	if not inst then
		log("missing", file)
		return
	end
	local ok, src = pcall(decompile, inst)
	if ok and type(src) == "string" then
		writefile("fisch_ref/" .. file, src)
		log("ok", file, #src)
	else
		log("fail", file, tostring(src))
	end
end
local npcmod = rs.shared.modules:FindFirstChild("character")
if npcmod then
	local m = npcmod:FindFirstChild("npc")
	dump(m, "shared_character_npc.lua")
end
if not (char and hrp) then
	log("no char")
	return
end
local saved = hrp.CFrame
local spots = {
	{ "Moosewood", Vector3.new(400, 137, 265) },
	{ "Roslit", Vector3.new(-1716, 150, 732) },
	{ "Forsaken", Vector3.new(-2566, 182, 1353) },
	{ "Snowcap", Vector3.new(2930, 282, 2594) },
	{ "AncientIsle", Vector3.new(5506, 148, -315) },
}
local cs = game:GetService("CollectionService")
for _, s in ipairs(spots) do
	char:PivotTo(CFrame.new(s[2]))
	task.wait(2.2)
	local found = {}
	for _, d in ipairs(ws:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			local parent = d.Parent
			local pp
			if parent and parent:IsA("BasePart") then
				pp = parent.Position
			elseif parent then
				local ok, pv = pcall(function() return parent:GetPivot().Position end)
				pp = ok and pv or nil
			end
			if pp and (pp - s[2]).Magnitude < 14 then
				local tags = {}
				local model = parent and parent:FindFirstAncestorWhichIsA("Model")
				if model then
					for _, t in ipairs(cs:GetTags(model)) do tags[#tags + 1] = t end
				end
				found[#found + 1] = d:GetFullName() .. " | obj=" .. tostring(d.ObjectText) .. " | act=" .. tostring(d.ActionText) .. " | en=" .. tostring(d.Enabled) .. " | pos=" .. string.format("%.1f,%.1f,%.1f", pp.X, pp.Y, pp.Z) .. " | model=" .. tostring(model and model:GetFullName()) .. " | tags=" .. table.concat(tags, ",")
			end
		end
	end
	log("SPOT " .. s[1] .. " prompts:", #found, table.concat(found, " || "))
	local t2 = {}
	for _, b in ipairs(cs:GetTagged("PuzzleButton")) do
		local ok, pv = pcall(function() return b:GetPivot().Position end)
		if ok and pv and (pv - s[2]).Magnitude < 25 then
			t2[#t2 + 1] = b:GetFullName() .. "@" .. tostring(pv)
		end
	end
	log("SPOT " .. s[1] .. " tagged PuzzleButton nearby:", #t2, table.concat(t2, " | "))
end
char:PivotTo(saved)
log("done")
