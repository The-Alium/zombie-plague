ConvarManager:CreateConVar("zp_max_allowed_primary_weapons", 1, 8, "cvar used to define how many primary weapons a player can have")
ConvarManager:CreateConVar("zp_max_allowed_secondary_weapons", 1, 8, "cvar used to define how many secondary weapons a player can have")
ConvarManager:CreateConVar("zp_max_allowed_melee_weapons", 1, 8, "cvar used to define how many melee weapons a player can have")

WEAPON_PRIMARY = 1
WEAPON_SECONDARY = 2
WEAPON_MELEE = 3

NATIVE_WEAPONS = {
	"weapon_crowbar",
	"weapon_stunstick"
}

WeaponManager = {PrimaryWeapons = {}, SecondaryWeapons = {}, MeleeWeapons = {}, WeaponsMultiplier = {}, ServerWeapons = NATIVE_WEAPONS}
function WeaponManager:ApplyAmmoLogic(ply, wep)
	if not IsValid(wep) then return end
	if wep:GetClass() == "weapon_rpg" then return end
	if cvars.Bool("zp_infiniteammo", 1) then
		if wep:GetMaxClip1() and wep:GetMaxClip1() > 0 then
			if ply:GetAmmoCount(wep:GetPrimaryAmmoType()) < wep:GetMaxClip1() then
				ply:GiveAmmo(wep:GetMaxClip1(), wep:GetPrimaryAmmoType(), true)
			end
		end
	else
		if wep:GetMaxClip1() and wep:GetMaxClip1() > 0 then
			ply:GiveAmmo(wep:GetMaxClip1() * 10, wep:GetPrimaryAmmoType(), true)
		elseif wep:GetMaxClip2() and wep:GetMaxClip2() > 0 then
			ply:GiveAmmo(wep:GetMaxClip2() * 10, wep:GetSecondaryAmmoType(), true)
		end
	end
end
function WeaponManager:SearchWeapons()
	for k, Weapon in pairs(weapons.GetList()) do
		table.insert(self.ServerWeapons, Weapon.ClassName)
	end

	local Files = Utils:RecursiveFileSearch("zombieplague/gamemode/weapons", ".lua")
	if Files then
		for k, File in pairs(Files) do
			Weapon = WeaponManager:CreateNewWeapon()

			include(File)

			if not Weapon.PrettyName then
				Utils:Print(WARNING_MESSAGE, "Cannot load: '" .. File .. "', unknown 'Pretty Name'not ")
			elseif not Weapon.WeaponID then
				Utils:Print(WARNING_MESSAGE, "Cannot load: '" .. File .. "', unknown 'WeaponID'not ")
			elseif not WeaponManager:IsValidWeaponType(Weapon.WeaponType) then
				Utils:Print(WARNING_MESSAGE, "Cannot load: '" .. File .. "', Invalid weapon typenot ")
			elseif WeaponManager:ServerHasWeapon(Weapon.WeaponID) && Weapon:ShouldBeEnabled() then
				self:AddWeapon(Weapon, Weapon.WeaponType)
			end
		end
	end
end

function WeaponManager:ServerHasWeapon(WeaponClass)
	for k, Weapon in pairs(self.ServerWeapons) do
		if Weapon == WeaponClass then
			return true
		end
	end

	return false
end
function WeaponManager:IsChoosableWeapon(Weap)
	for k, Weapon in pairs(self.PrimaryWeapons) do
		if Weapon.WeaponID == Weap then
			return true
		end
	end
	for k, Weapon in pairs(self.SecondaryWeapons) do
		if Weapon.WeaponID == Weap then
			return true
		end
	end

	return false
end
function WeaponManager:IsValidWeaponType(WeaponType)
	return WeaponType == WEAPON_PRIMARY ||
	WeaponType == WEAPON_SECONDARY ||
	WeaponType == WEAPON_MELEE
