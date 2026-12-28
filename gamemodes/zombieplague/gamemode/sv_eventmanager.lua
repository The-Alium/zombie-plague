local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES
local HUMANWIN_TIMEOUT = ZP.HUMANWIN_TIMEOUT
local ROUND_WAITING_PLAYERS = ZP.ROUND_WAITING_PLAYERS
local ROUND_STARTING_NEW_ROUND = ZP.ROUND_STARTING_NEW_ROUND
local ROUND_PLAYING = ZP.ROUND_PLAYING
local ROUND_CHOOSING_ZOMBIES = ZP.ROUND_CHOOSING_ZOMBIES
local AdminHumanPlayerModel = ZP.AdminHumanPlayerModel
local AdminZombiePlayerModel = ZP.AdminZombiePlayerModel
local FallDamageSounds = ZP.FallDamageSounds
local BurnDamageSounds = ZP.BurnDamageSounds
local GenericDamageSounds = ZP.GenericDamageSounds
local NemesisDamageSounds = ZP.NemesisDamageSounds
local ZombieDeathSounds = ZP.ZombieDeathSounds
local ZombieIdle = ZP.ZombieIdle
local HumanDrownSounds = ZP.HumanDrownSounds
local ZombieDrownSounds = ZP.ZombieDrownSounds
local HumanSuffocateSound = ZP.HumanSuffocateSound
local ZombieSuffocateSound = ZP.ZombieSuffocateSound
local RoundManager = ZP.RoundManager
local PlayerManager = ZP.PlayerManager
local WeaponManager = ZP.WeaponManager
local Commands = ZP.Commands
local ConvarManager = ZP.ConvarManager
local InfectionManager = ZP.InfectionManager
local CurTime = CurTime
local IsValid = IsValid
local cvars_Bool = cvars.Bool
local cvars_Number = cvars.Number
local math_random = math.random

ConvarManager:CreateConVar("zp_friendly_fire", 0, 8, "cvar used to enable friendly fire")
ConvarManager:CreateConVar("zp_infection_bomb_radius", 40000, 8, "cvar used to calculate infection bomb radius")
ConvarManager:CreateConVar("zp_falldamage", 0, 8, "cvar used to set fall damage for players (0 - None, 1 - Only zombies, 2 - Only Humans, 3 - Everyone)")
ConvarManager:CreateConVar("zp_nemesis_damage", 10, 8, "cvar used to set how stronger nemesis will be.")
ConvarManager:CreateConVar("zp_survivor_damage", 2.0, 8, "cvar used to set how stronger survivor will be.")
ConvarManager:CreateConVar("zp_battery_flashlight_should_drain", 0, "cvar used to set if flashlight should drain battery")
ConvarManager:CreateConVar("zp_battery_flashlight_drain", 1, 8, "cvar used to set flashlight battery drain")
ConvarManager:CreateConVar("zp_battery_nightvision_should_drain", 0, "cvar used to set if nightvision should drain battery")
ConvarManager:CreateConVar("zp_battery_nightvision_drain", 1, 8, "cvar used to set nightvision battery drain")
ConvarManager:CreateConVar("zp_battery_voice_should_drain", 0, "cvar used to set if voice should drain battery")
ConvarManager:CreateConVar("zp_battery_voice_drain", 0.5, 8, "cvar used to set voice battery drain")
ConvarManager:CreateConVar("zp_battery_charge", 0.5, 8, "cvar used to set battery recharge")
ConvarManager:CreateConVar("zp_water_drain", 0, 8, "cvar used to set if water will drain player's breath.")
ConvarManager:CreateConVar("zp_run_drain", 0, 8, "cvar used to set if run will drain player's breath.")
ConvarManager:CreateConVar("zp_breath_drain", 1, 8, "cvar used to set breath drain")
ConvarManager:CreateConVar("zp_breath_damage", 1, 8, "cvar used to set breath damage")
ConvarManager:CreateConVar("zp_breath_recover", 0.5, 8, "cvar used to set breath recover")
ConvarManager:CreateConVar("zp_last_human_reward_mode", 0, 8, "cvar used to set last human reward")
ConvarManager:CreateConVar("zp_last_human_reward_health", 25, 8, "cvar used to set last human health reward")
ConvarManager:CreateConVar("zp_last_zombie_reward_mode", 1, 8, "cvar used to set last zombie reward")
ConvarManager:CreateConVar("zp_last_zombie_reward_health", 250, 8, "cvar used to set last zombie health reward")
ConvarManager:CreateConVar("zp_health_should_regen", 1, 8, "cvar used to set if zombies will regen health.")
ConvarManager:CreateConVar("zp_health_regen_time_delay", 20, 8, "cvar used to set the delay time after last damage to regen zombie's health.")
ConvarManager:CreateConVar("zp_health_regen", 1, 8, "cvar used to set which % of maximum health zombies will regen.")
ConvarManager:CreateConVar("zp_zombie_should_run", 1, 8, "cvar used to enable zombies to run")

ConvarManager:CreateConVar("zp_max_ammopacks", 100, 8, "cvar used to set the maximum amount of ammo packs a player can have")



local MoveKeys = {IN_ATTACK,
	IN_ATTACK2,
	IN_BACK,
	IN_DUCK,
	IN_FORWARD,
	IN_JUMP,
	IN_MOVELEFT,
	IN_MOVERIGHT,
	IN_RELOAD,
	IN_SPEED,
	IN_USE,
	IN_WALK,
	IN_ZOOM,
	IN_WEAPON1,
	IN_WEAPON2
}

