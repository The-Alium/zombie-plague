local ZP = ZombiePlague
local MapManager = ZP.MapManager

do
	local init = {Configs = {}}
	local _zp_dst = ZombiePlague.MapManager
	for _zp_k, _zp_v in pairs(init) do
		_zp_dst[_zp_k] = _zp_v
	end
end

function MapManager:SearchConfigs()
	local Files = file.Find("zombieplague/gamemode/mapconfigs/*.lua", "LUA")
	if Files then
		for k = 1, #Files do
			local File = Files[k]
			ZP.MapConfig = {}
			local MapConfig = ZP.MapConfig
			include("zombieplague/gamemode/mapconfigs/" .. File)
			if (MapConfig.Prefix or MapConfig.MapName) and MapConfig.Start then
				MapManager:AddMapConfig(MapConfig)
			end
		end
	end
end
function MapManager:AddMapConfig(MapConfig)
	MapManager.Configs[#MapManager.Configs + 1] = MapConfig
end
function MapManager:GetMapConfig(MapName)
	for k = 1, #MapManager.Configs do
		local MapConfig = MapManager.Configs[k]
		if MapConfig.MapName == MapName then
			return MapConfig
		end
	end
	for k = 1, #MapManager.Configs do
		local MapConfig = MapManager.Configs[k]
		if MapConfig.Prefix and string.StartWith(MapName, MapConfig.Prefix) then
			return MapConfig
		end
	end
	return nil
end

hook.Add("InitPostEntity", "LoadMapConfig", function()
	local SetupConfig = MapManager:GetMapConfig(game.GetMap())
	if SetupConfig then
		SetupConfig:Start()
	end
end)
