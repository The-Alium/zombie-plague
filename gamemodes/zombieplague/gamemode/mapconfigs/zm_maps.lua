local ZP = ZombiePlague
local MapConfig = ZP.MapConfig

MapConfig.Prefix = "zm_"
MapConfig.Start = function()
	RunConsoleCommand("sv_defaultdeployspeed", 2)
end