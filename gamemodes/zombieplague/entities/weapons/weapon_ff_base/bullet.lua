
local net_SendOmit = net.SendOmit
local net_Start = net.Start
local net_Send = net.Send
local net_WriteVector = net.WriteVector
local net_SendToServer = net.SendToServer

local IsValid = IsValid
local trace_line = util.TraceLine
local trace_hull = util.TraceHull
local Vector = Vector

local EntityMeta = FindMetaTable( "Entity" )

if EntityMeta == nil then
    return
end

local IsPlayer = EntityMeta.IsPlayer
local GetAngles = EntityMeta.GetAngles
local FireBullets = EntityMeta.FireBullets
local TakeDamageInfo = EntityMeta.TakeDamageInfo
local DistToSqr = FindMetaTable( "Vector" ).DistToSqr
local GetPos = EntityMeta.GetPos
local GetOwner = EntityMeta.GetOwner
local IsWeapon = EntityMeta.IsWeapon

local SharedRandom = util.SharedRandom

local PlayerMeta = FindMetaTable( "Player" )

if PlayerMeta == nil then
    return
end

local Alive = PlayerMeta.Alive

local GetAmmoData = game.GetAmmoData
local GetAmmoID = game.GetAmmoID

local string_byte = string.byte

local bullet = {}

local cv_clientside = CreateConVar("sv_frontfire_clientside_hitreg", "0", bit.bor( FCVAR_ARCHIVE, FCVAR_REPLICATED ), "client side bullet hitreg", 0, 1)
local dev = GetConVar("developer")

local function net_WriteVectorExtact( v )
    net.WriteDouble( v.x )
    net.WriteDouble( v.y )
    net.WriteDouble( v.z )
end
local function net_ReadVectorExtact( v )
    return Vector( net.ReadDouble(), net.ReadDouble(), net.ReadDouble() )
end

local predicted_time = {}
local predicted_time_remove = 0

local function IsFuckFirstTimePredicted( old_check, add_ct )
    if old_check then
        return IsFirstTimePredicted()
    end

    local ct = CurTime() + ( add_ct or 0 )

    if ct > predicted_time_remove then
        for i = 1, #predicted_time do
            predicted_time[ i ] = nil
        end
    end

    if predicted_time[ ct ] then
        return false
    end

    predicted_time[ ct ] = true

    predicted_time_remove = ct + 1

    return true
end

--[[-------------------------------------------------------------------------
local bullet = {}
bullet.Num = self.Primary.NumberofShots
bullet.Src = self.Owner:GetShootPos()
bullet.Dir = self.Owner:GetAimVector()
bullet.Spread = Vector( self.Primary.Spread * 0.1 , self.Primary.Spread * 0.1, 0)
bullet.Tracer = 1
bullet.Force = self.Primary.Force
bullet.Damage = self.Primary.Damage
bullet.AmmoType = self.Primary.Ammo
---------------------------------------------------------------------------]]

local hits_client = {}
local hits_server = {}
local default_bullet_distance = 56756

