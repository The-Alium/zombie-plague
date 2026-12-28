local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local ITEM_ZOMBIE = ZP.ITEM_ZOMBIE
local RoundManager = ZP.RoundManager

ExtraItem.ID = "ZPPushBomb"
ExtraItem.Name = "ExtraItemPushBombName"
ExtraItem.Price = 3
ExtraItem.Type = ITEM_ZOMBIE
ExtraItem.Order = 2
function ExtraItem:OnBuy(ply)
	local Weap = ply:GetWeapon("zp_push_grenade_thrower")
	if IsValid(Weap) then
		Weap:SetClip1(Weap:Clip1() + 1)
	else
		ply:GiveZombieAllowedWeapon("zp_push_grenade_thrower")
	end
end
function ExtraItem:CanBuy(ply)
	return RoundManager:IsPlayingRound() and ply:Alive()
end
