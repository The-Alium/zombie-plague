AddCSLuaFile()
SWEP.Base               = "weapon_ff_knife"
SWEP.PrintName          = "Hammer"
SWEP.Author             = "Kamikaze"
SWEP.Category           = "[FF] CS:O Melee"
SWEP.Slot               = 0
SWEP.SlotPos            = 6
SWEP.HoldType           = "melee2"
SWEP.Spawnable          = true
SWEP.Weight             = 5
SWEP.ViewModel          = Model("models/weapons/tfa_cso/c_hammer.mdl")
SWEP.WorldModel         = Model("models/weapons/tfa_cso/w_hammer.mdl")
SWEP.WMPos              = { 2, 4, -15 }
SWEP.WMAng              = { 0, -120, 185 }
SWEP.ViewModelFOV       = 85
SWEP.ViewModelStandartFlip = false
SWEP.MeleeDamageType    = DMG_SLASH
SWEP.DeploySound        = "weapons/tfa_cso/hammer/hammer_draw.wav"

-- TODO: подберите букву шрифта CSSelectIcons для иконки убийства
SWEP.IconLetter         = "j"
SWEP.KillIconAddFont    = { "CSKillIcons", SWEP.IconLetter, color_white, 0.5 }

-- Замедление при тихом режиме (в оригинале входная скорость ограничена 70 единицами)
SWEP.SilencedMoveMult   = 0.3

-- Задержка от начала замаха до удара (в TFA "delay")
SWEP.DelayNormal        = 1      -- без глушителя
SWEP.DelaySilenced      = 0.2    -- с глушителем

-- Последовательности модели для надевания/снятия глушителя (как в старом TFA-коде)
SWEP.SilencerSeqOn      = 6
SWEP.SilencerSeqOff     = 7

SWEP.Primary.Damage     = 150
SWEP.Primary.Dist       = 140
SWEP.Primary.Cooldown   = 2      -- время до следующего замаха (в TFA "end")
SWEP.Primary.Swings     = {
    { act = ACT_VM_PRIMARYATTACK, snd = "weapons/tfa_cso/hammer/hammer_swing.wav", hit = "weapons/tfa_cso/hammer/hammer_hit_slash.wav", wall = "TFABaseMelee.Null" },
}
-- В тихом режиме удар-укол с толчком цели
SWEP.Primary.SwingsSilenced = {
    { act = ACT_VM_PRIMARYATTACK_SILENCED, snd = "weapons/tfa_cso/hammer/hammer_swing.wav", hit = "weapons/tfa_cso/hammer/hammer_hit_stab.wav", wall = "TFABaseMelee.Null" },
}

SWEP.Secondary.IsSilent = true   -- ПКМ переключает глушитель

function SWEP:PrimaryAttack()
    if self.PendingAttack then return end

    local silenced = self:GetSilenced()
    local t = self.Primary
    self:CycleSwing( silenced and t.SwingsSilenced or t.Swings, false )

    -- Анимация замаха проигрывается сразу
    self:SendWeaponAnim( self.KnifeAnimPrimary )

    -- Трейс удара — через задержку; повторный замах заблокирован до Cooldown
    self.PendingAttack = CurTime() + ( silenced and self.DelaySilenced or self.DelayNormal )
    self:SetNextPrimaryFire( CurTime() + t.Cooldown )
    self:SetNextSecondaryFire( CurTime() + t.Cooldown )
end

function SWEP:SecondaryAttack()
    if self.PendingAttack or self:GetInReload() then return end
    if CurTime() < self:GetNextPrimaryFire() then return end
    self:ToggleSilenced()
end

-- Переключение глушителя с анимацией модели; повторное нажатие до конца анимации игнорируется
function SWEP:ToggleSilenced()
    if self:GetSilentTime() ~= -1 then return end

    local seq = self:GetSilenced() and self.SilencerSeqOff or self.SilencerSeqOn
    local vm = self:GetOwner():GetViewModel()
    if IsValid( vm ) then
        vm:SendViewModelMatchingSequence( seq )
    end

    local len = self:SequenceDuration( seq )
    self:SetFireLockTime( len )
    self:SetSilentTime( CurTime() + len )   -- сам флаг глушителя переключит базовый Think в конце анимации
    self:SetNextIdle( CurTime() + len )
end

function SWEP:Think()
    self.MoveSpeedMult = self:GetSilenced() and self.SilencedMoveMult or 1

    -- Отложенный удар после замаха
    if self.PendingAttack and CurTime() >= self.PendingAttack then
        self.PendingAttack = nil
        if IsValid( self:GetOwner() ) then
            local t = self.Primary
            self.SkipKnifeAnim = true      -- анимация уже проиграна при замахе
            self:KnifeAttack( t.Damage, false, t.Dist )
            self.SkipKnifeAnim = false
            self:PostKnifePrimaryAttack()
        end
    end

    return self.BaseClass.Think( self )
end

function SWEP:Holster( ... )
    self.PendingAttack = nil
    return self.BaseClass.Holster( self, ... )
end

-- Вызывается из KnifeAttack на сервере после попадания
function SWEP:OnKnifeHit( victim )
    if not self:GetSilenced() then return end
    if not ( victim:IsPlayer() or victim:IsNPC() ) then return end

    local vel = Angle( 0, self:GetOwner():EyeAngles().y, 0 ):Forward() * 400
    vel.z = vel.z + 256
    victim:SetVelocity( vel )
end
