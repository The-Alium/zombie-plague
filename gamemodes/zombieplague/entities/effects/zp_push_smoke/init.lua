function EFFECT:Init( data )
	local pos = data:GetOrigin()
	
	local emitter = ParticleEmitter( pos )
	
	for i = 1, 15 do
		local particle = emitter:Add( "particle/particle_smokegrenade", pos )
		
		if particle then
			particle:SetVelocity( VectorRand() * math.Rand( 150, 300 ) )
			
			particle:SetLifeTime( 0 )

			particle:SetDieTime( math.Rand( 0.2, 0.7 ) )
			
			particle:SetStartAlpha( 200 )
			particle:SetEndAlpha( 0 )
			
			particle:SetStartSize( math.Rand( 40, 60 ) )
			particle:SetEndSize( math.Rand( 80, 120 ) )
			
			particle:SetRoll( math.Rand( -180, 180 ) )
			particle:SetRollDelta( math.Rand( -2, 2 ) )
			
			particle:SetColor( 255, 255, 100 )
			
			particle:SetAirResistance( 200 )
			particle:SetGravity( Vector( 0, 0, 1000 ) ) 
		end
	end
	
	emitter:Finish()
end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end
