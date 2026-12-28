ClassManager = {
    ZombieClasses = { },
    HumanClasses = { }
}

function ClassManager:SearchClasses( )
    ZPClass = ClassManager:NewZombieClass( )
    ZPClass.Order = 0
    ClassManager:AddZPClass( "DefaultZombie", ZPClass, TEAM_ZOMBIES )

    ZPClass = ClassManager:NewHumanClass( )
    ZPClass.Order = 0
    ClassManager:AddZPClass( "DefaultHuman", ZPClass, TEAM_HUMANS )
end

function ClassManager:GetZombieClasses( )
    return ClassManager.ZombieClasses
end

function ClassManager:GetHumanClasses( )
    return ClassManager.HumanClasses
end

function ClassManager:CreateClassAbility( DrainOnActivation, ActivationAction, ResetAction, ResetDelay )
    local Ability = {
        DrainOnActivation = DrainOnActivation,
        Drain = 60,
        MaxAbilityPower = 60
    }
    function Ability:UseAction( ply )
        ActivationAction( ply )

        if ResetAction then
            local ResetTime = ResetDelay or ( Ability.Drain - 10 )
            ply:SetAbilityTimer( "ZPClassAbility", ResetTime, function( )
                ResetAction( ply )
            end )
        end
    end
    function Ability:CanUseAbility( )
        return true
    end

    return Ability
end
local ZPTeamClasses = { }
function ClassManager:AddZPClass( ClassID, ZPClass, TeamID )
    if ZombieClass or ( TeamID == TEAM_HUMANS or TeamID == TEAM_ZOMBIES ) then
        ZPTeamClasses = ( TeamID == TEAM_HUMANS ) and ClassManager.HumanClasses or ClassManager.ZombieClasses
        ZPTeamClasses[ ClassID ] = ZPClass

        resource.AddFile( ZPClass.PModel )
    else
        Utils:Print( WARNING_MESSAGE, "Invalid ZP class: " .. ClassID )
    end
end
function ClassManager:GetZPClass( ID, TeamID )
    return (( TeamID == TEAM_HUMANS ) and ClassManager.HumanClasses or ClassManager.ZombieClasses )[ ID ] or SafeTableRandom( ZPTeamClasses )
end
function ClassManager:SetZPClass( ply, ClassID, TeamID )
    if TeamID == TEAM_HUMANS then
        ply:SetHumanClass( ClassManager:GetHumanClass( ClassID ))
    else
        ply:SetZombieClass( ClassManager:GetZombieClass( ClassID ))
    end
end
function ClassManager:NewHumanClass( )
    return { Name = "HumanDefaultClassName",
        Description = "HumanDefaultClassDescription",
        MaxHealth = 100,
        Armor = 0,
        PModel = Model"models/player/gasmask.mdl",
        Speed = 250,
        RunSpeed = 100,
        CrouchSpeed = 1,
        Gravity = 1,
        Battery = 100,
        Breath = 100,
        JumpPower = 250,
        Footstep = true,
        DamageAmplifier = 1,
        FallFunction = function( )return true end,
        ShouldBeEnabled = function( )return true end,
        Order = 100
    }
end
function ClassManager:NewZombieClass( )
    local ZombieClass = {
        Name = "ZombieDefaultClassName",
        Description = "ZombieDefaultClassDescription",
        MaxHealth = 4000,
        PModel = Model"models/player/zombie_classic.mdl",
        Speed = 270,
        RunSpeed = 100,
        CrouchSpeed = 1,
        Gravity = 1,
        Breath = 100,
        Footstep = true,
        JumpPower = 250,
        DamageAmplifier = 1,
        FallFunction = function( )
        	return true
        end,
        ShouldBeEnabled = function( )
        	return true
        end,
        Order = 100
    }
    function ZombieClass:WeaponGive( ply )
        ply:Give( ZOMBIE_KNIFE )
        ply:Give( PUSH_GRENADE )
        ply:Give( PUSH_GRENADE_CONTACT )
    end
    return ZombieClass
end

net.Receive( "RequestAbility", function( len, ply )
    if ply:Alive( ) and ply:Team( ) ~= TEAM_SPECTATOR then
        local Ability = ply:GetZPClass( ).Ability
        if Ability then
            if not ( ply:IsNemesis( ) or ply:IsSurvivor( )) then
                if Ability:CanUseAbility( ) then
                    if ply:GetAbilityPower( ) >= Ability.Drain then
                        if Ability.DrainOnActivation then
                            ply:DrainAbilityPower( Ability.Drain )
                        end
                        Ability:UseAction( ply )
                    else
                        SendPopupMessage( ply, "NoticeNotEnoughAbilityPower" )
                    end
                else
                    SendPopupMessage( ply, "NoticeNotAllowed" )
                end
            else
                SendPopupMessage( ply, "NoticeSpecialClassNotAllowed" )
            end
        else
            SendPopupMessage( ply, "NoticeNoAbility" )
        end
    else
        SendPopupMessage( ply, "NoticeIsNotAlive" )
    end
end )
net.Receive( "SendHumanClass", function( len, ply )
    ply:SetNextHumanClass( ClassManager:GetZPClass( net.ReadString( ), TEAM_HUMANS ))
end )
net.Receive( "SendZombieClass", function( len, ply )
    ply:SetNextZombieClass( ClassManager:GetZPClass( net.ReadString( ), TEAM_ZOMBIES ))
end )
Commands:AddCommand( "zombies", "Open zombie class menu.", function( ply, args )
    ClassManager:OpenZPClassMenu( ply, false )
end )
Commands:AddCommand( "humans", "Open human class menu.", function( ply, args )
    ClassManager:OpenZPClassMenu( ply, true )
end )
net.Receive( "RequestZombieMenu", function( len, ply )
    ClassManager:OpenZPClassMenu( ply, false )
end )
net.Receive( "RequestHumanMenu", function( len, ply )
    ClassManager:OpenZPClassMenu( ply, true )
end )

util.AddNetworkString( "RequestZombieMenu" )
util.AddNetworkString( "RequestHumanMenu" )
util.AddNetworkString( "RequestAbility" )
util.AddNetworkString( "SendHumanClass" )
util.AddNetworkString( "SendZombieClass" )
