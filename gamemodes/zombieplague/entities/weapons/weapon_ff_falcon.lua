AddCSLuaFile()

-- Звуки оружия (вшиты из загрузки)
sound.Add({
	name        = "Falcon.Fire",
	channel     = CHAN_USER_BASE+11,
	volume      = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend    = 100,
	sound       = "weapons/tfa_cso/falcon/fire.wav"
})

-- Звуки перезарядки (тайминги TODO: подогнать под анимацию)
sound.Add({
	name        = "Falcon.Reload1",
	channel     = CHAN_WEAPON,
	volume      = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend    = 100,
	sound       = "weapons/tfa_cso/falcon/reload1.wav"
})

sound.Add({
	name        = "Falcon.Reload2",
	channel     = CHAN_WEAPON,
	volume      = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend    = 100,
	sound       = "weapons/tfa_cso/falcon/reload2.wav"
})

SWEP.Base               = "weapon_ff_base"
SWEP.PrintName          = "Falcon"
SWEP.Author             = "Kamikaze"
SWEP.Slot               = 2
SWEP.SlotPos            = 2
SWEP.Weight             = 30
SWEP.AutoSwitchTo       = false
SWEP.AutoSwitchFrom     = false
SWEP.HoldType           = "ar2"
SWEP.Spawnable          = true
SWEP.Category           = "[FF] CS:O Weapons"

SWEP.ViewModel          = Model("models/weapons/tfa_cso/c_falcon.mdl")
SWEP.WorldModel         = Model("models/weapons/tfa_cso/w_falcon.mdl")
SWEP.WMPos              = { 0.5, 11, -6 }
SWEP.WMAng              = { 0, -90, 170 }
SWEP.ViewModelFOV       = 80
SWEP.ViewModelStandartFlip = true
SWEP.DamageForce = 15000

SWEP.SoundTableAuto = {
	{
		time = 0.4,
		song = {"Falcon.Reload1"},
	},

	{
		time = 1.2,
		song = {"Falcon.Reload2"},
	},
}

SWEP.MoveSpeedMult = 1

-- TODO: подберите букву шрифта CSSelectIcons для иконки убийства
SWEP.IconLetter = "b"
if CLIENT then
	killicon.Add( "weapon_ff_falcon", "vgui/killicons/tfa_cso_falcon", Color( 255, 255, 255, 255 ) )
end

SWEP.Primary.Sound			= Sound("Falcon.Fire")
SWEP.Primary.Damage			= 350
SWEP.Primary.NumShots		= 1
SWEP.Primary.ClipSize		= 1
SWEP.Primary.DefaultClip	= 31
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo			= "SniperPenetratedRound"
SWEP.Primary.RPM 			= 100
SWEP.Primary.DistanceMin	= 800
SWEP.Primary.DistanceMax	= 1600
SWEP.Primary.DamageMin 		= 300
SWEP.Primary.PunchScale		= 0

SWEP.ArmorScale 			= 0.9

SWEP.Secondary.ZoomNoCrosshair = true
SWEP.Secondary.ZoomNoDrawViewModel = true
SWEP.Secondary.ZoomDrawLines = true
if CLIENT then
	SWEP.Secondary.ScopeMaterial = surface.GetTextureID("sprites/scope_arc")
	SWEP.Secondary.ScopeWScale = 1
	SWEP.Secondary.ScopeHScale = 1
	SWEP.Secondary.ScopeColor = color_black
end
-- FOV-множитель = IronFOV / 90 (IronFOV = 10 в TFA)
SWEP.Secondary.Zoom			= { 0.11 }
SWEP.Secondary.ZoomMaxState = 1
SWEP.Secondary.ZoomTime 	= 0
SWEP.Secondary.ZoomUnZoomOnAttack = true   -- болтовка: выход из прицела после выстрела
SWEP.Secondary.SpeadNoZoom = 0.035         -- разброс от бедра, в прицеле не добавляется
SWEP.Secondary.SoundZoom = Sound("Default.Zoom")

SWEP.MoveAddSpreadWalk 			= 0.2
SWEP.MoveAddSpreadAir 			= 0.2

SWEP.PercentForAddSpread 		= 0.25

SWEP.PenetrationMax 			= 3
SWEP.PenetrationPower 			= 128

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2,    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
    [HITGROUP_LEFTARM] = 1,
    [HITGROUP_RIGHTARM] = 1,
}

-- Отдача: приблизительно по KickUp = 0.75 из исходника TFA
SWEP.Primary.MaxViewPunch 		= Angle(-7, -5, 0)
SWEP.Primary.UsePatternPunch 	= true
SWEP.Primary.PatternPunch		= {
	Angle(-0.375, 0, 0),
}

SWEP.Primary.AddSpeadPerShot 	= 0
SWEP.Primary.MaxSpread 			= 0

function SWEP:SecondaryAttack()
	self:ToggleScope()

	self:SetNextSecondaryFire(CurTime() + 0.2)

	self:EmitSound(self.Secondary.SoundZoom)
	return false
end
