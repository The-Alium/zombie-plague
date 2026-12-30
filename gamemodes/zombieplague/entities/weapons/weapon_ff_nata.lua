AddCSLuaFile()
SWEP.Base               = "weapon_ff_knife"
SWEP.PrintName          = "Nata Knife"
SWEP.Author             = "Kamikaze"
SWEP.Category           = "[FF] CS:O Melee"
SWEP.Slot               = 0
SWEP.SlotPos            = 5
SWEP.HoldType           = "knife"
SWEP.Spawnable          = true
SWEP.Weight             = 5
SWEP.ViewModel          = Model("models/weapons/tfa_cso/c_nata.mdl")
SWEP.WorldModel         = Model("models/weapons/tfa_cso/w_nata.mdl")
SWEP.WMPos              = { 1.5, 5, -5 }
SWEP.WMAng              = { -180, 50, -40 }
SWEP.ViewModelFOV       = 80
SWEP.ViewModelStandartFlip = true
SWEP.MeleeDamageType    = DMG_SLASH
SWEP.DeploySound        = Sound("Nata.Draw")

-- TODO: подберите букву шрифта CSSelectIcons для иконки убийства
SWEP.IconLetter         = "j"
SWEP.KillIconAddFont    = { "CSKillIcons", SWEP.IconLetter, color_white, 0.5 }

sound.Add( { name = "Nata.Draw", channel = CHAN_STATIC, sound = "weapons/tfa_cso/nata/draw.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Nata.Hit1", channel = CHAN_STATIC, sound = "weapons/tfa_cso/nata/hit1.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Nata.Hit2", channel = CHAN_STATIC, sound = "weapons/tfa_cso/nata/hit2.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Nata.Slash", channel = CHAN_WEAPON, sound = "weapons/tfa_cso/nata/slash.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Nata.Stab", channel = CHAN_WEAPON, sound = "weapons/tfa_cso/nata/stab.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Nata.Wall", channel = CHAN_STATIC, sound = "weapons/tfa_cso/nata/wall.wav", pitch = { 100, 100 } } )

SWEP.Primary.Damage     = 85
SWEP.Primary.Dist       = 80
SWEP.Primary.Cooldown   = 0.6
SWEP.Primary.Swings     = {
    { act = ACT_VM_HITLEFT, snd = "Nata.Slash", hit = "Nata.Hit1", wall = "Nata.Wall" },
}

SWEP.Secondary.Damage   = 200
SWEP.Secondary.Dist     = 95
SWEP.Secondary.Cooldown = 1.8
SWEP.Secondary.Swings   = {
    { act = ACT_VM_MISSRIGHT, snd = "Nata.Stab", hit = "Nata.Hit2", wall = "Nata.Wall" },
}

function SWEP:PrimaryAttack()
    self:MeleeAttack( false )
end

function SWEP:SecondaryAttack()
    self:MeleeAttack( true )
end
