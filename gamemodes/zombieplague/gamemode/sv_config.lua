local ZP = ZombiePlague
local ZombieKnifeSound = ZP.ZombieKnifeSound
local ConvarManager = ZP.ConvarManager

ZP.ALLOWED_PREFIX = {
	"zm_",
	"ze_",
	"zp_"
}
local ALLOWED_PREFIX = ZP.ALLOWED_PREFIX

ZP.AdminHumanPlayerModel = "models/player/combine_super_soldier.mdl"
local AdminHumanPlayerModel = ZP.AdminHumanPlayerModel
ZP.AdminZombiePlayerModel = "models/player/zombie_soldier.mdl"
local AdminZombiePlayerModel = ZP.AdminZombiePlayerModel

ZP.NemesisClass = {
		Health = 5000,
		Speed = 270,
		RunSpeed = 270,
		CrouchedSpeed = 0.5,
		Gravity = 0.5,
		Ability = false,
		PlayerModel = "models/player/zombie_soldier.mdl"
	}
local NemesisClass = ZP.NemesisClass
ZP.SurvivorClass = {
		Health = 250,
		Speed = 270,
		RunSpeed = 230,
		CrouchedSpeed = 0.4,
		Gravity = 0.8,
		PlayerModel = "models/player/combine_super_soldier.mdl"
	}
local SurvivorClass = ZP.SurvivorClass

---------------------------------Sounds---------------------------------
ZP.FallDamageSounds = {"zombieplague/zombie_fall1.mp3"} -- For Zombies
local FallDamageSounds = ZP.FallDamageSounds
ZP.BurnDamageSounds = {"zombieplague/zombie_burn3.mp3",
	"zombieplague/zombie_burn4.mp3",
	"zombieplague/zombie_burn5.mp3",
	"zombieplague/zombie_burn6.mp3",
	"zombieplague/zombie_burn7.mp3"} -- For Zombies
local BurnDamageSounds = ZP.BurnDamageSounds

ZP.GenericDamageSounds = {"npc/zombie/zombie_pain1.wav",
	"npc/zombie/zombie_pain2.wav",
	"npc/zombie/zombie_pain3.wav",
	"npc/zombie/zombie_pain5.wav",
	"npc/zombie/zombie_pain6.wav"} -- For Zombies
local GenericDamageSounds = ZP.GenericDamageSounds

ZP.NemesisDamageSounds = {"zombieplague/nemesis_pain1.mp3",
	"zombieplague/nemesis_pain2.mp3",
	"zombieplague/nemesis_pain3.mp3"}
local NemesisDamageSounds = ZP.NemesisDamageSounds

ZP.InfectionSounds = {"zombieplague/zombie_infec1.mp3",
	"zombieplague/zombie_infec2.mp3",
	"zombieplague/zombie_infec3.mp3"}
local InfectionSounds = ZP.InfectionSounds

ZP.CureSounds = {"items/smallmedkit1.wav"}
local CureSounds = ZP.CureSounds

ZP.HumanWinSounds = {
	"zombieplague/win_humans1.mp3",
	"zombieplague/win_humans2.mp3"
}
local HumanWinSounds = ZP.HumanWinSounds

ZP.ZombieWinSounds = {
	"zombieplague/win_zombies1.mp3",
	"zombieplague/win_zombies2.mp3",
	"zombieplague/win_zombies3.mp3"
}
local ZombieWinSounds = ZP.ZombieWinSounds

ZP.DrawSounds = {
	"ambient/atmosphere/cave_hit1.wav",
	"ambient/atmosphere/cave_hit2.wav",
	"ambient/atmosphere/cave_hit3.wav",
	"ambient/atmosphere/cave_hit4.wav",
	"ambient/atmosphere/cave_hit5.wav",
	"ambient/atmosphere/cave_hit6.wav"
}
local DrawSounds = ZP.DrawSounds

ZP.ZombieDeathSounds = {
	"npc/zombie/zombie_die1.wav",
	"npc/zombie/zombie_die2.wav",
	"npc/zombie/zombie_die3.wav",
	"npc/zombie/zombie_pain4.wav"
}
local ZombieDeathSounds = ZP.ZombieDeathSounds

ZP.ZombieIdle = {
	"zombieplague/zombie_brains1.mp3",
	"zombieplague/zombie_brains2.mp3"
}
local ZombieIdle = ZP.ZombieIdle

ZP.ZombieMadnessSounds = {
	"zombieplague/zombie_madness1.mp3"
}
local ZombieMadnessSounds = ZP.ZombieMadnessSounds

