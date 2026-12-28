local cv_flipviewmodel = GetConVar( "cl_ff_flip" )

if ( SERVER ) then

    AddCSLuaFile ( "shared.lua" )
    SWEP.Weight = 5
    SWEP.AutoSwitchTo = false
    SWEP.AutoSwitchFrom = false
end

SWEP.PrintName = "Grenade"
SWEP.Slot = 3
SWEP.SlotPos = 1
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true

-- SWEP.ViewModelFOV            = 80
-- SWEP.ViewModelFlip       = true
SWEP.CSMuzzleFlashes = false

SWEP.HoldType = "grenade"
SWEP.Primary.MaxAmmo = 1
SWEP.Primary.MaxAmmoExt = 2

SWEP.Spawnable = true
SWEP.AdminSpawnable = true
SWEP.UseHands = true
SWEP.AllowDrop = false
SWEP.IsGrenade = true
SWEP.Base = "weapon_ff_base"

SWEP.ViewModel = Model"models/weapons/cstrike/reanims/c_eq_fraggrenade.mdl"
SWEP.WorldModel = Model"models/weapons/w_eq_fraggrenade.mdl"
SWEP.ViewModelOffsetPos = Vector( 0, -1, 0.5 )
SWEP.ViewModelFOV = 80
SWEP.ViewModelFlip = false
SWEP.ViewModelStandartFlip = false
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = 1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "grenade_he"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = 1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"

SWEP.Primed = 0
SWEP.Throw = CurTime( )
SWEP.PrimaryThrow = true

SWEP.IsGrenade = true

SWEP.was_thrown = false
SWEP.detonate_timer = 5
SWEP.DeploySpeed = 2.5
SWEP.DelayTrowTime = 0.4
SWEP.NotAllowDrop = true
SWEP.Primary.Delay = 1.5

/*---------------------------------------------------------
Initialize
---------------------------------------------------------*/
function SWEP:Initialize( )
    if self.SetHoldType then
        self:SetHoldType( self.HoldType )
    end

    self:SetDeploySpeed( self.DeploySpeed )

    self:SetDetTime( 0 )
    self:SetThrowTime( 0 )
    self:SetPin( false )

    self.was_thrown = false

    if CLIENT then
        local bFlip = false

        if self.ViewModelStandartFlip then
            bFlip = not cv_flipviewmodel:GetBool( )
        else
            bFlip = cv_flipviewmodel:GetBool( )
        end

        if ( bFlip ) ~= self.ViewModelFlip then
            self.ViewModelFlip = bFlip
        end
    end
end

function SWEP:GetShotsFired( )
    return 0
end

/*---------------------------------------------------------
Holster
---------------------------------------------------------*/
function SWEP:Holster( )
    self.Primed = 0
    self.Throw = CurTime( )
    return true
end

AccessorFunc( SWEP, "det_time", "DetTime" )
AccessorFunc( SWEP, "trow_delay", "TrowDelay" )

function SWEP:OnSetupDataTables( )
    self:NetworkVar( "Bool", 0, "Pin" )
    self:NetworkVar( "Int", 0, "ThrowTime" )
end

function SWEP:Attack1( scale_velocity )
    if hook.Run( "FFWeaponDoFire", self ) == false then
        return false
    end

    local ct = CurTime( )
    local endTime = ct + self.Primary.Delay
    self:SetNextPrimaryFire( endTime )
    self:SetNextSecondaryFire( endTime )

    self:PullPin( scale_velocity )
end

function SWEP:PrimaryAttack( scale_velocity )
    self:Attack1( 1.5 )
end

function SWEP:SecondaryAttack( )
    self:Attack1( 0.7 )
end

function SWEP:PullPin( scale_velocity )
    self.ScaleVelocity = scale_velocity

    if self:GetPin( ) then return end

    local ply = self:GetOwner( )
    if not IsValid( ply ) then return end

    self:SendWeaponAnim( ACT_VM_PULLPIN )

    if self.SetHoldType then
        self:SetHoldType( self.HoldType )
    end

    self:SetPin( true )

    -- self:SetDetTime(CurTime() + self.detonate_timer)
    self:SetTrowDelay( CurTime( ) + self.DelayTrowTime )
