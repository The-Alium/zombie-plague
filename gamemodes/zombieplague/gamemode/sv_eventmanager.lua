-- ===================== ConVars =====================
ConvarManager:CreateConVar( "zp_friendly_fire", 0, 8, "cvar used to enable friendly fire" )
ConvarManager:CreateConVar( "zp_infection_bomb_radius", 40000, 8, "cvar used to calculate infection bomb radius" )
ConvarManager:CreateConVar( "zp_falldamage", 1, 8, "cvar used to set fall damage for players (1 - None, 2 - Only zombies, 3 - Only Humans, 4 - Everyone)" )
ConvarManager:CreateConVar( "zp_nemesis_damage", 10, 8, "cvar used to set how stronger nemesis will be." )
ConvarManager:CreateConVar( "zp_survivor_damage", 2.0, 8, "cvar used to set how stronger survivor will be." )

ConvarManager:CreateConVar( "zp_battery_flashlight_should_drain", 0, 8, "cvar used to set if flashlight should drain battery" )
ConvarManager:CreateConVar( "zp_battery_flashlight_drain", 1, 8, "cvar used to set flashlight battery drain" )
ConvarManager:CreateConVar( "zp_battery_nightvision_should_drain", 0, 8, "cvar used to set if nightvision should drain battery" )
ConvarManager:CreateConVar( "zp_battery_nightvision_drain", 1, 8, "cvar used to set nightvision battery drain" )
ConvarManager:CreateConVar( "zp_battery_voice_should_drain", 0, 8, "cvar used to set if voice should drain battery" )
ConvarManager:CreateConVar( "zp_battery_voice_drain", 0.5, 8, "cvar used to set voice battery drain" )
ConvarManager:CreateConVar( "zp_battery_charge", 0.5, 8, "cvar used to set battery recharge" )

ConvarManager:CreateConVar( "zp_water_drain", 0, 8, "cvar used to set if water will drain player's breath." )
ConvarManager:CreateConVar( "zp_run_drain", 0, 8, "cvar used to set if run will drain player's breath." )
ConvarManager:CreateConVar( "zp_breath_drain", 1, 8, "cvar used to set breath drain" )
ConvarManager:CreateConVar( "zp_breath_damage", 1, 8, "cvar used to set breath damage" )
ConvarManager:CreateConVar( "zp_breath_recover", 0.5, 8, "cvar used to set breath recover" )

ConvarManager:CreateConVar( "zp_health_should_regen", 1, 8, "cvar used to set if zombies will regen health." )
ConvarManager:CreateConVar( "zp_health_regen_time_delay", 20, 8, "cvar used to set the delay time after last damage to regen zombie's health." )
ConvarManager:CreateConVar( "zp_health_regen", 1, 8, "cvar used to set which % of maximum health zombies will regen." )
ConvarManager:CreateConVar( "zp_zombie_should_run", 1, 8, "cvar used to enable zombies to run" )
ConvarManager:CreateConVar( "zp_max_ammopacks", 100, 8, "cvar used to set the maximum amount of ammo packs a player can have" )

-- ===================== Constants =====================
FALL_DMG_NONE = 0
FALL_DMG_ZOMBIES = 1
FALL_DMG_HUMANS = 2
FALL_DMG_ALL = 3

WMODE_NONE = 0
WMODE_INFINITE_CLIP = 1
WMODE_INFINITE = 2

local HUMAN_PROJECTILES = {
    npc_grenade_frag = true,
    rpg_missile = true,
    m9k_gdcwa_rpg_heat = true,
    grenade_ar2 = true,
    crossbow_bolt = true,
}

local HAZARD_ENTITIES = {
    npc_satchel = true,
    npc_tripmine = true,
}

local SLOT_GETTERS = {
    [ 1 ] = "GetInventoryPrimaryWeapon",
    [ 2 ] = "GetInventorySecondaryWeapon",
    [ 3 ] = "GetInventoryMeleeWeapon",
}

util.AddNetworkString( "RequestSpectator" )
util.AddNetworkString( "RequestNightvision" )
util.AddNetworkString( "SetCamera" )
util.AddNetworkString( "PlayerFlinchNet" )

