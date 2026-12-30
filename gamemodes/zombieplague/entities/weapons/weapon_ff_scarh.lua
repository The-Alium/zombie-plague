AddCSLuaFile()

-- Звуки оружия (вшиты из загрузки)
sound.Add({
	name        = "SCAR.Fire" ,
	channel     = CHAN_USER_BASE+11,
	volume      = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend    = 100,
	sound       = "weapons/tfa_cso/scarh/fire.wav"
})

sound.Add({
	name        = "SCAR.Fire2" ,
	channel     = CHAN_USER_BASE+11,
	volume      = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend    = 100,
	sound       = "weapons/tfa_cso/scarh/fire2.wav"
})
SWEP.Base               = "weapon_ff_base"
SWEP.PrintName          = "SCAR"
SWEP.Author             = "Kamikaze"
SWEP.Slot               = 2
SWEP.SlotPos            = 1
SWEP.HoldType           = "ar2"
SWEP.Spawnable          = true
SWEP.Category           = "[FF] CS:O Weapons"
SWEP.Weight             = 30
SWEP.AutoSwitchTo       = false
SWEP.AutoSwitchFrom     = false
SWEP.ViewModel          = Model("models/weapons/tfa_cso/c_scarh.mdl")
SWEP.WorldModel         = Model("models/weapons/tfa_cso/w_scarh.mdl")
SWEP.WMPos              = { 0.7, 7.5, -4.5 }
SWEP.WMAng              = { 0, -90, 170 }
SWEP.ViewModelFOV       = 80
SWEP.ViewModelStandartFlip = true
SWEP.MoveSpeedMult      = 1

-- TODO: подберите букву шрифта CSSelectIcons для иконки убийства
SWEP.IconLetter         = "b"
if CLIENT then
    killicon.Add( "weapon_ff_scarh", "vgui/killicons/tfa_cso_scarh", Color( 255, 255, 255, 255 ) )
end

SWEP.Primary.Sound      = Sound( "SCAR.Fire" )
SWEP.Primary.SoundSilenced = Sound( "SCAR.Fire2" )
SWEP.Primary.Damage     = 28             -- обычный режим
SWEP.Primary.DamageSilenced = 34         -- тихий режим (Damage_Secondary в TFA)
SWEP.Primary.DamageMin  = 14
SWEP.Primary.NumShots   = 1
SWEP.Primary.ClipSize   = 30
SWEP.Primary.DefaultClip = 120
SWEP.Primary.Ammo       = "ar2"
SWEP.Primary.Automatic  = true
SWEP.Primary.RPM        = 700
SWEP.Primary.DistanceMin = 650
SWEP.Primary.DistanceMax = 900

SWEP.Primary.AddSpeadPerShot = 0.003
SWEP.Primary.MaxSpread  = 0.02
SWEP.Secondary.IsSilent = true   -- ПКМ переключает глушитель (базовый SecondaryAttack)

SWEP.PenetrationMax     = 2
SWEP.PenetrationPower   = 64
SWEP.PenetrationDamageScale = 1

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2,
    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
}

-- Отдача: приблизительно по KickUp / KickHorizontal из исходника TFA
local kickUp, kickSide = 0.24 * 0.5, 0.12 * 0.5
SWEP.Primary.UsePatternPunch = true
SWEP.Primary.PatternPunch = {}
for i = 1, 30 do
    SWEP.Primary.PatternPunch[ i ] = Angle( -kickUp, ( i % 2 == 0 and 1 or -1 ) * kickSide, 0 )
end
SWEP.Primary.PatternPunch[ 1 ] = Angle( -kickUp, 0, 0 )

-- Урон в тихом режиме
function SWEP:GetPrimaryDamage( tr, dmginfo )
    local dmg = self:GetSilenced() and self.Primary.DamageSilenced or self.Primary.Damage
    return hook.Run( "FFPrimaryDamage", self, tr, dmginfo ) or dmg
end

-- Звуки доставания и перезарядки (тайминги TODO: подогнать под анимацию)
sound.Add({
	name        = "SCAR.Draw" ,
	channel     = CHAN_WEAPON,
	volume      = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend    = 100,
	sound       = "weapons/tfa_cso/scarh/draw.wav"
})

sound.Add({
	name        = "SCAR.ClipOut" ,
	channel     = CHAN_WEAPON,
	volume      = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend    = 100,
	sound       = "weapons/tfa_cso/scarh/clipout.wav"
})

sound.Add({
	name        = "SCAR.ClipIn" ,
	channel     = CHAN_WEAPON,
	volume      = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend    = 100,
	sound       = "weapons/tfa_cso/scarh/clipin.wav"
})
SWEP.DeploySound     = Sound("SCAR.Draw")
SWEP.DeploySoundTime = 0
SWEP.SoundTableAuto = {
    { time = 0.4, song = { "SCAR.ClipOut" } },
    { time = 1.2, song = { "SCAR.ClipIn" } },
}