end
function WeaponManager:CreateNewWeapon()
	local Weapon = {}
	Weapon.WeaponType = WEAPON_PRIMARY
	Weapon.DamageMultiplier = 1
	Weapon.Order = 100
	function Weapon:GiveWeapon(ply)
		if ply:Team() == TEAM_SPECTATOR then return end
		local Weap = ply:GetWeapon(self.WeaponID)

    	if not IsValid(Weap) then
    	    Weap = ply:Give(self.WeaponID)
    	end
		WeaponManager:ApplyAmmoLogic(ply, Weap)
		--giving player a addition frag here
		if self.WeaponType == WEAPON_MELEE and not ply:GetMeleeWeaponGiven() then
			local frag = ply:GetWeapon("weapon_frag")
			if not IsValid(frag) then
				ply:Give("weapon_frag")
				if ply:GetAmmoPacks() >= 75 then
					ply:GiveAmmo(2,"Grenade",true)
				elseif ply:GetAmmoPacks() >= 50 then
					ply:GiveAmmo(1,"Grenade",true)
				end
			end
			if ply:Team() == TEAM_SURVIVOR then
				ply:EmitSound("items/ammopickup.wav",75,100,1,CHAN_AUTO)
			end
		end

	end
	function Weapon:ShouldBeEnabled()
		return true
	end

	return Weapon
end
function WeaponManager:GetWeaponMultiplier(Weapon)
	return self.WeaponsMultiplier[Weapon]
end
function WeaponManager:AddWeaponMultiplier(WeaponID, DamageMultiplier)
	self.WeaponsMultiplier[WeaponID] = DamageMultiplier
end
function WeaponManager:AddWeapon(Weapon, WeaponType)
	local Weapons = self:GetWeaponsTableByWeaponType(WeaponType)

	Weapons[Weapon.WeaponID] = Weapon

	WeaponManager:AddWeaponMultiplier(Weapon.ProjectileID and Weapon.ProjectileID or Weapon.WeaponID, Weapon.DamageMultiplier)
end
function WeaponManager:GetPrimaryWeapons()
	return self.PrimaryWeapons
end
function WeaponManager:GetSecondaryWeapons()
	return self.SecondaryWeapons
end
function WeaponManager:GetMeleeWeapons()
	return self.MeleeWeapons
end
function WeaponManager:PlayerCanPickupWeapon(Ply, WeaponClass)
	local PrimaryWeapons = self:GetWeaponsTableByWeaponType(WEAPON_PRIMARY)

	if PrimaryWeapons[WeaponClass] then
		return self:CountPlayerWeaponsByWeaponType(Ply, WEAPON_PRIMARY) < cvars.Number("zp_max_allowed_primary_weapons", 1)
	end

	local SecondaryWeapons = self:GetWeaponsTableByWeaponType(WEAPON_SECONDARY)

	if SecondaryWeapons[WeaponClass] then
		return self:CountPlayerWeaponsByWeaponType(Ply, WEAPON_SECONDARY) < cvars.Number("zp_max_allowed_secondary_weapons", 1)
	end

	local MeeleWeapons = self:GetWeaponsTableByWeaponType(WEAPON_MELEE)

	if MeeleWeapons[WeaponClass] then
		return self:CountPlayerWeaponsByWeaponType(Ply, WEAPON_MELEE) < cvars.Number("zp_max_allowed_melee_weapons", 1)
	end

	return true
end
function WeaponManager:CountPlayerWeaponsByWeaponType(Ply, WeaponType)
	local Weapons = self:GetWeaponsTableByWeaponType(WeaponType)

	local Amount = 0
	for _, Weapon in pairs(Ply:GetWeapons()) do
		if Weapons[Weapon:GetClass()] then
			Amount = Amount + 1
		end
	end

	return Amount