-- ===================== Damage =====================
hook.Add( "ZPDamageAttackerIsPlayer", "HandlePlayerDamage", function( Attacker, Target, DmgInfo )
    local inflictor = DmgInfo:GetInflictor( )
    local multiplier = IsValid( inflictor ) and WeaponManager:GetWeaponMultiplier( inflictor:GetClass( )) or nil

    if not multiplier and Attacker:Alive( ) and IsValid( Attacker:GetActiveWeapon( )) then
        multiplier = WeaponManager:GetWeaponMultiplier( Attacker:GetActiveWeapon( ):GetClass( ))
    end

    DmgInfo:ScaleDamage( multiplier or 1 )
    DmgInfo:ScaleDamage( Attacker:GetDamageAmplifier( ))

    -- Stunstick knockback
    if Target:IsPlayer( ) and not Target:Crouching( ) and Attacker:Alive( ) then
        local activeWeapon = Attacker:GetActiveWeapon( )
        if IsValid( activeWeapon ) and inflictor == activeWeapon then
            local knockbackMult = WeaponManager:GetWeaponKnockbackMultiplier( activeWeapon:GetClass( ))
            if knockbackMult > 1 then
                local pushDir = Target:GetPos( ) - Attacker:GetPos( )
                pushDir.z = 0
                pushDir:Normalize( )
                Target:SetVelocity( pushDir * DmgInfo:GetDamage( ) * knockbackMult * 5 + Vector( 0, 0, 300 ))
            end
        end
    end

    if Target:IsPlayer( ) then
        hook.Run( Attacker:IsZombie( ) and "ZPZombieInflictedDamageOnPlayer" or "ZPHumanInflictedDamageOnPlayer", Attacker, Target, DmgInfo )
    else
        DmgInfo:ScaleDamage( cvars.Number( "zp_map_prop_damage_multiplier", 1 ))
    end
end )

hook.Add( "ZPZombieTakeDamage", "HandleZombieDamage", function( Target, DmgInfo )
    local sound
    if DmgInfo:IsDamageType( DMG_FALL ) then
        if DmgInfo:GetDamage( ) > 0 then
            sound = FallDamageSounds
        end
    elseif DmgInfo:IsDamageType( DMG_BURN ) then
        sound = BurnDamageSounds
    else
        sound = Target:IsNemesis( ) and NemesisDamageSounds or GenericDamageSounds
    end

    if sound then
        Target:ZPEmitSound( SafeTableRandom( sound ), 1 )
    end
end )

hook.Add( "ZPZombieInflictedDamageOnPlayer", "HandleZombieCausingDamage", function( Attacker, Target, DmgInfo )
    if not ( RoundManager:IsRealisticMod( ) or RoundManager:GetRoundState( ) == ROUND_PLAYING ) then
        DmgInfo:SetDamage( 0 )
        return
    end

    local damage = Target:TakeArmorDamage( DmgInfo:GetDamage( ))
    local inflictor = DmgInfo:GetInflictor( )
    local isFrag = IsValid( inflictor ) and inflictor:GetClass( ) == "npc_grenade_frag"
    local friendlyFire = cvars.Bool( "zp_friendly_fire", false ) and Target:Team( ) == TEAM_ZOMBIES
    local canHurt = damage > 0 and ( Target:Team( ) == TEAM_HUMANS or friendlyFire )

    DmgInfo:SetDamage( canHurt and damage or 0 )

    if RoundManager:IsSpecialRound( ) or RoundManager:LastHuman( ) then return end
    if Target:Team( ) == TEAM_ZOMBIES or isFrag then return end

    if damage > 0 then
        InfectionManager:Infect( Target, Attacker )
        DmgInfo:SetDamage( 0 )
    end
end )

hook.Add( "ZPHumanInflictedDamageOnPlayer", "HandleHumanCausingDamage", function( Attacker, Target, DmgInfo )
    if Target:IsZombie( ) then
        Attacker:AddTotalDamage( DmgInfo:GetDamage( ))
        hook.Run( "ZPHumanDamage", Target, Attacker, DmgInfo )
    end
end )

