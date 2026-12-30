PlayerManager = {}

function PlayerManager:GetPlayerID(ply)
	return ply:SteamID64()
end

function PlayerManager:DiscoverPlayerByTextID(TextID)
	for i, ply in ipairs(player.GetAll()) do
		if (self:GetPlayerID(ply)) == TextID then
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
    -- if ent1:IsPlayer() and ent2:IsPlayer() then
    --     if ent1:Team() == ent2:Team() then
    --         return false -- Disable collision between teammates
    --     end
    -- end
    -- return true
end)

hook.Add("StartCommand", "BlockAttackButton", function(ply, cmd)
	if !(RoundManager:GetRoundState() == ROUND_STARTING_NEW_ROUND) or ply:Team() == TEAM_SPECTATOR then return end
	if cmd:KeyDown(IN_ATTACK) then
		cmd:RemoveKey(IN_ATTACK)
	elseif cmd:KeyDown(IN_ATTACK2) then
		cmd:RemoveKey(IN_ATTACK2)
	end
end)
