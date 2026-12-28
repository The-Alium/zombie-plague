local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local WEAPON_PRIMARY = ZP.WEAPON_PRIMARY
local WEAPON_SECONDARY = ZP.WEAPON_SECONDARY
local WEAPON_MELEE = ZP.WEAPON_MELEE
local WARNING_MESSAGE = ZP.WARNING_MESSAGE
local RoundManager = ZP.RoundManager
local WeaponManager = ZP.WeaponManager
local Utils = ZP.Utils
local Commands = ZP.Commands
local ConvarManager = ZP.ConvarManager

ConvarManager:CreateConVar("zp_max_allowed_primary_weapons", 1, 8, "cvar used to define how many primary weapons a player can have")
ConvarManager:CreateConVar("zp_max_allowed_secondary_weapons", 1, 8, "cvar used to define how many secondary weapons a player can have")
ConvarManager:CreateConVar("zp_max_allowed_melee_weapons", 1, 8, "cvar used to define how many melee weapons a player can have")


ZP.NATIVE_WEAPONS = {
	"weapon_crowbar",
	"weapon_stunstick"
}
local NATIVE_WEAPONS = ZP.NATIVE_WEAPONS

do
	local WeaponManager = ZombiePlague.WeaponManager
	WeaponManager.PrimaryWeapons = WeaponManager.PrimaryWeapons or {}
	WeaponManager.SecondaryWeapons = WeaponManager.SecondaryWeapons or {}
	WeaponManager.MeleeWeapons = WeaponManager.MeleeWeapons or {}
	WeaponManager.WeaponsMultiplier = WeaponManager.WeaponsMultiplier or {}
	WeaponManager.ServerWeapons = WeaponManager.ServerWeapons or NATIVE_WEAPONS
end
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
function WeaponManager:EnsureWeapons()
	if table.IsEmpty(self.PrimaryWeapons) or table.IsEmpty(self.SecondaryWeapons) or table.IsEmpty(self.MeleeWeapons) then
		self:SearchWeapons()
	end
