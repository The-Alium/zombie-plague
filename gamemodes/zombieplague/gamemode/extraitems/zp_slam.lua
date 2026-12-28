local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local RoundManager = ZP.RoundManager
local WeaponManager = ZP.WeaponManager

ExtraItem.ID = "ZPSlam"
ExtraItem.Name = "ExtraItemSlamName"
ExtraItem.Price = 8
ExtraItem.Order = 3
function ExtraItem:OnBuy(ply)
	local Weap = ply:GetWeapon("weapon_slam")
	if IsValid(Weap) then
		ply:GiveAmmo(3, "slam", true)
	else
		ply:Give("weapon_slam")
	end
end

function ExtraItem:CanBuy(ply)
	return RoundManager:IsPlayingRound() and not RoundManager:IsSpecialRound() and ply:Alive()
end

WeaponManager:AddWeaponMultiplier("npc_tripmine", 6)
WeaponManager:AddWeaponMultiplier("npc_satchel", 8)
