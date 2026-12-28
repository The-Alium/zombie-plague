
local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES
local ROUND_WAITING_PLAYERS = ZP.ROUND_WAITING_PLAYERS
local ROUND_PLAYING = ZP.ROUND_PLAYING
local RoundManager = ZP.RoundManager

function RoundManager:SetSpecialRound(SpecialRound)
	SetGlobalBool("SpecialRound", SpecialRound)
end
function RoundManager:SetRespawn(Respawn)
	SetGlobalBool("Respawn", Respawn)
end
function RoundManager:SetRound(Round)
	SetGlobalInt("Round", Round)
end
function RoundManager:SetAllowLateWeaponChoice(Allow)
	SetGlobalBool("AllowLateWeaponChoice", Allow)
end
function RoundManager:SetRoundState(RoundState)
	SetGlobalInt("RoundState", RoundState)
end
function RoundManager:SetRoundType(RoundType)
	SetGlobalString("RoundType", RoundType)
end
function RoundManager:IsSpecialRound()
	return GetGlobalBool("SpecialRound", false)
end
function RoundManager:IsRespawn()
	return GetGlobalBool("Respawn", false)
end
function RoundManager:IsAllowLateWeaponChoice()
	return GetGlobalBool("AllowLateWeaponChoice", false)
end
function RoundManager:GetRound()
	return GetGlobalInt("Round", 0)
end
function RoundManager:GetRoundState()
	return GetGlobalInt("RoundState", ROUND_WAITING_PLAYERS)
end
function RoundManager:GetRoundType()
	return GetGlobalString("RoundType", "")
end
function RoundManager:IsPlayingRound()
	return self:GetRoundState() == ROUND_PLAYING
end
function RoundManager:IsRealisticMod()
	return cvars.Bool("zp_realistic_mode", false)
end
function RoundManager:LastHuman()
	local i = 0
	for _, ply in player.Iterator() do
		if ply:Team() ~= TEAM_HUMANS then continue end
		if ply:Alive() then
			i = i + 1
			if i > 1 then
				return false
			end
		end
	end
	return i == 1
end
function RoundManager:LastZombie()
	local i = 0
	for _, ply in player.Iterator() do
		if ply:Team() ~= TEAM_ZOMBIES then continue end
		if ply:Alive() then
			i = i + 1
			if i > 1 then
				return false
			end
		end
	end
	return i == 1
end
function RoundManager:NoHumans()
	for i, ply in player.Iterator() do
		if ply:Team() ~= TEAM_HUMANS then continue end
		if ply:Alive() then
			return false
		end
	end
	return true
end
function RoundManager:NoZombies()
	for i, ply in player.Iterator() do
		if ply:Team() ~= TEAM_ZOMBIES then continue end
		if ply:Alive() then
			return false
		end
	end
	return true
end
function RoundManager:CountHumansAlive()
	local i = 0
	for _, ply in player.Iterator() do
		if ply:Team() ~= TEAM_HUMANS then continue end
		if ply:Alive() then
			i = i + 1
		end
	end
	return i
end
function RoundManager:CountZombiesAlive()
	local i = 0
	for _, ply in player.Iterator() do
		if ply:Team() ~= TEAM_ZOMBIES then continue end
		if ply:Alive() then
			i = i + 1
		end
	end
	return i
end
function RoundManager:GetAliveHumans()
	local AliveHumans = {}
	for i, ply in player.Iterator() do
		if ply:Team() ~= TEAM_HUMANS then continue end
		if ply:Alive() then
			AliveHumans[#AliveHumans + 1] = ply
		end
	end
	return AliveHumans
end
function RoundManager:GetAliveZombies()
	local AliveZombies = {}
	for i, ply in player.Iterator() do
		if ply:Team() ~= TEAM_ZOMBIES then continue end
		if ply:Alive() then
			AliveZombies[#AliveZombies + 1] = ply
		end
	end
	return AliveZombies
end
function RoundManager:GetAlivePlayers()
	local AlivePlayers = RoundManager:GetAliveHumans()

	local AliveZombies = RoundManager:GetAliveZombies()
	for K = 1, #AliveZombies do
		local Ply = AliveZombies[K]
		AlivePlayers[#AlivePlayers + 1] = Ply
	end

	return AlivePlayers
end
