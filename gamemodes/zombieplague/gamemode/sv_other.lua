hook.Add( "zp.SlowTickPlayer", "zp.ZombieGrenade", function( pl )
	if pl:Team() == TEAM_ZOMBIES then
		do
			local time_end = pl:GetNW2Float( "zp.PushGrenadeRespawn", 0 )
			local time = CurTime()

			if time_end == 0 then
				if not pl:HasWeapon( PUSH_GRENADE ) then
					pl:SetNW2Float( "zp.PushGrenadeRespawn", time + PUSH_GRENADE_RESPAWN )
				end
			elseif time >= time_end then
				pl:Give( PUSH_GRENADE )
				pl:SetNW2Float( "zp.PushGrenadeRespawn", 0 )
			end
		end
		do
			local time_end = pl:GetNW2Float( "zp.PushGrenadeRespawnGreen", 0 )
			local time = CurTime()

			if time_end == 0 then
				if not pl:HasWeapon( PUSH_GRENADE_CONTACT ) then
					pl:SetNW2Float( "zp.PushGrenadeRespawnGreen", time + PUSH_GRENADE_RESPAWN_CONTACT )
				end
			elseif time >= time_end then
				pl:Give( PUSH_GRENADE_CONTACT )
				pl:SetNW2Float( "zp.PushGrenadeRespawnGreen", 0 )
			end
		end
	end
end )

function GM:ScalePlayerDamage()

end
