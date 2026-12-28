ExtraItem.ID = "Dual Infinity"
ExtraItem.Name = "Dual Infinity"
ExtraItem.Price = 5
ExtraItem.Order = 7

---@param ply Player
function ExtraItem:OnBuy(ply)
    for _, wep in ipairs( ply:GetWeapons() ) do
        if wep:GetSlot() == 1 then
            ply:StripWeapon( wep:GetClass() )
            break
        end
    end

    local Weap = ply:GetWeapon("weapon_ff_dual_infinity")
    if not IsValid(Weap) then
        local WeaponTable = WeaponManager:FindWeaponByWeaponId("weapon_ff_dual_infinity", WEAPON_SECONDARY)
        if WeaponTable then
            ply:GiveWeapon(WeaponTable)
        end
    end
end