hook.Add( "PostEntityTakeDamage", "PlayerFlinch", function( ent )
    if not ( IsValid( ent ) and ent:IsPlayer( ) and ent:Alive( )) then return end

    net.Start( "PlayerFlinchNet" )
    net.WriteBool( true )
    net.WriteEntity( ent )
    net.Broadcast( )
end )

hook.Add( "EntityTakeDamage", "ZPFireDamageAttackerFix", function( ent, dmginfo )
    if not ent:IsPlayer( ) then return end

    local attacker = dmginfo:GetAttacker( )
    if IsValid( attacker ) and attacker:GetClass( ) == "entityflame" then
        local realKiller = ent.WhoLastIgnited
        if IsValid( realKiller ) then
            dmginfo:SetAttacker( realKiller )
        end
    end
end )

function GM:EntityTakeDamage( Target, DmgInfo )
    local Attacker = DmgInfo:GetAttacker( )
    local Inflictor = DmgInfo:GetInflictor( )

    if Target:IsPlayer( ) and Target:IsHuman( ) and IsValid( Inflictor ) and HUMAN_PROJECTILES[ Inflictor:GetClass( )] then
        if ( IsValid( Attacker ) and Attacker:IsPlayer( ) and Attacker:IsZombie( )) or Inflictor.ZP_FiredByZombie then
            DmgInfo:SetDamage( 0 )
            return true
        end
    end

    if Attacker:IsPlayer( ) then
        if not RoundManager:IsRealisticMod( ) and Target:IsPlayer( ) and RoundManager:GetRoundState( ) ~= ROUND_PLAYING then
            return true
        end
        hook.Run( "ZPDamageAttackerIsPlayer", Attacker, Target, DmgInfo )
    end

    if not ( Target:IsPlayer( ) and Attacker:IsPlayer( )) then return end

    local preventDamage = Attacker:Team( ) == Target:Team( )

    if Target:IsZombie( ) then
        if DmgInfo:GetDamage( ) > 0 then
            hook.Run( "ZPZombieTakeDamage", Target, DmgInfo )
        end
    elseif Target:IsHuman( ) then
        local vel = Target:GetVelocity( )
        vel.z = 0
        Target:SetVelocity( -vel )
    end

    Target:TakeLastDamage( )

    return preventDamage
end

-- ===================== Projectile / hazard tracking =====================
-- Фильтруем по классу сразу, таймер создаётся только для нужных сущностей
hook.Add( "OnEntityCreated", "ZPEntityCreated", function( ent )
    local class = ent:GetClass( )
    local isProjectile = HUMAN_PROJECTILES[ class ]
    local isHazard = HAZARD_ENTITIES[ class ]
    if not isProjectile and not isHazard then return end

    timer.Simple( 0, function( )
        if not IsValid( ent ) then return end

        if isHazard then
            ent:SetHealth( 999999 )
            return
        end

        local owner = ent:GetOwner( )
        if not IsValid( owner ) and ent.GetThrower then
            owner = ent:GetThrower( )
        end

        if IsValid( owner ) and owner:IsPlayer( ) and owner:IsZombie( ) then
            ent.ZP_FiredByZombie = true
        end
    end )
end )

-- ===================== Fall / shouldtakedamage =====================
function GM:GetFallDamage( ply, speed )
    if not ply:ShouldTakeFallDamage( ) then return 0 end
    return math.max( 0, math.ceil( 0.2418 * speed - 141.75 )) -- https://wiki.garrysmod.com/page/GM/GetFallDamage
end

function GM:PlayerShouldTakeDamage( ply, attacker )
    if cvars.Bool( "zp_realistic_mode", false ) then return true end
    if RoundManager:GetRoundState( ) ~= ROUND_PLAYING then return false end

    if attacker:IsPlayer( ) then
        return cvars.Bool( "zp_friendly_fire", false ) or attacker:Team( ) ~= ply:Team( )
    end

    return true
end

