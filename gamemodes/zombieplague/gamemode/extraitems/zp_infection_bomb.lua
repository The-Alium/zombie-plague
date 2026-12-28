local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local ITEM_ZOMBIE = ZP.ITEM_ZOMBIE
local INFECTION_BOMB = ZP.INFECTION_BOMB
local RoundManager = ZP.RoundManager

ExtraItem.ID = "ZPInfectionBomb"
ExtraItem.Name = "ExtraItemInfectionBombName"
ExtraItem.Price = 12
ExtraItem.Type = ITEM_ZOMBIE
ExtraItem.Order = 1
function ExtraItem:OnBuy(ply)
	local Weap = ply:GetWeapon(INFECTION_BOMB)
	if IsValid(Weap) then
		Weap:SetClip1(Weap:Clip1() + 1)
	else
		ply:GiveZombieAllowedWeapon(INFECTION_BOMB)
	end
end
function ExtraItem:CanBuy(ply)
	return RoundManager:IsPlayingRound() and not RoundManager:IsSpecialRound() and ply:Alive()
end
