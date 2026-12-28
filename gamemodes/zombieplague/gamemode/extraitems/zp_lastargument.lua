local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local WEAPON_PRIMARY = ZP.WEAPON_PRIMARY

ExtraItem.ID = "ZPSuicide"
ExtraItem.Name = "ExtraItemSuicideName"
ExtraItem.Price = 6
ExtraItem.DamageMultiplier = 1
ExtraItem.WeaponType = WEAPON_PRIMARY
ExtraItem.Order = 6
function ExtraItem:OnBuy(ply)
	local primary = ply:GetInventoryPrimaryWeapon()
	if IsValid(primary) then
		ply:DropNamedWeapon(primary:GetClass())
	end

	local Weap = ply:GetWeapon("weapon_lastargument")
	if IsValid(Weap) then
		return true
	else
		ply:Give("weapon_lastargument")
		ply:SetArmor(math.min(ply:Armor() + 20, 100))
	end
end

--WeaponManager:AddWeaponMultiplier("weapon_lastargument", 1)