end
function WeaponManager:GetWeaponsTableByWeaponType(WeaponType)
	if WeaponType == WEAPON_PRIMARY then
		return self.PrimaryWeapons
	end
	if WeaponType == WEAPON_SECONDARY then
		return self.SecondaryWeapons
	end

	return self.MeleeWeapons
end
function WeaponManager:FindWeaponByWeaponId(ID, WeaponType)
	for k, Weapon in pairs(self:GetWeaponsTableByWeaponType(WeaponType)) do
		if Weapon.WeaponID == ID then
			return Weapon
		end
	end

	return nil
end

 function WeaponManager:FindWeaponByIdAnyType(ID)
	for i=1, #self.PrimaryWeapons do
		if self.PrimaryWeapons[i].WeaponID == ID then
			return self.PrimaryWeapons[i]
		end
	end
	for i=1, #self.SecondaryWeapons do
		if self.SecondaryWeapons[i].WeaponID == ID then
			return self.SecondaryWeapons[i]
		end
	end
	for i=1, #self.MeleeWeapons do
		if self.MeleeWeapons[i].WeaponID == ID then
			return self.MeleeWeapons[i]
		end
	end

	return nil
end

function WeaponManager:IsChosenWeapon(Weapon)
	for k, Weap in pairs(self.PrimaryWeapons) do
		if Weap.WeaponID == Weapon then
			return true
		end
	end
	for k, Weap in pairs(self.SecondaryWeapons) do
		if Weap.WeaponID == Weapon then
			return true
		end
	end
	return false
end
function WeaponManager:GetWeaponMenu(ply, WeaponType)
	local PrettyWeapons = {}
	for k, Weapon in pairs(self:GetWeaponsTableByWeaponType(WeaponType)) do
		if Weapon.ShouldNOTBeSelectable then continue end
		local desc = (Weapon.Description and Weapon.Description ~= "") and (" - " .. Weapon.Description) or ""
		PrettyWeapons[Weapon.WeaponID] = {
			Description = Weapon.PrettyName .. desc,
			Order = Weapon.Order,
			PhraseKeys = Weapon.Description and {Weapon.Description} or {},
		}
	end

	return PrettyWeapons
end
function WeaponManager:OpenWeaponMenu(ply, WeaponType)
	local FixedOptions = {
		ShouldSaveWeapon = {
			DescribeText = "SaveSelection",
			Type = "Boolean",
			Value = WeaponManager:IsWeaponTypeSet(ply, WeaponType)
		}
	}

	net.Start("OpenBackMenu")
		net.WriteString(WeaponManager:GetWeaponNetworkString(WeaponType))
		net.WriteTable(WeaponManager:GetWeaponMenu(ply, WeaponType))
		net.WriteBool(true)
		net.WriteTable(FixedOptions)
	net.Send(ply)
end
function WeaponManager:IsWeaponTypeSet(ply, WeaponType)
	if WeaponType == WEAPON_PRIMARY then
		return not not ply:GetPrimaryWeapon()
	end

	if WeaponType == WEAPON_SECONDARY then
		return not not ply:GetSecondaryWeapon()
	end

	return not not ply:GetMeleeWeapon()
end
function WeaponManager:GetWeaponNetworkString(WeaponType)
	if WeaponType == WEAPON_PRIMARY then
		return "SendPrimaryWeapon"
	end

	if WeaponType == WEAPON_SECONDARY then
		return "SendSecondaryWeapon"
	end

	return "SendMeleeWeapon"
end

function WeaponManager:GetWeaponJumpPowerBonus(WeaponID)
    local Weapon = self:FindWeaponByWeaponId(WeaponID, WEAPON_MELEE)
    return (Weapon and Weapon.JumpPowerBonus) or 0
end

function WeaponManager:GetWeaponKnockbackMultiplier(WeaponID)
    local Weapon = self:FindWeaponByWeaponId(WeaponID, WEAPON_MELEE)
    return (Weapon and Weapon.KnockbackMultiplier) or 1
