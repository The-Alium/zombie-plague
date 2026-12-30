ZOMBIE_KNIFE = "zp_weapon_fists"

INFECTION_BOMB = "zp_infection_grenade_thrower"
ANTIDOTE_GRENADE = "zp_antidote_grenade_thrower"
PUSH_GRENADE = "weapon_ff_grenade_zombie"
PUSH_GRENADE_CONTACT = "weapon_ff_grenade_zombie_contact"
PUSH_GRENADE_RESPAWN = 25
PUSH_GRENADE_RESPAWN_CONTACT = 25

ALLOWED_PREFIX = {
    "zm_",
    "ze_",
    "zp_"
}

AdminHumanPlayerModel = "models/player/combine_super_soldier.mdl"
AdminZombiePlayerModel = "models/player/zombie_soldier.mdl"

NemesisClass = {
    Health = 5000,
    Speed = 270,
    RunSpeed = 270,
    CrouchedSpeed = 0.5,
    Gravity = 0.5,
    Ability = false,
    PlayerModel = "models/player/zombie_soldier.mdl"
}
SurvivorClass = {
    Health = 250,
    Speed = 270,
    RunSpeed = 230,
    CrouchedSpeed = 0.4,
    Gravity = 0.8,
    PlayerModel = "models/player/combine_super_soldier.mdl"
}

---------------------------------Sounds---------------------------------
RoundStartMusic = Sound "zombieplague_de/music2.mp3"

FallDamageSounds = { "zombieplague/zombie_fall1.mp3" } -- For Zombies
BurnDamageSounds = {
    "zombieplague_de/zombie/zombi_hurt_01.wav",
    "zombieplague_de/zombie/zombi_hurt_02.wav",
} -- For Zombies

GenericDamageSounds = {
    "zombieplague_de/zombie/zombi_hurt_01.wav",
    "zombieplague_de/zombie/zombi_hurt_02.wav",
} -- For Zombies

NemesisDamageSounds = {
    "zombieplague_de/zombie/metatronic_pain_hurt.wav",
}

InfectionSounds = {
    "zombieplague_de/human_death_01.wav",
    "zombieplague_de/human_death_02.wav",
}

CureSounds = { "items/smallmedkit1.wav" }

HumanWinSounds = {
    "zombieplague_de/win_human.mp3",
}

ZombieWinSounds = {
    "zombieplague_de/win_zombie.mp3",
}

DrawSounds = {
    "ambient/atmosphere/cave_hit1.wav",
    "ambient/atmosphere/cave_hit2.wav",
    "ambient/atmosphere/cave_hit3.wav",
    "ambient/atmosphere/cave_hit4.wav",
    "ambient/atmosphere/cave_hit5.wav",
    "ambient/atmosphere/cave_hit6.wav"
}

ZombieDeathSounds = {
    "zombieplague_de/zombie/zombi_death_1.wav",
    "zombieplague_de/zombie/zombi_death_2.wav",

}

ZombieIdle = {
    "zombieplague/zombie_brains1.mp3",
    "zombieplague/zombie_brains2.mp3"
}

ZombieMadnessSounds = {
    "zombieplague/zombie_madness1.mp3"
}

HumanTaunts = { }

HumanDrownSounds = {
    "player/pl_drown1.wav",
    "player/pl_drown2.wav",
    "player/pl_drown3.wav"
}

ZombieDrownSounds = {
    "player/pl_drown1.wav",
    "player/pl_drown2.wav",
    "player/pl_drown3.wav"
}

HumanSuffocateSound = {
    "player/pl_pain5.wav",
    "player/pl_pain6.wav",
    "player/pl_pain7.wav"
}

ZombieSuffocateSound = {
    "player/pl_pain5.wav",
    "player/pl_pain6.wav",
    "player/pl_pain7.wav"
}


UnfreezeSounds = {
    "radio/moveout.wav",
    "radio/locknload.wav",
    "radio/go.wav",
    "radio/com_go.wav"
}

NIGHTVISION_ON_SOUND = "zombieplague/nightvision.mp3"
NIGHTVISION_OFF_SOUND = "zombieplague/nightvision.mp3"

---------------------------------Sounds---------------------------------
-------------------------------Ammo Pack--------------------------------
ConvarManager:CreateConVar( "zp_ap_total", 1, 8, "cvar used to set how many ammo packs humans will win after cause x damage." )
ConvarManager:CreateConVar( "zp_ap_damage", 500, 8, "cvar used to set how much damage humans should cause to earn zp_ap_total ammo packs, set 0 to disable." )