ZP.HumanTaunts = {}
local HumanTaunts = ZP.HumanTaunts

ZP.HumanDrownSounds = {
	"player/pl_drown1.wav",
	"player/pl_drown2.wav",
	"player/pl_drown3.wav"
}
local HumanDrownSounds = ZP.HumanDrownSounds

ZP.ZombieDrownSounds = {
	"player/pl_drown1.wav",
	"player/pl_drown2.wav",
	"player/pl_drown3.wav"
}
local ZombieDrownSounds = ZP.ZombieDrownSounds

ZP.HumanSuffocateSound = {
	"player/pl_pain5.wav",
	"player/pl_pain6.wav",
	"player/pl_pain7.wav"
}
local HumanSuffocateSound = ZP.HumanSuffocateSound

ZP.ZombieSuffocateSound = {
	"player/pl_pain5.wav",
	"player/pl_pain6.wav",
	"player/pl_pain7.wav"
}
local ZombieSuffocateSound = ZP.ZombieSuffocateSound

ZP.CountDownSound = {
	"zombieplague/1_one.wav",
	"zombieplague/2_two.wav",
	"zombieplague/3_three.wav",
	"zombieplague/4_four.wav",
	"zombieplague/5_five.wav",
	"zombieplague/6_six.wav",
	"zombieplague/7_seven.wav",
	"zombieplague/8_eight.wav",
	"zombieplague/9_nine.wav",
	"zombieplague/10_ten.wav",
}
local CountDownSound = ZP.CountDownSound

ZP.UnfreezeSounds = {
	"radio/moveout.wav",
	"radio/locknload.wav",
	"radio/go.wav",
	"radio/com_go.wav"
}
local UnfreezeSounds = ZP.UnfreezeSounds

ZP.NIGHTVISION_ON_SOUND = "zombieplague/nightvision.mp3"
local NIGHTVISION_ON_SOUND = ZP.NIGHTVISION_ON_SOUND
ZP.NIGHTVISION_OFF_SOUND = "zombieplague/nightvision.mp3"
local NIGHTVISION_OFF_SOUND = ZP.NIGHTVISION_OFF_SOUND

