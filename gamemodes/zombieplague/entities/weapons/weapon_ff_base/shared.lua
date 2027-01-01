local Lerp = Lerp
local IsValid = IsValid
local math = math
local util = util
local net = net
local hook = hook
local bit = bit

-- ===================== ConVars =====================
local cv_debugHitgroup = CreateConVar( "sv_ff_debug_hitgroup", 0, bit.bor( FCVAR_REPLICATED, FCVAR_NOTIFY ), "", 0, 1 )
local cv_defaultDamageForce = CreateConVar( "sv_ff_default_damage_force", 0, bit.bor( FCVAR_REPLICATED, FCVAR_NOTIFY ), "", 0, 1 )
local cv_lagcomp = CreateConVar( "sv_frontfire_clientside_lagcomp", 1, bit.bor( FCVAR_REPLICATED, FCVAR_NOTIFY, FCVAR_ARCHIVE ), "", 0, 1 )
-- Не используется в этом файле, оставлен на случай чтения из других файлов
local cv_dynamicBulletForce = CreateConVar( "zp_dynamic_bullet_force", 1, FCVAR_REPLICATED + FCVAR_NOTIFY, "Toggle the dynamic force of bullets, which is calculated on a distance basis", 0, 1 )
local cv_fovDesired = GetConVar( "fov_desired" ) -- nil на сервере, это нормально

if SERVER then
    cvars.AddChangeCallback( "sv_ff_default_damage_force", function( _, _, value_new )
        local enabled = tobool( tonumber( value_new ) or 0 )
        for _, v in player.Iterator() do
            if enabled then
                v:RemoveEFlags( EFL_NO_DAMAGE_FORCES )
            else
                v:AddEFlags( EFL_NO_DAMAGE_FORCES )
            end
        end
    end )
end

local cv_flipviewmodel, classic_bob, cv_ff_tracer
if CLIENT then
    cv_flipviewmodel = CreateClientConVar( "cl_ff_flip", 0, true, false, "Flip viewmodel", 0, 1 )
    classic_bob = CreateClientConVar( "cl_ff_classicviewbob", 1, true, false, "", 0, 1 )
    cv_ff_tracer = CreateClientConVar( "cl_ff_tracer", "default", true, false, "Tracer name" )
end

AddCSLuaFile()
include( "ammo.lua" )
if CLIENT then
    include( "crosshair.lua" )
    include( "scope.lua" )
else
    AddCSLuaFile( "crosshair.lua" )
    AddCSLuaFile( "scope.lua" )
    AddCSLuaFile( "ammo.lua" )
end

-- ===================== Sounds =====================
sound.Add( { name = "newshell.pistol", channel = CHAN_ITEM, volume = 0.5, level = 75,
    sound = { "weapons/shell/pistol01.wav", "weapons/shell/pistol01.wav", "weapons/shell/pistol03.wav" } } )
sound.Add( { name = "newshell.rifle", channel = CHAN_ITEM, volume = 0.5, level = 75,
    sound = { "weapons/shell/rifle01.wav", "weapons/shell/rifle02.wav", "weapons/shell/rifle03.wav" } } )
sound.Add( { name = "newshell.shotgun", channel = CHAN_ITEM, volume = 0.5, level = 100,
    sound = { "weapons/shell/shotgun01.wav", "weapons/shell/shotgun02.wav", "weapons/shell/shotgun03.wav" } } )

-- ===================== Shared helpers =====================
local function UpdateViewModelFlip( wep )
    if not CLIENT then return end
    local flip = cv_flipviewmodel:GetBool()
    if wep.ViewModelStandartFlip then flip = not flip end
    wep.ViewModelFlip = flip
end

local function ResetViewModel( vm )
    if not ( CLIENT and IsValid( vm ) ) then return end
    vm:SetColor( color_white )
    vm:SetMaterial( "" )
    for i = 0, vm:GetBoneCount() - 1 do
        vm:ManipulateBoneScale( i, Vector( 1, 1, 1 ) )
        vm:ManipulateBoneAngles( i, Angle( 0, 0, 0 ) )
        vm:ManipulateBonePosition( i, Vector( 0, 0, 0 ) )
    end
end

local function ClampAbs( v, lim )
    lim = math.abs( lim )
    return math.Clamp( v, -lim, lim )
end

local function NextFireTime( current, delay )
    local now = CurTime()
    local diff = now - current
    if diff > engine.TickInterval() or diff < 0 then
        current = now
    end
    return current + delay
end

local HITGROUP_NAMES = {
    [HITGROUP_GENERIC] = "GENERIC",
    [HITGROUP_HEAD] = "HEAD",
    [HITGROUP_CHEST] = "CHEST",
    [HITGROUP_STOMACH] = "STOMACH",
    [HITGROUP_LEFTARM] = "LEFTARM",
    [HITGROUP_RIGHTARM] = "RIGHTARM",
    [HITGROUP_LEFTLEG] = "LEFTLEG",
    [HITGROUP_RIGHTLEG] = "RIGHTLEG",
    [HITGROUP_GEAR] = "GEAR",
}

local MAT_PENETRATION_SCALE = {
    [MAT_CONCRETE] = 0.5,
    [MAT_DIRT] = 0.7,
    [MAT_METAL] = 0.5,
    [MAT_WOOD] = 0.8,
    [MAT_GRASS] = 0.9,
    [MAT_TILE] = 0.9,
    [MAT_SAND] = 0.9,
    [MAT_DEFAULT] = 0,
}

local DEFAULT_MAX_VIEWPUNCH = Angle( 20, 20, 20 )
local DEFAULT_FIRE_MODES = { { Name = "Automatic", Automatic = true, ShotCount = 1, Delay = 0 } }
local DEFAULT_HITGROUP_SCALE = {}
local BULLET_ID_LIMIT = 50 ^ 2
local TRACE_LENGTH = 2 ^ 32
local TIMING_TEMPLATE = "{\ntime = %s,\nsong = {\"%s\"},\n},"

local tickInterval = engine.TickInterval()

-- ===================== SWEP base =====================
SWEP.Base = "weapon_base"
SWEP.IsFrontfireWep = true

SWEP.PrintName = "Frontfire base"
SWEP.Author = "denomito"
SWEP.Slot = 1
SWEP.SlotPos = 0
SWEP.ViewModelFOV = 85
SWEP.ViewModelFlip = false
SWEP.ViewModelStandartFlip = false
SWEP.DrawAmmo = true
SWEP.DrawCrosshair = true
SWEP.CSMuzzleFlashes = false
SWEP.CSMuzzleX = true
SWEP.AutoSwitchTo = false
SWEP.AutoSwitchFrom = false
SWEP.ArmorScale = 0.75
SWEP.MoveSpeedMult = 1
SWEP.DamageForceApply = true
SWEP.DamageForce = 65

SWEP.Weight = -1
SWEP.ResetFireShotsTime = 0.03
SWEP.ViewPunchAnglesScale = 3

SWEP.HoldType = "shotgun"
SWEP.Category = "Frontfire"
SWEP.UseHands = true
SWEP.Spawnable = false
SWEP.NoShell = true

SWEP.MoveAddSpreadAir = 0.04
SWEP.MoveAddSpreadCrouch = 0
SWEP.MoveAddSpreadSlowWalk = 0
SWEP.MoveAddSpreadWalk = 0.043
SWEP.MoveAddSpreadSprinting = 0
SWEP.PercentForAddSpread = 0.25

SWEP.DeployShotDelay = -1

