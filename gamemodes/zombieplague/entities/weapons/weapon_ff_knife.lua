AddCSLuaFile()
SWEP.Base               = "weapon_ff_base"
SWEP.PrintName          = "Knife"
SWEP.DrawAmmo           = false
SWEP.ViewModelFOV       = 60
SWEP.ViewModelFlip      = false
SWEP.CSMuzzleFlashes    = false
SWEP.NotAllowDrop       = true
SWEP.Spawnable              = true
SWEP.Slot               = 0
SWEP.SlotPos            = 1
SWEP.IconLetter     = "j"
SWEP.Category           = "[FF] Counter-Strike: Source Weapons"
SWEP.KillfeedIcon               = "weapons/icons/knife.png"

SWEP.IconLetter = "j"
SWEP.KillIconAddFont = {"CSKillIcons", SWEP.IconLetter, color_white, 0.5}

SWEP.Category               = "[FF] Counter-Strike: Source Weapons"

SWEP.HoldType           = "knife"

SWEP.Spawnable              = true
SWEP.AdminSpawnable         = true

SWEP.ViewModel              = Model("models/frontfire/weapons/cstrike/c_knife_t.mdl")
SWEP.WorldModel             = Model("models/weapons/w_knife_t.mdl")
SWEP.UseHands               = true

SWEP.Weight                 = 4
SWEP.AutoSwitchTo           = false
SWEP.AutoSwitchFrom         = false
SWEP.DrawAmmo               = false
SWEP.IsMelee                = true

SWEP.Primary.ClipSize           = -1
SWEP.Primary.Damage             = 35
SWEP.Primary.DefaultClip        = -1
SWEP.Primary.Automatic          = true
SWEP.Primary.Ammo           ="none"
SWEP.Primary.Dist           = 70

SWEP.KillReward             = 1000

SWEP.Secondary.ClipSize         = -1
SWEP.Secondary.DefaultClip      = -1
SWEP.Secondary.Damage           = 100
SWEP.Secondary.Automatic        = true
SWEP.Secondary.Dist             = 70

--fix wrong chan
sound.Add( {
    name = "Weapon_Knife.Deploy",
    sound = "weapons/knife/knife_deploy1.wav",
    channel = CHAN_ITEM,
    pitch = { 95, 105},
    level = 326,
    volume = 1,
} )

SWEP.MissSound              = Sound("Weapon_Knife.Slash")
SWEP.WallSound              = Sound("Weapon_Knife.Hitwall")
SWEP.HitSound               = Sound("Weapon_Knife.Hit")
SWEP.DeploySound            = Sound("Weapon_Knife.Deploy")
SWEP.DeploySoundTime        = 0


SWEP.DeployShotDelay        = .5

SWEP.KnifeAnimPrimary = ACT_VM_PRIMARYATTACK
SWEP.KnifeAnimSecondary = ACT_VM_SECONDARYATTACK

SWEP.KillfeedIcon               = "weapons/icons/knife.png"

SWEP.ViewModelOffsetPos = Vector( -0.3, 0, 0 )

function SWEP:PostKnifePrimaryAttack() end
function SWEP:PostKnifeSecondaryAttack() end

-- Выбирает следующий удар из списка (чередование левого/правого замаха и т.п.).
-- Элемент списка: { act = ACT_VM_..., snd = "...", hit = "...", wall = "..." }; все поля необязательны.
function SWEP:CycleSwing( list, secondary )
    if not list or #list == 0 then return end

    local key = secondary and "SecondarySwingIndex" or "PrimarySwingIndex"
    local i = ( self[ key ] or 0 ) % #list + 1
    self[ key ] = i

    local s = list[ i ]
    if secondary then
        self.KnifeAnimSecondary = s.act or self.KnifeAnimSecondary
    else
        self.KnifeAnimPrimary = s.act or self.KnifeAnimPrimary
    end
    self.MissSound = s.snd or self.MissSound
    self.HitSound = s.hit or self.HitSound
    self.WallSound = s.wall or self.WallSound
