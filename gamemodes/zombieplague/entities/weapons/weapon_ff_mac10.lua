AddCSLuaFile()
SWEP.Base 				= "weapon_ff_base"
SWEP.PrintName			= "Ingram MAC-10"
SWEP.Author				= "denomito"
SWEP.Slot				= 2
SWEP.SlotPos			= 1
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.HoldType 			= "ar2"
SWEP.Spawnable				= true
SWEP.ViewModel			= Model("models/frontfire/weapons/cstrike/c_smg_mac10.mdl")
SWEP.WorldModel			= Model("models/weapons/w_smg_mac10.mdl")
SWEP.Category 			= "[FF] Counter-Strike: Source Weapons"
SWEP.KillfeedIcon 				= "weapons/icons/mac10.png"
SWEP.KillfeedIconW = 1
SWEP.KillfeedIconH = 1

SWEP.SoundTableAuto = {
	{
		time = 0.69146728515625,
		song = {"Weapon_MAC10.Clipout"},
	},

	{
		time = 1.6026611328125,
		song = {"Weapon_MAC10.Clipin"},
	},

	{
		time = 2.5228271484375,
		song = {"Weapon_MAC10.Boltpull"},
	},

}

SWEP.IconLetter = "l"
SWEP.KillIconAddFont = {"CSKillIcons", SWEP.IconLetter, color_white, 0.5}

SWEP.Primary.Sound			= Sound( "Weapon_mac10.Single" )
SWEP.Primary.Damage			= 30
SWEP.Primary.DamageMin 		= 24
SWEP.Primary.NumShots		= 1
SWEP.Primary.ClipSize		= 30
SWEP.Primary.DefaultClip	= 120
SWEP.Primary.MaxAmmoExt		= SWEP.Primary.ClipSize * 6
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "ammo_11.43x23"
SWEP.Primary.RPM 			= 800
SWEP.Primary.DistanceMin	= 200
SWEP.Primary.DistanceMax	= 600
SWEP.Primary.PunchScale		= 0.032

SWEP.KillReward 			= 900

SWEP.PenetrationMax 			= 2
SWEP.PenetrationPower 			= 16
SWEP.PenetrationDamageScale 	= 0.62

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2.5,    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
    [HITGROUP_LEFTARM] = 1,
    [HITGROUP_RIGHTARM] = 1,
}

SWEP.Primary.MaxViewPunch 		= Angle(-2.5, -0.5, 0)
SWEP.Primary.UsePatternPunch 	= true
SWEP.Primary.PatternPunch		= {
	Angle(-0.5, 0, 0),
	Angle(-0.5, 0, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, -0.15, 0),
	Angle(-0.5, 0.24, 0),

}

SWEP.Primary.AddSpeadPerShot 	= 0.0025
SWEP.Primary.MaxSpread 			= 0.013
SWEP.MoveAddSpreadWalk 			= 0.02
