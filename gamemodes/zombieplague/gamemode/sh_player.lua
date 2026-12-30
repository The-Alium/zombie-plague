local PLAYER = FindMetaTable("Player")
assert( PLAYER, "no PLAYER" )

local SelectWeapon = CLIENT and input.SelectWeapon or PLAYER.SetActiveWeapon
local SelectWeaponClass = PLAYER.SelectWeapon
local HasWeapon = PLAYER.HasWeapon

function PLAYER:IsHuman()
	return self:Team() == TEAM_HUMANS
end
function PLAYER:IsZombie()
	return self:Team() == TEAM_ZOMBIES
end

function PLAYER:LastWeapon( )
    if self == nil then
        return
    end

    local wepClass = self.prev_wep
    if wepClass then
        if SERVER then
            if HasWeapon( self, wepClass ) then
                SelectWeaponClass( self, wepClass )
            end
        else
            local wep = self:GetWeapon( wepClass )
            if IsValid( wep ) then
                SelectWeapon( wep )
            end
        end
    end
end

hook.Add( "PlayerSwitchWeapon", "Weapons", function( ply, oldwep )
    if IsValid( oldwep ) then
        ply.prev_wep = oldwep:GetClass( )
    end

    return false
end )

do
	local bit_band = bit.band
	local bit_bxor = bit.bxor

	local IN_JUMP = _G.IN_JUMP

	hook.Add( "Move", "zp.Movement", function( pl, mv )
		if pl:GetNW2Bool( "zp.Freeze", false ) then
			mv:SetMaxSpeed( 0 )
			mv:SetMaxClientSpeed( 0 )
		end
	end )

	local buttons_disable = {
		IN_JUMP,
		IN_ATTACK,
		IN_ATTACK2,
	}
	local buttons_disable_count = #buttons_disable

	hook.Add( "StartCommand", "zp.Movement", function( pl, ucmd )
		if pl:GetNW2Bool( "zp.Freeze", false ) then
			local btns = ucmd:GetButtons()

			for i = 1, buttons_disable_count do
				local btn = buttons_disable[ i ]

				if bit_band( btns, btn ) ~= 0 then
					btns = bit_bxor( btns, btn )
				end
			end

			ucmd:SetButtons( btns )
		end
	end )
end