-- ===================== Chat / voice =====================
function GM:PlayerCanHearPlayersVoice( Listener, Talker )
    if RoundManager:GetRoundState( ) ~= ROUND_PLAYING then return true end

    local sameTeam = Listener:Team( ) == Talker:Team( )
    local sameAlive = Listener:Alive( ) == Talker:Alive( )

    if RoundManager:IsRealisticMod( ) then
        return sameTeam and sameAlive
    end
    if not Listener:Alive( ) then return true end

    local canHearDeath = cvars.Bool( "zp_can_hear_death", true )

    if cvars.Bool( "zp_voice_all", true ) then
        return canHearDeath or sameAlive
    end
    if canHearDeath then
        return sameTeam
    end
    return sameTeam and sameAlive
end

function GM:PlayerCanSeePlayersChat( txt, teamtalk, Listener, Talker )
    if RoundManager:GetRoundState( ) ~= ROUND_PLAYING then return true end

    local sameTeam = Listener:Team( ) == Talker:Team( )
    local sameAlive = Listener:Alive( ) == Talker:Alive( )

    if RoundManager:IsRealisticMod( ) then
        return sameTeam and sameAlive
    end
    if not Listener:Alive( ) then
        return not teamtalk or sameTeam
    end

    local canSeeDeath = cvars.Bool( "zp_can_see_death", true )

    if teamtalk or not cvars.Bool( "zp_chat_all", true ) then
        return sameTeam and ( canSeeDeath or sameAlive )
    end
    return canSeeDeath or sameAlive
end

-- ===================== Spawn / pickup =====================
function GM:PlayerInitialSpawn( ply )
    if not ply:IsBot( ) then return end

    timer.Simple( 1, function( )
        for _, bot in ipairs( player.GetBots( )) do
            if not table.HasValue( RoundManager:GetPlayersToPlay( ), bot ) then
                RoundManager:AddPlayerToPlay( bot )
            end
        end
    end )
end

function GM:PlayerUse( ply, ent )
    if not ply:Alive( ) then return false end
    if ( ply.NextPickUp or 0 ) > CurTime( ) then return false end
    if not IsValid( ent ) then return false end
    if ply:Team( ) ~= TEAM_HUMANS or ply:IsSurvivor( ) then return end

    local wep = ent:GetClass( )
    if not string.StartWith( wep, "weapon_" ) then return end

    local wepType = WeaponManager:GetTypeOfWeapon( wep )

    local getterName = SLOT_GETTERS[ wepType ]
    if getterName then
        local current = ply[ getterName ]( ply )
        if IsValid( current ) then
            ply:DropNamedWeapon( current:GetClass( ))
        end
    end

    local def = WeaponManager:FindWeaponByWeaponId( wep, wepType )
    if istable( def ) then
        ply:GiveWeapon( def )
        ply:SelectWeapon( wep )

        local given = ply:GetWeapon( wep )
        if IsValid( given ) then
            given:SetClip1( 0 )
        end
    else
        ply:Give( wep )
        ply:SelectWeapon( wep )
    end

    ent:Remove( )
    ply.NextPickUp = CurTime( ) + 1
end

function GM:PlayerCanPickupWeapon( ply, weapon )
    local class = weapon:GetClass( )
    if ply:IsZombie( ) then
        return ply:ZombieCanUseWeapon( class )
    end
    return WeaponManager:PlayerCanPickupWeapon( ply, class )
end

function GM:AllowPlayerPickup( ply, item )
    return false
end

function GM:ShowSpare1( ply ) end
function GM:ShowSpare2( ply ) end
function GM:PlayerDeathSound( ) return true end
function GM:CanPlayerSuicide( ply ) return false end

function GM:WeaponEquip( wep, ply )
    WeaponManager:ApplyAmmoLogic( ply, wep )
end

