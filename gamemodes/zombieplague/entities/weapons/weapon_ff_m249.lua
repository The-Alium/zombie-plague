AddCSLuaFile()
SWEP.Base 				= "weapon_ff_base"
SWEP.PrintName			= "FN M249"
SWEP.Author				= "denomito"
SWEP.Slot				= 2
SWEP.SlotPos			= 1
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.HoldType 			= "ar2"
SWEP.Spawnable				= true
SWEP.Category 			= "[FF] Counter-Strike: Source Weapons"
SWEP.KillfeedIcon 				= "weapons/icons/m249.png"

SWEP.SoundTableAuto 		= {
	{
		time = 0.50222778320313,
		song = {"Weapon_M249.Boxout"},
	},

	{
		time = 1.536865234375,
		song = {"Weapon_M249.Coverup"},
	},

	{
		time = 2.7063903808594,
		song = {"Weapon_M249.Boxin"},
	},

	{
		time = 3.3388977050781,
		song = {"Weapon_M249.Chain"},
	},

	{
		time = 4.539794921875,
		song = {"Weapon_M249.Coverdown"},
	},
}

SWEP.ViewModel			= Model("models/frontfire/weapons/cstrike/c_mach_m249para.mdl")
SWEP.WorldModel			= Model("models/weapons/w_mach_m249para.mdl")

SWEP.MoveSpeedMult = 1

SWEP.IconLetter = "z"
SWEP.KillIconAddFont = {"CSKillIcons", SWEP.IconLetter, color_white, 0.5}

SWEP.Primary.Sound			= Sound( "Weapon_m249.Single" )
SWEP.Primary.Damage			= 37
SWEP.Primary.DamageMin 		= 24
SWEP.Primary.NumShots		= 1
SWEP.Primary.ClipSize		= 250
SWEP.Primary.DefaultClip	= SWEP.Primary.ClipSize * 4
SWEP.Primary.MaxAmmoExt		= SWEP.Primary.ClipSize * 6
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "ammo_556x45"
SWEP.Primary.RPM 			= 750
SWEP.Primary.DistanceMin	= 700
SWEP.Primary.DistanceMax	= 1300

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2.5,    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
    [HITGROUP_LEFTARM] = 1,
    [HITGROUP_RIGHTARM] = 1,
}

SWEP.Primary.MaxViewPunch 		= Angle(-7, -7, 0)
SWEP.Primary.UsePatternPunch 	= true
SWEP.Primary.PatternPunch		= {
	Angle(-0.5, 0, 0),
	Angle(-0.5, 0, 0),
	Angle(-0.5, 0, 0),
	Angle(-0.5, 0, 0),
	Angle(-0.5, 0, 0),
	Angle(-0.5, -0.3, 0),
	Angle(-0.5, -0.3, 0),
	Angle(-0.5, -0.3, 0),
	Angle(-0.5, -0.3, 0),
	Angle(-0.5, -0.3, 0),
	Angle(-0.5, -0.3, 0),
	Angle(-0.5, -0.3, 0),
	Angle(-0.5, -0.3, 0),
	Angle(-0.5, -0.3, 0),
	Angle(-0.5, -0.3, 0),
	Angle(-0.5, 0.3, 0),
	Angle(-0.5, 0.3, 0),
	Angle(-0.5, 0.3, 0),
	Angle(-0.5, 0.3, 0),
	Angle(-0.5, 0.3, 0),
	Angle(-0.5, 0.3, 0),
	Angle(-0.5, 0.3, 0),
	Angle(-0.5, 0, 0),

}

SWEP.Primary.AddSpeadPerShot 	= 0.004
SWEP.Primary.MaxSpread 			= 0.02