end

-- Общая melee-атака: урон, дистанция и список ударов берутся из оружия.
function SWEP:MeleeAttack( secondary )
    local t = secondary and self.Secondary or self.Primary
    self:CycleSwing( t.Swings, secondary )
    self:KnifeAttack( t.Damage, secondary, t.Dist )
    if secondary then
        self:PostKnifeSecondaryAttack()
    else
        self:PostKnifePrimaryAttack()
    end
end

function SWEP:KnifeAttack(damage, secondary, dist)
    if hook.Run("FFWeaponDoFire", self) == false then
        return false
    end

    dist = dist or 70

    -- print(self:GetSequenceActivityName(self:LookupSequence("huntknife_stab")))

    self:GetOwner():SetAnimation( PLAYER_ATTACK1 )
    self:EmitSound( self.MissSound )

    self:SetNextPrimaryFire( CurTime() + ( self.Primary.Cooldown or 0.5 ) )
    self:SetNextSecondaryFire( CurTime() + ( self.Secondary.Cooldown or 1 ) )

    if not IsValid(self:GetOwner()) then return end

    self:GetOwner():LagCompensation(true)

    local spos = self:GetOwner():GetShootPos()
    local sdest = spos + (self:GetOwner():GetAimVector() * dist)

    local kmins = Vector(1,1,1) * -10
    local kmaxs = Vector(1,1,1) * 10

    local tr = util.TraceHull({start=spos, endpos=sdest, filter=self:GetOwner(), mask=MASK_SHOT_HULL, mins=kmins, maxs=kmaxs})

    if not IsValid(tr.Entity) then
        tr = util.TraceLine({start=spos, endpos=sdest, filter=self:GetOwner(), mask=MASK_SHOT_HULL})
    end

    local hitEnt = tr.Entity


    if not self.SkipKnifeAnim then
        self:SendWeaponAnim( not secondary and self.KnifeAnimPrimary or self.KnifeAnimSecondary )
    end

    self:SetNextIdle(CurTime() + 2)

    if IsValid(hitEnt) then
        local edata = EffectData()
        edata:SetStart(spos)
        edata:SetOrigin(tr.HitPos)
        edata:SetNormal(tr.Normal)
        edata:SetEntity(hitEnt)

        if hitEnt:IsPlayer() or hitEnt:GetClass() == "prop_ragdoll" or hitEnt:IsNPC() then
            util.Effect("BloodImpact", edata)
        end

        self:EmitSound( self.WallSound )

        if SERVER then
            damage = damage or 35

            if hitEnt:IsPlayer() then
                local angle_ply = hitEnt:GetAngles().y - (self:GetOwner():GetPos() - hitEnt:GetPos()):Angle().y
                angle_ply = math.abs(math.NormalizeAngle(angle_ply))

                if angle_ply > 130 then
                    damage = (damage) * 2
                end
            end

            local oldvel = hitEnt:GetVelocity()

            local dmg = DamageInfo()
            dmg:SetDamage(damage)
            dmg:SetAttacker(self:GetOwner())
            dmg:SetInflictor(self or self)
            dmg:SetDamageForce(self:GetOwner():GetAimVector() * 10)
            dmg:SetDamageType( self.MeleeDamageType or DMG_SLASH )
            dmg:SetReportedPosition(tr.StartPos)
            dmg:SetDamagePosition(tr.HitPos)

            local newvel = hitEnt:GetVelocity()
            hitEnt:SetVelocity( oldvel - newvel )

            hitEnt:DispatchTraceAttack(dmg, spos + (self:GetOwner():GetAimVector() * 3), sdest)

            if self.OnKnifeHit then self:OnKnifeHit( hitEnt ) end


        end

        if hitEnt:IsPlayer() or hitEnt:GetClass() == "prop_ragdoll" or hitEnt:IsNPC() then
            self:EmitSound(self.HitSound)
        end
    elseif tr.HitWorld then
        self:EmitSound( self.WallSound )
    end

    if IsFirstTimePredicted() then
        util.Decal("ManhackCut", tr.HitPos + tr.HitNormal, tr.HitPos - tr.HitNormal)
    end


   self:GetOwner():LagCompensation(false)
