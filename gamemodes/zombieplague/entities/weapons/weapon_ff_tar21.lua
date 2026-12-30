AddCSLuaFile()

-- Звуки оружия (вшиты из загрузки)
sound.Add({
	name 		= "TAR21.Fire" ,
	channel 	= CHAN_USER_BASE+11,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/tar_21/fire.wav"
})
SWEP.Base               = "weapon_ff_base"
SWEP.PrintName          = "TAR-21"
SWEP.Author             = "Kamikaze"
SWEP.Slot               = 2
SWEP.SlotPos            = 2
SWEP.HoldType           = "ar2"
SWEP.Spawnable          = true
SWEP.Category           = "[FF] CS:O Weapons"
SWEP.Weight             = 30
SWEP.AutoSwitchTo       = false
SWEP.AutoSwitchFrom     = false
SWEP.ViewModel          = Model("models/weapons/tfa_cso/c_tar_21.mdl")
SWEP.WorldModel         = Model("models/weapons/tfa_cso/w_tar_21.mdl")
SWEP.WMPos              = { 0.5, 9, -1 }
SWEP.WMAng              = { 0, 90, 190 }
SWEP.ViewModelFOV       = 80
SWEP.ViewModelStandartFlip = true

-- TODO: подберите букву шрифта CSSelectIcons для иконки убийства
SWEP.IconLetter         = "b"
if CLIENT then
    killicon.Add( "weapon_ff_tar21", "vgui/killicons/tfa_cso_tar_21", Color( 255, 255, 255, 255 ) )
end

SWEP.Primary.Sound      = Sound( "TAR21.Fire" )
SWEP.Primary.Damage     = 29
SWEP.Primary.DamageMin  = 15
SWEP.Primary.NumShots   = 1
SWEP.Primary.ClipSize   = 30
SWEP.Primary.DefaultClip = 150
SWEP.Primary.Ammo       = "ar2"
SWEP.Primary.Automatic  = true
SWEP.Primary.RPM        = 600
SWEP.Primary.DistanceMin = 650
SWEP.Primary.DistanceMax = 900

SWEP.Primary.AddSpeadPerShot = 0.003
SWEP.Primary.MaxSpread  = 0.02
SWEP.Secondary.SpeadNoZoom = 0.00375

SWEP.PenetrationMax     = 2
SWEP.PenetrationPower   = 64
SWEP.PenetrationDamageScale = 1

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2,
    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
}

-- Отдача: приблизительно по KickUp / KickHorizontal из исходника TFA
local kickUp, kickSide = 0.21 * 0.5, 0.175 * 0.5
SWEP.Primary.UsePatternPunch = true
SWEP.Primary.PatternPunch = {}
for i = 1, 30 do
    SWEP.Primary.PatternPunch[ i ] = Angle( -kickUp, ( i % 2 == 0 and 1 or -1 ) * kickSide, 0 )
end
SWEP.Primary.PatternPunch[ 1 ] = Angle( -kickUp, 0, 0 )

-- ACOG: ПКМ, FOV-множитель = IronFOV / 90 (IronFOV = 50 в TFA)
SWEP.Secondary.Zoom     = { 0.55 }
SWEP.Secondary.ZoomMaxState = 1
SWEP.Secondary.ZoomTime = 0.2

function SWEP:SecondaryAttack()
    self:ToggleScope()
end

-- Звуки доставания и перезарядки (тайминги TODO: подогнать под анимацию)
sound.Add({
	name 		= "TAR21.ClipOut" ,
	channel 	= CHAN_WEAPON,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/tar_21/clipout.wav"
})

sound.Add({
	name 		= "TAR21.ClipIn" ,
	channel 	= CHAN_WEAPON,
	volume 		= 1,
	soundlevel 	= 80,
	pitchstart 	= 100,
	pitchend 	= 100,
	sound 		= "weapons/tfa_cso/tar_21/clipin.wav"
})
SWEP.SoundTableAuto = {
    { time = 0.4, song = { "TAR21.ClipOut" } },
    { time = 1.2, song = { "TAR21.ClipIn" } },
}
