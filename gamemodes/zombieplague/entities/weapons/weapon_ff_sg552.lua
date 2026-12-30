AddCSLuaFile()
SWEP.Base               = "weapon_ff_base"
SWEP.PrintName          = "SIG SG552"
SWEP.Author             = "denomito"
SWEP.Slot               = 2
SWEP.SlotPos            = 1
SWEP.AutoSwitchTo           = true
SWEP.AutoSwitchFrom         = true
SWEP.HoldType           = "ar2"
SWEP.Spawnable              = true
SWEP.Category           = "[FF] Counter-Strike: Source Weapons"
SWEP.KillfeedIcon               = "weapons/icons/sg552.png"
SWEP.SoundTableAuto         = {
    {
        time = 0.45696779596619,
        song = {"Weapon_SG552.ClipOut"},
    },

    {
        time = 1.670536183985,
        song = {"Weapon_SG552.ClipIn"},
    },

    {
        time = 2.4572616745718,
        song = {"Weapon_SG552.BoltPull"},
    },
}

SWEP.ViewModelStandartFlip      = true
SWEP.ViewModelFOV = 75

SWEP.ViewModel          = Model("models/frontfire/weapons/cstrike/c_rif_sg552.mdl")
SWEP.WorldModel         = Model("models/weapons/w_rif_sg552.mdl")

SWEP.MoveSpeedMult = 1

SWEP.IconLetter = "A"
SWEP.KillIconAddFont = {"CSKillIcons", SWEP.IconLetter, color_white, 0.5}

SWEP.Primary.Sound          = Sound( "Weapon_sg552.Single" )
SWEP.Primary.Damage         = 33
SWEP.Primary.DamageMin      = 27
SWEP.Primary.NumShots       = 1
SWEP.Primary.ClipSize       = 30
SWEP.Primary.DefaultClip    = 120
SWEP.Primary.MaxAmmoExt     = SWEP.Primary.ClipSize * 6
SWEP.Primary.Automatic      = true
SWEP.Primary.Ammo           = "ammo_556x45"
SWEP.Primary.RPM            = 720
SWEP.Primary.DistanceMin    = 700
SWEP.Primary.DistanceMax    = 1300
SWEP.ArmorScale                 = 0.85

SWEP.Secondary.ZoomNoCrosshair = false
SWEP.Secondary.ZoomNoDrawViewModel = false
-- SWEP.Secondary.ZoomDrawLines = true
-- SWEP.Secondary.ScopeMaterial = FF_WEAPON_MATERIAL_SCOPE_NORMAL
SWEP.Secondary.Zoom = {0.8}

SWEP.PenetrationMax             = 2
SWEP.PenetrationPower           = 64

SWEP.ViewModelOffsetPos = Vector( 1.5, 1, 0 )

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2.5,    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
    [HITGROUP_LEFTARM] = 1,
    [HITGROUP_RIGHTARM] = 1,
}

SWEP.Primary.MaxViewPunch       = Angle(-2.8, -5, 0)
SWEP.Primary.UsePatternPunch    = true
SWEP.Primary.PatternPunch       = {
    Angle(-0.27, 0, 0),
    Angle(-0.27, 0, 0),
    Angle(-0.27, 0, 0),
    Angle(-0.27, 0, 0),
    Angle(-0.27, 0, 0),
    Angle(-0.27, 0.2, 0),
    Angle(-0.27, 0.2, 0),
    Angle(-0.27, 0.2, 0),
    Angle(-0.27, 0, 0),
    Angle(-0.27, 0, 0),
    Angle(-0.27, 0, 0),
    Angle(-0.27, 0, 0),
    Angle(-0.27, 0, 0),
    Angle(-0.27, -0.3, 0),
    Angle(-0.27, -0.3, 0),
    Angle(-0.27, -0.3, 0),
    Angle(-0.27, -0.3, 0),
    Angle(-0.27, -0.3, 0),
    Angle(-0.27, 0.3, 0),
    Angle(-0.27, 0.3, 0),
    Angle(-0.27, 0.3, 0),
    Angle(-0.27, 0.3, 0),
    Angle(-0.27, 0.3, 0),
    Angle(-0.27, 0, 0),
}

SWEP.Primary.AddSpeadPerShot    = 0.0017
SWEP.Primary.MaxSpread          = 0.023

SWEP.Secondary.ZoomRPMScale = 1.6

function SWEP:SecondaryAttack()
    self:ToggleScope()
    return false
end

