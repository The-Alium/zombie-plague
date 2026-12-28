local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local WeaponManager = ZP.WeaponManager

ExtraItem.ID = "ZPExtraAmmo"
ExtraItem.Name = "ExtraItemExtraAmmoName"
ExtraItem.Price = 3
function ExtraItem:OnBuy(ply)
	local Weapons = ply:GetWeapons()
	for k = 1, #Weapons do
		local Weap = Weapons[k]
		if WeaponManager:IsChoosableWeapon(Weap:GetClass()) then
			if Weap:GetMaxClip1() then
				ply:GiveAmmo(Weap:GetMaxClip1() * 15, Weap:GetPrimaryAmmoType(), true)
			else
				ply:GiveAmmo(Weap:GetMaxClip2() * 15, Weap:GetSecondaryAmmoType(), true)
			end
		end
	end
end
function ExtraItem:CanBuy(ply)
	return
end

function ExtraItem:ShouldBeEnabled()
	if cvars.Bool("zp_infiniteammo ", true) then
		return false
	end
	return true
end