hook.Add("ZPDamageAttackerIsPlayer", "HandlePlayerDamage", function(Attacker, Target, DmgInfo)
	local Multiplier = WeaponManager:GetWeaponMultiplier(DmgInfo:GetInflictor():GetClass())
	if not Multiplier and Attacker:Alive() and IsValid(Attacker:GetActiveWeapon()) then
		Multiplier = WeaponManager:GetWeaponMultiplier(Attacker:GetActiveWeapon():GetClass())
	end
	DmgInfo:ScaleDamage(Multiplier and Multiplier or 1)
	DmgInfo:ScaleDamage(Attacker:GetDamageAmplifier())

	--this is for stunstick
	if Attacker:Alive() and IsValid(Attacker:GetActiveWeapon()) and Target:IsPlayer() and not Target:Crouching() then
		local activeWeapon = Attacker:GetActiveWeapon()
		local inflictor = DmgInfo:GetInflictor()

		if inflictor == activeWeapon then
			local weaponClass = activeWeapon:GetClass()
			local knockbackMult = WeaponManager:GetWeaponKnockbackMultiplier(weaponClass)

			if knockbackMult > 1 then
				local pushDir = (Target:GetPos() - Attacker:GetPos())
				pushDir.z = 0
				pushDir = pushDir:GetNormalized()

				local pushForce = DmgInfo:GetDamage() * knockbackMult * 5

				local finalVelocity = pushDir * pushForce
				finalVelocity.z = 300

				Target:SetVelocity(finalVelocity)
			end
		end
	end

	if Target:IsPlayer() then
		if Attacker:IsZombie() then
			hook.Call("ZPZombieInflictedDamageOnPlayer", GAMEMODE, Attacker, Target, DmgInfo)
		else
			hook.Call("ZPHumanInflictedDamageOnPlayer", GAMEMODE, Attacker, Target, DmgInfo)
		end
	else
		DmgInfo:ScaleDamage(cvars_Number("zp_map_prop_damage_multiplier", 1))
	end
end)

