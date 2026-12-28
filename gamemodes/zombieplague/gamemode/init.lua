include("shared.lua")

local ZP = ZombiePlague
local RoundManager = ZP.RoundManager
local WeaponManager = ZP.WeaponManager
local ExtraItemsManager = ZP.ExtraItemsManager
local ClassManager = ZP.ClassManager
local MapManager = ZP.MapManager
local PModelsManager = ZP.PModelsManager

ZP.BOT_MODE = true
local BOT_MODE = ZP.BOT_MODE
resource.AddWorkshop("3830847704")

include("sv_utils.lua")
include("sv_commands.lua")
include("sv_convar.lua")
include("sv_config.lua")
include("sv_player.lua")
include("sv_message.lua")
include("sv_classmanager.lua")
include("sv_roundmanager.lua")
include("sv_eventmanager.lua")
include("sv_infectionmanager.lua")
include("sv_weaponmanager.lua")
include("sv_extraitems.lua")
include("sv_particlemanager.lua")
include("sv_votemap.lua")
include("sv_mapmanager.lua")
include("sv_bank.lua")
include("sv_bots.lua")
include("sv_resource_killicons.lua")
include("sv_PMmenu.lua")
include("sv_taunts.lua")

AddCSLuaFile("cl_taunts.lua")
AddCSLuaFile("rndx.lua")
AddCSLuaFile("shared.lua")
AddCSLuaFile("sh_bank.lua")
AddCSLuaFile("sh_roundmanager.lua")
AddCSLuaFile("sh_player.lua")
AddCSLuaFile("sh_playermanager.lua")
AddCSLuaFile("cl_hud.lua")
AddCSLuaFile("cl_language.lua")
AddCSLuaFile("cl_message.lua")
AddCSLuaFile("cl_player.lua")
AddCSLuaFile("cl_roundmanager.lua")
AddCSLuaFile("cl_menu.lua")
AddCSLuaFile("cl_particlemanager.lua")
AddCSLuaFile("cl_keymanager.lua")
AddCSLuaFile("cl_derma.lua")
AddCSLuaFile("cl_scoreboard.lua")
AddCSLuaFile("cl_voice_zp.lua")
AddCSLuaFile("cl_killfeed.lua")
AddCSLuaFile("sh_frontfire.lua")
AddCSLuaFile("cl_targetid.lua")
AddCSLuaFile("cl_safe_killicons.lua")
AddCSLuaFile("vgui/vgui_keybinding.lua")
AddCSLuaFile("vgui/vgui_hudcustomizer.lua")
AddCSLuaFile("cl_motd.lua")

hook.Add("PlayerDisconnected", "ZombiePlagueDisconnect", function(ply)
	RoundManager:RemovePlayerToPlay(ply)
end)
local function LoadZombiePlagueData()
	ClassManager:SearchClasses()
	RoundManager:SearchRounds()
	WeaponManager:SearchWeapons()
	ExtraItemsManager:Search()
	MapManager:SearchConfigs()
	PModelsManager:CheckAdditionalPMs()
end

hook.Add("Initialize", "ServerReady", LoadZombiePlagueData)
hook.Add("InitPostEntity", "ZPEnsureData", function()
	ClassManager:EnsureClasses()
	WeaponManager:EnsureWeapons()
	ExtraItemsManager:EnsureItems()
end)
net.Receive("RequestServerStatus", function(len, ply)

	local Status = RoundManager:GetServerStatus(ply)
	net.Start("SendServerStatus")
		net.WriteTable(Status)
	net.Send(ply)
end)

util.AddNetworkString("OpenZPMenu")
util.AddNetworkString("RequestServerStatus")
util.AddNetworkString("SendServerStatus")
util.AddNetworkString("OpenBackMenu")