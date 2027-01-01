AddCSLuaFile()

-- Звуки оружия (вшиты из загрузки)
sound.Add({
	name		= "SVDEX.Fire" ,
	channel	 = CHAN_USER_BASE+11,
	volume	  = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend	= 100,
	sound	   = "weapons/tfa_cso/svdex/fire.wav"
})

sound.Add({
	name		= "SVDEX.Launcher" ,
	channel	 = CHAN_USER_BASE+11,
	volume	  = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend	= 100,
	sound	   = "weapons/tfa_cso/svdex/launcher.wav"
})
SWEP.Base               = "weapon_ff_base"
SWEP.PrintName          = "SVD Custom"
SWEP.Author             = "Kamikaze"
SWEP.Slot               = 2
SWEP.SlotPos            = 3
SWEP.HoldType           = "ar2"
SWEP.Spawnable          = true
SWEP.Category           = "[FF] CS:O Weapons"
SWEP.Weight             = 30
SWEP.AutoSwitchTo       = false
SWEP.AutoSwitchFrom     = false
SWEP.ViewModel          = Model("models/weapons/tfa_cso/c_svdex.mdl")
SWEP.WorldModel         = Model("models/weapons/tfa_cso/w_svdex.mdl")
SWEP.WMPos              = { 1, 17.5, -4.2 }
SWEP.WMAng              = { 0, -90, 170 }
SWEP.ViewModelFOV       = 80
SWEP.ViewModelStandartFlip = true

-- TODO: подберите букву шрифта CSSelectIcons для иконки убийства
SWEP.IconLetter         = "b"
if CLIENT then
    killicon.Add( "weapon_ff_svdex", "vgui/killicons/tfa_cso_svdex", Color( 255, 255, 255, 255 ) )
end

SWEP.Primary.Sound      = Sound( "SVDEX.Fire" )
SWEP.Primary.Damage     = 160
SWEP.Primary.DamageMin  = 70
SWEP.Primary.NumShots   = 1
SWEP.Primary.ClipSize   = 20
SWEP.Primary.DefaultClip = 200
SWEP.Primary.Ammo       = "ar2"
SWEP.Primary.Automatic  = true
SWEP.Primary.RPM        = 180
SWEP.Primary.DistanceMin = 900
SWEP.Primary.DistanceMax = 1500

SWEP.Primary.AddSpeadPerShot = 0.002
SWEP.Primary.MaxSpread  = 0.012
SWEP.Secondary.SpeadNoZoom = 0.0036

SWEP.PenetrationMax     = 2
SWEP.PenetrationPower   = 64
SWEP.PenetrationDamageScale = 1

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2,
    [HITGROUP_LEFTLEG] = .9,
    [HITGROUP_RIGHTLEG] = .9,
}

-- Отдача: приблизительно по KickUp / KickHorizontal из исходника TFA
local kickUp, kickSide = 0.16 * 0.5, 0.125 * 0.5
SWEP.Primary.UsePatternPunch = true
SWEP.Primary.PatternPunch = {}
for i = 1, 30 do
    SWEP.Primary.PatternPunch[ i ] = Angle( -kickUp, ( i % 2 == 0 and 1 or -1 ) * kickSide, 0 )
end
SWEP.Primary.PatternPunch[ 1 ] = Angle( -kickUp, 0, 0 )

-- Подствольный гранатомёт: ПКМ, один заряд тратит 1 патрон "slam"
SWEP.Secondary.Ammo     = "slam"
SWEP.Secondary.Sound    = Sound( "SVDEX.Launcher" )
SWEP.Secondary.Projectile = "svdex_nade"
SWEP.Secondary.ProjectileVelocity = 1800
SWEP.Secondary.Cooldown = 1.5

function SWEP:SecondaryAttack()
    local owner = self:GetOwner()
    if not IsValid( owner ) or self:GetInReload() then return end
    if CurTime() < self:GetNextSecondaryFire() then return end
    if owner:GetAmmoCount( self.Secondary.Ammo ) <= 0 then return end

    self:SetNextPrimaryFire( CurTime() + self.Secondary.Cooldown )
    self:SetNextSecondaryFire( CurTime() + self.Secondary.Cooldown )
    self:EmitSound( self.Secondary.Sound )

    if SERVER then
        owner:RemoveAmmo( 1, self.Secondary.Ammo )

        local nade = ents.Create( self.Secondary.Projectile )
        if IsValid( nade ) then
            nade:SetPos( owner:GetShootPos() + owner:GetAimVector() * 16 )
            nade:SetAngles( owner:EyeAngles() )
            nade:SetOwner( owner )
            nade:Spawn()

            local phys = nade:GetPhysicsObject()
            if IsValid( phys ) then
                phys:SetVelocity( owner:GetAimVector() * self.Secondary.ProjectileVelocity )
            end
        end
    end
end

-- Звуки доставания и перезарядки (тайминги TODO: подогнать под анимацию)
sound.Add({
	name		= "SVDEX.Draw" ,
	channel	 = CHAN_WEAPON,
	volume	  = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend	= 100,
	sound	   = "weapons/tfa_cso/svdex/draw.wav"
})

sound.Add({
	name		= "SVDEX.ClipOut" ,
	channel	 = CHAN_WEAPON,
	volume	  = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend	= 100,
	sound	   = "weapons/tfa_cso/svdex/clipout.wav"
})

sound.Add({
	name		= "SVDEX.ClipIn" ,
	channel	 = CHAN_WEAPON,
	volume	  = 1,
	soundlevel  = 80,
	pitchstart  = 100,
	pitchend	= 100,
	sound	   = "weapons/tfa_cso/svdex/clipin.wav"
})
SWEP.DeploySound     = Sound("SVDEX.Draw")
SWEP.DeploySoundTime = 0
SWEP.SoundTableAuto = {
    { time = 0.4, song = { "SVDEX.ClipOut" } },
    { time = 1.2, song = { "SVDEX.ClipIn" } },
}
