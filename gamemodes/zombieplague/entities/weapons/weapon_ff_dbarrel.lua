AddCSLuaFile()

-- Звуки оружия (вшиты из загрузки)
sound.Add({
	name        = "Dbarrel.Fire" ,
	channel     = CHAN_USER_BASE+11,
	volume      = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend    = 100,
	sound       = "weapons/tfa_cso/dbarrel/fire.wav"
})
SWEP.Base               = "weapon_ff_base"
SWEP.PrintName          = "Double-barreled shotgun"
SWEP.Author             = "Kamikaze"
SWEP.Slot               = 2
SWEP.SlotPos            = 1
SWEP.HoldType           = "shotgun"
SWEP.Spawnable          = true
SWEP.Category           = "[FF] CS:O Weapons"
SWEP.Weight             = 30
SWEP.AutoSwitchTo       = false
SWEP.AutoSwitchFrom     = false
SWEP.ViewModel          = Model("models/weapons/tfa_cso/c_dbarrel.mdl")
SWEP.WorldModel         = Model("models/weapons/tfa_cso/w_dbarrel.mdl")
SWEP.WMPos              = { 0.2, 9, -4 }
SWEP.WMAng              = { 0, -90, 175 }
SWEP.ViewModelFOV       = 80
SWEP.ViewModelStandartFlip = true
SWEP.ShotgunReloadLike  = false   -- перезарядка по одной гильзе
SWEP.DamageForce = 10000

-- TODO: подберите букву шрифта CSSelectIcons для иконки убийства
SWEP.IconLetter         = "k"
if CLIENT then
    killicon.Add( "weapon_ff_dbarrel", "vgui/killicons/tfa_cso_dbarrel", Color( 255, 255, 255, 255 ) )
end

SWEP.Primary.Sound      = Sound( "Dbarrel.Fire" )
SWEP.Primary.Damage     = 16
SWEP.Primary.DamageMin  = 8
SWEP.Primary.NumShots   = 10
SWEP.Primary.ClipSize   = 2
SWEP.Primary.DefaultClip = 42
SWEP.Primary.Ammo       = "buckshot"
SWEP.Primary.Automatic  = false
SWEP.Primary.RPM        = 400
SWEP.Primary.DistanceMin = 200
SWEP.Primary.DistanceMax = 600

-- Разброс дробинок: отдельный угол на каждую дробинку
SWEP.IsShotgunPattern   = true
SWEP.Primary.ShotGunPattern = FFGenerageRandomShotgunPattern( 1000, SWEP.Primary.NumShots, -0.05, 0.05 )

SWEP.Primary.AddSpeadPerShot = 0
SWEP.Primary.MaxSpread  = 0
SWEP.Secondary.SpeadNoZoom = 0.04

SWEP.PenetrationMax     = 1
SWEP.PenetrationPower   = 64
SWEP.PenetrationDamageScale = 1

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2,
    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
}

-- Отдача: приблизительно по KickUp / KickHorizontal из исходника TFA
local kickUp, kickSide = 0.65 * 0.5, 0.10 * 0.5
SWEP.Primary.UsePatternPunch = true
SWEP.Primary.PatternPunch = {}
for i = 1, 30 do
    SWEP.Primary.PatternPunch[ i ] = Angle( -kickUp, ( i % 2 == 0 and 1 or -1 ) * kickSide, 0 )
end
SWEP.Primary.PatternPunch[ 1 ] = Angle( -kickUp, 0, 0 )

-- Звуки доставания и перезарядки (тайминги TODO: подогнать под анимацию)
sound.Add({
	name        = "Dbarrel.Draw" ,
	channel     = CHAN_WEAPON,
	volume      = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend    = 100,
	sound       = "weapons/tfa_cso/dbarrel/draw.wav"
})
SWEP.DeploySound     = Sound("Dbarrel.Draw")
SWEP.DeploySoundTime = 0
