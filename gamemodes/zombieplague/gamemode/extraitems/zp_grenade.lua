local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local WeaponManager = ZP.WeaponManager

ExtraItem.ID = "ZPGrenade"
ExtraItem.Name = "ExtraItemGrenadeName"
ExtraItem.Price = 3
ExtraItem.Order = 2
function ExtraItem:OnBuy(ply)
	local Weap = ply:GetWeapon("weapon_frag")
	if IsValid(Weap) then
		ply:GiveAmmo(1, Weap:GetPrimaryAmmoType(), true)
	else
		ply:Give("weapon_frag")
	end
end

WeaponManager:AddWeaponMultiplier("npc_grenade_frag", 10)
