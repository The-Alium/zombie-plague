local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local ITEM_ZOMBIE = ZP.ITEM_ZOMBIE

ExtraItem.ID = "ZPZombieMadness"
ExtraItem.Name = "ExtraItemZombieMadnessName"
ExtraItem.Price = 10
ExtraItem.Type = ITEM_ZOMBIE
ExtraItem.Order = 4
function ExtraItem:OnBuy(ply)
	ply:ZombieMadness(5)
end
function ExtraItem:CanBuy(ply)
	return ply:Alive()
end