end

function WeaponManager:GetWeaponSpeedBonus(WeaponID)
    local Weapon = self:FindWeaponByWeaponId(WeaponID, WEAPON_MELEE)
    return (Weapon and Weapon.SpeedBonus) or 0
end

function WeaponManager:GetTypeOfWeapon(WeaponID)

	for weapon, data in pairs(self.PrimaryWeapons) do
		if data.WeaponID == WeaponID then
			return WEAPON_PRIMARY
		end
	end

	for weapon, data in pairs(self.SecondaryWeapons) do
		if data.WeaponID == WeaponID then
			return WEAPON_SECONDARY
		end
	end

	for weapon, data in pairs(self.MeleeWeapons) do
		if data.WeaponID == WeaponID then
			return WEAPON_MELEE
		end
	end

	return nil

end

local function CanPlayerTakeLateWeapon(ply, weaponType)
	if not IsValid(ply) or not ply:Alive() or ply:Team() ~= TEAM_HUMANS or ply:IsSurvivor() then
		return false
	end
	if not RoundManager:IsAllowLateWeaponChoice() then
		return false
	end
	if weaponType == WEAPON_PRIMARY and ply.ChosenPrimaryInRound then
		return false
	elseif weaponType == WEAPON_SECONDARY and ply.ChosenSecondaryInRound then
		return false
	elseif weaponType == WEAPON_MELEE and ply.ChosenMeleeInRound then
		return false
	end
	return true
end

