AddCSLuaFile()
SWEP.Base               = "weapon_ff_base"
SWEP.PrintName          = "AKM"
SWEP.Author             = "denomito"
SWEP.Slot               = 2
SWEP.SlotPos            = 1
SWEP.HoldType           = "ar2"
SWEP.Spawnable              = true
SWEP.Category           = "[FF] Counter-Strike: Source Weapons"
SWEP.Weight                 = 5
SWEP.AutoSwitchTo               = false
SWEP.AutoSwitchFrom             = false
SWEP.KillfeedIcon               = "weapons/icons/akm.png"

if CLIENT then
    SWEP.ViewModelCustomMaterial = "material/models/tfa_cso2/v/mach_m60/v_m60"
end

SWEP.SoundTableAuto         = {
    {
        time = 0.455810546875,
        song = {"Weapon_AK47.Clipout"},
    },

    {
        time = 1.650634765625,
        song = {"Weapon_AK47.Clipin"},
    },
}

SWEP.MoveSpeedMult = 1

SWEP.ViewModel          = Model("models/frontfire/weapons/cstrike/c_rif_ak47.mdl")
SWEP.WorldModel         = Model("models/weapons/w_rif_ak47.mdl")

SWEP.IconLetter = "b"
SWEP.KillIconAddFont = {"CSKillIcons", SWEP.IconLetter, color_white, 0.5}

SWEP.Primary.Sound          = Sound( "weapon_ak47.single" )
SWEP.Primary.Damage         = 38
-- SWEP.Primary.DamageZombie    = 38
SWEP.Primary.DamageMin      = 38
SWEP.Primary.NumShots       = 1
SWEP.Primary.ClipSize       = 30
SWEP.Primary.DefaultClip    = SWEP.Primary.ClipSize * 4
SWEP.Primary.MaxAmmoExt     = SWEP.Primary.ClipSize * 6
SWEP.Primary.Automatic      = true
SWEP.Primary.Ammo           = "ammo_762x39"
SWEP.Primary.RPM            = 600
SWEP.Primary.DistanceMin    = 650
SWEP.Primary.DistanceMax    = 900
SWEP.ViewPunchAnglesScale   = 4.7
SWEP.ArmorScale = 0.76
SWEP.WeaponBaseClass = "weapon_akm"

SWEP.PenetrationMax             = 4
SWEP.PenetrationPower           = 64
SWEP.PenetrationDamageScale     = 1

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2.5,    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
    [HITGROUP_LEFTARM] = 1,
    [HITGROUP_RIGHTARM] = 1,
}

SWEP.Primary.MaxViewPunch       = Angle(-2, -2, 0)
SWEP.Primary.UsePatternPunch    = true
SWEP.Primary.PatternPunch       = {
    Angle(-.2, 0, 0),
    Angle(-.3, 0, 0),
    Angle(-.37, 0, 0),
    Angle(-.37, 0, 0),
    Angle(-.37, 0, 0),
    Angle(-.37, -0.3, 0),
    Angle(-.37, -0.3, 0),
    Angle(-.37, -0.3, 0),
    Angle(-.37, -0.3, 0),
    Angle(-.37, -0.3, 0),
    Angle(-.37, 0.3, 0),
    Angle(-.37, 0.3, 0),
    Angle(-.37, 0.3, 0),
    Angle(-.37, 0.3, 0),
    Angle(-.37, 0.3, 0),
    Angle(-.37, 0.3, 0),
    Angle(-.37, 0.3, 0),
    Angle(-.37, 0.3, 0),
    Angle(-.37, 0.3, 0),


    Angle(-0.37, -0.3, 0),
}

SWEP.Primary.AddSpeadPerShot    = 0.004
SWEP.Primary.MaxSpread          = 0.024

