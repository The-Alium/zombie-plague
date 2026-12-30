AddCSLuaFile()
SWEP.Base               = "weapon_ff_base"
SWEP.PrintName          = "Galil AR"
SWEP.Author             = "denomito"
SWEP.Slot               = 2
SWEP.SlotPos            = 1
SWEP.AutoSwitchTo           = true
SWEP.AutoSwitchFrom         = true
SWEP.HoldType           = "ar2"
SWEP.Spawnable              = true
SWEP.Category           = "[FF] Counter-Strike: Source Weapons"
SWEP.ViewModelStandartFlip = true
SWEP.ViewModelFOV = 70
SWEP.ViewModelOffsetPos = Vector(0, -1, -0.5)
SWEP.KillfeedIcon               = "weapons/icons/galil.png"

SWEP.SoundTableAuto         = {
    {
        time = 0.43670649523847,
        song = {"Weapon_Galil.ClipOut"},
    },

    {
        time = 1.672483082395,
        song = {"Weapon_Galil.ClipIn"},
    },

    {
        time = 2.0858639790677,
        song = {"Weapon_Galil.BoltPull"},
    },
}

SWEP.MoveSpeedMult = 1

SWEP.ViewModel          = Model("models/frontfire/weapons/cstrike/c_rif_galil.mdl")
SWEP.WorldModel         = Model("models/weapons/w_rif_galil.mdl")

SWEP.IconLetter = "v"
SWEP.KillIconAddFont = {"CSKillIcons", SWEP.IconLetter, color_white, 0.5}

SWEP.Primary.Sound          = Sound( "Weapon_galil.Single" )
SWEP.Primary.Damage         = 30
SWEP.Primary.DamageMin      = 25
SWEP.Primary.NumShots       = 1
SWEP.Primary.ClipSize       = 35
SWEP.Primary.DefaultClip    = SWEP.Primary.ClipSize * 4
SWEP.Primary.MaxAmmoExt     = SWEP.Primary.ClipSize * 6
SWEP.Primary.Automatic      = true
SWEP.Primary.Ammo           = "ammo_556x45"
SWEP.Primary.RPM            = 600
SWEP.Primary.DistanceMin    = 400
SWEP.Primary.DistanceMax    = 900
SWEP.ArmorScale             = 0.65

SWEP.PenetrationMax             = 2
SWEP.PenetrationPower           = 64

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2.5,    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
    [HITGROUP_LEFTARM] = 1,
    [HITGROUP_RIGHTARM] = 1,
}

SWEP.Primary.MaxViewPunch       = Angle(-3.4, -2, 0)
SWEP.Primary.UsePatternPunch    = true
SWEP.Primary.PatternPunch       = {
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
    Angle(-0.5, 0.3, 0),
    Angle(-0.5, 0.3, 0),
    Angle(-0.5, 0.3, 0),
    Angle(-0.5, 0.3, 0),
    Angle(-0.5, 0.3, 0),
    Angle(-0.5, 0.3, 0),
    Angle(-0.5, 0.3, 0),
    Angle(-0.5, 0.3, 0),
    Angle(-0.5, 0.3, 0),
    Angle(-0.5, 0.3, 0),
    Angle(-0.5, 0.3, 0),
    Angle(-0.5, 0.3, 0),
    Angle(-0.5, 0.3, 0),
    Angle(-0.5, -0.3, 0),

}

SWEP.Primary.AddSpeadPerShot    = 0.0045
SWEP.Primary.MaxSpread          = 0.02