end
function WeaponManager:SearchWeapons()
	self.PrimaryWeapons = {}
	self.SecondaryWeapons = {}
	self.MeleeWeapons = {}
	self.WeaponsMultiplier = {}
	self.ServerWeapons = {NATIVE_WEAPONS[1], NATIVE_WEAPONS[2]}
	local WeaponList = weapons.GetList()
	for k = 1, #WeaponList do
		local Weapon = WeaponList[k]
		self.ServerWeapons[#self.ServerWeapons + 1] = Weapon.ClassName
	end

	local Files = Utils:RecursiveFileSearch("zombieplague/gamemode/weapons", ".lua")
	if not Files or #Files == 0 then
		Files = Utils:RecursiveFileSearch("gamemodes/zombieplague/gamemode/weapons", ".lua")
	end
	if Files then
		for k = 1, #Files do
			local File = Files[k]
			ZP.Weapon = WeaponManager:CreateNewWeapon()
			local Weapon = ZP.Weapon

			include(File)

			if not Weapon.PrettyName then
				Utils:Print(WARNING_MESSAGE, "Cannot load: '" .. File .. "', unknown 'Pretty Name'!")
			elseif not Weapon.WeaponID then
				Utils:Print(WARNING_MESSAGE, "Cannot load: '" .. File .. "', unknown 'WeaponID'!")
			elseif not WeaponManager:IsValidWeaponType(Weapon.WeaponType) then
				Utils:Print(WARNING_MESSAGE, "Cannot load: '" .. File .. "', Invalid weapon type!")
			elseif WeaponManager:ServerHasWeapon(Weapon.WeaponID) and Weapon:ShouldBeEnabled() then
				self:AddWeapon(Weapon, Weapon.WeaponType)
			end
		end
	end
end

function WeaponManager:ServerHasWeapon(WeaponClass)
	for k = 1, #self.ServerWeapons do
		local Weapon = self.ServerWeapons[k]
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
	return WeaponType == WEAPON_PRIMARY or
	WeaponType == WEAPON_SECONDARY or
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
			if ply:IsSurvivor() then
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
	local InvWeapons = Ply:GetWeapons()
	for i = 1, #InvWeapons do
		local Weapon = InvWeapons[i]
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
	for _, Weapon in pairs(self.PrimaryWeapons) do
		if Weapon.WeaponID == ID then
			return Weapon
		end
	end
	for _, Weapon in pairs(self.SecondaryWeapons) do
		if Weapon.WeaponID == ID then
			return Weapon
		end
	end
	for _, Weapon in pairs(self.MeleeWeapons) do
		if Weapon.WeaponID == ID then
			return Weapon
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
	WeaponManager:EnsureWeapons()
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
	if not IsValid(ply) then return end
	WeaponManager:EnsureWeapons()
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
	if weaponType == WEAPON_PRIMARY and ply:HasChosenPrimaryInRound() then
		return false
	elseif weaponType == WEAPON_SECONDARY and ply:HasChosenSecondaryInRound() then
		return false
	elseif weaponType == WEAPON_MELEE and ply:HasChosenMeleeInRound() then
		return false
	end
	return true
end

net.Receive("SendPrimaryWeapon", function(len, ply)
	local WeaponID = net.ReadString()
	local hasFixed = net.ReadBool()
	local fixedOptions = hasFixed and net.ReadTable() or nil

	if not IsValid(ply) or ply:Team() == TEAM_SPECTATOR then return end

	local Weapon = WeaponManager:FindWeaponByWeaponId(WeaponID, WEAPON_PRIMARY)
	local ShouldSaveWeapon = false
	if hasFixed and fixedOptions and fixedOptions.ShouldSaveWeapon then
		ShouldSaveWeapon = fixedOptions.ShouldSaveWeapon.Value
	end

	if not Weapon then return end

	if ShouldSaveWeapon then
		ply:SetPrimaryWeapon(Weapon)
	elseif not ply:GetPrimaryWeaponGiven() then
		ply:GiveWeapon(Weapon)
		ply:SetPrimaryWeaponGiven(true)
		ply:SetChosenPrimaryInRound(true)
	elseif CanPlayerTakeLateWeapon(ply, WEAPON_PRIMARY) then
		local currentPrimary = ply:GetInventoryPrimaryWeapon()
		if IsValid(currentPrimary) then
			ply:DropNamedWeapon(currentPrimary:GetClass())
		end
		ply:GiveWeapon(Weapon)
		ply:SetPrimaryWeaponGiven(true)
		ply:SetChosenPrimaryInRound(true)
	end

	if not ShouldSaveWeapon then
		ply:SetPrimaryWeapon(nil)
	end
end)
net.Receive("SendSecondaryWeapon", function(len, ply)
	local WeaponID = net.ReadString()
	local hasFixed = net.ReadBool()
	local fixedOptions = hasFixed and net.ReadTable() or nil

	if not IsValid(ply) or ply:Team() == TEAM_SPECTATOR then return end

	local Weapon = WeaponManager:FindWeaponByWeaponId(WeaponID, WEAPON_SECONDARY)
	local ShouldSaveWeapon = false
	if hasFixed and fixedOptions and fixedOptions.ShouldSaveWeapon then
		ShouldSaveWeapon = fixedOptions.ShouldSaveWeapon.Value
	end

	if not Weapon then return end

	if ShouldSaveWeapon then
		ply:SetSecondaryWeapon(Weapon)
	elseif not ply:GetSecondaryWeaponGiven() then
		ply:GiveWeapon(Weapon)
		ply:SetSecondaryWeaponGiven(true)
		ply:SetChosenSecondaryInRound(true)
	elseif CanPlayerTakeLateWeapon(ply, WEAPON_SECONDARY) then
		local currentSecondary = ply:GetInventorySecondaryWeapon()
		if IsValid(currentSecondary) then
			ply:DropNamedWeapon(currentSecondary:GetClass())
		end
		ply:GiveWeapon(Weapon)
		ply:SetSecondaryWeaponGiven(true)
		ply:SetChosenSecondaryInRound(true)
	end

	if not ShouldSaveWeapon then
		ply:SetSecondaryWeapon(nil)
	end
end)
net.Receive("SendMeleeWeapon", function(len, ply)
	local WeaponID = net.ReadString()
	local hasFixed = net.ReadBool()
	local fixedOptions = hasFixed and net.ReadTable() or nil

	if not IsValid(ply) or ply:Team() == TEAM_SPECTATOR then return end

	local Weapon = WeaponManager:FindWeaponByWeaponId(WeaponID, WEAPON_MELEE)
	local ShouldSaveWeapon = false
	if hasFixed and fixedOptions and fixedOptions.ShouldSaveWeapon then
		ShouldSaveWeapon = fixedOptions.ShouldSaveWeapon.Value
	end

	if not Weapon then return end

	if ShouldSaveWeapon then
		ply:SetMeleeWeapon(Weapon)
	elseif not ply:GetMeleeWeaponGiven() then
		ply:GiveWeapon(Weapon)
		ply:SetMeleeWeaponGiven(true)
		ply:SetChosenMeleeInRound(true)
	elseif CanPlayerTakeLateWeapon(ply, WEAPON_MELEE) then
		local currentMelee = ply:GetInventoryMeleeWeapon()
		if IsValid(currentMelee) then
			ply:DropNamedWeapon(currentMelee:GetClass())
		end
		ply:GiveWeapon(Weapon)
		ply:SetMeleeWeaponGiven(true)
		ply:SetChosenMeleeInRound(true)
	end

	if not ShouldSaveWeapon then
		ply:SetMeleeWeapon(nil)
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