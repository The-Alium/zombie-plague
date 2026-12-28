local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local WeaponManager = ZP.WeaponManager

ExtraItem.ID = "ZPRPG"
ExtraItem.Name = "ExtraItemRPGName"
ExtraItem.Price = 20
ExtraItem.Order = 4
function ExtraItem:OnBuy(ply)
    local Weap = ply:GetWeapon("weapon_rpg")
    if IsValid(Weap) then
        ply:GiveAmmo(1, Weap:GetPrimaryAmmoType(), true)
    else
        ply:Give("weapon_rpg")
        timer.Simple(0.1, function()
            if not IsValid(ply) then return end
			ply:SelectWeapon("weapon_rpg")
            ply:SetAmmo(1, "RPG_Round")
        end)
    end
end

WeaponManager:AddWeaponMultiplier("rpg_missile", 12)
