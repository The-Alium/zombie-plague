AddCSLuaFile()
SWEP.Base               = "weapon_ff_knife"
SWEP.PrintName          = "Dual Nata Knives"
SWEP.Author             = "Kamikaze"
SWEP.Category           = "[FF] CS:O Melee"
SWEP.Slot               = 0
SWEP.SlotPos            = 3
SWEP.HoldType           = "knife"
SWEP.Spawnable          = true
SWEP.Weight             = 5
SWEP.ViewModel          = Model("models/weapons/tfa_cso/c_dualnata.mdl")
SWEP.WorldModel         = Model("models/weapons/tfa_cso/w_dualnata.mdl")
SWEP.WMPos              = { 1, 3, -2 }
SWEP.WMAng              = { -90, 80, -90 }
SWEP.ViewModelFOV       = 80
SWEP.ViewModelStandartFlip = false
SWEP.MeleeDamageType    = DMG_SLASH
SWEP.DeploySound        = Sound("Dualnata.Draw")

-- TODO: подберите букву шрифта CSSelectIcons для иконки убийства
SWEP.IconLetter         = "j"
SWEP.KillIconAddFont    = { "CSKillIcons", SWEP.IconLetter, color_white, 0.5 }

sound.Add( { name = "Dualnata.Draw", channel = CHAN_STATIC, sound = "weapons/tfa_cso/dualnata/draw.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Dualnata.Slash1", channel = CHAN_STATIC, sound = "weapons/tfa_cso/dualnata/slash1.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Dualnata.Slash2", channel = CHAN_STATIC, sound = "weapons/tfa_cso/dualnata/slash2.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Dualnata.Wall", channel = CHAN_STATIC, sound = "weapons/tfa_cso/dualnata/wall.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Dualnata.Stab", channel = CHAN_STATIC, sound = "weapons/tfa_cso/dualnata/stab.wav", pitch = { 100, 100 } } )
sound.Add( { name = "Dualnata.Stab_Hit", channel = CHAN_STATIC, sound = "weapons/tfa_cso/dualnata/stab_hit.wav", pitch = { 100, 100 } } )

SWEP.Primary.Damage     = 500
SWEP.Primary.Dist       = 80
SWEP.Primary.Cooldown   = 0.5
SWEP.Primary.Swings     = {
    { act = ACT_VM_HITLEFT,  snd = "Dualnata.Slash1", hit = "Weapon_Knife.Hit", wall = "Dualnata.Wall" },
    { act = ACT_VM_HITRIGHT, snd = "Dualnata.Slash2", hit = "Weapon_Knife.Hit", wall = "Dualnata.Wall" },
}

SWEP.Secondary.Damage   = 800
SWEP.Secondary.Dist     = 100
SWEP.Secondary.Cooldown = 1.25
SWEP.Secondary.Swings   = {
    { act = ACT_VM_MISSRIGHT, snd = "Dualnata.Stab", hit = "Dualnata.Stab_Hit", wall = "Dualnata.Wall" },
}

function SWEP:PrimaryAttack()
    self:MeleeAttack( false )
end

function SWEP:SecondaryAttack()
    self:MeleeAttack( true )
end
