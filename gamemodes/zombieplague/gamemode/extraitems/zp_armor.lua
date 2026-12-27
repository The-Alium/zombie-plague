ExtraItem.ID = "ZPArmor"
ExtraItem.Name = "ExtraItemArmorName"
ExtraItem.Price = 10
ExtraItem.Order = 1
function ExtraItem:OnBuy(ply)
	ply:SetArmor(100)
	ply.BoughtArmor = true
end

function ExtraItem:CanBuy(ply)
	return !ply.BoughtArmor
end
