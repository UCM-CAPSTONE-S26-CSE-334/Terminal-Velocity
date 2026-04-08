local dataManager = {}

-- Store Profiles from Profile Store
dataManager.Profiles = {}

--[[ -- Example of having a function that modifies the data inside the profile store
function dataManager.addGold(player: Player, amount: number)
	local profile = dataManager.Profiles[player]
	if not profile then return end
	
	profile.Data.gold += amount
	player.leaderstats.gold.Value = profile.Data.gold
end]]

return dataManager
