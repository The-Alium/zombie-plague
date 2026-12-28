local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local WEAPON_PRIMARY = ZP.WEAPON_PRIMARY
local WeaponManager = ZP.WeaponManager

ExtraItem.ID = "AWP"
ExtraItem.Name = "ExtraItemAWPName"
ExtraItem.Price = 5
ExtraItem.Order = 7
function ExtraItem:OnBuy(ply)

	local primary = ply:GetInventoryPrimaryWeapon()
	if IsValid(primary) then
		ply:DropNamedWeapon(primary:GetClass())
	end

    local Weap = ply:GetWeapon("weapon_ff_awp")
    if not IsValid(Weap) then
        local WeaponTable = WeaponManager:FindWeaponByWeaponId("weapon_ff_awp", WEAPON_PRIMARY)
        if WeaponTable then
            ply:GiveWeapon(WeaponTable)
        end
    end
end