function GM:PlayerSpawn( ply )
    if not ply.isFirstSpawn then
        ply:KillSilent( )
        ply:Spectate( OBS_MODE_ROAMING )
        RoundManager:RemovePlayerToPlay( ply )
        ply.isFirstSpawn = true

        local camera = ents.FindByClass( "point_camera" )[ 1 ]
        if IsValid( camera ) then
            ply:SetPos( camera:GetPos( ))
            local ang = camera:GetAngles( )
            ply:SetEyeAngles( Angle( ang.pitch, ang.yaw, 0 ))
        end
    end

    if ply:Team( ) == TEAM_SPECTATOR then
        ply:KillSilent( )
        ply:Spectate( OBS_MODE_ROAMING )
    else
        ply:UnSpectate( )
        hook.Run( "PlayerSetModel", ply )
        hook.Run( "PlayerLoadout", ply )

        if RoundManager:GetRoundState( ) == ROUND_STARTING_NEW_ROUND then
            RoundManager:FreezePlayer( ply )
            timer.Simple( 0, function( )
                if IsValid( ply ) and RoundManager:GetRoundState( ) == ROUND_STARTING_NEW_ROUND then
                    RoundManager:FreezePlayer( ply )
                end
            end )
        end
    end

    net.Start( "SendAmmoPacks" )
    net.WriteString( PlayerManager:GetPlayerID( ply ))
    net.WriteInt( ply:GetAmmoPacks( ) or 0, 32 )
    net.Send( ply )
end

function GM:PlayerLoadout( ply )
    if ply:Team( ) == TEAM_ZOMBIES then
        ply:Infect( true )
        if ply:IsNemesis( ) then
            ply:MakeNemesis( )
        end
    else
        ply:MakeHuman( )
        if ply:IsSurvivor( ) then
            ply:MakeSurvivor( )
        end
    end
end

function GM:PlayerSetModel( ply )
    local model, color

    if ply:IsZombie( ) then
        if cvars.Bool( "zp_admin_zombie_model", false ) then
            model = AdminZombiePlayerModel
        else
            model = ply:GetZombieClass( ).PModel
            color = Vector( 1, 1, 1 )
        end
    else
        if cvars.Bool( "zp_admin_human_model", false ) then
            model = AdminHumanPlayerModel
        else
            model = ply.ChosenPM or ply:GetHumanClass( ).PModel
            color = ply.PMColor or Vector( 0, 0, 0 )
        end
    end

    ply:SetModel( model )
    ply:SetPlayerColor( color or Vector( 1, 1, 1 ))
    ply:SetupHands( )

    for _, v in ipairs( player.GetAll( )) do
        if v:GetObserverTarget( ) == ply then
            v:SetupHands( ply )
        end
    end
end

function PlayerCanSpawn( ply )
    if not table.HasValue( RoundManager:GetPlayersToPlay( ), ply ) then return false end

    local state = RoundManager:GetRoundState( )

    if state == ROUND_PLAYING then
        if RoundManager:IsRespawn( ) then
            local respawnFn = RoundManager:GetCurrentRoundPlaying( ).RespawnFunction
            if respawnFn then
                return respawnFn( ply )
            end
            return true
        end
        return false
    end

    return state == ROUND_STARTING_NEW_ROUND or state == ROUND_WAITING_PLAYERS or state == ROUND_CHOOSING_ZOMBIES
end

-- ===================== Death / spectate =====================
hook.Add( "PlayerDeath", "ZPPlayerDeath", function( ply, wep, killer )
    ply.DeathTime = CurTime( )
    ply:SetPrimaryWeaponGiven( false )
    ply:SetSecondaryWeaponGiven( false )
    ply:SetLight( nil )
    ply:Extinguish( )

    local isZombie = ply:IsZombie( )
    if isZombie then
        ply:EmitSound( SafeTableRandom( ZombieDeathSounds ))
    end

    if IsValid( killer ) and killer:IsPlayer( ) and killer ~= ply then
        local pointsConvar = isZombie and "zp_point_points_per_zombie_kill" or "zp_point_points_per_human_kill"
        local pointsDefault = isZombie and 100 or 30

        killer:GiveAmmoPacks( cvars.Number( "zp_ap_kill_zombie", 5 ))
        killer:AddPoints( cvars.Number( pointsConvar, pointsDefault ))

        ply:Spectate( OBS_MODE_CHASE )
        ply:SpectateEntity( killer )
    end

    if killer == ply then
        ply:RemovePoints( cvars.Number( "zp_point_negative_points_per_suicide", 100 ))
    end

    if RoundManager:GetRoundState( ) == ROUND_PLAYING and RoundManager:GetRoundType( ) ~= "RoundNemesisName" then
        local curTimer = RoundManager:GetTime( )
        if curTimer > 60 then
            RoundManager:SetTimer( math.max( 60, curTimer - 20 ), function( )
                RoundManager:EndRound( HUMANWIN_TIMEOUT )
            end )
            net.Start( "ZPTimerEvent" )
            net.WriteUInt( 3, 2 )
            net.Broadcast( )
        end
    end

    hook.Run( "ZPResetAbilityEvent" .. ply:SteamID64( ))
end )

