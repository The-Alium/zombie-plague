local ZP = ZombiePlague

AddCSLuaFile()
SWEP.Base 				= "weapon_ff_base"
SWEP.PrintName			= "HK MP5A3"
SWEP.Author				= "denomito"
SWEP.Slot				= 2
SWEP.SlotPos			= 1
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.HoldType 			= "ar2"
SWEP.Spawnable				= true
SWEP.ViewModel			= Model("models/weapons/cstrike/c_smg_mp5.mdl")
SWEP.WorldModel			= Model("models/weapons/w_smg_mp5.mdl")
SWEP.ViewModelOffsetPos = Vector(1.5, 2.5, 0)
SWEP.Category 			= "[FF] Counter-Strike: Source Weapons"
SWEP.KillfeedIcon 				= "weapons/icons/mp5a3.png"

ZP.FFCopySound("Weapon_MP5Navy.Clipout")
ZP.FFCopySound("Weapon_MP5Navy.Clipin")
ZP.FFCopySound("Weapon_MP5Navy.Slideback")

SWEP.SoundTableAuto = {
	{
		time = 0.33639526367188,
		song = {"FFWeapon_MP5Navy.Clipout"},
	},

	{
		time = 1.1866760253906,
		song = {"FFWeapon_MP5Navy.Clipin"},
	},

	{
		time = 2.2898254394531,
		song = {"FFWeapon_MP5Navy.Slideback"},
	},
}

SWEP.MuteSounds = {
	["Weapon_MP5Navy.Clipout"] = true,
	["Weapon_MP5Navy.Clipin"] = true,
	["Weapon_MP5Navy.Slideback"] = true,
}

SWEP.IconLetter = "x"
SWEP.KillIconAddFont = {"CSKillIcons", SWEP.IconLetter, color_white, 0.5}

SWEP.Primary.Sound			= Sound( "Weapon_MP5Navy.Single" )
SWEP.Primary.Damage			= 32
SWEP.Primary.DamageMin		= 23
SWEP.Primary.NumShots		= 1
SWEP.Primary.ClipSize		= 30
SWEP.Primary.DefaultClip	= 120
SWEP.Primary.MaxAmmoExt		= SWEP.Primary.ClipSize * 6
SWEP.Primary.Automatic		= true
SWEP.Primary.Ammo			= "ammo_9x19"
SWEP.Primary.RPM 			= 800
SWEP.Primary.DistanceMin	= 500
SWEP.Primary.DistanceMax	= 800
SWEP.Primary.DamageMin 		= 26
SWEP.Primary.PunchScale		= 0.028
SWEP.ArmorScale 			= 0.52

SWEP.KillReward 			= 700

SWEP.PenetrationMax 			= 2
SWEP.PenetrationPower 			= 16
SWEP.PenetrationDamageScale 	= 0.67

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 1,
    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
    [HITGROUP_LEFTARM] = 1,
    [HITGROUP_RIGHTARM] = 1,
}

SWEP.Primary.FireModes = {
	{
		Name = "Automatic",
		Automatic = true,
		ShotCount = 1,
		Delay = 0,
	},

	{
		Name = "Burst",
		Burst = true,
		ShotCount = 2,
		Delay = 0.12,
		SpreadScale = 1.5,
		XScale = 0.8,
		XScale = 0.8,
	},
}

SWEP.Primary.MaxViewPunch 		= Angle(-3, -1, 0)
SWEP.Primary.UsePatternPunch 	= true
SWEP.Primary.PatternPunch		= {
	Angle(-0.3, 0, 0),
	Angle(-0.3, 0, 0),
	Angle(-0.3, 0, 0),
	Angle(-0.3, 0, 0),
	Angle(-0.3, 0, 0),
	Angle(-0.3, 0, 0),
	Angle(-0.3, 0, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, -0.15, 0),
	Angle(-0.3, 0.15, 0),
	Angle(-0.3, 0.15, 0),
	Angle(-0.3, 0.15, 0),
	Angle(-0.3, 0.15, 0),
	Angle(-0.3, 0.15, 0),
	Angle(-0.3, 0, 0),

}

SWEP.Primary.AddSpeadPerShot 	= 0.0025
SWEP.Primary.MaxSpread 			= 0.01
SWEP.MoveAddSpreadWalk 			= 0.02

function SWEP:SecondaryAttack()
	if IsFirstTimePredicted() then
		self:ToggleFireMode()
	end

	return false
end

