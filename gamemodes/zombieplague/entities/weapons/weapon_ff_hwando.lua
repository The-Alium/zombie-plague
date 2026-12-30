AddCSLuaFile()
SWEP.Base               = "weapon_ff_knife"
SWEP.PrintName          = "Hwando"
SWEP.Author             = "Kamikaze"
SWEP.Category           = "[FF] CS:O Melee"
SWEP.Slot               = 0
SWEP.SlotPos            = 4
SWEP.HoldType           = "melee2"
SWEP.Spawnable          = true
SWEP.Weight             = 5
SWEP.ViewModel          = Model("models/weapons/tfa_cso/c_hwando.mdl")
SWEP.WorldModel         = Model("models/weapons/tfa_cso/w_hwando.mdl")
SWEP.WMPos              = { 1, 3, 0 }
SWEP.WMAng              = { -105, 0, -80 }
SWEP.ViewModelFOV       = 85
SWEP.ViewModelStandartFlip = false
SWEP.MeleeDamageType    = DMG_SLASH
SWEP.DeploySound        = Sound("Hwando.Draw")

-- TODO: подберите букву шрифта CSSelectIcons для иконки убийства
SWEP.IconLetter         = "j"
SWEP.KillIconAddFont    = { "CSKillIcons", SWEP.IconLetter, color_white, 0.5 }

sound.Add( { name = "Hwando.Draw", channel = CHAN_WEAPON, sound = "weapons/tfa_cso/hwando/draw.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Hwando.Slash1", channel = CHAN_STATIC, sound = "weapons/tfa_cso/hwando/slash1.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Hwando.Slash2", channel = CHAN_STATIC, sound = "weapons/tfa_cso/hwando/slash2.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Hwando.HitFleshSlash1", channel = CHAN_WEAPON, sound = "weapons/tfa_cso/hwando/hit.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Hwando.HitWall", channel = CHAN_WEAPON, sound = "weapons/tfa_cso/hwando/wall.wav", pitch = { 100, 100 } } )

SWEP.Primary.Damage     = 80
SWEP.Primary.Dist       = 140
SWEP.Primary.Cooldown   = 1
SWEP.Primary.Swings     = {
    { act = ACT_VM_HITLEFT,  snd = "Hwando.Slash1", hit = "Hwando.HitFleshSlash1", wall = "Hwando.HitWall" },
    { act = ACT_VM_HITRIGHT, snd = "Hwando.Slash2", hit = "Hwando.HitFleshSlash1", wall = "Hwando.HitWall" },
}

SWEP.Secondary.Damage   = 150
SWEP.Secondary.Dist     = 150
SWEP.Secondary.Cooldown = 1.4
SWEP.Secondary.Swings   = {
    { act = ACT_VM_MISSLEFT, snd = "Hwando.Slash2", hit = "Hwando.HitFleshSlash1", wall = "Hwando.HitWall" },
}

function SWEP:PrimaryAttack()
    self:MeleeAttack( false )
end

function SWEP:SecondaryAttack()
    self:MeleeAttack( true )
end
