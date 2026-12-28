local ZP = ZombiePlague
local MapConfig = ZP.MapConfig
local TEAM_HUMANS = ZP.TEAM_HUMANS
local RoundManager = ZP.RoundManager
local ExtraItemsManager = ZP.ExtraItemsManager

MapConfig.Prefix = "ze_"
MapConfig.Start = function()
	RunConsoleCommand("zp_map_prop_damage_multiplier", 2)
	RunConsoleCommand("zp_round_time", 450)

	local OriginalBuyItem = ExtraItemsManager.BuyItem
	function ExtraItemsManager:BuyItem(ply, ExtraItem)
		if ply:Team() == TEAM_HUMANS then return end
		return OriginalBuyItem(self, ply, ExtraItem)
	end

	local OriginalOpenMenu = ExtraItemsManager.OpenExtraItemMenu
	function ExtraItemsManager:OpenExtraItemMenu(ply)
		if ply:Team() == TEAM_HUMANS then return end
		return OriginalOpenMenu(self, ply)
	end

	hook.Add("ZPNewRound", "ze_zombie_respawn", function()
		local AliveZombies = RoundManager:GetAliveZombies()
		for i = 1, #AliveZombies do
			local ply = AliveZombies[i]
			ply:Spawn()
		end
	end)
end
