local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local WEAPON_PRIMARY = ZP.WEAPON_PRIMARY
local WeaponManager = ZP.WeaponManager

ExtraItem.ID = "D3/AU-1"
ExtraItem.Name = "ExtraItemG3SG1Name"
ExtraItem.Price = 4
ExtraItem.Order = 8
function ExtraItem:OnBuy(ply)

	local primary = ply:GetInventoryPrimaryWeapon()
	if IsValid(primary) then
		ply:DropNamedWeapon(primary:GetClass())
	end

    local Weap = ply:GetWeapon("weapon_ff_g3sg1")
    if not IsValid(Weap) then
        local WeaponTable = WeaponManager:FindWeaponByWeaponId("weapon_ff_g3sg1", WEAPON_PRIMARY)
        if WeaponTable then
            ply:GiveWeapon(WeaponTable)
        end
    end
end