hook.Add("ZPZombieTakeDamage", "HandleZombieDamage", function(Target, DmgInfo)
	if DmgInfo:IsDamageType(DMG_FALL) then
		if DmgInfo:GetDamage() > 0 then
			Target:ZPEmitSound(FallDamageSounds[math_random(#FallDamageSounds)], 1)
		end
	elseif DmgInfo:IsDamageType(DMG_BURN) then
		Target:ZPEmitSound(BurnDamageSounds[math_random(#BurnDamageSounds)], 1)
	else
		local DamageSounds = Target:IsNemesis() and NemesisDamageSounds or GenericDamageSounds
		Target:ZPEmitSound(DamageSounds[math_random(#DamageSounds)], 1)
	end

end)

hook.Add("ZPZombieInflictedDamageOnPlayer", "HandleZombieCausingDamage", function(Attacker, Target, DmgInfo)
	if RoundManager:IsRealisticMod() or RoundManager:GetRoundState() == ROUND_PLAYING then
		local Damage = Target:TakeArmorDamage(DmgInfo:GetDamage())
		local Inflictor = DmgInfo:GetInflictor()
		if Inflictor:GetClass() == "npc_grenade_frag" then DmgInfo:SetDamage(0) end
		if Damage > 0 and (Target:Team() == TEAM_HUMANS or (cvars_Bool("zp_friendly_fire", false) and Target:Team() == TEAM_ZOMBIES)) then
			DmgInfo:SetDamage(Damage)
		else
			DmgInfo:SetDamage(0)
		end
		if not RoundManager:IsSpecialRound() and not RoundManager:LastHuman() then
			if Target:Team() ~= TEAM_ZOMBIES then
				if Inflictor:GetClass() == "npc_grenade_frag" then return end
				if Damage > 0 then
					InfectionManager:Infect(Target, Attacker)
					DmgInfo:SetDamage(0)
				end

				return
			end
		end
	else
		DmgInfo:SetDamage(0)
	end
end)
hook.Add("ZPHumanInflictedDamageOnPlayer", "HandleHumanCausingDamage", function(Attacker, Target, DmgInfo)
	if Target:IsZombie() then
		Attacker:AddTotalDamage(DmgInfo:GetDamage())
		hook.Call("ZPHumanDamage", GAMEMODE, Target, Attacker, DmgInfo)
	end
end)

hook.Add("PostEntityTakeDamage", "PlayerFlinch", function(ent, dmginfo, wasTaken)
	if not wasTaken then return end
	if IsValid(ent) and ent:IsPlayer() and ent:Alive() then
		net.Start("PlayerFlinchNet")
			net.WriteBool(true)
			net.WriteEntity(ent)
		net.Broadcast()
	end
end)

local phasedPlayers = {}

local function SetPhased(ply, state)
    if not IsValid(ply) then return end

    if state then
        ply:SetCollisionGroup(COLLISION_GROUP_WORLD)
		ply:SetRenderMode(RENDERMODE_TRANSALPHA)
        --ply:SetColor(Color(255, 255, 255, 254))
		ply:SetRenderFX(15)
    else
        ply:SetCollisionGroup(COLLISION_GROUP_PLAYER)
		ply:SetColor(Color(255, 255, 255, 255))
        ply:SetRenderMode(RENDERMODE_NORMAL)
		ply:SetRenderFX(0)
    end

end

local function ApplyPhaseEffect(victim)
    if not IsValid(victim) then return end

    local steamID = victim:SteamID64()
    local timerName = "FF_Phase_" .. steamID

    if not phasedPlayers[victim] then
        phasedPlayers[victim] = true
        SetPhased(victim, true)
    end

    timer.Create(timerName, 5, 1, function()
        if IsValid(victim) then
            SetPhased(victim, false)
        end
        phasedPlayers[victim] = nil
    end)
end

--[[ hook.Add("PostCleanupMap", "FF_PhaseResetAll", function()
    for victim in pairs(phasedPlayers) do
        if IsValid(victim) then
            timer.Remove("FF_Phase_" .. victim:SteamID64())
            SetPhased(victim, false)
        end
    end
    phasedPlayers = {}
end) ]]


local HUMAN_PROJECTILES = {
	["npc_grenade_frag"]   = true,
	["rpg_missile"]        = true,
	["m9k_gdcwa_rpg_heat"] = true,
	["grenade_ar2"]        = true,
	["crossbow_bolt"]      = true,
}

function GM:EntityTakeDamage(Target, DmgInfo)
	local preventdamage

	local Attacker = DmgInfo:GetAttacker()
	local Inflictor = DmgInfo:GetInflictor()

	if Target:IsPlayer() and Target:IsHuman() and IsValid(Inflictor) and HUMAN_PROJECTILES[Inflictor:GetClass()] then
		if (IsValid(Attacker) and Attacker:IsPlayer() and Attacker:IsZombie()) or Inflictor.ZP_FiredByZombie then
			DmgInfo:SetDamage(0)
			return true
		end
	end

--[[ 	if Target:IsPlayer() and Attacker:IsPlayer() and Attacker:Team() == Target:Team() and Attacker ~= Target then
		if Attacker:GetPos():Distance(Target:GetPos()) < 64 then
			ApplyPhaseEffect(Target)
		end
	end ]]

	if Attacker:IsPlayer() then
		if not RoundManager:IsRealisticMod() then
			if Target:IsPlayer() and RoundManager:GetRoundState() ~= ROUND_PLAYING then
				return true
			end
		end
		hook.Call("ZPDamageAttackerIsPlayer", GAMEMODE, Attacker, Target, DmgInfo)
	end

	if Target:IsPlayer() and Attacker:IsPlayer() then

		if Attacker:Team() == Target:Team() then preventdamage = true end

		if Target:IsZombie() then
			if DmgInfo:GetDamage() > 0 then
				hook.Call("ZPZombieTakeDamage", GAMEMODE, Target, DmgInfo)
			end
		elseif Target:IsHuman() then
			local targetspeed = Target:GetVelocity()
			targetspeed.z = 0
			Target:SetVelocity(-targetspeed)
		end

		Target:TakeLastDamage()

	end

	return preventdamage
end

hook.Add("OnEntityCreated", "ZP_TrackHumanProjectiles", function(ent)
	timer.Simple(0, function()
		if not IsValid(ent) or not HUMAN_PROJECTILES[ent:GetClass()] then return end

		local owner = ent:GetOwner()
		if not IsValid(owner) and ent.GetThrower then
			owner = ent:GetThrower()
		end

		if IsValid(owner) and owner:IsPlayer() and owner:IsZombie() then
			ent.ZP_FiredByZombie = true
		end
	end)
end)

hook.Add("OnEntityCreated", "SatchelNoHitFix", function(ent)
    timer.Simple(0, function()
        if IsValid(ent) and (ent:GetClass() == "npc_satchel" or ent:GetClass() == "npc_tripmine") then
            ent:SetHealth(999999)
        end
    end)
end)

function GM:GetFallDamage(ply, speed)
	return (ply:ShouldTakeFallDamage() and math.max(0, math.ceil(0.2418*speed - 141.75)) or 0) -- https://wiki.garrysmod.com/page/GM/GetFallDamage
end
function GM:PlayerShouldTakeDamage(ply, Attacker)

	if cvars_Bool("zp_realistic_mode", false) then
		return true
	end
	if RoundManager:GetRoundState() ~= ROUND_PLAYING then
		return false
	end
	if Attacker:IsPlayer() then
		if cvars_Bool("zp_friendly_fire", false) then
			return true
		end

		return Attacker:Team() ~= ply:Team()
	end

	return true
end

function GM:AllowPlayerPickup(ply, item)
	return false
end
function GM:ShowSpare1(ply)
end
function GM:ShowSpare2(ply)
end
function GM:PlayerDeathSound()
	return true
end
function GM:PlayerCanHearPlayersVoice(Listener, Talker)
	if RoundManager:GetRoundState() ~= ROUND_PLAYING then
		return true
	end
	if RoundManager:IsRealisticMod() then
		return Listener:Team() == Talker:Team() and Listener:Alive() == Talker:Alive()
	end
	if not Listener:Alive() then
		return true
	end
	if not cvars_Bool("zp_voice_all", true) then
		if not cvars_Bool("zp_can_hear_death", true) then
			return Listener:Alive() == Talker:Alive() and Listener:Team() == Talker:Team()
		end
		return Listener:Team() == Talker:Team()
	end
	if not cvars_Bool("zp_can_hear_death", true) then
		return Listener:Alive() == Talker:Alive()
	end
	return true
end
function GM:PlayerCanSeePlayersChat(txt, teamtalk, Listener, Talker)
	if RoundManager:GetRoundState() ~= ROUND_PLAYING then
		return true
	end
	if RoundManager:IsRealisticMod() then
		return Listener:Team() == Talker:Team() and Listener:Alive() == Talker:Alive()
	end
	if not Listener:Alive() then
		if teamtalk then
			return Listener:Team() == Talker:Team()
		end
		return true
	end
	if teamtalk or not cvars_Bool("zp_chat_all", true)  then
		if not cvars_Bool("zp_can_see_death", true) then
			return Listener:Team() == Talker:Team() and Listener:Alive() == Talker:Alive()
		end
		return Listener:Team() == Talker:Team()
	end
	if not cvars_Bool("zp_can_see_death", true) then
		return Listener:Alive() == Talker:Alive()
	end
	return true
end

function GM:PlayerInitialSpawn(ply)
	if ply:IsBot() then
		timer.Create("bot", 1, 1, function()
			local PlayersToPlay = RoundManager:GetPlayersToPlay()
			for k, Bot in player.Iterator() do
				if not Bot:IsBot() then continue end
				if not table.HasValue(PlayersToPlay, Bot) then
					RoundManager:AddPlayerToPlay(Bot)
				end
			end
		end)
	end

--[[ 	ply:KillSilent()
	ply:Spectate(OBS_MODE_ROAMING)
	RoundManager:RemovePlayerToPlay(ply) ]]

end

function GM:PlayerUse(ply, ent)
    if not ply:Alive() then return false end
	if ply.NextPickUp and ply.NextPickUp > CurTime() then return false end

    if not IsValid(ent) then return false end

	if ply:Team() == TEAM_HUMANS and not ply:IsSurvivor() then
		local wep = ent:GetClass()
		local WepType = WeaponManager:GetTypeOfWeapon(wep)
		if string.StartWith(wep, "weapon_") then

			if WepType == 1 then
				local primary = ply:GetInventoryPrimaryWeapon()
				if IsValid(primary) then
					ply:DropNamedWeapon(primary:GetClass())
				end

			elseif WepType == 2 then
				local secondary = ply:GetInventorySecondaryWeapon()
				if IsValid(secondary) then
					ply:DropNamedWeapon(secondary:GetClass())
				end
			elseif WepType == 3 then
				local melee = ply:GetInventoryMeleeWeapon()
				if IsValid(melee) then
					ply:DropNamedWeapon(melee:GetClass())
				end
			end

			local WeaponFromTable = WeaponManager:FindWeaponByWeaponId(wep, WepType)

			if not istable(WeaponFromTable) or WeaponFromTable == nil then 
				ply:Give(wep)
				ply:SelectWeapon(wep)
				return 
			end

			ply:GiveWeapon(WeaponFromTable)
			ply:SelectWeapon(wep)
			
			local given_wep = ply:GetWeapon(wep)
			if IsValid(given_wep) then
				given_wep:SetClip1(0)
			end

			ent:Remove()

			ply.NextPickUp = CurTime() + 1

		end
	end
end

function GM:PlayerSpawn(ply)

	if not ply.isFirstSpawn then
		ply:KillSilent()
		ply:Spectate( OBS_MODE_ROAMING )
		RoundManager:RemovePlayerToPlay(ply)
		ply.isFirstSpawn = true

		local camera = ents.FindByClass("point_camera")[1]
		if IsValid(camera) then
			ply:SetPos(camera:GetPos())
			local angles = camera:GetAngles()
			ply:SetEyeAngles(Angle(angles.pitch, angles.yaw, 0))
		end
	end

	if ply:Team() == TEAM_SPECTATOR then
 		ply:KillSilent()
		ply:Spectate(OBS_MODE_ROAMING)
	else
		ply:UnSpectate()

		hook.Call("PlayerSetModel", GAMEMODE, ply)
		hook.Call("PlayerLoadout", GAMEMODE, ply)

		if RoundManager:GetRoundState() == ROUND_STARTING_NEW_ROUND then
			RoundManager:FreezePlayer(ply)
			timer.Simple(0, function()
				if IsValid(ply) and RoundManager:GetRoundState() == ROUND_STARTING_NEW_ROUND then
					RoundManager:FreezePlayer(ply)
				end
			end)
		end
	end

	net.Start("SendAmmoPacks")
		net.WriteString(PlayerManager:GetPlayerID(ply))
		net.WriteInt(ply:GetAmmoPacks() or 0, 32)
	net.Send(ply)
end

function GM:PlayerDeathThink(ply)
	if ZP.PlayerCanSpawn(ply) then
		ply:Spawn()
		return true
	end
	if CurTime() - ply.DeathTime > 3 then
		ZP.CalculateSpectator(ply)
	end
	return false
end

function GM:PlayerAmmoChanged(ply, ammo, old, new)
    if not cvars_Bool("zp_infiniteammo", 1) then return end
    if new >= old then return end
    local wep = ply:GetActiveWeapon()
    if not IsValid(wep) then return end
    if wep:GetClass() == "weapon_rpg" or wep:GetClass() == "weapon_slam" or wep:GetClass() == "weapon_frag" then return end

    ply:GiveAmmo(old - new, ammo, true)
end

function ZP.CalculateSpectator(ply)
	local PlayersToObserve
	local SpectateTeamOnly = false
	local SpectateBots = true

	if ply:Team() ~= TEAM_SPECTATOR and (RoundManager:IsRealisticMod() or SpectateTeamOnly) then
		if ply:IsZombie() then
			PlayersToObserve = RoundManager:GetAliveZombies()
		else
			PlayersToObserve = RoundManager:GetAliveHumans()
		end
	else
		PlayersToObserve = RoundManager:GetPlayersToPlay(true)
	end

	if not SpectateBots then
		local Filtered = {}
		for i = 1, #PlayersToObserve do
			local v = PlayersToObserve[i]
			if IsValid(v) and not v:IsBot() then
				Filtered[#Filtered + 1] = v
			end
		end
		PlayersToObserve = Filtered
	end

	if #PlayersToObserve > 0 then
		local Observed = ply:GetObserverTarget()
		if ZP.ShouldResetSpectate(ply, SpectateTeamOnly) then
			ply:MoveSpectateID(0, PlayersToObserve)
		elseif ply:KeyPressed(IN_JUMP) then
			ply:Spectate(((ply:GetObserverMode() + 1) % 3) + 4)
		elseif ply:GetObserverMode() ~= OBS_MODE_NONE and ply:KeyPressed(IN_ATTACK) then
			ply:MoveSpectateID(1, PlayersToObserve)
		elseif ply:GetObserverMode() ~= OBS_MODE_NONE and ply:KeyPressed(IN_ATTACK2) then
			ply:MoveSpectateID(-1, PlayersToObserve)
		elseif ply:GetObserverMode() == OBS_MODE_NONE and ply:KeyPressed(IN_ATTACK) then
			ply:Spectate(OBS_MODE_ROAMING)
			ply:MoveSpectateID(1, PlayersToObserve)
		elseif ply:GetObserverMode() == OBS_MODE_NONE and ply:KeyPressed(IN_ATTACK2) then
			ply:Spectate(OBS_MODE_ROAMING)
			ply:MoveSpectateID(-1, PlayersToObserve)
		end
	elseif ply:GetObserverMode() ~= OBS_MODE_ROAMING then
		ply:Spectate(OBS_MODE_ROAMING)
	end

	PlayersToObserve = nil
end
function ZP.ShouldResetSpectate(ply, SpectateTeamOnly)
	if ply:GetObserverMode() ~= OBS_MODE_ROAMING then
		local Observed = ply:GetObserverTarget()
		if not IsValid(Observed) or not Observed:IsPlayer() or not Observed:Alive() then
			return true
		end

		if ply:Team() ~= TEAM_SPECTATOR and SpectateTeamOnly then
			return Observed:Team() ~= ply:Team()
		end
	end
	return false
end
function ZP.ToggleNightvision(ply)
	if ply:GetBattery() > 0 then
		ply:SetNightvision(not ply:NightvisionIsOn())
	end
end

hook.Add("EntityTakeDamage", "ZPFireDamageAttackerFix", function(ent, dmginfo)
    if ent:IsPlayer() then
        local attacker = dmginfo:GetAttacker()
        if IsValid(attacker) and attacker:GetClass() == "entityflame" then
            local realKiller = ent.WhoLastIgnited
            if IsValid(realKiller) then
                dmginfo:SetAttacker(realKiller)
            end
        end
    end
end)

hook.Add("PlayerDeath", "ZPPlayerDeath", function(ply, wep, killer)
	ply.DeathTime = CurTime()
	ply:SetPrimaryWeaponGiven(false)
	ply:SetSecondaryWeaponGiven(false)
	ply:SetLight(nil)
	ply:Extinguish()
	if ply:NightvisionIsOn() then
		ply:SetNightvision(false)
	end
	ZP.DropDeathWeapon(ply)

	if ply:IsZombie() then
		ply:EmitSound(ZombieDeathSounds[math_random(#ZombieDeathSounds)])
		if ply ~= killer and killer:IsPlayer() then
			killer:GiveAmmoPacks(cvars_Number("zp_ap_kill_zombie", 5))
			killer:AddPoints(cvars_Number("zp_point_points_per_zombie_kill", 100))

			ply:Spectate(OBS_MODE_CHASE)
			ply:SpectateEntity(killer)
		end
	else
		if ply ~= killer and killer:IsPlayer() then
			killer:GiveAmmoPacks(cvars_Number("zp_ap_kill_zombie", 5))
			killer:AddPoints(cvars_Number("zp_point_points_per_human_kill", 30))

			ply:Spectate(OBS_MODE_CHASE)
			ply:SpectateEntity(killer)
		end
	end

	if(ply == killer) then
		ply:RemovePoints(cvars_Number("zp_point_negative_points_per_suicide", 100))
	end

	if RoundManager:GetRoundState() == ROUND_PLAYING then
		local curtimer = RoundManager:GetTime()
		if curtimer > 60 and RoundManager:GetRoundType() ~= "RoundNemesisName" then
			local newtimer = math.max(60, curtimer - 20)
			RoundManager:SetTimer(newtimer, function() RoundManager:EndRound(HUMANWIN_TIMEOUT) end) -- for Death
			net.Start("ZPTimerEvent")
			net.WriteUInt(3, 2)
			net.Broadcast()
		end
	end


	hook.Call("ZPResetAbilityEvent" .. ply:SteamID64(), GAMEMODE)
end)

--[[ hook.Add("PostPlayerDeath", "ZPDeathEvents", function(ply)
	if ply:IsZombie() then
		if RoundManager:LastZombie() then
			hook.Call("ZPLastZombieEvent")
		end
	else
		if RoundManager:LastHuman() then
			hook.Call("ZPLastHumanEvent")
		end
	end
end) ]]

function ZP.PlayerCanSpawn(ply)
	if table.HasValue(RoundManager:GetPlayersToPlay(), ply) then
		if RoundManager:GetRoundState() == ROUND_PLAYING then
			if RoundManager:IsRespawn() then
				local RespawnFunction = RoundManager:GetCurrentRoundPlaying().RespawnFunction

				if RespawnFunction then
					return RespawnFunction(ply)
				end
				return true
			end
		end
		return RoundManager:GetRoundState() == ROUND_STARTING_NEW_ROUND or RoundManager:GetRoundState() == ROUND_WAITING_PLAYERS or RoundManager:GetRoundState() == ROUND_CHOOSING_ZOMBIES
	end
	return false
end
function GM:PlayerLoadout(ply)
	if ply:Team() == TEAM_ZOMBIES then
		ply:Infect(true)
		if ply:IsNemesis() then
			ply:MakeNemesis()
		end
	else
		ply:MakeHuman()
		if ply:IsSurvivor() then
			ply:MakeSurvivor()
		end
	end
end
function GM:PlayerSetModel(ply)
	local ModelToSet
	local Clr
	if ply:IsZombie() then
		if cvars_Bool("zp_admin_zombie_model", false) then
			ModelToSet = AdminZombiePlayerModel
		else
			ModelToSet = ply:GetZombieClass().PModel
			clr = Vector(1,1,1)
		end
	else
		if cvars_Bool("zp_admin_human_model", false) then
			ModelToSet = AdminHumanPlayerModel
		else
			ModelToSet = ply.ChosenPM or ply:GetHumanClass().PModel
			clr = ply.PMColor or Vector(0,0,0)
		end
	end
	ply:SetModel(ModelToSet)
	ply:SetPlayerColor(clr)
	ply:SetupHands()
	for _, v in player.Iterator() do
		if v:GetObserverTarget() == ply then
			v:SetupHands(ply)
		end
	end
end
function GM:PlayerCanPickupWeapon(Ply, Weapon)
	local WeaponClass = Weapon:GetClass()

	if(Ply:IsZombie()) then
		return Ply:ZombieCanUseWeapon(WeaponClass)
	end

	return WeaponManager:PlayerCanPickupWeapon(Ply, WeaponClass)
end

function GM:WeaponEquip(wep, ply)
	WeaponManager:ApplyAmmoLogic(ply, wep)
end

function GM:CanPlayerSuicide(Ply)
	return IsValid(Ply) and Ply:Alive()
end

local DROP_DELAY = 0.5
local DroppedWeapons = {}

local function WeaponHasWorldModel(weapon)
	if not IsValid(weapon) then return false end
	local worldModel = weapon.GetWeaponWorldModel and weapon:GetWeaponWorldModel() or weapon:GetModel()
	if worldModel == nil or worldModel == "" then
		worldModel = weapon:GetModel()
	end
	return worldModel ~= nil and worldModel ~= ""
end

local function CanDropWeaponEntity(weapon)
	return WeaponHasWorldModel(weapon) and not weapon.NotAllowDrop
end

function ZP.DropActiveWeapon(ply)
	if not IsValid(ply) or not ply:Alive() then return end

	local weapon = ply:GetActiveWeapon()
	if CanDropWeaponEntity(weapon) then
		ply:DropWeapon(weapon)
	end
end

local function RememberHeldWeapon(ply, weapon)
	if IsValid(ply) and IsValid(weapon) then
		ply.ZPLastWeaponClass = weapon:GetClass()
	end
end

hook.Add("PlayerSwitchWeapon", "ZPRememberHeldWeapon", function(ply, oldWeapon, newWeapon)
	RememberHeldWeapon(ply, newWeapon)
end)

function ZP.DropDeathWeapon(ply)
	if not IsValid(ply) then return end

	local dropClass = ply.ZPLastWeaponClass
	local active = ply:GetActiveWeapon()
	if IsValid(active) then
		dropClass = active:GetClass()
	end

	local toDrop
	local weapons = ply:GetWeapons()
	for i = 1, #weapons do
		local weapon = weapons[i]
		if IsValid(weapon) and weapon:GetClass() == dropClass and CanDropWeaponEntity(weapon) then
			toDrop = weapon
			break
		end
	end

	if IsValid(toDrop) then
		ply:DropWeapon(toDrop)
	end

	local extras = {}
	local leftover = ply:GetWeapons()
	for i = 1, #leftover do
		local weapon = leftover[i]
		if IsValid(weapon) then
			extras[#extras + 1] = weapon
			weapon:Remove()
		end
	end

	timer.Simple(0, function()
		for i = 1, #extras do
			local weapon = extras[i]
			if IsValid(weapon) then
				weapon:Remove()
			end
		end
	end)
end

concommand.Add("+drop", function(ply)
	ZP.DropActiveWeapon(ply)
end)
concommand.Add("drop", function(ply)
	ZP.DropActiveWeapon(ply)
end)

hook.Add("PlayerDroppedWeapon", "ZPDroppedWeapon", function(ply, weapon)
	if IsValid(weapon) then
		DroppedWeapons[weapon] = {
			owner = ply,
			readyTime = CurTime() + DROP_DELAY
		}
	end
end)

hook.Add("PlayerCanPickupWeapon", "ZPDroppedWeaponPickup", function(ply, weapon)
	if not IsValid(ply) or not IsValid(weapon) then return end

	local dropped = DroppedWeapons[weapon]
	if dropped and dropped.owner == ply and CurTime() < dropped.readyTime then
		return false
	end
end)

hook.Add("WeaponEquip", "ZPDroppedWeaponEquipped", function(weapon)
	if IsValid(weapon) then
		DroppedWeapons[weapon] = nil
	end
end)

hook.Add("EntityRemoved", "ZPDroppedWeaponRemoved", function(ent)
	DroppedWeapons[ent] = nil
end)

function ZP.FlashlightShouldDrain()
	return cvars_Bool("zp_battery_flashlight_should_drain", false) or RoundManager:IsRealisticMod()
end
function ZP.NightvisionShouldDrain()
	return cvars_Bool("zp_battery_nightvision_should_drain", false) or RoundManager:IsRealisticMod()
end
function ZP.VoiceShouldDrain()
	return cvars_Bool("zp_battery_voice_should_drain", false) or RoundManager:IsRealisticMod()
end
function ZP.WaterShouldDrain()
	return (RoundManager:IsRealisticMod() or cvars_Bool("zp_water_should_drain", 0))
end
function ZP.RunShouldDrain(ply)
	return ply:GetWalkSpeed() ~= ply:GetRunSpeed() and (RoundManager:IsRealisticMod() or cvars_Bool("zp_run_should_drain", 0))
end
timer.Create("TickManager", 0.1, 0, function()
	hook.Call("TickManager")
end)
timer.Create("HalfSecondTickManager", 0.5, 0, function()
	hook.Call("HalfSecondTickManager")
end)
timer.Create("SecondTickManager", 1, 0, function()
	hook.Call("SecondTickManager")
end)
net.Receive("RequestSpectator", function(len, ply)
	if ply:Team() ~= TEAM_SPECTATOR then
		RoundManager:RemovePlayerToPlay(ply)
		if RoundManager:GetRoundState() == ROUND_PLAYING then
			if ply:Alive() then
				ply:Kill()
			end
		else
			ply:KillSilent()
		end
		ply:Spectate(OBS_MODE_ROAMING)
	else
		RoundManager:AddPlayerToPlay(ply)
		if ZP.PlayerCanSpawn(ply) then
			ply:Spawn()
		end
	end
end)
net.Receive("RequestNightvision", function(len, ply)
	ZP.ToggleNightvision(ply)
end)
Commands:AddCommand("zp", "Open Zombie Plague's menu.", function(ply, args)
	net.Start("OpenZPMenu")
	net.Send(ply)
end)
hook.Add("SecondTickManager", "ZPHealthRegenerator", function()
	if cvars_Bool("zp_health_should_regen", true) then
		local AliveZombies = RoundManager:GetAliveZombies()
		for i = 1, #AliveZombies do
			local ply = AliveZombies[i]
			if CurTime() - ply:GetLastDamage() > cvars_Number("zp_health_regen_time_delay", 20) and ply:Health() < ply:GetMaxHealth() then
				local TotalHealth = ply:Health() + (ply:GetMaxHealth() * cvars_Number("zp_health_regen", 10) / 100)
				ply:SetHealth((TotalHealth > ply:GetMaxHealth() and ply:GetMaxHealth() or TotalHealth))
			end
		end
	end
end)
hook.Add("SecondTickManager", "ZPAFKManager", function()
	local AliveZombies = RoundManager:GetAliveZombies()
	for i = 1, #AliveZombies do
		local ply = AliveZombies[i]
		if CurTime() - ply:GetLastMove() > math_random(15, 30) then
			ply:ZPEmitSound(ZombieIdle[math_random(#ZombieIdle)], 2, true)
			ply:SetLastMove(CurTime())
		end
	end
end)
hook.Add("HalfSecondTickManager", "ZPBreathManager", function()
	local TotalDrain
	local BreathPlayers = RoundManager:GetPlayersToPlay()
	for i = 1, #BreathPlayers do
		local ply = BreathPlayers[i]
		if ply:Alive() then
			TotalDrain = 0
			if ZP.WaterShouldDrain() and ply:WaterLevel() > 2 then
				TotalDrain = TotalDrain + cvars_Number("zp_water_drain", 1)
			end
			if ply:IsHuman() then
				if ZP.RunShouldDrain(ply) and ply:KeyDown(IN_SPEED) and (ply:KeyDown(IN_FORWARD) or ply:KeyDown(IN_BACK) or ply:KeyDown(IN_MOVELEFT) or ply:KeyDown(IN_MOVERIGHT)) then
					TotalDrain = TotalDrain + cvars_Number("zp_run_drain", 1)
				end
			end

			if TotalDrain > 0 then
				if ply:GetBreath() > 0 then
					ply:TakeBreath(TotalDrain)
				else
					hook.Call("ZPSuffocate", GAMEMODE, ply)
				end
			elseif ply:GetBreath() < ply:GetMaxBreath() then
				ply:AddBreath(cvars_Number("zp_breath_recover", 1))
			end
		end
	end
end)
hook.Add("ZPSuffocate", "ZPBreathDamage", function(ply)
	local DmgInfo = DamageInfo()
	DmgInfo:SetDamage(cvars_Number("zp_breath_damage", 5))
	DmgInfo:SetDamageType(DMG_DROWNRECOVER)
	ply:TakeDamageInfo(DmgInfo)

	ply:ScreenFade(SCREENFADE.IN, Color(255, 255, 255, 20), 0.3, 0)
	if ply:WaterLevel() > 2 then
		local DrownSounds = ply:IsHuman() and HumanDrownSounds or ZombieDrownSounds
		ply:ZPEmitSound(DrownSounds[math_random(#DrownSounds)], 1.0)
	else
		local SuffocateSounds = ply:IsHuman() and HumanSuffocateSound or ZombieSuffocateSound
		ply:ZPEmitSound(SuffocateSounds[math_random(#SuffocateSounds)], 1.0)
	end
end)
hook.Add("TickManager", "GravityManager", function()
	local GravityPlayers = RoundManager:GetPlayersToPlay()
	for i = 1, #GravityPlayers do
		local ply = GravityPlayers[i]
		if ply:GetGravity() ~= ply:GetAuxGravity() then
			ply:SetGravity(ply:GetAuxGravity())
		end
	end
end)
hook.Add("ZPCureEvent", "GetCuredEffect", function(ply)
	-- ScreenFade is handled in PLAYER:Cure()
end)
hook.Add("TickManager", "DrainManager", function()
	local TotalDrain
	local AliveHumans = RoundManager:GetAliveHumans()
	for i = 1, #AliveHumans do
		local ply = AliveHumans[i]
		TotalDrain = 0
		if ZP.FlashlightShouldDrain() and ply:FlashlightIsOn() then
			TotalDrain = TotalDrain + cvars_Number("zp_battery_flashlight_drain", 1)
		end
		if ZP.NightvisionShouldDrain() and ply:NightvisionIsOn() then
			TotalDrain = TotalDrain + cvars_Number("zp_battery_nightvision_drain", 2)
		end
		if ZP.VoiceShouldDrain() and ply:IsTalking() then
			TotalDrain = TotalDrain + cvars_Number("zp_battery_voice_drain", 0.5)
		end

		if TotalDrain > 0 then
			if ply:GetBattery() > 0 then
				ply:DrainBattery(TotalDrain)
			end
		elseif ply:GetBattery() < ply:GetMaxBatteryCharge() then
			ply:ChargeBattery(cvars_Number("zp_battery_charge", 0.5))
		end
	end
end)
--[[ hook.Add("SetupMove", "IdleManager", function(ply, mvd)
	if ply:Alive() then
		for k = 1, #MoveKeys do
			local key = MoveKeys[k]
			if mvd:KeyDown(key) then
				ply:SetLastMove(CurTime())
			end
		end
	end
end) ]]
hook.Add("PlayerBatteryOver", "ZPBatteryOver", function(ply)
	if ply:FlashlightIsOn() then
		ply:Flashlight(false)
	end
	if ply:NightvisionIsOn() then
		ply:SetNightvision(false)
	end
end)
--[[ hook.Add("ZPLastHumanEvent", "LastHumanHealth", function()
	local Mode = cvars.Number("zp_last_human_reward_mode", 0)
	local LastHuman = table.Random(RoundManager:GetAliveHumans())
	if Mode == 1 then
		LastHuman:SetHealth(LastHuman:Health() + (RoundManager:CountZombiesAlive() * cvars.Number("zp_last_human_reward_health", 10)))
	elseif Mode == 2 then
		LastHuman:SetHealth(LastHuman:Health() + cvars.Number("zp_last_human_reward_health", 10))
	end
end) ]]
--[[ hook.Add("ZPLastZombieEvent", "LastZombieHealth", function()
	local Mode = cvars.Number("zp_last_zombie_reward_mode", 0)
	local LastZombie = table.Random(RoundManager:GetAliveZombies())
	if Mode == 1 then
		LastZombie:SetHealth(LastZombie:Health() + (RoundManager:CountHumansAlive() * cvars.Number("zp_last_zombie_reward_health", 250)))
	elseif Mode == 2 then
		LastZombie:SetHealth(LastZombie:Health() + cvars.Number("zp_last_zombie_reward_health", 25))
	end
end) ]]

hook.Add("PlayerSwitchWeapon", "ZPWeaponPassiveAbilities", function(ply, oldWeapon, newWeapon)
	if RoundManager:GetRoundState() == ROUND_STARTING_NEW_ROUND then return end
    if not IsValid(ply) or not ply:Alive() or not IsValid(newWeapon) then return end
	if ply:Team() == TEAM_ZOMBIES then return end
	local ZPClass = ply:GetZPClass()
	local baseJumpPower = ZPClass.JumpPower or 200
	local baseSpeed = ZPClass.Speed or 215

	local weaponClass = newWeapon:GetClass()
	local jumpBonus = WeaponManager:GetWeaponJumpPowerBonus(weaponClass)
	local speedBonus = WeaponManager:GetWeaponSpeedBonus(weaponClass)

	ply:SetJumpPower(baseJumpPower + jumpBonus)
	ply:SetWalkSpeed(baseSpeed + speedBonus)

end)

hook.Add("OnDamagedByExplosion", "ZPGrenadeIgnite", function(ply, dmgInfo)
	if not IsValid(ply) or not ply:IsPlayer() or not ply:Alive() then return end

	local inflictor = dmgInfo:GetInflictor()

	if not IsValid(inflictor) or inflictor:GetClass() ~= "npc_grenade_frag" then return end

	local attacker = dmgInfo:GetAttacker()
	if ply:IsHuman() and ((IsValid(attacker) and attacker:IsPlayer() and attacker:IsZombie()) or inflictor.ZP_FiredByZombie) then
		return
	end

	local ZPClass = ply:GetZPClass()
	local ZPClassSpeed = (ZPClass and ZPClass.Speed) or 260

	ply:Ignite(8)
	ply:SetWalkSpeed(ZPClassSpeed * 0.5)
	ply.WhoLastIgnited = dmgInfo:GetAttacker()

	local timerName = "ZPfragslow" .. ply:SteamID64()

	timer.Create(timerName, 8, 1, function()
		if IsValid(ply) and ply:Alive() and not timer.Exists("ZPZombieMadness" .. ply:SteamID64()) then
			ply:SetWalkSpeed(ZPClassSpeed)
		end
	end)
end)




util.AddNetworkString("RequestSpectator")
util.AddNetworkString("RequestNightvision")
util.AddNetworkString("SetCamera")
util.AddNetworkString("PlayerFlinchNet")
