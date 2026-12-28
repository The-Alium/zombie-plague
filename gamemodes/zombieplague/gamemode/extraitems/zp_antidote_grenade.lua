local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local ANTIDOTE_GRENADE = ZP.ANTIDOTE_GRENADE
local RoundManager = ZP.RoundManager

ExtraItem.ID = "ZPAntidoteGrenade"
ExtraItem.Name = "ExtraItemAntidoteGrenade"
ExtraItem.Price = 20
ExtraItem.BuySounds = { "items/medshot4.wav" }
ExtraItem.Order = 5
function ExtraItem:OnBuy(ply)
    local Weap = ply:GetWeapon(ANTIDOTE_GRENADE)
	if IsValid(Weap) then
		ply:GiveAmmo(1, Weap:GetPrimaryAmmoType(), true)
	else
		ply:GiveZombieAllowedWeapon(ANTIDOTE_GRENADE)
	end

	ply:SelectWeapon(ANTIDOTE_GRENADE)
end
function ExtraItem:CanBuy(ply)
	local AntidoteGrenade = ply:GetWeapon(ANTIDOTE_GRENADE)

	return RoundManager:IsPlayingRound() and not RoundManager:IsSpecialRound() and not RoundManager:LastZombie() and ply:Alive() and (not IsValid(AntidoteGrenade) or (IsValid(AntidoteGrenade) and AntidoteGrenade:Clip1() < 1))
end