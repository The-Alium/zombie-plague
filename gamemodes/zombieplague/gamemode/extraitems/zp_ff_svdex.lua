ExtraItem.ID = "SVDEX"
ExtraItem.Name = "SVD Custom"
ExtraItem.Price = 10
ExtraItem.Order = 7
function ExtraItem:OnBuy(ply)

	local primary = ply:GetInventoryPrimaryWeapon()
	if IsValid(primary) then
		ply:DropNamedWeapon(primary:GetClass())
	end

    local Weap = ply:GetWeapon("weapon_ff_svdex")
    if not IsValid(Weap) then
        local WeaponTable = WeaponManager:FindWeaponByWeaponId("weapon_ff_svdex", WEAPON_PRIMARY)
        if WeaponTable then
            ply:GiveWeapon(WeaponTable)
        end
    end
end
