local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES

local PLAYER = FindMetaTable("Player")
function PLAYER:IsHuman()
	return self:Team() == TEAM_HUMANS
end
function PLAYER:IsZombie()
	return self:Team() == TEAM_ZOMBIES
end
function PLAYER:GetPrimaryWeaponGiven()
	return self:GetNW2Bool("ZPPrimaryWeaponGiven", false)
end
function PLAYER:GetSecondaryWeaponGiven()
	return self:GetNW2Bool("ZPSecondaryWeaponGiven", false)
end
function PLAYER:GetMeleeWeaponGiven()
	return self:GetNW2Bool("ZPMeleeWeaponGiven", false)
end
function PLAYER:HasChosenPrimaryInRound()
	return self:GetNW2Bool("ZPChosenPrimaryInRound", false)
end
function PLAYER:HasChosenSecondaryInRound()
	return self:GetNW2Bool("ZPChosenSecondaryInRound", false)
end
function PLAYER:HasChosenMeleeInRound()
	return self:GetNW2Bool("ZPChosenMeleeInRound", false)
end