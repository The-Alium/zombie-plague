local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem

ExtraItem.ID = "ZPShield"
ExtraItem.Name = "ExtraItemShieldName"
ExtraItem.Price = 5
ExtraItem.Order = 7
function ExtraItem:OnBuy(ply)
	local Weap = ply:GetWeapon("zp_shield")
	if not IsValid(Weap) then
		ply:Give("zp_shield")
	end
end

--WeaponManager:AddWeaponMultiplier("rpg_missile", 12)