do
	local math = math

	local CMOVEDATA = FindMetaTable( "CMoveData" )
	local ENTITY    = FindMetaTable( "Entity" )
	local VECTOR    = FindMetaTable( "Vector" )

	assert( CMOVEDATA, "no CMoveData" )
	assert( ENTITY, "no ENTITY" )
	assert( VECTOR, "no VECTOR" )

	local mc = math.Clamp
	local lp, ft = LocalPlayer, FrameTime
	local MoveData_SetMaxSpeed = CMOVEDATA.SetMaxSpeed
	local MoveData_SetMaxClientSpeed = CMOVEDATA.SetMaxClientSpeed
	local MoveData_GetMaxSpeed = CMOVEDATA.GetMaxSpeed
	local bit_band = bit.band
	local Entity_IsOnGround = ENTITY.IsOnGround
	local Entity_GetVelocity = ENTITY.GetVelocity
	local Vector_Length = VECTOR.Length

	local hook_Run = hook.Run

	local Entity_SetNW2Bool  = ENTITY.SetNW2Bool
	local Entity_GetNW2Bool  = ENTITY.GetNW2Bool
	local Entity_SetNW2Float = ENTITY.SetNW2Float
	local Entity_GetNW2Float = ENTITY.GetNW2Float

	local MoveData_GetVelocity = CMOVEDATA.GetVelocity
	local MoveData_SetVelocity = CMOVEDATA.SetVelocity
	hook.Add( "Move", "Defaults", function( pl, data )
	    if not IsValid( pl ) then return end

	    if lp and pl ~= lp( ) then return end
	    local og = Entity_IsOnGround( pl )

	    if hook_Run( "frontfire.ShouldMove", pl ) == false then
	        MoveData_SetMaxSpeed( data, 0 )
	        MoveData_SetMaxClientSpeed( data, 0 )

	        local vel = MoveData_GetVelocity( data )
	        MoveData_SetVelocity( data, Vector( 0, 0, vel.z ) )

	        return
	    end

	    local reset = Entity_GetNW2Float( pl, "frontfire.HitgroundCountReset", 0 )

	    local new_speed = MoveData_GetMaxSpeed( data )

	    if reset > 0 then
	        if CurTime( ) >= reset then
	            Entity_SetNW2Float( pl, "frontfire.HitgroundCount", 0 )
	            Entity_SetNW2Float( pl, "frontfire.HitgroundCountReset", 0 )
	        elseif og then
	            new_speed = new_speed * 0.65
	        end
	    end

	    if Entity_GetNW2Bool( pl, "frontfire.Hitground", false ) then
	        local velocity = MoveData_GetVelocity( data )
	        local count = Entity_GetNW2Float( pl, "frontfire.HitgroundCount", 0 )
	        local mult = math.max( 1 - ( math.max( count - 1, 0 ) * 0.15 ), 0.4 )

	        data:SetVelocity( Vector( velocity.x * mult, velocity.y * mult, velocity.z ) )

	        Entity_SetNW2Bool( pl, "frontfire.Hitground", false )
	    end

	    if pl:IsFlagSet( FL_DUCKING ) then
	        new_speed = new_speed * pl:GetDuckSpeed( )
	    end

	    if pl:IsOnFire( ) then
	    	new_speed = new_speed * 0.8
	    end

	    MoveData_SetMaxClientSpeed( data, new_speed )
	    MoveData_SetMaxSpeed( data, new_speed )

	    if og or not pl:Alive( ) then return end

	    local aa, mv = 5000, 38
	    local aim = data:GetMoveAngles( )
	    local forward, right = aim:Forward( ), aim:Right( )
	    local fmove = data:GetForwardSpeed( )
	    local smove = data:GetSideSpeed( )

	    forward.z, right.z = 0, 0
	    forward:Normalize( )
	    right:Normalize( )

	    local wishvel = forward * fmove + right * smove
	    wishvel.z = 0

	    local wishspeed = wishvel:Length( )
	    if wishspeed > data:GetMaxSpeed( ) then
	        wishvel = wishvel * ( data:GetMaxSpeed( ) / wishspeed )
	        wishspeed = data:GetMaxSpeed( )
	    end

	    local wishspd = wishspeed
	    wishspd = mc( wishspd, 0, mv )

	    local wishdir = wishvel:GetNormalized( )
	    local current = data:GetVelocity( ):Dot( wishdir )

	    local addspeed = wishspd - current
	    if addspeed <= 0 then return end

	    local accelspeed = aa * ft( ) * wishspeed
	    if accelspeed > addspeed then
	        accelspeed = addspeed
	    end

	    local vel = data:GetVelocity( )
	    vel = vel + ( wishdir * accelspeed )

	    data:SetVelocity( vel )
	end )

	hook.Add( "OnPlayerHitGround", "Defaults", function( pl )
	    if Entity_GetNW2Bool( pl, "frontfire.IsJump", false ) then
	        Entity_SetNW2Bool( pl, "frontfire.Hitground", true )

	        local new_count = Entity_GetNW2Float( pl, "frontfire.HitgroundCount", 0 ) + 1

	        if new_count > 1 then
	            new_count = new_count + 1
	        end

	        Entity_SetNW2Float( pl, "frontfire.HitgroundCount", new_count )
	        Entity_SetNW2Float(
	            pl,
	            "frontfire.HitgroundCountReset",
	            CurTime( ) + math.Clamp( Vector_Length( Entity_GetVelocity( pl ) ) / 600, 0.5, 1.2 )
	        )
	        Entity_SetNW2Bool( pl, "frontfire.IsJump", false )
	    end
	end )

	hook.Add( "OnPlayerJump", "Defaults", function ( pl )
	    Entity_SetNW2Bool( pl, "frontfire.IsJump", true )
	end )

	hook.Add( "StartCommand", "Defaults", function( pl, cmd )
	    if hook_Run( "frontfire.ShouldMove", pl ) == false then
	        local bts = cmd:GetButtons( )
	        if bit_band( bts, IN_JUMP ) ~= 0 then
	            bts = bts - IN_JUMP
	        end

	        cmd:ClearMovement( )
	        cmd:SetButtons( bts )
	    end
	end )

	local frontfire_sprint = CreateConVar(
	    "frontfire_sprint", "0",
		---@diagnostic disable-next-line: param-type-mismatch
	    bit.bor( FCVAR_REPLICATED, FCVAR_NOTIFY ),
	    "Toggle sprint key behavior (+speed -> +walk)",
	    0, 1
	)

	if CLIENT then
	    local input_LookupBinding = input.LookupBinding
	    local input_GetKeyCode = input.GetKeyCode

	    hook.Add( "PlayerBindPress", "Defaults", function( _, bind )
	        if not frontfire_sprint:GetBool( ) then
	            return
	        end

	        if bind == "+speed" then
	            return true
	        end
	    end )

	    hook.Add( "PlayerButtonDown", "Defaults", function( _, key )
	        if not frontfire_sprint:GetBool( ) then
	            return
	        end

	        if not IsFirstTimePredicted( ) then
	            return
	        end

	        local key_name = input_LookupBinding( "+speed" )

	        if not key_name then
	            return
	        end

	        if key == input_GetKeyCode( key_name ) then
	            RunConsoleCommand( "+walk" )
	        end
	    end )

	    hook.Add( "PlayerButtonUp", "Defaults", function( _, key )
	        if not frontfire_sprint:GetBool( ) then
	            return
	        end

	        if not IsFirstTimePredicted( ) then
	            return
	        end

	        local key_name = input_LookupBinding( "+speed" )

	        if not key_name then
	            return
	        end

	        if key == input_GetKeyCode( key_name ) then
	            RunConsoleCommand( "-walk" )
	        end
	    end )
	end

	local cvars_list = {
	    { "sv_gravity", 800 },
	    { "sv_airaccelerate", 10000 },
	    { "sv_sticktoground", 0 },
	    { "sv_accelerate", 5.5 },
	    { "sv_friction", 4 },
	    { "sv_stopspeed", 75 },
	}

	if SERVER then
	    hook.Add( "InitPostEntity", "Defaults", function( )
	        for _, v in ipairs( cvars_list ) do
	            RunConsoleCommand( unpack( v ) )
	        end
	    end )
	end

	---@diagnostic disable-next-line: duplicate-set-field
	function GM:Move() end
	---@diagnostic disable-next-line: duplicate-set-field
	function GM:FinishMove() end
	---@diagnostic disable-next-line: duplicate-set-field
	function GM:CreateMove() end
end