SWEP.Primary.Sound = nil
SWEP.Primary.Damage = 1
SWEP.Primary.NumShots = 1
SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Ammo = "none"
SWEP.Primary.Automatic = false
SWEP.Primary.TakeAmmo = 1
SWEP.Primary.AnimAttack = ACT_VM_PRIMARYATTACK
SWEP.Primary.AnimAttackSilenced = ACT_VM_PRIMARYATTACK_SILENCED
SWEP.Primary.RPM = 600
SWEP.Primary.Delay = .1
SWEP.Primary.ChanceChangeSide = 45
SWEP.Primary.Pitch = -.5
SWEP.Primary.Yaw = .3
SWEP.Primary.MultSpreadPerShot = 1.1
SWEP.Primary.DistanceMax = 600
SWEP.Primary.DistanceMin = 200
SWEP.Primary.PunchScale = 0.022
SWEP.Primary.ScaleShotgunPatternX = 1
SWEP.Primary.ScaleShotgunPatternY = 1
SWEP.Primary.AddSpeadPerShot = 0.01
SWEP.Primary.MaxSpread = 0.045
SWEP.Primary.ResetShotsScale = 1.8
SWEP.Primary.ResetShotsScaleBurst = 1.3
SWEP.PenetrationMax = 2
SWEP.PenetrationPower = 64
SWEP.PenetrationDamageScale = 1

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Ammo = "none"
SWEP.Secondary.Automatic = false
SWEP.Secondary.TakeAmmo = 1
SWEP.Secondary.AnimAttack = ACT_VM_SECONDARYATTACK
SWEP.Secondary.Zoom = { 0.25, 0.1 }
SWEP.Secondary.ScopeWScale = 0.9
SWEP.Secondary.ScopeHScale = 0.9
SWEP.Secondary.ScopeColor = color_white
SWEP.Secondary.ZoomTime = 0.2
SWEP.Secondary.ZoomRPMScale = 1
SWEP.Secondary.ZoomMaxState = 1
SWEP.Secondary.ZoomUnZoomOnAttack = false
SWEP.Secondary.SpeadNoZoom = 0
SWEP.Secondary.IsSilent = false

SWEP.ShellModel = 1
SWEP.ShellAttachment = "2"
SWEP.IconScaleW = 1
SWEP.IconScaleH = 0.5

