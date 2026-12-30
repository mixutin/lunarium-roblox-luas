local api = getgenv().LunariumSpace
getgenv().__wfRunning = nil
if api then
	pcall(function() if api.MoneyFarm and api.MoneyFarm.running then api.StopMoneyFarm("reset") end end)
	pcall(function() api.StopFish() end)
	print("[fr] stopped; mf running=", tostring(api.MoneyFarm and api.MoneyFarm.running), "earned=", tostring(api.MoneyFarm and api.MoneyFarm.earned))
end