end

function SWEP:Think( )
    local ply = self:GetOwner( )
    if not IsValid( ply ) then return end

    -- pin pulled and attack loose = throw
    if self:GetTrowDelay( ) ~= nil and CurTime( ) > ( self:GetTrowDelay( ) or 0 ) then
        if self:GetPin( ) then
            -- we will throw now
            if not ply:KeyDown( IN_ATTACK ) then

                self:StartThrow( )
                self:SetPin( false )
                self:SendWeaponAnim( ACT_VM_THROW )

                if SERVER then
                    self:GetOwner( ):SetAnimation( PLAYER_ATTACK1 )
                end

            end
        elseif self:GetThrowTime( ) > 0 and self:GetThrowTime( ) < CurTime( ) then
            self:Throw( )
        end
    end
end

function SWEP:BlowInFace( )
    local ply = self:GetOwner( )
    if not IsValid( ply ) then return end

    if self.was_thrown then return end

    self.was_thrown = true

    -- drop the grenade so it can immediately explode

    local ang = ply:GetAngles( )
    local src = ply:GetPos( ) + ( ply:Crouching( ) and ply:GetViewOffsetDucked( ) or ply:GetViewOffset( ))
    src = src + ( ang:Right( ) * 10 )

    self:CreateGrenade( src, Angle( 0, 0, 0 ), Vector( 0, 0, 1 ), Vector( 0, 0, 1 ), ply )

    self:SetThrowTime( 0 )
    self:Remove( )
end

function SWEP:StartThrow( )
    self:SetThrowTime( CurTime( ) + 0.1 )
end

function SWEP:OnAmmoOut( )
    self:Remove( )
end

function SWEP:Throw( )
    if CLIENT then
        self:SetThrowTime( 0 )
    elseif SERVER then

        local ply = self:GetOwner( )
        if not IsValid( ply ) then return end

        if self.was_thrown then return end

        self.was_thrown = true

        local ang = ply:EyeAngles( )
        local src = ply:GetPos( ) + ( ply:Crouching( ) and ply:GetViewOffsetDucked( ) or ply:GetViewOffset( )) + ( ang:Forward( ) / 2 )
        local target = ply:GetEyeTraceNoCursor( ).HitPos
        local tang = ( target - src ):Angle( ) -- A target angle to actually throw the grenade to the crosshair instead of fowards
        -- Makes the grenade go upgwards
        if not self.NotUp then
            if tang.p < 90 then
                tang.p = -2 + tang.p * (( 90 + 10 ) / 90 )
            else
                tang.p = 360 - tang.p
                tang.p = -2 + tang.p * -(( 90 + 10 ) / 90 )
            end
        end
        tang.p = math.Clamp( tang.p, -90, 90 ) -- Makes the grenade not go backwards :/
        local vel = math.min( 800, ( 90 - tang.p ) * 6 )
        local thr = tang:Forward( ) * vel + ply:GetVelocity( )
        thr = thr * ( self.ScaleVelocity or 1.1 )
        if ply:GetVelocity( ):Length( ) >= 10 then
            thr = thr * 1.1
        end
        self:CreateGrenade( src, Angle( 0, 0, 0 ), thr, Vector( 0, 0, 0 ), ply )

        self:SetThrowTime( 0 )
        self:TakePrimaryAmmo( 1 )

        if ply:GetAmmoCount( self:GetPrimaryAmmoType( )) <= 0 then
            self:OnAmmoOut( )
        else
            if self.SetHoldType then
                self:SetHoldType( self.HoldType )
            end

            self:SetDeploySpeed( self.DeploySpeed )

            self:SetDetTime( 0 )
            self:SetThrowTime( 0 )
            self:SetPin( false )

            self.was_thrown = false

            local anim = ACT_VM_DRAW
            local len = self:SequenceDuration( seq )
            self:SendWeaponAnim( anim )

            if self.SetHoldType then
                self:SetHoldType( self.HoldType )
            end

            self:SetThrowTime( 0 )
            self:SetPin( false )
            self:NextPrimaryFire( len )
            self:NextSecondaryFire( len )
            -- timer.Simple(2, function()
            --  if IsValid(self) and self:GetOwner():GetActiveWeapon() == self then

            --  end
            -- end)
        end
    end

    hook.Run( "ThrowGrenade", self:GetOwner( ), self )
