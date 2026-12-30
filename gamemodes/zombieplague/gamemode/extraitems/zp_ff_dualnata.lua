ExtraItem.ID = "Dual Nata"
ExtraItem.Name = "Dual Nata"
ExtraItem.Price = 12
ExtraItem.Order = 7
function ExtraItem:OnBuy(ply)

	for _, wep in ipairs( ply:GetWeapons() ) do
        if wep:GetSlot() == 0 then
            ply:StripWeapon( wep:GetClass() )
            break
        end
    end

    local Weap = ply:GetWeapon("weapon_ff_dualnata")
    if not IsValid(Weap) then
        local WeaponTable = WeaponManager:FindWeaponByWeaponId("weapon_ff_dualnata", WEAPON_MELEE)
        if WeaponTable then
            ply:GiveWeapon(WeaponTable)
        end
    end
end
