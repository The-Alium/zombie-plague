local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local ITEM_ZOMBIE = ZP.ITEM_ZOMBIE
local RoundManager = ZP.RoundManager
local InfectionManager = ZP.InfectionManager

ExtraItem.ID = "ZPAntidote"
ExtraItem.Name = "ExtraItemAntidoteName"
ExtraItem.Price = 20
ExtraItem.Type = ITEM_ZOMBIE
ExtraItem.Order = 3
function ExtraItem:OnBuy(ply)
	InfectionManager:Cure(ply, ply)
end
function ExtraItem:CanBuy(ply)
	return RoundManager:IsPlayingRound() and not RoundManager:IsSpecialRound() and not RoundManager:LastZombie() and ply:Alive()
end