end

-- subclasses must override with their own grenade ent
function SWEP:GetGrenadeName( )
    return "grenade_hegrenade"
end

function SWEP:OnCreateGrenade( ) end

function SWEP:CreateGrenade( src, ang, vel, angimp, ply )
    local gren = ents.Create( self:GetGrenadeName( ))
    if not IsValid( gren ) then return end

    gren:SetPos( src )
    gren:SetAngles( ang )

    --   gren:SetVelocity(vel)
    gren:SetOwner( ply )
    gren:Spawn( )

    local phys = gren:GetPhysicsObject()

    if IsValid( phys ) then
        phys:SetMass( 1 )
        phys:Wake( )
    end

    gren:SetVelocity( vel )

    gren:SetFriction( 0.5 )
    gren:SetElasticity( 0.5 )

    local phys = gren:GetPhysicsObject( )
    if IsValid( phys ) then
        phys:SetBuoyancyRatio( 0.5 )
        phys:SetDamping( 0.3, 0.3 )
        phys:EnableGravity( true )
    end
    gren:SetGravity( 0 )
    -- gren:PhysicsInitSphere(2)

    local phys = gren:GetPhysicsObject( )
    if IsValid( phys ) then
        phys:SetVelocity( vel )
        phys:AddAngleVelocity( angimp )
    end
    -- gren:SetAngles(Angle(90, 90, 0))
    local angGren = gren:GetAngles( )
    local angPly = ply:GetAngles( )
    gren:SetAngles( Angle( -90, angPly.y - 90, angGren.z ))

    self:OnCreateGrenade( gren, ang, vel, angimp, ply )

    return gren
end

function SWEP:PreDrop( )
    -- if owner dies or drops us while the pin has been pulled, create the armed
    -- grenade anyway
    if self:GetPin( ) then
        self:BlowInFace( )
    end
end

function SWEP:Deploy( )
    local anim = ACT_VM_DRAW
    local len = self:SequenceDuration( seq )
    self:SendWeaponAnim( anim )

    if self.SetHoldType then
        self:SetHoldType( self.HoldType )
    end

    self:SetThrowTime( 0 )
    self:SetPin( false )
    self:NextPrimaryFire( len )
    self:NextSecondaryFire( len )

    if CLIENT then
        local bFlip = false

        if self.ViewModelStandartFlip then
            bFlip = not cv_flipviewmodel:GetBool( )
        else
            bFlip = cv_flipviewmodel:GetBool( )
        end

        if ( bFlip ) ~= self.ViewModelFlip then
            self.ViewModelFlip = bFlip
        end
    end

    return true
end

function SWEP:Holster( )
    self:SetThrowTime( 0 )
    self:SetPin( false )
    return true
end

function SWEP:Reload( )
    return false
end

local function GetWeaponInSlot(ply, slot)
    for _, wep in pairs(ply:GetWeapons()) do
        if IsValid(wep) and wep:GetSlot() == slot then
            return wep
        end
    end
end

function SWEP:OnRemove()
    if SERVER and IsValid(self:GetOwner()) and self:GetOwner():Alive() then
        local ply = self:GetOwner()

        if ply.LastWeapon then
            local oldwep = ply:GetActiveWeapon()
            ply:LastWeapon()

            if ply:GetActiveWeapon() == oldwep then
                local slot1 = GetWeaponInSlot(ply, 0)
                local slot2 = GetWeaponInSlot(ply, 1)
                local slot3 = GetWeaponInSlot(ply, 2)

                if IsValid(slot1) then
                    ply:SelectWeapon(slot1:GetClass())
                elseif IsValid(slot2) then
                    ply:SelectWeapon(slot2:GetClass())
                elseif IsValid(slot3) then
                    ply:SelectWeapon(slot3:GetClass())
                end
            end
        else
            ply:ConCommand("lastinv")
        end
    end
end