local function insertHitClient( pos_start, pos_end )
    if #hits_client + 1 > 16 then
        table.remove( hits_client, 1 )
    end


    hits_client[ #hits_client + 1 ] = { StartPos = pos_start, HitPos = pos_end }
end

local function insertHitServer( pos_start, pos_end )
    if #hits_server + 1 > 16 then
        table.remove( hits_server, 1 )
    end

    hits_server[ #hits_server + 1 ] = { StartPos = pos_start, HitPos = pos_end }
end

local function debugCLHR( ... )
    if dev:GetBool() then
        print( "[CLHR]", ... )
    end
end

local predicted_list = {}
local next_empty = 0
local hitgroups_names = {
    "HITGROUP_HEAD", "HITGROUP_CHEST", "HITGROUP_STOMACH", "HITGROUP_LEFTARM", "HITGROUP_RIGHTARM", "HITGROUP_LEFTLEG", "HITGROUP_RIGHTLEG", "HITGROUP_GEAR"
}
function bullet.Fire( ent, inf, data, bullet_id, bullet_number, add_ct, skip_damage )

    local hull_size = data.HullSize or 0
    local src = data.Src or Vector()
    local dir = data.Dir or Vector()
    local distance = data.Distance or default_bullet_distance
    local attacker = data.Attacker or ent
    local inflictor = data.Inflictor or inf or NULL
    local num = data.Num or 1
    local ammo_type = data.AmmoType or ""
    local tracer_name = nil
    local spread = data.Spread or Vector()
    local ignore_ent = data.IgnoreEntity or ent
    local damage = data.Damage or 0

    dir = LocalToWorld( Vector(0, SharedRandom("frontfire.bullet.spreadX", -spread.x, spread.x, 0), SharedRandom("frontfire.bullet.spreadY", -spread.y, spread.y, 0) ), Angle(), dir, GetAngles(ent) )

    local ammo_data
    local ammo_id

    if string_byte( ammo_type, 1, 1 ) ~= nil then
        ammo_id = GetAmmoID( ammo_type )
        ammo_data = GetAmmoData( ammo_id )
    end

    local trace_result = hull_size > 0 and trace_hull( {
        start = src,
        endpos = src + dir * distance,
        filter = ent,
        mins = Vector( -hull_size, -hull_size, -hull_size ),
        maxs = Vector( hull_size, hull_size, hull_size ),
        mask = MASK_SHOT_HULL,
    } ) or trace_line( {
        start = src,
        endpos = src + dir * distance,
        filter = ent,
        mask = MASK_SHOT,
    } )

    local hit_pos = trace_result.HitPos
    local target = trace_result.Entity

    if not cv_clientside:GetBool() then
        FireBullets( ent, {
            Attacker = attacker,
            Damage = damage,
            Force = 0,
            Distance = distance,
            HullSize = hull_size,
            Num = num,
            Tracer = "",
            AmmoType = ammo_type,
            TracerName = nil,
            Spread = Vector(  ),
            Src = src,
            Dir = dir,
            Callback = function( attacker, tr, dmginfo )
                --if SERVER and IsValid( ent ) and ent:IsPlayer() then
                if SERVER then
                    if IsValid(ent) and ent:IsPlayer() then
                        net.Start( "ff_weapon.fire" )
                            net.WriteEntity( ent )
                            net.WriteEntity( inflictor )
                            net.WriteVector( tr.HitPos )
                        net.Send( ent )
                    end
                    dmginfo:SetReportedPosition(trace_result.StartPos)
                    dmginfo:SetDamagePosition(trace_result.HitPos)

                    local b_effect, b_damage = hook.Run( "FrontfireWeaponBulletFired", ent, tr, dmginfo, inflictor, bullet_id, bullet_number )

                    local trg = tr.Entity
                    if skip_damage[ trg ] then
                        b_damage = false
                        b_effect = false
                    end

                    skip_damage[ trg ] = true

                    return {effects = b_effect, damage = b_damage }
                end
            end
        } )

        if CLIENT then
            insertHitClient( trace_result.StartPos, trace_result.HitPos )
        end

--[[         if SERVER then
            local dmginfo = DamageInfo()
            dmginfo:SetAttacker( attacker )
            dmginfo:SetInflictor( inflictor )
            dmginfo:SetDamage( damage )
            dmginfo:SetDamageType( ammo_data and ammo_data.dmgtype or DMG_BULLET  )
            dmginfo:SetReportedPosition( src )
            dmginfo:SetDamagePosition( hit_pos )

            if ammo_id then
                dmginfo:SetAmmoType( ammo_id )
            end

            if hook.Run( "FrontfireWeaponBulletFired", ent, trace_result, dmginfo, inflictor, bullet_id, bullet_number ) ~= false then
                if IsValid( target ) then
                    if target.DispatchTraceAttack then
                        target:DispatchTraceAttack( dmginfo, trace_result, dir )
                    end
                end
            end

            if ent:IsPlayer() then
                net_Start("frontfire.bullet.sendinfo")
                    net_WriteVectorExtact( src )
                    net_WriteVectorExtact( hit_pos )
                net_Send( ent )
            end
        end ]]
    elseif IsFuckFirstTimePredicted( false, add_ct ) then
        if CLIENT then
            insertHitClient( src, hit_pos )

            FireBullets( ent, {
                Attacker = attacker,
                Damage = 0,
                Force = 0,
                Distance = distance,
                HullSize = hull_size,
                Num = num,
                Tracer = "",
                AmmoType = ammo_type,
                TracerName = nil,
                Spread = Vector(  ),
                Src = src,
                Dir = dir,
            } )

            net_Start( "frontfire.bullet.fire" )
                net_WriteVectorExtact( src )
                net_WriteVectorExtact( dir )
                net_WriteVectorExtact( hit_pos )

                net.WriteEntity( target )
                net.WriteEntity( inflictor )

                net.WriteUInt( trace_result.HitGroup or HITGROUP_GENERIC, 5 )
                net.WriteUInt( bullet_id, 32 )
                net.WriteUInt( bullet_number, 16 )
            net_SendToServer()
        end
    end
end

if SERVER then
    util.AddNetworkString("frontfire.bullet.fire")
    util.AddNetworkString("frontfire.bullet.sendinfo")

    net.Receive( "frontfire.bullet.fire", function( len, ply )
        if not Alive( ply ) then
            return
        end

        if not cv_clientside:GetBool() then
            return
        end

        local src = net_ReadVectorExtact()

        local dir = net_ReadVectorExtact()
        local hit_pos = net_ReadVectorExtact()

        local target = net.ReadEntity()
        local inflictor = net.ReadEntity()

        local hitgroup = net.ReadUInt( 5 )
        local bullet_id = net.ReadUInt( 32 )
        local bullet_number = net.ReadUInt( 16 )

        if not ( IsValid( inflictor ) and inflictor:IsWeapon() and inflictor:GetOwner() == ply ) then
            return
        end

        local trace_result = trace_line( {
            start = src,
            endpos = src + dir * default_bullet_distance,
            filter = ply,
            mask = MASK_SHOT,
        } )

        trace_result.Entity = target
        trace_result.HitPos = hit_pos
        trace_result.StartPos = src
        trace_result.HitGroup = hitgroup

        local dmginfo = DamageInfo()
        dmginfo:SetAttacker( ply )
        dmginfo:SetInflictor( inflictor )
        dmginfo:SetDamage( inflictor.Primary.Damage or 1 )
        dmginfo:SetDamageType( DMG_BULLET )
        dmginfo:SetReportedPosition( trace_result.StartPos )
        dmginfo:SetDamagePosition( trace_result.HitPos )

        local target = trace_result.Entity


        net.Start( "ff_weapon.fire" )
            net.WriteEntity( ply )
            net.WriteEntity( inflictor )
            net.WriteVector( trace_result.HitPos )
        net.Send( ply )

        if hook.Run( "FrontfireWeaponBulletFired", ply, trace_result, dmginfo, inflictor, bullet_id, bullet_number ) ~= false then
            if IsValid( target ) and target.TakeDamageInfo then
                if target.LastHitGroup and target.SetLastHitGroup then
                    target:SetLastHitGroup( trace_result.HitGroup )
                end

                target:DispatchTraceAttack( dmginfo, trace_result, dir )
            end
        end

        net_Start( "frontfire.bullet.fire" )
            net.WriteEntity( ply )
            net_WriteVectorExtact( src )
            net_WriteVectorExtact( dir )
            net_WriteVectorExtact( hit_pos )
        net.Broadcast()
    end )
else
    local color_red = Color( 255, 0, 0 )

    local debug_lines = CreateClientConVar("cl_frontfire_debug_bullets", "0", true, false, "", 0, 3)

    hook.Add( "PostDrawTranslucentRenderables", "TestReg", function()
        local debug_mode = debug_lines:GetInt()

        if dev:GetInt() > 1 then
            if debug_mode == 3 or debug_mode == 1 then
                for i = 1, #hits_client do
                	local v = hits_client[i]
                    render.SetColorMaterial( )
                    render.DrawSphere( v.HitPos, 2, 5, 5, color_white )

                    render.DrawLine( v.StartPos, v.HitPos, color_white, true )
                end
            end

            if debug_mode == 3 or debug_mode == 2 then
                for i = 1, #hits_server do
                	local v = hits_server[i]
                    render.SetColorMaterial( )
                    render.DrawSphere( v.HitPos, 2, 5, 5, color_red )

                    render.DrawLine( v.StartPos, v.HitPos, color_red, true )
                end
            end

        end
    end)

    net.Receive( "frontfire.bullet.sendinfo", function()
        insertHitServer( net_ReadVectorExtact(), net_ReadVectorExtact() )
    end )

    net.Receive( "frontfire.bullet.fire", function()
        local ply = net.ReadEntity()
        local src = net_ReadVectorExtact()
        local dir = net_ReadVectorExtact()

        local hit_pos = net_ReadVectorExtact()


        if ply == LocalPlayer() then
            insertHitServer( src, hit_pos )
        else
            local bullet = {}
            bullet.Num = 1
            bullet.Src = src
            bullet.Dir = dir
            bullet.Spread = Vector()
            bullet.Tracer = 1

            FireBullets( IsValid( ply ) and ply or game.GetWorld(), bullet )
        end
    end )

end

return bullet
