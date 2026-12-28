GM.Name 	= "Zombie Plague"
GM.Author 	= "The Fire Fuchs, DenDi85, Erick_Maksimets"
GM.Email 	= ""
GM.Website 	= ""

ZombiePlague = ZombiePlague or {}
local ZP = ZombiePlague

ZP.TEAM_HUMANS = 3
ZP.TEAM_ZOMBIES = 2

ZP.ZOMBIES_WIN = 1
ZP.HUMANS_WIN = 2
ZP.ROUND_DRAW = 3
ZP.HUMANWIN_TIMEOUT = 4

ZP.ROUND_WAITING_PLAYERS = 0
ZP.ROUND_STARTING_NEW_ROUND = 1
ZP.ROUND_PLAYING = 2
ZP.ROUND_ENDINGGAME = 3
ZP.ROUND_RESTARTING = 4
ZP.ROUND_VOTEMAP = 5
ZP.ROUND_CHANGING_MAP = 6
ZP.ROUND_CHOOSING_ZOMBIES = 7
ZP.ROUND_ENDINGROUND = 8

ZP.NIGHTVISION_COLOR = Color(0, 255, 0)
ZP.NEMESIS_COLOR = Color(255, 0, 0)
ZP.SURVIVOR_COLOR = Color(0, 0, 255)
ZP.HUMANS_COLOR = Color(71, 141, 255, 255)
ZP.ZOMBIES_COLOR = Color(255, 56, 56, 255)

ZP.ZombieKnifeSound = {
	"npc/zombie/claw_miss1.wav",
	"npc/zombie/claw_miss2.wav"
}

ZP.FALL_DMG_NONE = 0
ZP.FALL_DMG_ZOMBIES = 1
ZP.FALL_DMG_HUMANS = 2
ZP.FALL_DMG_ALL = 3

ZP.WMODE_NONE = 0
ZP.WMODE_INFINITE_CLIP = 1
ZP.WMODE_INFINITE = 2

ZP.WEAPON_PRIMARY = 1
ZP.WEAPON_SECONDARY = 2
ZP.WEAPON_MELEE = 3

ZP.ITEM_HUMAN = 0
ZP.ITEM_ZOMBIE = 1

ZP.HUD_TOP = 1
ZP.HUD_CENTER = 2
ZP.HUD_BOTTOM = 3
ZP.HUD_LEFT = 4
ZP.HUD_RIGHT = 5

ZP.WARNING_MESSAGE = 1
ZP.ERROR_MESSAGE = 2
ZP.INFO_MESSAGE = 3

ZP.ZOMBIE_KNIFE = "zp_weapon_fists"
ZP.INFECTION_BOMB = "zp_infection_grenade_thrower"
ZP.ANTIDOTE_GRENADE = "zp_antidote_grenade_thrower"
ZP.PUSH_GRENADE = "zp_push_grenade_thrower"

ZP.EXPLODE_ON_HIT_MODE = 0
ZP.ARM_ON_HIT_MODE = 1
ZP.TIME_MODE = 2

ZP.DEATH_NOTICE_FRIENDLY_VICTIM = 1
ZP.DEATH_NOTICE_FRIENDLY_ATTACKER = 2

ZP.IsOpenedMOTD = false
ZP.isEndGame = false
ZP.endCameraPos = nil
ZP.endCameraAng = nil

ZP.RoundManager = ZP.RoundManager or {}
ZP.PlayerManager = ZP.PlayerManager or {}
ZP.WeaponManager = ZP.WeaponManager or {}
ZP.ExtraItemsManager = ZP.ExtraItemsManager or {}
ZP.Utils = ZP.Utils or {}
ZP.Commands = ZP.Commands or {}
ZP.ConvarManager = ZP.ConvarManager or {}
ZP.ClassManager = ZP.ClassManager or {}
ZP.InfectionManager = ZP.InfectionManager or {}
ZP.MapManager = ZP.MapManager or {}
ZP.Bank = ZP.Bank or {}
ZP.ParticleEffectManager = ZP.ParticleEffectManager or {}
ZP.ZPVoteMap = ZP.ZPVoteMap or {}
ZP.PModelsManager = ZP.PModelsManager or {}
ZP.KeyManager = ZP.KeyManager or {}
ZP.HudManager = ZP.HudManager or {}
ZP.MMenu = ZP.MMenu or {}
ZP.Dictionary = ZP.Dictionary or {}
ZP.OptionMenu = ZP.OptionMenu or {}
ZP.HUDCustomizer = ZP.HUDCustomizer or {}
ZP.safe_killicon = ZP.safe_killicon or {}

local TEAM_HUMANS = ZP.TEAM_HUMANS
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES
local HUMANS_COLOR = ZP.HUMANS_COLOR
local ZOMBIES_COLOR = ZP.ZOMBIES_COLOR

function GM:CreateTeams()
	team.SetUp(TEAM_HUMANS, "Humans", HUMANS_COLOR, false)
 	team.SetUp(TEAM_ZOMBIES, "Zombies", ZOMBIES_COLOR, false)

	team.SetSpawnPoint(TEAM_ZOMBIES, "info_player_terrorist")
	team.SetSpawnPoint(TEAM_HUMANS, "info_player_counterterrorist")

	team.SetColor(TEAM_SPECTATOR, Color(255, 238, 0))
end

include("sh_roundmanager.lua")
include("sh_player.lua")
include("sh_bank.lua")
include("sh_playermanager.lua")
include("sh_frontfire.lua")
