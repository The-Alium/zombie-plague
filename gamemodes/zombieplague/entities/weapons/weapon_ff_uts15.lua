AddCSLuaFile()

-- Звуки оружия (вшиты из загрузки)
sound.Add({
	name = "UTS15.Fire",
	channel = CHAN_WEAPON,
	volume = 1,
	level = 100,
	pitch = { 100, 100 },
	sound = "^weapons/tfa_cso/uts15/fire.wav",
})
SWEP.Base               = "weapon_ff_base"
SWEP.PrintName          = "UTS-15"
SWEP.Author             = "Kamikaze"
SWEP.Slot               = 2
SWEP.SlotPos            = 4
SWEP.HoldType           = "shotgun"
SWEP.Spawnable          = true
SWEP.Category           = "[FF] CS:O Weapons"
SWEP.Weight             = 30
SWEP.AutoSwitchTo       = false
SWEP.AutoSwitchFrom     = false
SWEP.ViewModel          = Model("models/weapons/tfa_cso/c_uts15.mdl")
SWEP.WorldModel         = Model("models/weapons/tfa_cso/w_uts15.mdl")
SWEP.WMPos              = { -0.5, 7, -2.5 }
SWEP.WMAng              = { 40, -110, 185 }
SWEP.ViewModelFOV       = 80
SWEP.ViewModelStandartFlip = true
SWEP.ShotgunReloadLike  = true   -- перезарядка по одной гильзе

-- TODO: подберите букву шрифта CSSelectIcons для иконки убийства
SWEP.IconLetter         = "k"
if CLIENT then
    killicon.Add( "weapon_ff_uts15", "vgui/killicons/tfa_cso_uts15", Color( 255, 255, 255, 255 ) )
end

SWEP.Primary.Sound      = Sound( "UTS15.Fire" )
SWEP.Primary.Damage     = 11
SWEP.Primary.DamageMin  = 6
SWEP.Primary.NumShots   = 8
SWEP.Primary.ClipSize   = 15
SWEP.Primary.DefaultClip = 75
SWEP.Primary.Ammo       = "buckshot"
SWEP.Primary.Automatic  = true
SWEP.Primary.RPM        = 120
SWEP.Primary.DistanceMin = 200
SWEP.Primary.DistanceMax = 600

-- Разброс дробинок: отдельный угол на каждую дробинку
SWEP.IsShotgunPattern   = true
SWEP.Primary.ShotGunPattern = FFGenerageRandomShotgunPattern( 2000, SWEP.Primary.NumShots, -0.05, 0.05 )

SWEP.Primary.AddSpeadPerShot = 0
SWEP.Primary.MaxSpread  = 0
SWEP.Secondary.SpeadNoZoom = 0.05

SWEP.PenetrationMax     = 1
SWEP.PenetrationPower   = 64
SWEP.PenetrationDamageScale = 1

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2,
    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
}

-- Отдача: приблизительно по KickUp / KickHorizontal из исходника TFA
local kickUp, kickSide = 0.5 * 0.5, 0.1 * 0.5
SWEP.Primary.UsePatternPunch = true
SWEP.Primary.PatternPunch = {}
for i = 1, 30 do
    SWEP.Primary.PatternPunch[ i ] = Angle( -kickUp, ( i % 2 == 0 and 1 or -1 ) * kickSide, 0 )
end
SWEP.Primary.PatternPunch[ 1 ] = Angle( -kickUp, 0, 0 )

-- Звуки доставания и перезарядки (тайминги TODO: подогнать под анимацию)
sound.Add({
	name = "UTS15.Draw",
	channel = CHAN_ITEM,
	volume = 1,
	level = 75,
	pitch = { 100, 100 },
	sound = "weapons/tfa_cso/uts15/draw.wav",
})
SWEP.DeploySound     = Sound("UTS15.Draw")
SWEP.DeploySoundTime = 0