net.Receive("SendPrimaryWeapon", function(len, ply)
	if ply:Team() == TEAM_SPECTATOR then return end

	local WeaponID = net.ReadString()
	local Weapon = WeaponManager:FindWeaponByWeaponId(WeaponID, WEAPON_PRIMARY)
	local ShouldSaveWeapon = false
	if net.ReadBool() then
		ShouldSaveWeapon = net.ReadTable().ShouldSaveWeapon.Value
	end

	if ShouldSaveWeapon then
		ply:SetPrimaryWeapon(Weapon)
	elseif not ply:GetPrimaryWeaponGiven() then
		ply:GiveWeapon(Weapon)
		ply:SetPrimaryWeaponGiven(true)
		ply.ChosenPrimaryInRound = true
	elseif CanPlayerTakeLateWeapon(ply, WEAPON_PRIMARY) then
		local currentPrimary = ply:GetInventoryPrimaryWeapon()
		if IsValid(currentPrimary) then
			ply:DropNamedWeapon(currentPrimary:GetClass())
		end
		ply:GiveWeapon(Weapon)
		ply:SetPrimaryWeaponGiven(true)
		ply.ChosenPrimaryInRound = true
	end

	if not ShouldSaveWeapon then
		ply:SetPrimaryWeapon(nil)
	end

	if not ply:GetSecondaryWeaponGiven() then
		WeaponManager:OpenWeaponMenu(ply, WEAPON_SECONDARY)
	elseif not ply:GetMeleeWeaponGiven() then
		WeaponManager:OpenWeaponMenu(ply, WEAPON_MELEE)
	end
end)
net.Receive("SendSecondaryWeapon", function(len, ply)
	if ply:Team() == TEAM_SPECTATOR then return end

	local WeaponID = net.ReadString()
	local Weapon = WeaponManager:FindWeaponByWeaponId(WeaponID, WEAPON_SECONDARY)
	local ShouldSaveWeapon = false
	if net.ReadBool() then
		ShouldSaveWeapon = net.ReadTable().ShouldSaveWeapon.Value
	end

	if ShouldSaveWeapon then
		ply:SetSecondaryWeapon(Weapon)
	elseif not ply:GetSecondaryWeaponGiven() then
		ply:GiveWeapon(Weapon)
		ply:SetSecondaryWeaponGiven(true)
		ply.ChosenSecondaryInRound = true
	elseif CanPlayerTakeLateWeapon(ply, WEAPON_SECONDARY) then
		local currentSecondary = ply:GetInventorySecondaryWeapon()
		if IsValid(currentSecondary) then
			ply:DropNamedWeapon(currentSecondary:GetClass())
		end
		ply:GiveWeapon(Weapon)
		ply:SetSecondaryWeaponGiven(true)
		ply.ChosenSecondaryInRound = true
	end

	if not ShouldSaveWeapon then
		ply:SetSecondaryWeapon(nil)
	end

	if not ply:GetPrimaryWeaponGiven() then
		WeaponManager:OpenWeaponMenu(ply, WEAPON_PRIMARY)
	elseif not ply:GetMeleeWeaponGiven() then
		WeaponManager:OpenWeaponMenu(ply, WEAPON_MELEE)
	end
end)
net.Receive("SendMeleeWeapon", function(len, ply)
	if ply:Team() == TEAM_SPECTATOR then return end

	local WeaponID = net.ReadString()
	local Weapon = WeaponManager:FindWeaponByWeaponId(WeaponID, WEAPON_MELEE)
	local ShouldSaveWeapon = false
	if net.ReadBool() then
		ShouldSaveWeapon = net.ReadTable().ShouldSaveWeapon.Value
	end

	if ShouldSaveWeapon then
		ply:SetMeleeWeapon(Weapon)
	elseif not ply:GetMeleeWeaponGiven() then
		ply:GiveWeapon(Weapon)
		ply:SetMeleeWeaponGiven(true)
		ply.ChosenMeleeInRound = true
	elseif CanPlayerTakeLateWeapon(ply, WEAPON_MELEE) then
		local currentMelee = ply:GetInventoryMeleeWeapon()
		if IsValid(currentMelee) then
			ply:DropNamedWeapon(currentMelee:GetClass())
		end
		ply:GiveWeapon(Weapon)
		ply:SetMeleeWeaponGiven(true)
		ply.ChosenMeleeInRound = true
	end

	if not ShouldSaveWeapon then
		ply:SetMeleeWeapon(nil)
	end

	if not ply:GetPrimaryWeaponGiven() then
		WeaponManager:OpenWeaponMenu(ply, WEAPON_PRIMARY)
	elseif not ply:GetSecondaryWeaponGiven() then
		WeaponManager:OpenWeaponMenu(ply, WEAPON_SECONDARY)
	end
end)
net.Receive("RequestPrimaryWeaponMenu", function(len, ply)
	WeaponManager:OpenWeaponMenu(ply, WEAPON_PRIMARY)
end)
net.Receive("RequestSecondaryWeaponMenu", function(len, ply)
	WeaponManager:OpenWeaponMenu(ply, WEAPON_SECONDARY)
end)
net.Receive("RequestMeleeWeaponMenu", function(len, ply)
	WeaponManager:OpenWeaponMenu(ply, WEAPON_MELEE)
end)

Commands:AddCommand({"weapons", "primaryweapon"}, "Open primary weapons menu.", function(ply, args)
	WeaponManager:OpenWeaponMenu(ply, WEAPON_PRIMARY)
end)
Commands:AddCommand("secondaryweapon", "Open secondary weapons menu.", function(ply, args)
	WeaponManager:OpenWeaponMenu(ply, WEAPON_SECONDARY)
end)
Commands:AddCommand("meleeweapon", "Open melee weapons menu.", function(ply, args)
	WeaponManager:OpenWeaponMenu(ply, WEAPON_MELEE)
end)

util.AddNetworkString("RequestPrimaryWeaponMenu")
util.AddNetworkString("RequestSecondaryWeaponMenu")
util.AddNetworkString("RequestMeleeWeaponMenu")
util.AddNetworkString("SendPrimaryWeapon")
util.AddNetworkString("SendSecondaryWeapon")
util.AddNetworkString("SendMeleeWeapon")
