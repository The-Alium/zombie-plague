ExtraItem.ID = "Dual Infinity"
ExtraItem.Name = "Dual Infinity"
ExtraItem.Price = 5
ExtraItem.Order = 7
function ExtraItem:OnBuy(ply)

	local primary = ply:GetInventorySecondaryWeapon()
	if IsValid(primary) then
		ply:DropNamedWeapon(primary:GetClass())
	end

    local Weap = ply:GetWeapon("weapon_ff_dual_infinity")
    if not IsValid(Weap) then
        local WeaponTable = WeaponManager:FindWeaponByWeaponId("weapon_ff_dual_infinity", WEAPON_SECONDARY)
        if WeaponTable then
            ply:GiveWeapon(WeaponTable)
        end
    end
end