function GM:PlayerDeathThink( ply )
    if PlayerCanSpawn( ply ) then
        ply:Spawn( )
        return true
    end
    if CurTime( ) - ( ply.DeathTime or 0 ) > 3 then
        CalculateSpectator( ply )
    end
    return false
end

function ShouldResetSpectate( ply )
    if ply:GetObserverMode( ) == OBS_MODE_ROAMING then return false end

    local observed = ply:GetObserverTarget( )
    return not IsValid( observed ) or not observed:IsPlayer( ) or not observed:Alive( )
end

function CalculateSpectator( ply )
    local players
    if ply:Team( ) ~= TEAM_SPECTATOR and RoundManager:IsRealisticMod( ) then
        players = ply:IsZombie( ) and RoundManager:GetAliveZombies( ) or RoundManager:GetAliveHumans( )
    else
        players = RoundManager:GetPlayersToPlay( true )
    end

    local observe = { }
    for _, v in ipairs( players ) do
        if IsValid( v ) and not v:IsBot( ) then
            observe[ #observe + 1 ] = v
        end
    end

    if #observe > 0 then
        if ShouldResetSpectate( ply ) then
            ply:MoveSpectateID( 0, observe )
        elseif ply:KeyPressed( IN_JUMP ) then
            ply:Spectate((( ply:GetObserverMode( ) + 1 ) % 3 ) + 4 )
        elseif ply:GetObserverMode( ) ~= OBS_MODE_NONE then
            if ply:KeyPressed( IN_ATTACK ) then
                ply:MoveSpectateID( 1, observe )
            elseif ply:KeyPressed( IN_ATTACK2 ) then
                ply:MoveSpectateID( -1, observe )
            end
        end
    elseif ply:GetObserverMode( ) ~= OBS_MODE_ROAMING then
        ply:Spectate( OBS_MODE_ROAMING )
    end
end

-- ===================== Ammo / explosions / nightvision =====================
function GM:PlayerAmmoChanged( ply, ammo, old, new )
    if not cvars.Bool( "zp_infiniteammo", true ) then return end
    if new >= old then return end

    local wep = ply:GetActiveWeapon( )
    if not IsValid( wep ) then return end

    local class = wep:GetClass( )
    if class == "weapon_rpg" or class == "weapon_slam" or class == "weapon_frag" then return end

    ply:GiveAmmo( old - new, ammo, true )
end

function ToggleNightvision( ply )
    if ply:GetBattery( ) > 0 then
        ply:SetNightvision( not ply:NightvisionIsOn( ))
    end
end

hook.Add( "OnDamagedByExplosion", "ZPGrenadeIgnite", function( ply, dmgInfo )
    if not ( IsValid( ply ) and ply:IsPlayer( ) and ply:Alive( )) then return end

    local inflictor = dmgInfo:GetInflictor( )
    if not ( IsValid( inflictor ) and inflictor:GetClass( ) == "npc_grenade_frag" ) then return end

    local attacker = dmgInfo:GetAttacker( )
    if ply:IsHuman( ) and (( IsValid( attacker ) and attacker:IsPlayer( ) and attacker:IsZombie( )) or inflictor.ZP_FiredByZombie ) then
        return
    end

    ply:Ignite( 8 )
    ply.WhoLastIgnited = attacker
end )

hook.Add( "PlayerSwitchWeapon", "ZPWeaponPassiveAbilities", function( ply, oldWeapon, newWeapon )
    if RoundManager:GetRoundState( ) == ROUND_STARTING_NEW_ROUND then return end
    if not ( IsValid( ply ) and ply:Alive( ) and IsValid( newWeapon )) then return end
    if ply:Team( ) == TEAM_ZOMBIES then return end

    local zpClass = ply:GetZPClass( )
    local weaponClass = newWeapon:GetClass( )

    ply:SetJumpPower(( zpClass.JumpPower or 200 ) + WeaponManager:GetWeaponJumpPowerBonus( weaponClass ))
    ply:SetWalkSpeed(( zpClass.Speed or 215 ) + WeaponManager:GetWeaponSpeedBonus( weaponClass ))
end )

-- ===================== Breath / health / AFK =====================
hook.Add( "SecondTickManager", "ZPHealthRegenerator", function( )
    if not cvars.Bool( "zp_health_should_regen", true ) then return end

    local delay = cvars.Number( "zp_health_regen_time_delay", 20 )
    local regenFraction = cvars.Number( "zp_health_regen", 1 ) / 100
    local now = CurTime( )

    for _, ply in ipairs( RoundManager:GetAliveZombies( )) do
        local maxHealth = ply:GetMaxHealth( )
        local health = ply:Health( )
        if now - ply:GetLastDamage( ) > delay and health < maxHealth then
            ply:SetHealth( math.min( maxHealth, health + maxHealth * regenFraction ))
        end
    end
end )

hook.Add( "SecondTickManager", "ZPAFKManager", function( )
    local now = CurTime( )
    for _, ply in ipairs( RoundManager:GetAliveZombies( )) do
        if now - ply:GetLastMove( ) > math.random( 15, 30 ) then
            ply:ZPEmitSound( SafeTableRandom( ZombieIdle ), 2, true )
            ply:SetLastMove( now )
        end
    end
end )

-- Оба варианта «should drain» читаются из соответствующих ConVar (zp_water_drain / zp_run_drain — это флаги)
function WaterShouldDrain( )
    return RoundManager:IsRealisticMod( ) or cvars.Bool( "zp_water_drain", false )
end

function RunShouldDrain( ply )
    return ply:GetWalkSpeed( ) ~= ply:GetRunSpeed( )
    and ( RoundManager:IsRealisticMod( ) or cvars.Bool( "zp_run_drain", false ))
end

hook.Add( "HalfSecondTickManager", "ZPBreathManager", function( )
    local breathDrain = cvars.Number( "zp_breath_drain", 1 )
    local breathRecover = cvars.Number( "zp_breath_recover", 0.5 )
    local waterDrain = WaterShouldDrain( )

    for _, ply in ipairs( RoundManager:GetPlayersToPlay( )) do
        if ply:Alive( ) then
            local totalDrain = 0

            if waterDrain and ply:WaterLevel( ) > 2 then
                totalDrain = totalDrain + breathDrain
            end

            if ply:IsHuman( ) and RunShouldDrain( ply ) and ply:KeyDown( IN_SPEED )
                and ( ply:KeyDown( IN_FORWARD ) or ply:KeyDown( IN_BACK ) or ply:KeyDown( IN_MOVELEFT ) or ply:KeyDown( IN_MOVERIGHT )) then
                totalDrain = totalDrain + breathDrain
            end

            if totalDrain > 0 then
                if ply:GetBreath( ) > 0 then
                    ply:TakeBreath( totalDrain )
                else
                    hook.Run( "ZPSuffocate", ply )
                end
            elseif ply:GetBreath( ) < ply:GetMaxBreath( ) then
                ply:AddBreath( breathRecover )
            end
        end
    end
end )

hook.Add( "ZPSuffocate", "ZPBreathDamage", function( ply )
    local dmg = DamageInfo( )
    dmg:SetDamage( cvars.Number( "zp_breath_damage", 1 ))
    dmg:SetDamageType( DMG_DROWNRECOVER )
    ply:TakeDamageInfo( dmg )

    ply:ScreenFade( SCREENFADE.IN, Color( 255, 255, 255, 20 ), 0.3, 0 )

    local isHuman = ply:IsHuman( )
    local underwater = ply:WaterLevel( ) > 2
    local sounds
    if underwater then
        sounds = isHuman and HumanDrownSounds or ZombieDrownSounds
    else
        sounds = isHuman and HumanSuffocateSound or ZombieSuffocateSound
    end
    ply:ZPEmitSound( SafeTableRandom( sounds ), 1.0 )
end )

-- ===================== Battery / gravity =====================
function FlashlightShouldDrain( )
    return cvars.Bool( "zp_battery_flashlight_should_drain", false ) or RoundManager:IsRealisticMod( )
end

function NightvisionShouldDrain( )
    return cvars.Bool( "zp_battery_nightvision_should_drain", false ) or RoundManager:IsRealisticMod( )
end

function VoiceShouldDrain( )
    return cvars.Bool( "zp_battery_voice_should_drain", false ) or RoundManager:IsRealisticMod( )
end

hook.Add( "TickManager", "GravityManager", function( )
    for _, ply in ipairs( RoundManager:GetPlayersToPlay( )) do
        local aux = ply:GetAuxGravity( )
        if ply:GetGravity( ) ~= aux then
            ply:SetGravity( aux )
        end
    end
end )

hook.Add( "TickManager", "DrainManager", function( )
    local flashDrain = cvars.Number( "zp_battery_flashlight_drain", 1 )
    local nightDrain = cvars.Number( "zp_battery_nightvision_drain", 1 )
    local voiceDrain = cvars.Number( "zp_battery_voice_drain", 0.5 )
    local charge = cvars.Number( "zp_battery_charge", 0.5 )

    local flashShouldDrain = FlashlightShouldDrain( )
    local nightShouldDrain = NightvisionShouldDrain( )
    local voiceShouldDrain = VoiceShouldDrain( )

    for _, ply in ipairs( RoundManager:GetAliveHumans( )) do
        local totalDrain = 0

        if flashShouldDrain and ply:FlashlightIsOn( ) then
            totalDrain = totalDrain + flashDrain
        end
        if nightShouldDrain and ply:NightvisionIsOn( ) then
            totalDrain = totalDrain + nightDrain
        end
        if voiceShouldDrain and ply:IsTalking( ) then
            totalDrain = totalDrain + voiceDrain
        end

        if totalDrain > 0 then
            if ply:GetBattery( ) > 0 then
                ply:DrainBattery( totalDrain )
            end
        elseif ply:GetBattery( ) < ply:GetMaxBatteryCharge( ) then
            ply:ChargeBattery( charge )
        end
    end
end )

hook.Add( "PlayerBatteryOver", "ZPBatteryOver", function( ply )
    if ply:FlashlightIsOn( ) then
        ply:Flashlight( false )
    end
    if ply:NightvisionIsOn( ) then
        ply:SetNightvision( false )
    end
end )

-- ===================== Timers =====================
timer.Create( "TickManager", 0.1, 0, function( ) hook.Run( "TickManager" ) end )
timer.Create( "HalfSecondTickManager", 0.5, 0, function( ) hook.Run( "HalfSecondTickManager" ) end )
timer.Create( "SecondTickManager", 1, 0, function( ) hook.Run( "SecondTickManager" ) end )

-- ===================== Net / commands =====================
net.Receive( "RequestSpectator", function( _, ply )
    if ply:Team( ) ~= TEAM_SPECTATOR then
        RoundManager:RemovePlayerToPlay( ply )

        if RoundManager:GetRoundState( ) == ROUND_PLAYING then
            if not ply:Alive( ) then return end
            ply:Kill( )
        else
            ply:KillSilent( )
        end

        ply:Spectate( OBS_MODE_ROAMING )
    else
        RoundManager:AddPlayerToPlay( ply )
        if PlayerCanSpawn( ply ) then
            ply:Spawn( )
        end
    end
end )

net.Receive( "RequestNightvision", function( _, ply )
    ToggleNightvision( ply )
end )

Commands:AddCommand( "zp", "Open Zombie Plague's menu.", function( ply, args )
    net.Start( "OpenZPMenu" )
    net.Send( ply )
end )