end

function SWEP:PrimaryAttack()
    self:KnifeAttack(35, false, self.Primary.Dist)
    self:PostKnifePrimaryAttack()
end

function SWEP:SecondaryAttack()
    self:KnifeAttack(60, true, self.Secondary.Dist)
    self:PostKnifeSecondaryAttack()
end

function SWEP:Deploy( )
    local ply = self:GetOwner( )
    local anim = self:GetSilenced( ) and ACT_VM_DRAW_SILENCED or ACT_VM_DRAW
    local seq = self:SelectWeightedSequence( anim )
    local len = self:SequenceDuration( seq )

    self:SendWeaponAnim( anim )

    self:SetNextIdle( CurTime( ) + len )

    self:Resets( )

    self.NextCheckReload = CurTime( ) + ( len * 1.1 )

    self.BurstFire = nil

    if self.DeployShotDelay >= 0 then
        len = self.DeployShotDelay
    end

    self:SetShotsFired( 0 )

    self:SetFireLockTime( len, true )
    self:SetInZoom( false )
    self:SetZoomState( 0 )
    self:SetShotsFiredTime( -1 )
    self:SetRecoverZoomState( 0 )
    self:SetRecoverZoom( -1 )
    self:SetFOVScale( 1 )
    self:SetInReload( false )
    self:SetReloadEnd( 0 )
    self.SoundTablePlay = nil
    self:SetFireModeDelay( -1 )
    self:SetShotgunReloadNext( -1 )
    self:SetShotgunReloadFinish( -1 )
    self:NextPrimaryFire( len )
    self:NextSecondaryFire( len )

    if self.DelayShell then
        self.DelayShellTime = CurTime( ) + self.DelayShellDrop
    end

    self.FixRapidFirePrimary = false

    if CLIENT then

        local vm = self:GetOwner():GetViewModel()
        if IsValid(vm) then
            vm:SetColor(color_white)
            vm:SetMaterial("")

            if (!vm:GetBoneCount()) then return end
            for i=0, vm:GetBoneCount() do
                vm:ManipulateBoneScale( i, Vector(1, 1, 1) )
                vm:ManipulateBoneAngles( i, Angle(0, 0, 0) )
                vm:ManipulateBonePosition( i, Vector(0, 0, 0) )
            end
        end


        local bFlip = false

        local flipconvar = GetConVar("cl_ff_flip")
        if self.ViewModelStandartFlip then
            bFlip = not flipconvar:GetBool( )
        else
            bFlip = flipconvar:GetBool( )
        end

        if ( bFlip ) ~= self.ViewModelFlip then
            self.ViewModelFlip = bFlip
        end
    end

    self.TimeDeploySound = nil

    timer.Simple(0, function()
        if IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon():GetClass() == "weapon_ff_knife" then
            if self.DeploySound and IsFirstTimePredicted( ) then
                if ( self.DeploySoundTime or 0 ) <= 0 then
                    if CurTime( ) >= ( self.NextDeploySound or 0 ) then
                        if self.DeploySoundOnlyClient then
                            if CLIENT then
                                ply:EmitSound( self.DeploySound )
                            end
                        else
                            ply:EmitSound( self.DeploySound )
                        end

                        self.NextDeploySound = CurTime( ) + 0.1
                    end
                else
                    self.TimeDeploySound = CurTime( ) + ( self.DeploySoundTime or 0 )
                end
            end
        end
    end)

    -- if self.SkinModelView then
    --  -- local vm0 = self:GetOwner():GetViewModel(0)
    --  -- if IsValid(vm0) then
    --  --  vm0:SetWeaponModel(self.SkinModelView, self)
    --  -- end
    -- end

    return true
end

function SWEP:MedalOnFrag(target, attacker)
    attacker:AddMedal(MEDAL_KNIFE)
end
