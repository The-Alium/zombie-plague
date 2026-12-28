AddCSLuaFile( )
ENT.Base = "base_ffgrenade"
ENT.Type = "anim"
ENT.PrintName = "Zombie Grenade"
ENT.Author = "denomito"
ENT.Spawnable = false
ENT.DefaultTimer = 1.3
ENT.Model = Model( "models/weapons/w_eq_fraggrenade_thrown.mdl" )
ENT.SoundBounce = Sound( "ZombieGrenade.Bounce" )
ENT.DistanceKnock = 400
ENT.DistanceKnockSqr = ENT.DistanceKnock ^ 2
ENT.KnockForce = 400

function ENT:CheckAllowDrop( )
    return false
end

sound.Add({
    name = "ZombieGrenade.Explode",
    level = 140,
    channel = 140,
    pitch = 100,
    volume = 1,
    sound = {
        "zombieplague_de/grenade/explode.wav",
    },
})

sound.Add({
    name = "ZombieGrenade.Bounce",
    level = 326,
    channel = 2,
    pitch = 100,
    volume = 1,
    sound = {
        "zombieplague_de/grenade/bounce1.wav",
        "zombieplague_de/grenade/bounce2.wav",
    },
})

if SERVER then
    function ENT:Explode( )
        local pos = self:GetPos( )

        for _, v in player.Iterator( ) do
            local plyPos = v:WorldSpaceCenter( )
            local dist = pos:DistToSqr( plyPos )
            local forceKnock = self.KnockForce
            if v:Alive( ) and dist <= self.DistanceKnockSqr then
                local direction = ( plyPos - pos ):GetNormalized( )

                local max = self.DistanceKnockSqr

                local scale = math.Clamp( dist / max, 0, 1 )
                scale = 1 - scale

                forceKnock = forceKnock * scale

                if not v:OnGround( ) then
                    forceKnock = forceKnock * 1.3
                end

                local force = direction * forceKnock
                v:SetVelocity( force )

                local eyeAngles = v:EyeAngles( )

                v:SetEyeAngles( eyeAngles + Angle( math.Rand( -20, 20 ), math.Rand( -20, 20 ), 0 ))
            end
        end

        self:EmitSound( "ZombieGrenade.Explode" )

        util.ScreenShake( Vector( 0, 0, 0 ), 30, 30, 0.6, self.DistanceKnockSqr )

        SafeRemoveEntity( self )
    end
end
