local function log(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[#parts + 1] = tostring(select(i, ...))
	end
	print("[rd2]", table.concat(parts, " "))
end
local okAll, errAll = pcall(function()
	local rs = game.ReplicatedStorage
	local ws = workspace
	local lp = game.Players.LocalPlayer
	local pg = lp:FindFirstChild("PlayerGui")
	local char = lp.Character
	local inter = ws.world and ws.world:FindFirstChild("interactables")
	local disp = inter and inter:FindFirstChild("Red Energy Crystal")
	local prompt
	if disp then
		for _, d in ipairs(disp:GetDescendants()) do
			if d:IsA("ProximityPrompt") then prompt = d; break end
		end
	end
	if not (prompt and char) then log("missing prompt/char"); return end
	local pos = disp:GetPivot().Position
	char:PivotTo(CFrame.new(pos + Vector3.new(0, 3, 3)))
	task.wait(1.0)
	pcall(fireproximityprompt, prompt)
	task.wait(1.2)
	local over = pg:FindFirstChild("over")
	local pui = over and over:FindFirstChild("prompt")
	log("promptUI", tostring(pui))
	if pui then
		for _, d in ipairs(pui:GetDescendants()) do
			if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then
				log("  text", d:GetFullName():sub(#pui:GetFullName() + 2), "=", tostring(d.Text):sub(1, 120))
			end
		end
		-- close it: click confirm (deny dialog ok)
		local confirm = pui:FindFirstChild("confirm")
		if confirm then
			pcall(function() firesignal(confirm.Activated) end)
			task.wait(0.3)
			pcall(function() firesignal(confirm.MouseButton1Click) end)
		end
	end
	-- inspect library item for Red Energy Crystal and FischUtils.CanPurchase
	local lib = require(rs.shared.modules.library)
	for _, tblName in ipairs({ "items", "fish" }) do
		local tbl = lib[tblName]
		if type(tbl) == "table" then
			for k, v in pairs(tbl) do
				local nm = type(v) == "table" and tostring(v.Name or k) or tostring(k)
				if nm:lower():find("red energy crystal") then
					log("library." .. tblName .. " key", tostring(k), "name", nm)
					if type(v) == "table" then
						local partsT = {}
						for kk, vv in pairs(v) do
							if type(vv) ~= "table" and type(vv) ~= "function" then
								partsT[#partsT + 1] = tostring(kk) .. "=" .. tostring(vv)
							else
								partsT[#partsT + 1] = tostring(kk) .. "={" .. type(vv) .. "}"
							end
						end
						log("  fields:", table.concat(partsT, " | "))
					end
				end
			end
		end
	end
	local fu = require(rs.shared.utils.FischUtils)
	log("FischUtils keys:", (function()
		local k = {}
		for key in pairs(fu) do k[#k + 1] = tostring(key) end
		return table.concat(k, ",")
	end)())
end)
log("done ok=", okAll, tostring(errAll))
