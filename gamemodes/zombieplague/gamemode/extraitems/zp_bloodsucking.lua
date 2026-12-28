local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local ITEM_ZOMBIE = ZP.ITEM_ZOMBIE
local RoundManager = ZP.RoundManager

ExtraItem.ID = "ZPBloodSucking"
ExtraItem.Name = "ExtraItemBloodSuckingName"
ExtraItem.Price = 10
ExtraItem.Type = ITEM_ZOMBIE

function ExtraItem:OnBuy(ply)
    ply:SetNW2Bool("ZPHasBloodSucking", true)
end

function ExtraItem:CanBuy(ply)
	return RoundManager:IsPlayingRound() and not RoundManager:IsSpecialRound() and ply:Alive() and ply:IsZombie() and not ply:GetNW2Bool("ZPHasBloodSucking", false)
end

hook.Add("ZPInfectionEvent", "ZPBloodSucking", function(_, attacker)
    if not IsValid(attacker) then return end
    if not attacker:GetNW2Bool("ZPHasBloodSucking", false) then return end
    if attacker:IsHuman() then
        attacker:SetNW2Bool("ZPHasBloodSucking", false)
        return
    end

    attacker:SetHealth(attacker:Health() + 1000)
end)
