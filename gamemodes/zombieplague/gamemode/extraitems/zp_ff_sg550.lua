local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local WEAPON_PRIMARY = ZP.WEAPON_PRIMARY
local WeaponManager = ZP.WeaponManager

ExtraItem.ID = "SG550"
ExtraItem.Name = "ExtraItemSG550Name"
ExtraItem.Price = 4
ExtraItem.Order = 9
function ExtraItem:OnBuy(ply)

	local primary = ply:GetInventoryPrimaryWeapon()
	if IsValid(primary) then
		ply:DropNamedWeapon(primary:GetClass())
	end

    local Weap = ply:GetWeapon("weapon_ff_sg550")
    if not IsValid(Weap) then
        local WeaponTable = WeaponManager:FindWeaponByWeaponId("weapon_ff_sg550", WEAPON_PRIMARY)
        if WeaponTable then
            ply:GiveWeapon(WeaponTable)
        end
    end
end