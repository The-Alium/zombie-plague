AddCSLuaFile()

-- Звуки оружия (вшиты из загрузки)
sound.Add({
	name		= "XM8.Fire" ,
	channel	 = CHAN_USER_BASE+11,
	volume	  = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend	= 100,
	sound	   = "weapons/tfa_cso/xm8/fire.wav"
})

sound.Add({
	name		= "XM8.Fire2" ,
	channel	 = CHAN_USER_BASE+11,
	volume	  = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend	= 100,
	sound	   = "weapons/tfa_cso/xm8/fire2.wav"
})
SWEP.Base               = "weapon_ff_base"
SWEP.PrintName          = "XM8"
SWEP.Author             = "Kamikaze"
SWEP.Slot               = 2
SWEP.SlotPos            = 3
SWEP.HoldType           = "ar2"
SWEP.Spawnable          = true
SWEP.Category           = "[FF] CS:O Weapons"
SWEP.Weight             = 30
SWEP.AutoSwitchTo       = false
SWEP.AutoSwitchFrom     = false
SWEP.ViewModel          = Model("models/weapons/tfa_cso/c_xm8s.mdl")
SWEP.WorldModel         = Model("models/weapons/tfa_cso/w_xm8.mdl")
SWEP.WMPos              = { 0.5, 8, -5 }
SWEP.WMAng              = { 0, -90, 170 }
SWEP.ViewModelFOV       = 82
SWEP.ViewModelStandartFlip = true

-- TODO: подберите букву шрифта CSSelectIcons для иконки убийства
SWEP.IconLetter         = "b"
if CLIENT then
    killicon.Add( "weapon_ff_xm8", "vgui/killicons/tfa_cso_xm8", Color( 255, 255, 255, 255 ) )
end

SWEP.Primary.Sound      = Sound( "XM8.Fire" )
SWEP.Primary.SoundSilenced = Sound( "XM8.Fire2" )
SWEP.Primary.Damage     = 29             -- обычный режим
SWEP.Primary.DamageSilenced = 60         -- тихий режим (Damage_Secondary в TFA)
SWEP.Primary.DamageMin  = 15
SWEP.Primary.NumShots   = 1
SWEP.Primary.ClipSize   = 30
SWEP.Primary.DefaultClip = 120
SWEP.Primary.Ammo       = "ar2"
SWEP.Primary.Automatic  = true
SWEP.Primary.RPM        = 650
SWEP.Primary.DistanceMin = 650
SWEP.Primary.DistanceMax = 900

-- Режимы огня: Auto и 3-выстрельная очередь. Переключение: вызов self:ToggleFireMode()
SWEP.Primary.FireModes  = {
    { Name = "Auto",   Automatic = true,  ShotCount = 1, Delay = 0 },
    { Name = "3Burst", Automatic = false, ShotCount = 3, Delay = 0.06, Burst = true },
}

SWEP.Primary.AddSpeadPerShot = 0.003
SWEP.Primary.MaxSpread  = 0.02
SWEP.Secondary.SpeadNoZoom = 0.00475
SWEP.Secondary.IsSilent = false   -- ПКМ переключает глушитель (базовый SecondaryAttack)

SWEP.PenetrationMax     = 2
SWEP.PenetrationPower   = 64
SWEP.PenetrationDamageScale = 1

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2,
    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
}

-- Отдача: приблизительно по KickUp / KickHorizontal из исходника TFA
local kickUp, kickSide = 0.20 * 0.5, 0.225 * 0.5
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
	name		= "XM8.Draw" ,
	channel	 = CHAN_WEAPON,
	volume	  = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend	= 100,
	sound	   = "weapons/tfa_cso/xm8/draw.wav"
})

sound.Add({
	name		= "XM8.ClipOut" ,
	channel	 = CHAN_WEAPON,
	volume	  = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend	= 100,
	sound	   = "weapons/tfa_cso/xm8/clipout.wav"
})

sound.Add({
	name		= "XM8.ClipIn" ,
	channel	 = CHAN_WEAPON,
	volume	  = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend	= 100,
	sound	   = "weapons/tfa_cso/xm8/clipin.wav"
})
SWEP.DeploySound     = Sound("XM8.Draw")
SWEP.DeploySoundTime = 0
SWEP.SoundTableAuto = {
    { time = 0.4, song = { "XM8.ClipOut" } },
    { time = 1.2, song = { "XM8.ClipIn" } },
}
