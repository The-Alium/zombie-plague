AddCSLuaFile()
SWEP.Base               = "weapon_ff_knife"
SWEP.PrintName          = "Crowbar"
SWEP.Author             = "Kamikaze"
SWEP.Category           = "[FF] CS:O Melee"
SWEP.Slot               = 0
SWEP.SlotPos            = 2
SWEP.HoldType           = "melee"
SWEP.Spawnable          = true
SWEP.Weight             = 5
SWEP.ViewModel          = Model("models/weapons/tfa_cso/c_crowbar.mdl")
SWEP.WorldModel         = Model("models/weapons/tfa_cso/w_crowbar.mdl")
SWEP.WMPos              = { 0, 3.5, -8 }
SWEP.WMAng              = { 210, 90, -10 }
SWEP.ViewModelFOV       = 85
SWEP.ViewModelStandartFlip = false
SWEP.MeleeDamageType    = DMG_CLUB
SWEP.DeploySound        = Sound("Crowbar.Draw")

-- TODO: подберите букву шрифта CSSelectIcons для иконки убийства
SWEP.IconLetter         = "j"
SWEP.KillIconAddFont    = { "CSKillIcons", SWEP.IconLetter, color_white, 0.5 }

sound.Add( { name = "Crowbar.Draw", channel = CHAN_WEAPON, sound = "weapons/tfa_cso/crowbar/draw.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Crowbar.Slash1", channel = CHAN_STATIC, sound = "weapons/tfa_cso/crowbar/slash1.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Crowbar.Slash2", channel = CHAN_STATIC, sound = "weapons/tfa_cso/crowbar/slash2.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Crowbar.Stab", channel = CHAN_STATIC, sound = "weapons/tfa_cso/crowbar/stab.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Crowbar.HitFleshSlash1", channel = CHAN_WEAPON, sound = "weapons/tfa_cso/crowbar/hit1.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Crowbar.HitFleshSlash2", channel = CHAN_WEAPON, sound = "weapons/tfa_cso/crowbar/hit2.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Crowbar.HitFleshSlash3", channel = CHAN_WEAPON, sound = "weapons/tfa_cso/crowbar/hit3.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Crowbar.HitWall", channel = CHAN_WEAPON, sound = "weapons/tfa_cso/crowbar/wall.wav", pitch = { 100, 100 } } )

SWEP.Primary.Damage     = 45
SWEP.Primary.Dist       = 130
SWEP.Primary.Cooldown   = 0.4
SWEP.Primary.Swings     = {
    { act = ACT_VM_HITLEFT,  snd = "Crowbar.Slash1", hit = "Crowbar.HitFleshSlash1", wall = "Crowbar.HitWall" },
    { act = ACT_VM_HITRIGHT, snd = "Crowbar.Slash2", hit = "Crowbar.HitFleshSlash2", wall = "Crowbar.HitWall" },
}

SWEP.Secondary.Damage   = 150
SWEP.Secondary.Dist     = 130
SWEP.Secondary.Cooldown = 1
SWEP.Secondary.Swings   = {
    { act = ACT_VM_MISSLEFT, snd = "Crowbar.Stab", hit = "Crowbar.HitFleshSlash3", wall = "Crowbar.HitWall" },
}

function SWEP:PrimaryAttack()
    self:MeleeAttack( false )
end

function SWEP:SecondaryAttack()
    self:MeleeAttack( true )
end
