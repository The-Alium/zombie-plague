AddCSLuaFile()
SWEP.Base               = "weapon_ff_base"
SWEP.PrintName          = "HK UMP-45"
SWEP.Author             = "denomito"
SWEP.Slot               = 2
SWEP.SlotPos            = 1
SWEP.AutoSwitchTo           = true
SWEP.AutoSwitchFrom         = true
SWEP.HoldType           = "ar2"
SWEP.Spawnable              = true
SWEP.ViewModel          = Model("models/frontfire/weapons/cstrike/c_smg_ump45.mdl")
SWEP.WorldModel         = Model("models/weapons/w_smg_ump45.mdl")
SWEP.Category           = "[FF] Counter-Strike: Source Weapons"
SWEP.KillfeedIcon               = "weapons/icons/ump45.png"
SWEP.SoundTableAuto = {
    {
        time = 0.72784423828125,
        song = {"Weapon_UMP45.Clipout"},
    },

    {
        time = 1.8112182617188,
        song = {"Weapon_UMP45.Clipin"},
    },

    {
        time = 2.6382446289063,
        song = {"Weapon_UMP45.Boltslap"},
    },

}

SWEP.IconLetter = "q"
SWEP.KillIconAddFont = {"CSKillIcons", SWEP.IconLetter, color_white, 0.5}

SWEP.Primary.Sound          = Sound( "Weapon_ump45.Single" )
SWEP.Primary.Damage         = 36
SWEP.Primary.DamageMin      = 26
SWEP.Primary.NumShots       = 1
SWEP.Primary.ClipSize       = 25
SWEP.Primary.DefaultClip    = SWEP.Primary.ClipSize * 4
SWEP.Primary.MaxAmmoExt     = SWEP.Primary.ClipSize * 6
SWEP.Primary.Automatic      = true
SWEP.Primary.Ammo           = "ammo_11.43x23"
SWEP.Primary.RPM            = 600
SWEP.Primary.DistanceMin    = 400
SWEP.Primary.DistanceMax    = 750
SWEP.Primary.DamageMin      = 26
SWEP.Primary.PunchScale     = 0.028
SWEP.ArmorScale             = 0.55
SWEP.ShellAttachment = 2

SWEP.PenetrationMax             = 2
SWEP.PenetrationPower           = 16
SWEP.PenetrationDamageScale     = 0.64

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2.5,    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
    [HITGROUP_LEFTARM] = 1,
    [HITGROUP_RIGHTARM] = 1,
}

SWEP.Primary.MaxViewPunch       = Angle(-2, -5, 0)
SWEP.Primary.UsePatternPunch    = true
SWEP.Primary.PatternPunch       = {
    Angle(-0.5, 0, 0),
    Angle(-0.5, 0, 0),
    Angle(-0.5, 0, 0),
    Angle(-0.5, 0, 0),
    Angle(-0.5, 0, 0),
    Angle(-0.5, 0, 0),
    Angle(-0.5, 0, 0),
    Angle(-0.5, 0, 0),
    Angle(-0.5, 0, 0),
    Angle(-0.5, 0, 0),
    Angle(-0.5, 0, 0),
    Angle(-0.5, 0, 0),
    Angle(-0.5, 0.15, 0),
    Angle(-0.5, 0.15, 0),
    Angle(-0.5, 0.15, 0),
    Angle(-0.5, 0.15, 0),
    Angle(-0.5, 0.15, 0),
    Angle(-0.5, 0.15, 0),
    Angle(-0.5, 0.15, 0),
    Angle(-0.5, 0.15, 0),
    Angle(-0.5, 0.15, 0),
    Angle(-0.5, 0.15, 0),
    Angle(-0.5, -0.15, 0),
    Angle(-0.5, -0.15, 0),
    Angle(-0.5, -0.15, 0),
    Angle(-0.5, 0, 0),

}

SWEP.Primary.AddSpeadPerShot    = 0.003
SWEP.Primary.MaxSpread          = 0.015
SWEP.MoveAddSpreadWalk          = 0.02

SWEP.KillReward             = 700