ConvarManager:CreateConVar( "zp_ap_zombies", 1, 8, "cvar used to set if Zombies should earn ammo packs when infected players." )
ConvarManager:CreateConVar( "zp_ap_zombies_total", 4, 8, "cvar used to set the amount of ammo packs the zombie will win after infect a player." )

ConvarManager:CreateConVar( "zp_ap_kill_human", 5, 8, "cvar used to set how many ammo packs player will win if killed an human." )
ConvarManager:CreateConVar( "zp_ap_kill_zombie", 2, 8, "cvar used to set how many ammo packs player will win if killed a zombie." )
-------------------------------Ammo Pack--------------------------------
-----------------------------Point system-------------------------------
ConvarManager:CreateConVar( "zp_point_damage_amount_to_point", 2000, 8, "cvar used to set how much damage humans should cause to earn zp_point_amount_received points, set 0 to disable." )
ConvarManager:CreateConVar( "zp_point_amount_received", 1, 8, "cvar used to set how many points a human will receive after causing X damage." )
ConvarManager:CreateConVar( "zp_point_points_per_zombie_kill", 1, 8, "cvar used to set how many points a human will receive after killing a zombie." )
ConvarManager:CreateConVar( "zp_point_points_per_human_kill", 1, 8, "cvar used to set how many points a zombie will receive after killing a human." )
ConvarManager:CreateConVar( "zp_point_points_per_infection", 1, 8, "cvar used to set how many points a zombie will receive after infecting a human." )
ConvarManager:CreateConVar( "zp_point_points_per_cure", 1, 8, "cvar used to set how many points a human will receive after curing a zombie." )
ConvarManager:CreateConVar( "zp_point_negative_points_per_suicide", 1, 8, "cvar used to set how many points someone who suicided will be penalized." )
-----------------------------Point system-------------------------------
---------------------------------Configs--------------------------------
ConvarManager:CreateConVar( "zp_realistic_mode", 0, 8, "cvar used to set realistic mode on Zombie Plague." )

ConvarManager:CreateConVar( "zp_infiniteammo", 1, 8, "cvar used to set infinite ammo on Zombie Plague." )

ConvarManager:CreateConVar( "zp_nemesis_health_mode", 1, 8, "cvar used to set nemesis' health mode." )
ConvarManager:CreateConVar( "zp_nemesis_health_player", 500, 8, "cvar used to set how much health nemesis will earn per player." )
ConvarManager:CreateConVar( "zp_nemesis_health", 5000, 8, "cvar used to the health of nemesis." )
ConvarManager:CreateConVar( "zp_nemesis_override_player_mode", 0, 8, "cvar used to set if nemesis' player model will be a fixed model" )

ConvarManager:CreateConVar( "zp_survivor_health_mode", 1, 8, "cvar used to set survivor's health mode." )
ConvarManager:CreateConVar( "zp_survivor_health_player", 50, 8, "cvar used to set how much health survivor will earn per player." )
ConvarManager:CreateConVar( "zp_survivor_health", 300, 8, "cvar used to the health of survivor." )
ConvarManager:CreateConVar( "zp_survivor_override_player_mode", 0, 8, "cvar used to set if survivor's player model will be a fixed model" )

ConvarManager:CreateConVar( "zp_zombie_footstep", 1, 8, "cvar used to set if zombies will emit footstep sounds." )
ConvarManager:CreateConVar( "zp_zombie_screen_filter", 1, 8, "cvar used to set if zombie will have a \"red\" effect in his screen" )

ConvarManager:CreateConVar( "zp_admin_human_model", 0, 8, "cvar used to set if admin will receive a special human player model." )
ConvarManager:CreateConVar( "zp_admin_zombie_model", 0, 8, "cvar used to set if admin will receive a special zombie player model." )

ConvarManager:CreateConVar( "zp_voice_all", 1, 8, "cvar used to set if players will hear other team players." )
ConvarManager:CreateConVar( "zp_can_hear_death", 1, 8, "cvar used to set if players will hear death players" )
ConvarManager:CreateConVar( "zp_chat_all", 1, 8, "cvar used to set if players will read other team players." )
ConvarManager:CreateConVar( "zp_can_see_death", 0, 8, "cvar used to set if players will read death players" )

ConvarManager:CreateConVar( "zp_maps_to_vote", 7, 8, "cvar used to set how many maps will be displayed on votemap" )
ConvarManager:CreateConVar( "zp_map_prop_damage_multiplier", 1, 8, "cvar used to set the map prop multiplier" )

ConvarManager:CreateConVar( "zp_nemesis_earn", 0, 8, "cvar used to set if nemesis will earn class atributes" )
ConvarManager:CreateConVar( "zp_survivor_earn", 0, 8, "cvar used to set if survivor will earn class atributes" )