-- ===================== CLIENT: отрисовка =====================
if CLIENT then
    local BaseClass = baseclass.Get( "weapon_base" )
    local angMeta = debug.getregistry().Angle
    local AngRight = angMeta.Right
    local AngUp = angMeta.Up
    local AngForward = angMeta.Forward
    local AngRotateAroundAxis = angMeta.RotateAroundAxis

    surface.CreateFont( "CSSelectIcons", { font = "csd", weight = "500", size = ScreenScale( 60 ), antialiasing = true, additive = true, blursize = 1, scanlines = 2 } )
    surface.CreateFont( "CSKillIcons", { font = "csd", weight = "500", size = ScreenScale( 30 ), antialiasing = true, additive = true } )

    cvars.AddChangeCallback( "cl_ff_flip", function()
        for _, v in ipairs( ents.GetAll() ) do
            if IsValid( v ) and v:IsWeapon() and v.IsFrontfireWep then
                UpdateViewModelFlip( v )
            end
        end
    end )

    function SWEP:OnRemove()
        if IsValid( self.WMEnt ) then
            self.WMEnt:Remove()
        end
    end

    function SWEP:DrawWorldModel()
        local wm = self.WMEnt
        local owner = self:GetOwner()
        local lply = LocalPlayer()
        local spectatingOwner = lply:GetObserverMode() == OBS_MODE_IN_EYE and lply:GetObserverTarget() == owner

        if not ( self.WMPos and self.WMAng and IsValid( wm ) ) or spectatingOwner then
            self:DrawModel()
            return
        end

        if IsValid( owner ) then
            local bone = owner:LookupBone( "ValveBiped.Bip01_R_Hand" )
            if not bone then return end

            local pos, ang = owner:GetBonePosition( bone )
            if not ( pos and ang ) then return end

            AngRotateAroundAxis( ang, AngRight( ang ), self.WMAng[ 1 ] )
            AngRotateAroundAxis( ang, AngUp( ang ), self.WMAng[ 2 ] )
            AngRotateAroundAxis( ang, AngForward( ang ), self.WMAng[ 3 ] )

            pos = pos + self.WMPos[ 1 ] * AngRight( ang )
            pos = pos + self.WMPos[ 2 ] * AngForward( ang )
            pos = pos + self.WMPos[ 3 ] * AngUp( ang )

            wm:SetRenderOrigin( pos )
            wm:SetRenderAngles( ang )
            wm:DrawModel()
        else
            wm:SetRenderOrigin( self:GetPos() )
            wm:SetRenderAngles( self:GetAngles() )
            wm:DrawModel()
            wm:DrawShadow()
        end
    end

    -- Bob: кэшируется на кадр, так как вызывается из CalcView и CalcViewModelView
    -- Источник: https://steamcommunity.com/id/schwarzkruppzo
    local CL_BOBCYCLE, CL_BOBUP, CL_BOB = 0.8, 0.5, 0.01
    local bobFrame, bobValue = -1, 0

    function SWEP:CalcBob()
        local frame = FrameNumber()
        if bobFrame == frame then return bobValue end
        bobFrame = frame
        bobValue = 0

        local ply = self:GetOwner()
        if not ( IsValid( ply ) and ply.GetVelocity ) then return bobValue end

        local bobtime = CurTime()
        local cycle = bobtime - math.ceil( bobtime / CL_BOBCYCLE ) * CL_BOBCYCLE
        cycle = cycle / CL_BOBCYCLE

        if cycle < CL_BOBUP then
            cycle = math.pi * cycle / CL_BOBUP
        else
            cycle = math.pi + math.pi * ( cycle - CL_BOBUP ) / ( 1 - CL_BOBUP )
        end

        local vel = ply:GetVelocity()
        local bob = math.sqrt( vel.x * vel.x + vel.y * vel.y ) * CL_BOB
        bob = bob * 0.3 + bob * 0.7 * math.sin( cycle )
        bobValue = math.Clamp( bob, -7, 4 )
        return bobValue
    end

    SWEP.ViewModelOffsetPos = Vector( 1.5, 3.6, 0 )
    SWEP.ViewModelOffsetAng = Angle( 0, 0, 0 )

    function SWEP:CalcViewModelView( vm, oldPos, oldAng, pos, ang )
        if not IsValid( self:GetOwner() ) then return end

        local nPos, nAng
        if classic_bob:GetBool() then
            if not ( oldPos and oldAng ) then return end
            local bob = self:CalcBob()
            nPos = oldPos + ( oldAng:Forward() - oldAng:Right() * 0.05 + oldAng:Up() * 0.25 ) * bob * 0.4 - Vector( 0, 0, 1 - bob )
            nAng = oldAng
        else
            nPos, nAng = pos, ang
        end

        local offsetPos = self.ViewModelOffsetPos
        local offset = ang:Right() * offsetPos.x - ang:Up() * offsetPos.z - ang:Forward() * offsetPos.y

        return nPos + offset, nAng + self.ViewModelOffsetAng
    end

    function SWEP:CalcView( ply, pos, ang, fov )
        local owner = self:GetOwner()
        local lply = LocalPlayer()

        -- Наблюдатель, смотрящий от лица владельца, получает текущий FOV
        local defFov = tonumber( cv_fovDesired:GetDefault() ) or 75
        if not lply:Alive() and lply:GetObserverTarget() == owner and fov >= defFov then
            fov = cv_fovDesired:GetInt()
        end

        fov = fov * self:GetFOVScale()

        if classic_bob:GetBool() then
            pos[ 3 ] = pos[ 3 ] + ( self:CalcBob() or 0 )
        end

        return pos, ang, fov
    end

    function SWEP:DrawWeaponSelection( x, y, wide, tall, alpha )
        if self.Icon then
            local iconH = tall * self.IconScaleH
            surface.SetDrawColor( 255, 255, 255, 255 )
            surface.SetTexture( self.Icon )
            surface.DrawTexturedRect( x + wide * 0.2, y + iconH * 0.5, tall * self.IconScaleW, iconH )
            return
        end

        if self.IconLetter then
            draw.SimpleText( self.IconLetter, "CSSelectIcons", x + wide * 0.5, y + tall * 0.2, Color( 255, 238, 0 ), TEXT_ALIGN_CENTER )
        else
            BaseClass.DrawWeaponSelection( self, x, y, wide, tall, alpha )
        end
    end

    function SWEP:ShouldDrawViewModel()
        return not ( self:GetInZoom() and self.Secondary.ZoomNoDrawViewModel )
    end

    function SWEP:AdjustMouseSensitivity()
        local ply = self:GetOwner()
        if not ( IsValid( ply ) and ply.GetFOV and self:GetInZoom() and cv_fovDesired ) then return 1 end

        local fov = ply:GetFOV() * self:GetFOVScale()
        local maxFov = math.Clamp( cv_fovDesired:GetInt(), 75, cv_fovDesired:GetMax() or 100 )
        if fov >= maxFov then return 1 end

        return 1 - ( maxFov - fov ) / maxFov
    end

    -- Клиентские данные по выстрелам (отладка, developer >= 2)
    local shotMarkers = {}
    local cv_developer = GetConVar( "developer" )

    net.Receive( "ff_weapon.fire", function()
        local _ = net.ReadEntity()
        local ent = net.ReadEntity()
        local pos = net.ReadVector()

        shotMarkers[ #shotMarkers + 1 ] = { pos = pos, time = CurTime() + 5 }
        hook.Run( "ReceiveWeaponShot", _, ent, pos )
    end )

    net.Receive( "ff_weapon.hitgroup_info", function()
        local target = net.ReadEntity()
        local inf = net.ReadEntity()
        local attacker = net.ReadEntity()
        local tbl = net.ReadTable()
        local totalDamage = net.ReadUInt( 32 )

        hook.Run( "ClientFFKillTargetHitgroupInfo", target, inf, attacker, tbl, totalDamage )
    end )

    hook.Add( "PostDrawTranslucentRenderables", "FFWeaponShotDebug", function()
        if cv_developer:GetInt() < 2 then return end
        if not LocalPlayer():IsSuperAdmin() then return end

        local now = CurTime()
        render.SetColorMaterial()
        for i = #shotMarkers, 1, -1 do
            local m = shotMarkers[ i ]
            if now > m.time then
                table.remove( shotMarkers, i )
            else
                render.DrawSphere( m.pos, 2, 5, 5, color_white )
            end
        end
    end )

    hook.Add( "InitPostEntity", "FFWeaponsIcons", function()
        for _, v in ipairs( weapons.GetList() ) do
            if v.Base == "weapon_ff_base" then
                if v.KillIconAddFont then
                    killicon.AddFont( v.ClassName, unpack( v.KillIconAddFont ) )
                end
                if v.KillIconAdd then
                    killicon.Add( v.ClassName, unpack( v.KillIconAdd ) )
                end
            end
        end
    end )
end

-- ===================== SERVER: сетевые строки =====================
if SERVER then
    util.AddNetworkString( "ff_weapon.fire" )
    util.AddNetworkString( "ff_weapon.reload" )
    util.AddNetworkString( "ff_weapon.hitgroup_info" )
end

-- ===================== Setup / lifecycle =====================
function SWEP:Initialize2() end

function SWEP:Initialize()
    self:SetHoldType( self.HoldType )

    if CLIENT then
        if self.WMPos and self.WMAng then
            self.WMEnt = ClientsideModel( self.WorldModel, RENDERGROUP_BOTH )
            self.WMEnt:SetNoDraw( true )
        end
        UpdateViewModelFlip( self )
    end

    local autoSounds = self.SoundTableAuto
    if autoSounds then
        self.MuteSounds = self.MuteSounds or {}
        for _, v in ipairs( autoSounds ) do
            local snds = {}
            for i, snd in ipairs( v.song ) do
                self.MuteSounds[ snd ] = true
                snds[ i ] = "FF" .. snd
                FFCopySound( snd )
            end

            self.SoundTable = self.SoundTable or {}
            table.insert( self.SoundTable, { time = v.time, song = snds } )
        end
    end

    self:Initialize2()
end

function SWEP:SetupDataTables()
    self:NetworkVar( "Int", 0, "ShotsFired" )
    self:NetworkVar( "Int", 1, "ShotsFiredOld" )
    self:NetworkVar( "Int", 2, "FireMode" )
    self:NetworkVar( "Int", 3, "ZoomState" )
    self:NetworkVar( "Int", 4, "FireModeBulletShoted" )
    self:NetworkVar( "Int", 5, "LastBulletPredictedID" )
    self.NetworkVarIntCount = 5

    self:NetworkVar( "Float", 0, "ResetFireShots" )
    self:NetworkVar( "Float", 1, "RecoverZoom" )
    self:NetworkVar( "Float", 2, "RecoverZoomState" )
    self:NetworkVar( "Float", 3, "ReloadEnd" )
    self:NetworkVar( "Float", 4, "ViewPunchStart" )
    self:NetworkVar( "Float", 5, "ViewPunchTimeBack" )
    self:NetworkVar( "Float", 6, "ViewPunchLerp" )
    self:NetworkVar( "Float", 7, "FOVScale" )
    self:NetworkVar( "Float", 8, "FOVScaleStart" )
    self:NetworkVar( "Float", 9, "FOVScaleTime" )
    self:NetworkVar( "Float", 10, "FOVScaleTo" )
    self:NetworkVar( "Float", 11, "FOVScaleFrom" )
    self:NetworkVar( "Float", 12, "ShotsFiredTime" )
    self:NetworkVar( "Float", 13, "SilentTime" )
    self:NetworkVar( "Float", 14, "FireModeDelay" )
    self:NetworkVar( "Float", 15, "ShotgunReloadFinish" )
    self:NetworkVar( "Float", 16, "ShotgunReloadNext" )
    self:NetworkVar( "Float", 17, "NextIdle" )
    self.NetworkVarIntFloat = 17

    self:NetworkVar( "Bool", 0, "Silenced" )
    self:NetworkVar( "Bool", 1, "Automatic" )
    self:NetworkVar( "Bool", 2, "InZoom" )
    self:NetworkVar( "Bool", 3, "IsLeftBarrel" )
    self:NetworkVar( "Bool", 4, "InReload" )
    self.NetworkVarIntBool = 4

    self:NetworkVar( "Vector", 1, "ViewPunchFrom" )
    self:NetworkVar( "Vector", 2, "ViewPunchTo" )
    self:NetworkVar( "Vector", 3, "ViewPunchMax" )
    self.NetworkVarIntVector = 3

    self:SetSilentTime( -1 )
    self:SetShotsFired( 0 )
    self:SetShotsFiredTime( -1 )
    self:SetZoomState( 0 )
    self:SetInZoom( false )
    self:SetFireMode( 1 )
    self:SetAutomatic( self.Primary.Automatic )
    self:SetResetFireShots( -1 )
    self:SetRecoverZoomState( 0 )
    self:SetRecoverZoom( -1 )
    self:SetFOVScaleStart( -1 )
    self:SetFOVScaleTo( -1 )
    self:SetFOVScale( 1 )
    self:SetFOVScaleTime( -1 )
    self:SetNextIdle( 0 )

    if self.OnSetupDataTables then
        self:OnSetupDataTables()
    end
end

function SWEP:Resets()
    self:SetSilentTime( -1 )
    self:SetFireModeDelay( -1 )

    if self.LockFireReset then
        self.LockFire = nil
        self.LockFireTimer = nil
    end
end

function SWEP:NextPrimaryFire( delay )
    self:SetNextPrimaryFire( NextFireTime( self:GetNextPrimaryFire(), delay ) )
end

function SWEP:NextSecondaryFire( delay )
    self:SetNextSecondaryFire( NextFireTime( self:GetNextSecondaryFire(), delay ) )
end

function SWEP:SetFireLockTime( time )
    self:NextPrimaryFire( time )
    self:NextSecondaryFire( time )
end

function SWEP:Deploy()
    local owner = self:GetOwner()
    local anim = self:GetSilenced() and ACT_VM_DRAW_SILENCED or ACT_VM_DRAW
    local seq = self:SelectWeightedSequence( anim )
    local len = self:SequenceDuration( seq )

    self:SendWeaponAnim( anim )
    self:SetNextIdle( CurTime() + len )
    self:Resets()

    self.NextCheckReload = CurTime() + len * 1.1
    self.BurstFire = nil
    self.TimeDeploySound = nil

    self:SetShotsFired( 0 )
    self:SetInZoom( false )
    self:SetZoomState( 0 )
    self:SetShotsFiredTime( -1 )
    self:SetRecoverZoomState( 0 )
    self:SetRecoverZoom( -1 )
    self:SetFOVScale( 1 )
    self:SetInReload( false )
    self:SetReloadEnd( 0 )
    self:SetFireModeDelay( -1 )
    self:SetShotgunReloadNext( -1 )
    self:SetShotgunReloadFinish( -1 )
    self.SoundTablePlay = nil

    if self.DeployShotDelay >= 0 then
        len = self.DeployShotDelay
    end
    self:SetFireLockTime( len )

    if CLIENT then
        ResetViewModel( owner:GetViewModel() )
        UpdateViewModelFlip( self )
    end

    if self.DeploySound and IsFirstTimePredicted() then
        if ( self.DeploySoundTime or 0 ) <= 0 then
            if CurTime() >= ( self.NextDeploySound or 0 ) then
                if not self.DeploySoundOnlyClient or CLIENT then
                    owner:EmitSound( self.DeploySound )
                end
                self.NextDeploySound = CurTime() + 0.1
            end
        else
            self.TimeDeploySound = CurTime() + self.DeploySoundTime
        end
    end

    return true
end

function SWEP:Holster()
    self:Resets()
    self:SetInZoom( false )
    self:SetZoomState( 0 )
    self:SetRecoverZoomState( 0 )
    self:SetRecoverZoom( -1 )
    self:SetFOVScale( 1 )

    if CLIENT then
        local owner = self:GetOwner()
        if IsValid( owner ) then
            ResetViewModel( owner:GetViewModel() )
        end
    end

    return true
end

-- ===================== View punch =====================
function SWEP:GetViewPunch2()
    local vp = self.viewpunch
    if not vp then return Angle( 0, 0, 0 ) end

    local max = self:GetViewPunchMax()
    return Angle(
        ClampAbs( vp.x or 0, max.x ),
        ClampAbs( vp.y or 0, max.y ),
        ClampAbs( vp.z or 0, max.z )
    )
end

function SWEP:ViewPunch2( ang, max )
    max = max or self.Primary.MaxViewPunch or DEFAULT_MAX_VIEWPUNCH

    local cur = self:GetViewPunch2()
    local from = Vector( cur.x, cur.y, cur.z )
    local to = Vector( ang.x, ang.y, ang.z )

    self.viewpunch = self.viewpunch or {}
    self:SetViewPunchStart( CurTime() )
    self:SetViewPunchFrom( from )
    self:SetViewPunchTo( to )
    self:SetViewPunchLerp( 0.01 )
    self:SetViewPunchMax( Vector( max.x, max.y, max.z ) )

    -- В момент старта прогресс равен 0, значит значение равно from
    self.viewpunch.x = from.x
    self.viewpunch.y = from.y
    self.viewpunch.z = from.z
end

function SWEP:ThinkViewPunch()
    local vp = self.viewpunch
    if not vp then return end

    local t = ( CurTime() - self:GetViewPunchStart() ) / self:GetViewPunchLerp()
    local from, to = self:GetViewPunchFrom(), self:GetViewPunchTo()

    vp.x = Lerp( t, from.x, to.x )
    vp.y = Lerp( t, from.y, to.y )
    vp.z = Lerp( t, from.z, to.z )
end

function SWEP:ApplyRecoil( punch, ang )
    local owner = self:GetOwner()
    self:ViewPunch2( punch + ang )

    local viewang = owner:GetViewPunchAngles() + ang * self.ViewPunchAnglesScale
    owner:SetViewPunchAngles( viewang )

    for _, v in ipairs( owner:GetPlayerSpectatorsInEyes() ) do
        v:SetViewPunchAngles( viewang )
    end
end

-- ===================== Hit groups / damage =====================
local default_hitgroup = DEFAULT_HITGROUP_SCALE

function SWEP:GetScaleHitGroup( hitgroup, dmginfo, target, tr )
    local callback = hook.Run( "FFHitGroupScale", self, hitgroup, dmginfo, target, tr )
    if callback then
        return callback[ hitgroup ] or 1
    end

    local scale = self.HitGroupScale or default_hitgroup
    return scale[ hitgroup ] or 1
end

function SWEP:CalculateDamageDistance( dist, endDist, startDist, baseDamage, minDamage )
    if dist <= startDist then return baseDamage end
    if dist >= endDist then return minDamage end

    local t = ( dist - startDist ) / ( endDist - startDist )
    return baseDamage - ( baseDamage - minDamage ) * t
end

function SWEP:GetPrimaryDamage( tr, dmginfo )
    return hook.Run( "FFPrimaryDamage", self, tr, dmginfo ) or self.Primary.Damage
end

function SWEP:GetArmorScale( target, attacker, dmginfo )
    return hook.Run( "FFArmorScale", self, self.ArmorScale, target, attacker, dmginfo ) or self.ArmorScale
end

function SWEP:GetDamageForce()
    local forceTable = { force = self.DamageForce }
    hook.Run( "MultiplierCustomDamageForce", self, forceTable )
    return forceTable.force
end

function SWEP:CalculateTimeToKill( targetHealth, fireRate, damage, dist, hitgroup )
    targetHealth = targetHealth or 100
    fireRate = fireRate or 600
    damage = damage or 30

    if dist then
        damage = self:CalculateDamageDistance( dist, self.Primary.DistanceMax, self.Primary.DistanceMin, damage, self.Primary.DamageMin or damage * 0.5 )
    end

    if hitgroup then
        damage = damage * self:GetScaleHitGroup( hitgroup )
    end

    local shotsToKill = math.ceil( targetHealth / damage )
    return shotsToKill / ( fireRate / 60 )
end

-- ===================== Movement / spread =====================
function SWEP:GetPercentForAddSpread()
    return self.PercentForAddSpread
end

function SWEP:GetAddSpread()
    local ply = self:GetOwner()
    if not IsValid( ply ) then return 0 end

    local vel = ply:GetVelocity()
    local speed2D = vel:Length2D()
    local speed3D = vel:Length()
    local threshold = ply:GetMaxSpeed() * self:GetPercentForAddSpread()

    if not ply:OnGround() then return self.MoveAddSpreadAir or 0.1 end
    if ply:Crouching() then return self.MoveAddSpreadCrouch or 0.1 end
    if ply:IsWalking() and speed3D >= threshold then return self.MoveAddSpreadSlowWalk or 0.1 end
    if ply:IsSprinting() and speed3D >= threshold then return self.MoveAddSpreadSprinting or 0.1 end
    if speed2D >= threshold then return self.MoveAddSpreadWalk or 0.1 end

    return 0
end

function SWEP:GetSpread()
    local spread = ( self:GetShotsFired() - 1 ) * self.Primary.AddSpeadPerShot
    return math.min( spread, self.Primary.MaxSpread )
end

function SWEP:CalcSpread( scale )
    local spread = self:GetSpread() + self:GetAddSpread()
    if not self:GetInZoom() then
        spread = spread + self.Secondary.SpeadNoZoom
    end
    return math.max( spread * ( scale or 1 ), 0 )
end

-- ===================== Punch / sound / misc getters =====================
function SWEP:GetWorldModelEnt()
    if CLIENT and IsValid( self.WMEnt ) then
        return self.WMEnt
    end
    return self
end

function SWEP:GetAnimRate( anim )
    local rates = self.AnimRate
    return rates and rates[ anim ] or 1
end

function SWEP:GetAkimboAttackAnim()
    return self:GetIsLeftBarrel() and ACT_VM_PRIMARYATTACK or ACT_VM_SECONDARYATTACK
end

function SWEP:GetPrimaryAttackAnim()
    local anim = self:GetSilenced() and self.Primary.AnimAttackSilenced or self.Primary.AnimAttack
    if isstring( anim ) then
        anim = self:LookupSequence( anim )
    end
    return anim
end

function SWEP:GetRPM()
    local num = 60 / self.Primary.RPM
    if self:GetInZoom() then
        num = num * self.Secondary.ZoomRPMScale
        if self.Secondary.ZoomRPM then
            num = 60 / self.Secondary.ZoomRPM
        end
    end
    return num
end

function SWEP:GetPunch()
    local tbl = ( self.Primary.UsePatternPunch and self.Primary.PatternPunch ) or self.RandomPatternPunch or {}
    local punch = tbl[ math.Clamp( self:GetShotsFired(), 1, #tbl ) ] or tbl[ 1 ] or Angle()
    return hook.Run( "FFWeaponGetPunchPattern", self, punch ) or punch
end

function SWEP:GetPrimarySound()
    if self:GetSilenced() then
        return self.Primary.SoundSilenced, 65
    end
    return self.Primary.Sound
end

function SWEP:GetShellModel() return self.ShellModel end
function SWEP:GetShellAttachment() return self.ShellAttachment end
function SWEP:GetShotgunPattern() return self.Primary.ShotGunPattern end
function SWEP:GetReloadAnim() return self:GetSilenced() and ACT_VM_RELOAD_SILENCED or ACT_VM_RELOAD end

-- Отключено: гильзы не создаются. Методы оставлены, чтобы не ломать вызовы в других файлах.
function SWEP:CreateShell( shell, attachment, shelltype, delay ) end

function SWEP:GetShellDir( attach )
    local owner = self:GetOwner()
    local punch = self:GetViewPunch2()
    local angles = owner:EyeAngles()
    angles.x = punch.x + angles.x
    angles.y = punch.y + angles.y

    local shellVel, shellOrigin = Vector(), Vector()
    shellVel, shellOrigin = GetDefaultShellInfo( owner, attach, owner:GetVelocity(), shellVel, shellOrigin, angles, 20, -8, not self.ViewModelFlip and 10 or -10, false )
    return shellOrigin, shellVel, angles.y
end

function SWEP:ShouldDrawViewModel()
    return not ( self:GetInZoom() and self.Secondary.ZoomNoDrawViewModel )
end

function SWEP:OnPrimaryAttack() end
function SWEP:Think2() end

-- ===================== Visual effects =====================
function SWEP:ShootEffects2( anim )
    local owner = self:GetOwner()
    anim = anim or self:GetPrimaryAttackAnim()

    local len = self:SequenceDuration( self:SelectWeightedSequence( anim ) )
    self:SetNextIdle( CurTime() + len )

    if IsValid( owner ) then
        owner:MuzzleFlash()
        owner:SetAnimation( PLAYER_ATTACK1 )
        self:SendWeaponAnim( anim )
    end
end

function SWEP:FireAnimationEvent( pos, ang, event, options )
    if not self.CSMuzzleFlashes then return end

    if event == 5001 or event == 5011 or event == 5021 or ( event == 5031 and self:GetSilenced() ) then
        return true
    end
    if event == 20 then
        return true
    end
end

-- ===================== Reload =====================
function SWEP:ShotgunReload()
    local owner = self:GetOwner()
    local ct = CurTime()

    local finish = self:GetShotgunReloadFinish()
    if finish ~= -1 and ct >= finish then
        self:SendWeaponAnim( ACT_SHOTGUN_RELOAD_FINISH )
        self:SetShotgunReloadFinish( -1 )
        self:SetNextIdle( ct + self:SequenceDuration( self:SelectWeightedSequence( ACT_SHOTGUN_RELOAD_FINISH ) ) )
    end

    local nextReload = self:GetShotgunReloadNext()
    if nextReload ~= -1 and ct >= nextReload then
        local ammoType = self:GetPrimaryAmmoType()
        local len = self:SequenceDuration( self:SelectWeightedSequence( ACT_VM_RELOAD ) ) * 1.1
        local ammoLeft = owner:GetAmmoCount( ammoType ) - 1

        self:SetClip1( math.min( self:Clip1() + 1, self:GetMaxClip1() ) )
        owner:SetAmmo( ammoLeft, ammoType )
        self:SetShotgunReloadNext( ct + len )

        self:SendWeaponAnim( ACT_VM_RELOAD )

        if self:Clip1() >= self:GetMaxClip1() or ammoLeft <= 0 then
            self:SetShotgunReloadFinish( ct + len )
            self:SetShotgunReloadNext( -1 )
        else
            owner:SetAnimation( PLAYER_RELOAD )
        end
    end
end

function SWEP:StandartReload( anim )
    local owner = self:GetOwner()
    if self:GetMaxClip1() <= 0 or self:Clip1() >= self:GetMaxClip1() or self:GetInReload() then return end
    if owner:GetAmmoCount( self:GetPrimaryAmmoType() ) <= 0 then return end

    local len = self:SequenceDuration( self:SelectWeightedSequence( anim ) )
    self.NextCheckReload = CurTime() + len * 1.5

    self:SetInReload( true )
    self:SetReloadEnd( CurTime() + len )
    self:SendWeaponAnim( anim )
    owner:SetAnimation( PLAYER_RELOAD )
    self:PlaySoundTable()
    self:SetNextIdle( CurTime() + len )
end

function SWEP:Reload()
    if CLIENT then return end

    local ct = CurTime()
    local owner = self:GetOwner()

    if ct < self:GetNextPrimaryFire() or ct < self:GetNextSecondaryFire() or self.LockFire then return end
    if owner:GetAmmoCount( self:GetPrimaryAmmoType() ) <= 0 then return end

    self:SetInZoom( false )
    self:SetNextIdle( 0 )

    if not self.ShotgunReloadLike then
        local anim = self:GetReloadAnim()
        self.NextCheckReload = ct + self:SequenceDuration( self:SelectWeightedSequence( anim ) ) * 1.5
        self:StandartReload( anim )
        self:UnZoom()
    elseif self:Clip1() < self:GetMaxClip1() then
        local startLen = self:SequenceDuration( self:SelectWeightedSequence( ACT_SHOTGUN_RELOAD_START ) )
        local reloadLen = self:SequenceDuration( self:SelectWeightedSequence( ACT_VM_RELOAD ) )

        self:SendWeaponAnim( ACT_SHOTGUN_RELOAD_START )
        owner:SetAnimation( ACT_SHOTGUN_RELOAD_START )
        self:SetShotgunReloadNext( ct + startLen )
        self:SetFireLockTime( ( startLen + self:GetRPM() + reloadLen ) * 1.1 )

        self:UnZoom()
        self:PlaySoundTable()
    end

    self:SetFireModeDelay( -1 )
end

function SWEP:PlaySoundTable()
    if not SERVER then return end

    local now = CurTime()
    local list = {}
    for i, v in ipairs( self.SoundTable or {} ) do
        list[ i ] = { song = v.song, time = now + v.time }
    end
    self.SoundTablePlay = list
end

-- ===================== Fire modes / zoom =====================
function SWEP:GetFireModes()
    return self.Primary.FireModes or DEFAULT_FIRE_MODES
end

function SWEP:GetFireModeTable()
    local modes = self:GetFireModes()
    return modes[ self:GetFireMode() ] or DEFAULT_FIRE_MODES[ 1 ]
end

function SWEP:NextFireMode()
    local modes = self:GetFireModes()
    local nextMode = self:GetFireMode() + 1
    if not modes[ nextMode ] then
        nextMode = 1
    end

    local automatic = modes[ nextMode ].Automatic and true or false
    self:SetAutomatic( automatic )
    self.Primary.Automatic = automatic
    self:SetFireMode( nextMode )
end

function SWEP:ToggleFireMode()
    self:NextFireMode()

    if CLIENT then
        local owner = self:GetOwner()
        local mode = self:GetFireModes()[ self:GetFireMode() ]
        owner:PrintMessage( HUD_PRINTCENTER, language.GetPhrase( ( mode and mode.Name ) or "Unknown" ) )
        owner:EmitSound( "weapons/elite/elite_sliderelease.wav", 75, 100, 1, CHAN_ITEM )
    end

    self:NextPrimaryFire( 0.1 )
    self:NextSecondaryFire( 0.3 )
end

function SWEP:ToggleSilenced()
    local anim = self:GetSilenced() and ACT_VM_DETACH_SILENCER or ACT_VM_ATTACH_SILENCER
    self:SendWeaponAnim( anim )

    if not IsFirstTimePredicted() then return end

    local len = self:SequenceDuration( self:SelectWeightedSequence( anim ) )
    self:SetFireLockTime( len )
    self:SetSilentTime( CurTime() + len )
    self:SetNextIdle( CurTime() + len )
    self:NextSecondaryFire( len )
end

function SWEP:SetFOVScaleSmooth( fov, time )
    time = time or 0

    if time <= 0 then
        self:SetFOVScale( fov )
    else
        self:SetFOVScaleStart( CurTime() )
        self:SetFOVScaleTime( time )
        self:SetFOVScaleTo( fov )
        self:SetFOVScaleFrom( self:GetFOVScale() or 1 )
    end
end

function SWEP:UnZoom()
    self:SetInZoom( false )
    self:SetZoomState( 0 )
    self:SetFOVScale( 1 )
end

function SWEP:Zoom( b, state )
    local zoomTime = self.Secondary.ZoomTime

    if b then
        state = state or 1
        local tbl = self.Secondary.Zoom or {}
        local fov = tbl[ math.min( state, #tbl ) ] or 0

        self:SetInZoom( true )
        self:SetZoomState( state )
        self:SetFOVScaleSmooth( fov, zoomTime )
    else
        self:SetInZoom( false )
        self:SetZoomState( 0 )
        self:GetOwner():SetFOV( 0 )
        self:SetFOVScaleSmooth( 1, zoomTime )
    end
end

function SWEP:ToggleScope()
    if CurTime() < self:GetRecoverZoom() then return end

    if not self:GetInZoom() then
        self:Zoom( true, 1 )
        return
    end

    local nextState = self:GetZoomState() + 1
    if nextState > self.Secondary.ZoomMaxState then
        self:Zoom( false )
    else
        self:Zoom( true, nextState )
    end
end

-- ===================== Think =====================
function SWEP:Think()
    local ct = CurTime()
    local owner = self:GetOwner()

    if self.TimeDeploySound and IsFirstTimePredicted() and ct >= self.TimeDeploySound then
        owner:EmitSound( self.DeploySound )
        self.TimeDeploySound = nil
    end

    self:ThinkViewPunch()

    if self:GetResetFireShots() ~= -1 and ct > self:GetResetFireShots() then
        self:SetShotsFiredTime( ct )
        self:SetResetFireShots( -1 )
        self:SetShotsFiredOld( self:GetShotsFired() )
    end

    local shotsFiredTime = self:GetShotsFiredTime()
    if shotsFiredTime ~= -1 then
        local shotsOld = self:GetShotsFiredOld()
        local timeLerp = math.Clamp( shotsOld / 200, 0.01, 0.05 )
        local shots = math.ceil( Lerp( ( ct - shotsFiredTime ) / timeLerp, shotsOld, 0 ) )
        self:SetShotsFired( shots )

        local cur = self:GetViewPunch2()
        self:SetViewPunchStart( ct )
        self:SetViewPunchFrom( Vector( cur.x, cur.y, cur.z ) )
        self:SetViewPunchTo( Vector( 0, 0, 0 ) )
        self:SetViewPunchLerp( timeLerp )

        if shots <= 0 then
            self:SetShotsFiredTime( -1 )
            self:SetResetFireShots( -1 )
        end
    end

    if self.LockFireTimer and ct >= self.LockFireTimer then
        self.LockFire = false
        self.LockFireTimer = nil
    end

    if SERVER then
        if IsFirstTimePredicted() and self:GetMaxClip1() > 0 and self:Clip1() <= 0 and ct > ( self.NextCheckReload or 0 ) then
            self:Reload()
        end
        self:ShotgunReload()

        local list = self.SoundTablePlay
        if list then
            for i = #list, 1, -1 do
                local v = list[ i ]
                if ct >= v.time then
                    owner:EmitSound( table.Random( v.song ) )
                    table.remove( list, i )
                end
            end
        end
    end

    if self:GetSilentTime() ~= -1 and ct >= self:GetSilentTime() then
        self:SetSilenced( not self:GetSilenced() )
        self:SetSilentTime( -1 )
    end

    local burst = self.BurstFire
    if burst and self:GetFireModeDelay() ~= -1 and ct >= self:GetFireModeDelay() then
        if self:Clip1() <= 0 then
            self:SetFireModeDelay( -1 )
        else
            self:FireBurstShot( burst, ct )
        end
    end

    if self:GetRecoverZoom() > -1 and ct >= self:GetRecoverZoom() then
        self:Zoom( true, self:GetRecoverZoomState() )
        self:SetRecoverZoom( -1 )
    end

    if self:GetInReload() and self:GetReloadEnd() ~= -1 and ct >= self:GetReloadEnd() then
        local ammoType = self:GetPrimaryAmmoType()
        local amount = owner:GetAmmoCount( ammoType )
        local clipAdd = math.min( self:GetMaxClip1() - self:Clip1(), amount )

        self:SetClip1( self:Clip1() + clipAdd )
        owner:SetAmmo( amount - clipAdd, ammoType )

        self:SetInReload( false )
        self:SetReloadEnd( -1 )
    end

    local fovStart = self:GetFOVScaleStart()
    if fovStart ~= -1 then
        local duration = self:GetFOVScaleTime()
        local frac = duration > 0 and math.Clamp( ( ct - fovStart ) / duration, 0, 1 ) or 1
        self:SetFOVScale( Lerp( frac, self:GetFOVScaleFrom(), self:GetFOVScaleTo() ) )
        if frac >= 1 then
            self:SetFOVScaleStart( -1 )
        end
    end

    local nextIdle = self:GetNextIdle()
    if nextIdle > 0 and ct >= nextIdle then
        self:SetNextIdle( 0 )
        self:SendWeaponAnim( self:GetSilenced() and ACT_VM_IDLE_SILENCED or ACT_VM_IDLE )
    end

    self:Think2()
end

function SWEP:FireBurstShot( burst, ct )
    local owner = self:GetOwner()
    local xScale = burst.XScale or 1
    local yScale = burst.YScale or 1

    self:ShootEffects2()
    owner:LagCompensation( true )

    local punch = self:GetViewPunch2()
    self:SetShotsFired( self:GetShotsFired() + 1 )
    self:FireBullets2( self:GetDir( xScale, yScale ), self.Primary.NumShots, self:CalcSpread( burst.SpreadScale or 1 ) )
    self:SetFireModeBulletShoted( self:GetFireModeBulletShoted() - 1 )

    burst.CurDelay = ct + burst.Delay

    local p = self:GetPunch()
    self:ApplyRecoil( punch, Angle( p.x * xScale, p.y * yScale, 0 ) )

    owner:LagCompensation( false )

    self:EmitSound( self:GetPrimarySound() )
    self:TakePrimaryAmmo( 1 )
    self:SetResetFireShots( ct + self:GetRPM() * self.Primary.ResetShotsScaleBurst )
    self:SetShotsFiredTime( -1 )
    self:SetFireModeDelay( ct + burst.Delay )

    if self:GetFireModeBulletShoted() <= 0 then
        self:SetFireModeDelay( -1 )
    end
end

-- ===================== Aim / direction =====================
function SWEP:GetDir( XScale, YScale )
    local ply = self:GetOwner()
    local punch = self:GetViewPunch2() + ply:GetViewPunchAngles() * 0.33

    local x = punch.y * self.Primary.PunchScale * ( XScale or 1 )
    local y = -punch.x * self.Primary.PunchScale * ( YScale or 1 )

    local dir, dirAng = LocalToWorld( Vector( 0, x, y ), Angle( 0, 0, 0 ), ply:GetAimVector(), ply:GetAngles() )
    return dir, dirAng, x, y
end

-- ===================== Shooting =====================
function SWEP:ShotWeapon( dir, spread, punch, ang )
    local owner = self:GetOwner()
    local pattern = self.IsShotgunPattern and self:GetShotgunPattern()

    if pattern then
        local aim, angles = owner:GetAimVector(), owner:GetAngles()
        local baseX = punch.y * self.Primary.PunchScale
        local baseY = -punch.x * self.Primary.PunchScale

        for k, v in ipairs( pattern ) do
            local d = LocalToWorld(
                Vector( 0, baseX + v.x * self.Primary.ScaleShotgunPatternX, baseY + v.y * self.Primary.ScaleShotgunPatternY ),
                Angle( 0, 0, 0 ), aim, angles )
            self:FireBullets2( d, 1, 0, nil, nil, nil, k )
        end
    else
        self:FireBullets2( dir, self.Primary.NumShots, spread )
    end

    self:ApplyRecoil( punch, ang )
end

function SWEP:ShotWeaponBurst( mode )
    local lockTime = mode.Delay * mode.ShotCount + ( mode.LockTime or 0.2 )
    self.BurstFire = mode

    self:NextPrimaryFire( lockTime )
    self:NextSecondaryFire( lockTime )
    self:SetFireModeDelay( CurTime() )
    self:SetFireModeBulletShoted( mode.ShotCount )
end

function SWEP:CanFire( nocheckclip )
    if self:GetInReload() then return false end
    if hook.Run( "FFWeaponDoFire", self ) == false then return false end

    if not nocheckclip and self:Clip1() <= 0 then
        self:EmitSound( "Weapon_Pistol.Empty" )
        self:NextPrimaryFire( 0.3 )
        self:NextSecondaryFire( 0.3 )
        if SERVER then
            self:Reload()
        end
        return false
    end

    return true
end

function SWEP:CanPrimaryAttack( nocheckclip )
    return self:CanFire( nocheckclip )
end

function SWEP:CanSecondaryAttack( nocheckclip )
    return self:CanFire( nocheckclip )
end

function SWEP:Attack1( dir, mode, punch, spread, ang, anim )
    local owner = self:GetOwner()
    mode = mode or self:GetFireModeTable()

    self:SetShotgunReloadNext( -1 )
    self:NextPrimaryFire( self:GetRPM() )
    self:NextSecondaryFire( self:GetRPM() )

    if not self:CanPrimaryAttack() or self.LockFire then return end

    self:SetShotsFired( self:GetShotsFired() + 1 )

    local lagComp = cv_lagcomp:GetBool()
    if lagComp then owner:LagCompensation( true ) end

    punch = punch or self:GetViewPunch2()
    spread = spread or self:CalcSpread()
    ang = ang or self:GetPunch()

    if mode.Burst then
        self:ShotWeaponBurst( mode )
    else
        dir = dir or self:GetDir()
        self:ShotWeapon( dir, spread, punch, ang )
    end

    self:SetResetFireShots( CurTime() + self:GetRPM() * self.Primary.ResetShotsScale )
    self:SetShotsFiredTime( -1 )

    if not mode.Burst then
        self:ShootEffects2( anim )
        self:TakePrimaryAmmo( 1 )
    end

    if lagComp then owner:LagCompensation( false ) end

    self:EmitSound( self:GetPrimarySound() )
    self:OnPrimaryAttack()

    if self.Secondary.ZoomUnZoomOnAttack and self:GetInZoom() then
        self:SetRecoverZoomState( self:GetZoomState() )
        self:SetRecoverZoom( CurTime() + self:GetRPM() )
        self:UnZoom()
    end
end

function SWEP:PrimaryAttack()
    self:Attack1()
    return false
end

function SWEP:SecondaryAttack()
    if self.Secondary.IsSilent and not self:GetInReload() then
        self:ToggleSilenced()
    end
end

-- ===================== Ammo =====================
function SWEP:CalcMaxAmmo( ply, data, maxAmmo, maxAmmoExt )
    local ammo = data.DefaultClip - self:GetMaxClip1()
    if maxAmmo then
        ammo = maxAmmo
    end

    if ply:GetNW2Bool( "PouchesExtend", false ) then
        ammo = ( data.DefaultClip2 or data.DefaultClip * 2 ) - self:GetMaxClip1()
        if maxAmmoExt then
            ammo = maxAmmoExt
        end
    end

    return hook.Run( "FFMaxPrimaryAmmo", self, ply, ammo ) or ammo
end

function SWEP:GetMaxAmmoPrimary( ply )
    return self:CalcMaxAmmo( ply, self.Primary, self.Primary.MaxAmmo, self.Primary.MaxAmmoExt )
end

function SWEP:GetMaxAmmoSecondary( ply )
    return self:CalcMaxAmmo( ply, self.Secondary, self.Secondary.MaxAmmo, self.Secondary.MaxAmmoExt )
end

-- ===================== Bullets =====================
local bullet_lib = include( "bullet.lua" )
AddCSLuaFile( "bullet.lua" )

local function FireBulletNow( wep, dir, spread, src, damage, bulletID, bulletNumber, addCt, skipDamage )
    local ply = wep:GetOwner()
    if not IsValid( ply ) then return end

    local tracer
    if CLIENT then
        local name = cv_ff_tracer:GetString()
        if name ~= "default" then
            tracer = name
        end
    end

    bullet_lib.Fire( ply, wep, {
        Num = 1,
        Src = src,
        Dir = dir,
        Spread = Vector( spread, spread, 0 ),
        Damage = damage,
        AmmoType = wep.Primary.Ammo,
        TracerName = tracer,
        Tracer = 10,
        Force = 1,
    }, bulletID, bulletNumber, addCt, skipDamage )
end

function SWEP:FireBullets2( dir, numShots, spread, src, damage, damageForce, addCt )
    local ply = self:GetOwner()
    if not ( IsValid( ply ) and ply.GetShootPos ) then return end

    local shootPos = ply:GetShootPos()
    damage = damage or self.Primary.Damage
    spread = spread or 0

    local spreadY = util.SharedRandom( "SpreadY", -spread, spread )
    local spreadZ = util.SharedRandom( "SpreadZ", -spread, spread )
    dir = LocalToWorld( Vector( 0, spreadY, spreadZ ), Angle(), dir, ply:GetAngles() )

    local trace = util.TraceLine( {
        start = shootPos,
        endpos = dir * TRACE_LENGTH,
        filter = ply,
        mask = MASK_SHOT,
    } )

    local newID = ( self:GetLastBulletPredictedID() or 0 ) + 1
    if newID > BULLET_ID_LIMIT then
        newID = 1
    end
    self:SetLastBulletPredictedID( newID )

    local skipDamage = {}
    FireBulletNow( self, dir, 0, trace.StartPos, damage, newID, 0, addCt, skipDamage )

    for i = 1, self.PenetrationMax - 1 do
        local prevHit = trace.HitPos
        trace = util.TraceLine( {
            start = prevHit + trace.Normal * 16,
            endpos = dir * TRACE_LENGTH,
            filter = ply,
            mask = MASK_SHOT,
        } )

        if not trace.Hit then break end

        damage = math.floor( damage * ( MAT_PENETRATION_SCALE[ trace.MatType ] or 0.5 ) * self.PenetrationDamageScale )
        if damage <= 0 then break end
        if prevHit:Distance( trace.StartPos ) >= self.PenetrationPower then break end

        FireBulletNow( self, dir, 0, trace.StartPos, damage, newID, i, addCt, skipDamage )
    end
end

function SWEP:GetDamageData( dmginfo )
    return nil
end

-- ===================== Misc =====================
function SWEP:GetDamageAmplifierFallback() end

function FFGenerageRandomShotgunPattern( basenumber, count, min, max )
    local result = {}
    for i = 1, count do
        math.randomseed( basenumber + i )
        result[ i ] = Angle( math.Rand( min, max ), math.Rand( min, max ), math.Rand( min, max ) )
    end
    math.randomseed( os.time() )
    return result
end

-- ===================== Battery / ammo =====================
hook.Add( "Move", "FFWeapon", function( ply, mv )
    local wep = ply:GetActiveWeapon()

    if IsValid( wep ) and wep.IsFrontfireWep and wep.MoveSpeedMult ~= 1 and ply:OnGround() then
        local maxSpeed = mv:GetMaxSpeed() * wep.MoveSpeedMult
        mv:SetMaxSpeed( maxSpeed )
        mv:SetMaxClientSpeed( maxSpeed )
    end

    if CurTime() <= ply:GetNW2Float( "MoveTime", 0 ) then
        local maxSpeed = mv:GetMaxSpeed() * ply:GetNW2Float( "MoveSpeed", 0.8 )
        mv:SetMaxSpeed( maxSpeed )
        mv:SetMaxClientSpeed( maxSpeed )
    end
end )

-- ===================== Server-only hooks =====================
if SERVER then
    net.Receive( "ff_weapon.reload", function( len, ply )
        if ply:IsSuperAdmin() or GetConVar( "sv_cheats" ):GetBool() then
            local wep = ply:GetActiveWeapon()
            if IsValid( wep ) and wep.IsFrontfireWep then
                wep:Reload()
            end
        end
    end )

    hook.Add( "PlayerAmmoChanged", "ff_weapon_autoreload", function( ply, ammoid )
        local wep = ply:GetActiveWeapon()
        if IsValid( wep ) and wep.IsFrontfireWep and wep:GetMaxClip1() > 0 and ply:GetAmmoCount( ammoid ) > 0 and wep:Clip1() <= 0 then
            wep:Reload()
        end
    end )

    hook.Add( "PlayerInitialSpawn", "ff_weapons", function( ply )
        ply.HitGroupsDamage = {}
        ply.TotalDamage = {}
        ply.FFLastAttackers = {}
        ply.FronfireDamagesList = {}
    end )

    hook.Add( "PlayerSpawn", "ff_weapons", function( ply )
        ply.FronfireDamagesList = {}

        if cv_defaultDamageForce:GetBool() then
            ply:RemoveEFlags( EFL_NO_DAMAGE_FORCES )
        elseif not ply:IsEFlagSet( EFL_NO_DAMAGE_FORCES ) then
            ply:AddEFlags( EFL_NO_DAMAGE_FORCES )
        end
    end )

    hook.Add( "PostPlayerDeath", "FFResetMoveSpeed", function( ply )
        ply:SetNW2Float( "MoveSpeed", 1 )
        ply:SetNW2Float( "MoveTime", 0 )
        ply.FronfireDamagesList = {}
    end )

    hook.Add( "PlayerDeath", "ff_weapons", function( target, inf, attacker )
        timer.Simple( 0, function()
            if not ( IsValid( target ) and IsValid( inf ) ) then return end

            local targetID = target:UserID()
            local isPlayerAttacker = IsValid( attacker ) and attacker:IsPlayer()
            local hitsTable = isPlayerAttacker and attacker.HitGroupsDamage or {}
            local totalTable = isPlayerAttacker and attacker.TotalDamage or {}
            local hits = hitsTable[ targetID ] or {}
            local total = totalTable[ targetID ] or 0

            if isPlayerAttacker and not table.IsEmpty( hits ) then
                net.Start( "ff_weapon.hitgroup_info" )
                    net.WriteEntity( target )
                    net.WriteEntity( inf )
                    net.WriteEntity( attacker )
                    net.WriteTable( hits )
                    net.WriteUInt( math.floor( total ), 32 )
                net.Send( target )
            end

            hook.Run( "FFKillTargetHitgroupInfo", target, inf, attacker, hitsTable, hits )

            hitsTable[ targetID ] = nil
            totalTable[ targetID ] = nil
        end )
    end )

    hook.Add( "PostEntityTakeDamage", "ff_weapons", function( target, dmginfo )
        local damage = dmginfo:GetDamage()
        local inf = dmginfo:GetInflictor()
        local attacker = dmginfo:GetAttacker()
        local isBullet = dmginfo:IsBulletDamage()
        local isValidTarget = IsValid( target )
        local isValidAttacker = IsValid( attacker )
        local isPlayerTarget = isValidTarget and target:IsPlayer()
        local isPlayerAttacker = isValidAttacker and attacker:IsPlayer()
        local hitGroup = isPlayerTarget and target:LastHitGroup() or HITGROUP_GENERIC

        if cv_debugHitgroup:GetBool() and isPlayerTarget and isBullet and inf == attacker and isPlayerAttacker and damage > 0 then
            attacker:ChatPrint( "HITGROUP: " .. ( HITGROUP_NAMES[ hitGroup ] or "UNKNOWN" ) .. " " .. damage .. " - " .. tostring( target ) )
        end

        if inf == attacker and isBullet and isPlayerAttacker then
            inf = attacker:GetActiveWeapon()
        end

        if damage > 0 and isPlayerTarget then
            local direction = ( dmginfo:GetDamagePosition() - dmginfo:GetReportedPosition() ):GetNormalized()
            local forceMult = ( IsValid( inf ) and inf.DamageForce ) or 1
            local distMult = target:OnGround() and 1 or 6

            local force = direction * forceMult * distMult * 0.1
            if target:IsNemesis() then
                force = force / 2
            end
            if timer.Exists( "ZPZombieMadness" .. target:SteamID64() ) then
                force = force * 0
            end

            if not target:OnGround() then
                force = force * 2
            end

            dmginfo:SetDamageForce( force )
        end

        if not cv_defaultDamageForce:GetBool() and damage > 0 and isValidTarget and inf and inf.DamageForceApply then
            target:SetVelocity( dmginfo:GetDamageForce() )
        end

        if isPlayerTarget and isPlayerAttacker then
            attacker.HitGroupsDamage = attacker.HitGroupsDamage or {}
            attacker.TotalDamage = attacker.TotalDamage or {}
            target.FFLastAttackers = target.FFLastAttackers or {}

            local targetID = target:UserID()

            attacker.TotalDamage[ targetID ] = ( attacker.TotalDamage[ targetID ] or 0 ) + damage

            if isBullet and hitGroup ~= HITGROUP_GENERIC then
                local hits = attacker.HitGroupsDamage[ targetID ] or {}
                attacker.HitGroupsDamage[ targetID ] = hits
                hits[ hitGroup ] = ( hits[ hitGroup ] or 0 ) + damage
            end

            target.FFLastAttackers[ attacker:UserID() ] = true

            if IsValid( inf ) and inf.IsFrontfireWep and isBullet then
                local isEnemy
                if target.IsTeamFriend then
                    isEnemy = not target:IsTeamFriend( attacker )
                else
                    isEnemy = target:Team() ~= attacker:Team()
                end

                if isEnemy then
                    target:SetNW2Float( "MoveSpeed", 0.36 )
                    target:SetNW2Float( "MoveTime", CurTime() + 0.3 )
                end
            end
        end
    end )
end

-- ===================== Bullet damage modification =====================
hook.Add( "FrontfireWeaponBulletFired", "ff_weapons", function( ent, tr, dmginfo, self, bulletID, bulletNumber )
    if not IsValid( self ) then return end

    local target = tr.Entity
    local isValidTarget = IsValid( target )
    local isPlayerOrNPC = isValidTarget and ( target:IsPlayer() or target:IsNPC() )
    bulletID = bulletID or -1

    if isValidTarget and ( bulletNumber or 0 ) > 0 and DMG_FRONTFIRE_PENETRATION then
        local customType = dmginfo:GetDamageCustom()
        if bit.band( customType, DMG_FRONTFIRE_PENETRATION ) ~= DMG_FRONTFIRE_PENETRATION then
            dmginfo:SetDamageCustom( bit.bor( customType, DMG_FRONTFIRE_PENETRATION ) )
        end
    end

    if isPlayerOrNPC then
        target.FronfireDamagesList = target.FronfireDamagesList or {}
        local key = bulletID + self:EntIndex()
        if target.FronfireDamagesList[ key ] then
            return false
        end
        if bulletID ~= -1 then
            target.FronfireDamagesList[ key ] = true
        end
    end

    local damage = self:GetPrimaryDamage( tr, dmginfo )
    dmginfo:SetDamage( damage )

    if self.Primary.DistanceMin and self.Primary.DistanceMax and damage > 0 then
        local dist = tr.HitPos:Distance( tr.StartPos )
        local newDamage = self:CalculateDamageDistance( dist, self.Primary.DistanceMax, self.Primary.DistanceMin, damage, self.Primary.DamageMin or damage * 0.5 )
        dmginfo:ScaleDamage( newDamage / damage )
    end

    dmginfo:ScaleDamage( self:GetScaleHitGroup( tr.HitGroup, dmginfo, target, tr ) )
    dmginfo:SetInflictor( self )
end )

-- ===================== Client debug hooks =====================
if CLIENT then
    hook.Add( "EntityEmitSound", "ReloadSoundSupp", function( data )
        local ent = data.Entity
        if not IsValid( ent ) or not ent:IsPlayer() then return end

        if ent == LocalPlayer() and ent.FFWeaponCheckingTiming then
            print( string.format( TIMING_TEMPLATE, CurTime() - ent.FFWeaponCheckingTiming, data.OriginalSoundName ) )
        end

        local wep = ent:GetActiveWeapon()
        if IsValid( wep ) and wep.IsFrontfireWep and wep:GetInReload() and wep.MuteSounds and wep.MuteSounds[ data.OriginalSoundName ] then
            return false
        end
    end )

    concommand.Add( "ff_weapon_reload_check", function()
        local ply = LocalPlayer()
        local wep = ply:GetActiveWeapon()
        if not ( IsValid( wep ) and wep.IsFrontfireWep ) then return end

        ply.FFWeaponCheckingTiming = CurTime()
        net.Start( "ff_weapon.reload" )
        net.SendToServer()

        local len = wep:SequenceDuration( wep:SelectWeightedSequence( wep:GetReloadAnim() ) )
        timer.Simple( len * 1.1, function()
            if IsValid( ply ) then
                ply.FFWeaponCheckingTiming = nil
            end
        end )
    end )

    concommand.Add( "ff_get_weapon_ttk", function( _, _, args )
        local wep = LocalPlayer():GetActiveWeapon()
        if not ( IsValid( wep ) and wep.IsFrontfireWep ) then return end

        print( wep:CalculateTimeToKill( tonumber( args[ 1 ] ), wep.Primary.RPM, wep.Primary.Damage, tonumber( args[ 2 ] ), tonumber( args[ 3 ] ) ) )
    end )

    concommand.Add( "ff_get_seq", function()
        local lines = {}
        for k, v in pairs( LocalPlayer():GetSequenceList() ) do
            lines[ #lines + 1 ] = "[" .. k .. "] = " .. v
        end
        SetClipboardText( table.concat( lines, "\n" ) )
    end )
end
