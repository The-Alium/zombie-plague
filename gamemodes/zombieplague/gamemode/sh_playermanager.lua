
local ZP = ZombiePlague
local ROUND_STARTING_NEW_ROUND = ZP.ROUND_STARTING_NEW_ROUND
local RoundManager = ZP.RoundManager
local PlayerManager = ZP.PlayerManager
local IsValid = IsValid
local player_Iterator = player.Iterator

function PlayerManager:GetPlayerID(ply)
	if not IsValid(ply) then return "" end

	-- Bots often share SteamID64 "0"; EntIndex keeps net payloads unique.
	if ply:IsBot() then
		return "bot:" .. tostring(ply:EntIndex())
	end

	local steamID64 = ply:SteamID64()
	if not steamID64 or steamID64 == "" or steamID64 == "0" then
		return "uid:" .. tostring(ply:UserID())
	end

	return steamID64
end

function PlayerManager:DiscoverPlayerByTextID(TextID)
	if not TextID or TextID == "" then return nil end

	for _, ply in player_Iterator() do
		if self:GetPlayerID(ply) == TextID then
			return ply
		end
	end

	return nil
end

hook.Add("PlayerSpawn", "EnableCustomCollisions", function(ply)
    ply:SetCustomCollisionCheck(true)
    ply:CollisionRulesChanged()
end)

hook.Add("ShouldCollide", "ZP_PlayerCollision", function(ent1, ent2)
    if ent1:IsPlayer() and ent2:IsPlayer() then
        if ent1:Team() == ent2:Team() then
            return false -- Disable collision between teammates
        end
    end
    return true
end)

hook.Add("StartCommand", "BlockAttackButton", function(ply, cmd)
	if not (RoundManager:GetRoundState() == ROUND_STARTING_NEW_ROUND) or ply:Team() == TEAM_SPECTATOR then return end
	if cmd:KeyDown(IN_ATTACK) then
		cmd:RemoveKey(IN_ATTACK)
	elseif cmd:KeyDown(IN_ATTACK2) then
		cmd:RemoveKey(IN_ATTACK2)
	end
end)