for k = 1, #ZombieKnifeSound do
	local SoundPath = ZombieKnifeSound[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #ZombieMadnessSounds do
	local SoundPath = ZombieMadnessSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #FallDamageSounds do
	local SoundPath = FallDamageSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #BurnDamageSounds do
	local SoundPath = BurnDamageSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #GenericDamageSounds do
	local SoundPath = GenericDamageSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #InfectionSounds do
	local SoundPath = InfectionSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #CureSounds do
	local SoundPath = CureSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #HumanWinSounds do
	local SoundPath = HumanWinSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #ZombieWinSounds do
	local SoundPath = ZombieWinSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #DrawSounds do
	local SoundPath = DrawSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #ZombieDeathSounds do
	local SoundPath = ZombieDeathSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #HumanTaunts do
	local SoundPath = HumanTaunts[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #NemesisDamageSounds do
	local SoundPath = NemesisDamageSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #ZombieIdle do
	local SoundPath = ZombieIdle[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #HumanDrownSounds do
	local SoundPath = HumanDrownSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #ZombieDrownSounds do
	local SoundPath = ZombieDrownSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #HumanSuffocateSound do
	local SoundPath = HumanSuffocateSound[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #ZombieSuffocateSound do
	local SoundPath = ZombieSuffocateSound[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #CountDownSound do
	local SoundPath = CountDownSound[k]
	resource.AddFile("sound/" .. SoundPath)
end
for k = 1, #UnfreezeSounds do
	local SoundPath = UnfreezeSounds[k]
	resource.AddFile("sound/" .. SoundPath)
end

resource.AddFile("sound/" .. NIGHTVISION_ON_SOUND)
resource.AddFile("sound/" .. NIGHTVISION_OFF_SOUND)

---------------------------------Sounds---------------------------------
-------------------------------Ammo Pack--------------------------------
ConvarManager:CreateConVar("zp_ap_total", 1, 8, "cvar used to set how many ammo packs humans will win after cause x damage.")
ConvarManager:CreateConVar("zp_ap_damage", 500, 8, "cvar used to set how much damage humans should cause to earn zp_ap_total ammo packs, set 0 to disable.")

ConvarManager:CreateConVar("zp_ap_zombies", 1, 8, "cvar used to set if Zombies should earn ammo packs when infected players.")
ConvarManager:CreateConVar("zp_ap_zombies_total", 4, 8, "cvar used to set the amount of ammo packs the zombie will win after infect a player.")

ConvarManager:CreateConVar("zp_ap_kill_human", 5, 8, "cvar used to set how many ammo packs player will win if killed an human.")
ConvarManager:CreateConVar("zp_ap_kill_zombie", 2, 8, "cvar used to set how many ammo packs player will win if killed a zombie.")
-------------------------------Ammo Pack--------------------------------
-----------------------------Point system-------------------------------
ConvarManager:CreateConVar("zp_point_damage_amount_to_point", 2000, 8, "cvar used to set how much damage humans should cause to earn zp_point_amount_received points, set 0 to disable.")
ConvarManager:CreateConVar("zp_point_amount_received", 1, 8, "cvar used to set how many points a human will receive after causing X damage.")
ConvarManager:CreateConVar("zp_point_points_per_zombie_kill", 1, 8, "cvar used to set how many points a human will receive after killing a zombie.")
ConvarManager:CreateConVar("zp_point_points_per_human_kill", 1, 8, "cvar used to set how many points a zombie will receive after killing a human.")
ConvarManager:CreateConVar("zp_point_points_per_infection", 1, 8, "cvar used to set how many points a zombie will receive after infecting a human.")
ConvarManager:CreateConVar("zp_point_points_per_cure", 1, 8, "cvar used to set how many points a human will receive after curing a zombie.")
ConvarManager:CreateConVar("zp_point_negative_points_per_suicide", 1, 8, "cvar used to set how many points someone who suicided will be penalized.")
-----------------------------Point system-------------------------------
---------------------------------Configs--------------------------------
ConvarManager:CreateConVar("zp_realistic_mode", 0, 8, "cvar used to set realistic mode on Zombie Plague.")

ConvarManager:CreateConVar("zp_infiniteammo", 1, 8, "cvar used to set infinite ammo on Zombie Plague.")

ConvarManager:CreateConVar("zp_nemesis_health_mode", 1, 8, "cvar used to set nemesis' health mode.")
ConvarManager:CreateConVar("zp_nemesis_health_player", 500, 8, "cvar used to set how much health nemesis will earn per player.")
ConvarManager:CreateConVar("zp_nemesis_health", 5000, 8, "cvar used to the health of nemesis.")
ConvarManager:CreateConVar("zp_nemesis_override_player_mode", 0, 8, "cvar used to set if nemesis' player model will be a fixed model")

ConvarManager:CreateConVar("zp_survivor_health_mode", 1, 8, "cvar used to set survivor's health mode.")
ConvarManager:CreateConVar("zp_survivor_health_player", 50, 8, "cvar used to set how much health survivor will earn per player.")
ConvarManager:CreateConVar("zp_survivor_health", 300, 8, "cvar used to the health of survivor.")
ConvarManager:CreateConVar("zp_survivor_override_player_mode", 0, 8, "cvar used to set if survivor's player model will be a fixed model")

ConvarManager:CreateConVar("zp_zombie_footstep", 1, 8, "cvar used to set if zombies will emit footstep sounds.")
ConvarManager:CreateConVar("zp_zombie_screen_filter", 1, 8, "cvar used to set if zombie will have a \"red\" effect in his screen")

ConvarManager:CreateConVar("zp_admin_human_model", 0, 8, "cvar used to set if admin will receive a special human player model.")
ConvarManager:CreateConVar("zp_admin_zombie_model", 0, 8, "cvar used to set if admin will receive a special zombie player model.")

ConvarManager:CreateConVar("zp_voice_all", 1, 8, "cvar used to set if players will hear other team players.")
ConvarManager:CreateConVar("zp_can_hear_death", 1, 8, "cvar used to set if players will hear death players")
ConvarManager:CreateConVar("zp_chat_all", 1, 8, "cvar used to set if players will read other team players.")
ConvarManager:CreateConVar("zp_can_see_death", 0, 8, "cvar used to set if players will read death players")

ConvarManager:CreateConVar("zp_maps_to_vote", 7, 8, "cvar used to set how many maps will be displayed on votemap")
ConvarManager:CreateConVar("zp_map_prop_damage_multiplier", 1, 8, "cvar used to set the map prop multiplier")

ConvarManager:CreateConVar("zp_nemesis_earn", 0, 8, "cvar used to set if nemesis will earn class atributes")
ConvarManager:CreateConVar("zp_survivor_earn", 0, 8, "cvar used to set if survivor will earn class atributes")
