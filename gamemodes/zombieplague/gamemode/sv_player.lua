local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES
local HUMANWIN_TIMEOUT = ZP.HUMANWIN_TIMEOUT
local ROUND_STARTING_NEW_ROUND = ZP.ROUND_STARTING_NEW_ROUND
local ROUND_PLAYING = ZP.ROUND_PLAYING
local NEMESIS_COLOR = ZP.NEMESIS_COLOR
local SURVIVOR_COLOR = ZP.SURVIVOR_COLOR
local FALL_DMG_NONE = ZP.FALL_DMG_NONE
local FALL_DMG_ZOMBIES = ZP.FALL_DMG_ZOMBIES
local FALL_DMG_HUMANS = ZP.FALL_DMG_HUMANS
local FALL_DMG_ALL = ZP.FALL_DMG_ALL
local WEAPON_PRIMARY = ZP.WEAPON_PRIMARY
local WEAPON_SECONDARY = ZP.WEAPON_SECONDARY
local WEAPON_MELEE = ZP.WEAPON_MELEE
local ZOMBIE_KNIFE = ZP.ZOMBIE_KNIFE
local PUSH_GRENADE = ZP.PUSH_GRENADE
local NemesisClass = ZP.NemesisClass
local SurvivorClass = ZP.SurvivorClass
local InfectionSounds = ZP.InfectionSounds
local CureSounds = ZP.CureSounds
local ZombieMadnessSounds = ZP.ZombieMadnessSounds
local NIGHTVISION_ON_SOUND = ZP.NIGHTVISION_ON_SOUND
local NIGHTVISION_OFF_SOUND = ZP.NIGHTVISION_OFF_SOUND
local RoundManager = ZP.RoundManager
local PlayerManager = ZP.PlayerManager
local WeaponManager = ZP.WeaponManager
local ClassManager = ZP.ClassManager
local Bank = ZP.Bank

local PLAYER = FindMetaTable("Player")

function PLAYER:SetZombieClass(ZombieClass)
	if not ZombieClass then
		ClassManager:EnsureClasses()
		ZombieClass = ClassManager:GetZPClass("DefaultZombie", TEAM_ZOMBIES)
	end
	if not ZombieClass then return end
	self.ZombieClass = ZombieClass
	net.Start("SendZombieClass")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteString(ZombieClass.Name)
	net.Broadcast()
end
function PLAYER:GetZombieClass()
	if not self.ZombieClass then
		self:SetZombieClass(ClassManager:GetZPClass("DefaultZombie", TEAM_ZOMBIES))
	end
	return self.ZombieClass
end
function PLAYER:SetNextZombieClass(NextZombieClass)
	self.NextZombieClass = NextZombieClass
end
function PLAYER:GetNextZombieClass()
	local NextZombieClass = self.NextZombieClass
	self.NextZombieClass = nil
	return NextZombieClass
end
function PLAYER:SetHumanClass(HumanClass)
	if not HumanClass then
		ClassManager:EnsureClasses()
		HumanClass = ClassManager:GetZPClass("DefaultHuman", TEAM_HUMANS)
	end
	if not HumanClass then return end
	self.HumanClass = HumanClass
	net.Start("SendHumanClass")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteString(HumanClass.Name)
	net.Broadcast()
end
function PLAYER:GetHumanClass()
	if not self.HumanClass then
		self:SetHumanClass(ClassManager:GetZPClass("DefaultHuman", TEAM_HUMANS))
	end
	return self.HumanClass
end
function PLAYER:SetNextHumanClass(NextHumanClass)
	self.NextHumanClass = NextHumanClass
end
function PLAYER:GetNextHumanClass()
	local NextHumanClass = self.NextHumanClass
	self.NextHumanClass = nil
	return NextHumanClass
end
function PLAYER:GetZPClass()
	if self:IsZombie() then
		return self:GetZombieClass()
	else
		return self:GetHumanClass()
	end
end

function PLAYER:SetAbilityPower(AbilityPower)
	self.AbilityPower = AbilityPower
	net.Start("SendAbilityPower")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteInt(AbilityPower, 16)
	net.Broadcast()
end
function PLAYER:GetAbilityPower()
	return self.AbilityPower or -1
end
function PLAYER:DrainAbilityPower(Power)
	local AbilityPower = self.AbilityPower - Power
	if AbilityPower <= 0 then
		AbilityPower = 0

		hook.Call("PlayerAbilityPowerOver" .. self:SteamID64(), GAMEMODE)
	end

	self:SetAbilityPower(AbilityPower)
	self:AddRechargeOnAbilityPower(1)
end
function PLAYER:AddRechargeOnAbilityPower(Amount)
	local RechargeAbilityPower = "RechargeAbilityPower" .. self:SteamID64()
	hook.Remove("SecondTickManager", RechargeAbilityPower)
	hook.Add("SecondTickManager", RechargeAbilityPower, function()
		if not IsValid(self) then
			hook.Remove("SecondTickManager", RechargeAbilityPower)
			return
		end
		self:AddAbilityPower(Amount)
	end)

	local EventName = "ZPResetAbilityEvent" .. self:SteamID64()
	hook.Add(EventName, RechargeAbilityPower, function()
		hook.Remove("SecondTickManager", RechargeAbilityPower)
		hook.Remove(EventName, RechargeAbilityPower)
	end)
end
function PLAYER:AddAbilityPower(Power)
	local AbilityPower = (self.AbilityPower or 0) + Power
	if AbilityPower >= self:GetMaxAbilityPower() then
		AbilityPower = self:GetMaxAbilityPower()

		hook.Remove("SecondTickManager", "RechargeAbilityPower" .. self:SteamID64())
	end

	self:SetAbilityPower(AbilityPower)
end

function PLAYER:SetMaxAbilityPower(MaxAbilityPower)
	self.MaxAbilityPower = MaxAbilityPower
	net.Start("SendMaxAbilityPower")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteInt(MaxAbilityPower, 16)
	net.Broadcast()
end
function PLAYER:GetMaxAbilityPower()
	return self.MaxAbilityPower or -1
end

function PLAYER:SetAbilityTimer(TimerName, Seconds, TimerAction)
	local TimerNameWithSteamID64 = TimerName .. self:SteamID64()
	timer.Create(TimerNameWithSteamID64, Seconds, 1, TimerAction)

	local EventName = "ZPResetAbilityEvent" .. self:SteamID64()
	hook.Add(EventName, TimerNameWithSteamID64, function()
		timer.Destroy(TimerNameWithSteamID64)
		hook.Remove(EventName, TimerNameWithSteamID64)
	end)
end

function PLAYER:GiveZombieAllowedWeapon(Weap)
	self:AddZombieAllowedWeapon(Weap)
	self:Give(Weap)
	self:SelectWeapon(Weap)
end
function PLAYER:AddZombieAllowedWeapon(Weap)
	if not self.AllowedWeapons then
		self.AllowedWeapons = {ZOMBIE_KNIFE, PUSH_GRENADE}
	end
	if not table.HasValue(self.AllowedWeapons, Weap) then
		self.AllowedWeapons[#self.AllowedWeapons + 1] = Weap
	end
end
function PLAYER:SetZombieAllowedWeapons(AllowedWeapons)
	self.AllowedWeapons = AllowedWeapons
end
function PLAYER:GetZombieAllowedWeapons()
	if not self.AllowedWeapons then
		self.AllowedWeapons = {ZOMBIE_KNIFE, PUSH_GRENADE}
	end
	return self.AllowedWeapons
end
function PLAYER:ZombieCanUseWeapon(Weap)
	if Weap == ZOMBIE_KNIFE or Weap == PUSH_GRENADE then
		return true
	end
	local AllowedWeapons = self:GetZombieAllowedWeapons()
	for k = 1, #AllowedWeapons do
		local LocalWeap = AllowedWeapons[k]
		if LocalWeap == Weap then
			return true
		end
	end
	return false
end
function PLAYER:RemoveZombieAllowedWeapon(Weapon)
	self:StripWeapon(Weapon)
	table.RemoveByValue(self:GetZombieAllowedWeapons(), Weapon)
end
function PLAYER:ResetZombieAllowedWeapons()
	self:SetZombieAllowedWeapons({ZOMBIE_KNIFE})
end
function PLAYER:SetFootstep(Footstep)
	self.Footstep = Footstep
	net.Start("SendFoostep")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteBool(Footstep)
	net.Broadcast()
end
function PLAYER:GetFootstep()
	return self.Footstep
end
function PLAYER:ZombieMadness(ZombieMadnessTime)
	local ZombieMadnessIdentifier = "ZPZombieMadness" .. self:SteamID64()
	local ZombieMadnessDuration = ZombieMadnessTime or 5

	if timer.Exists(ZombieMadnessIdentifier) then
		ZombieMadnessDuration = ZombieMadnessDuration + timer.TimeLeft(ZombieMadnessIdentifier)
		timer.Destroy(ZombieMadnessIdentifier)
	else
		if timer.Exists("ZPfragslow" .. self:SteamID64()) then
			local ZPClass = self:GetZPClass()
			local baseSpeed = (ZPClass and ZPClass.Speed) or 260
			self.OldWalkSpeed = baseSpeed
			self.OldRunSpeed = self:GetRunSpeed()
		else
			self.OldWalkSpeed = self:GetWalkSpeed()
			self.OldRunSpeed = self:GetRunSpeed()
		end
	end

	local stopZM = CurTime() + ZombieMadnessDuration

	self:SetLight(Color(255, 0, 0))
	self:ZPEmitSound(ZombieMadnessSounds[math.random(#ZombieMadnessSounds)], 5, true)
	self:SetWalkSpeed(200)
	self:SetRunSpeed(200)

	local function EndZombieMadness()
		timer.Destroy(ZombieMadnessIdentifier)
		if IsValid(self) then
			self:SetLight(nil)
			if not timer.Exists("ZPfragslow" .. self:SteamID64()) then
				self:SetWalkSpeed(self.OldWalkSpeed)
			end
			self:SetRunSpeed(self.OldRunSpeed)
		end
	end

	timer.Create(ZombieMadnessIdentifier, .1, 0, function()
		if not IsValid(self) then
			timer.Destroy(ZombieMadnessIdentifier)
			return
		end

		if RoundManager:GetRoundState() == ROUND_STARTING_NEW_ROUND then
			EndZombieMadness()
			self:SetHealth(self:GetMaxHealth())
			return
		end

		if CurTime() > stopZM then
			EndZombieMadness()
			return
		end

		local curhealth = self:Health()
		local maxhealth = self:GetMaxHealth()

		if curhealth < maxhealth then
			self:SetHealth(curhealth + 24)
		elseif curhealth < maxhealth * 1.5 then
			local smalleraddition = math.floor(12 * maxhealth / curhealth)
			self:SetHealth(curhealth + smalleraddition)
		end
	end)

	return ZombieMadnessIdentifier
end
---------------------------Damage---------------------------
function PLAYER:TakeLastDamage()
	self:SetLastDamage(CurTime())
end
function PLAYER:SetLastDamage(LastDamage)
	self.LastDamage = LastDamage
end
function PLAYER:GetLastDamage()
	return self.LastDamage or 0
end
function PLAYER:ShouldTakeFallDamage()
	local FallDamage = cvars.Number("zp_falldamage",  0)
	if FallDamage == FALL_DMG_NONE and not RoundManager:IsRealisticMod() then
		return false
	end
	if (self:IsZombie() and not self:GetZombieClass():FallFunction()) or (self:IsHuman() and not self:GetHumanClass():FallFunction()) then
		return false
	end

	return (FallDamage == FALL_DMG_ALL) or (self:IsZombie() and FallDamage == FALL_DMG_ZOMBIES) or (self:IsHuman() and FallDamage == FALL_DMG_HUMANS)
end
function PLAYER:AddTotalDamage(TotalDamage)
	local DamageToAP = cvars.Number("zp_ap_damage", 500)

	if(DamageToAP > 0) then
		local ExcedingAPTotalDamage = (self:GetTotalDamage() % DamageToAP) + TotalDamage
		local AmmoPacks = math.floor(ExcedingAPTotalDamage / DamageToAP)
		if AmmoPacks > 0 then
			self:GiveAmmoPacks(AmmoPacks)
		end
	end

	local DamageToPoints = cvars.Number("zp_point_damage_amount_to_point", 750)

	if(DamageToPoints > 0) then
		local ExcedingPointsTotalDamage = (self:GetTotalDamage() % DamageToPoints) + TotalDamage
		local Points = math.floor(ExcedingPointsTotalDamage / DamageToPoints)
		if Points > 0 then
			self:AddPoints(Points * cvars.Number("zp_point_amount_received", 5))
		end
	end

	self:SetTotalDamage(self:GetTotalDamage() + TotalDamage)
end
function PLAYER:SetTotalDamage(TotalDamage)
	self.ZPTotalDamage = TotalDamage
end
function PLAYER:GetTotalDamage()
	return self.ZPTotalDamage or 0
end
function PLAYER:TakeArmorDamage(Dmg)
	if self:Armor() > 0 then
		local Armor = self:Armor() - Dmg
		if Armor < 0 then
			Armor = 0
			if cvars.Bool("zp_realistic_mode", false) then
				self:SetArmor(Armor)
				return (Armor * -1)
			end
		end
		self:SetArmor(Armor)
		return 0
	end
	return Dmg
end
---------------------------Damage---------------------------
function PLAYER:SetTalking(Talking)
	self.Talking = Talking
end
function PLAYER:IsTalking()
	return self.Talking or false
end
-------------------------Ammo Packs-------------------------
function PLAYER:GiveAmmoPacks(Amount)
	self:SetAmmoPacks(self:GetAmmoPacks() + Amount)
end
function PLAYER:TakeAmmoPacks(Amount)
	self:SetAmmoPacks(self:GetAmmoPacks() - Amount)
end
function PLAYER:SetAmmoPacks(AmmoPacks, NotSave)
	local maxConVar = GetConVar("zp_max_ammopacks")
	local maxammopack = maxConVar and maxConVar:GetInt() or 100
	self.AmmoPacks = math.min(maxammopack, AmmoPacks)
	net.Start("SendAmmoPacks")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteInt(self.AmmoPacks, 32)
	net.Broadcast() --not sure why everyone need to know that your ap was changed
	--net.Send(self)

	if not NotSave and Bank.ShouldSaveAmmoPacks then
		Bank:SetPlayerAmmoPacks(self, AmmoPacks)
	end
end
function PLAYER:GetAmmoPacks()
	return self.AmmoPacks or 0
end
-------------------------Ammo Packs-------------------------
---------------------------Battery--------------------------
function PLAYER:ChargeBattery(Amount)
	Amount = self:GetBattery() + Amount
	if Amount > self:GetMaxBatteryCharge() then
		Amount = self:GetMaxBatteryCharge()
	end
	self:SetBattery(Amount)

	if Amount == self:GetMaxBatteryCharge() then
		hook.Call("PlayerBatteryCharge", GAMEMODE, self)
	end
end
function PLAYER:DrainBattery(Amount)
	Amount = self:GetBattery() - Amount
	if Amount < 0 then
		Amount = 0
	end
	self:SetBattery(Amount)

	if Amount == 0 then
		hook.Call("PlayerBatteryOver", GAMEMODE, self)
	end
end
function PLAYER:SetBattery(Battery)
	self.Battery = Battery
	net.Start("SendBatteryCharge")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteFloat(Battery)
	net.Broadcast()
end
function PLAYER:GetBattery()
	return self.Battery or self:GetMaxBatteryCharge()
end
function PLAYER:SetMaxBatteryCharge(MaxCharge)
	self.MaxCharge = MaxCharge
	net.Start("SendMaxBatteryCharge")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteFloat(MaxCharge)
	net.Broadcast()
end
function PLAYER:GetMaxBatteryCharge()
	return self.MaxCharge or 100
end
---------------------------Battery--------------------------
---------------------------Breath---------------------------
function PLAYER:AddBreath(Breath)
	self:SetBreath(self:GetBreath() + Breath)
end
function PLAYER:TakeBreath(Breath)
	self:SetBreath(self:GetBreath() - Breath)
end
function PLAYER:SetBreath(Breath)
	if Breath <= 0 then
		Breath = 0
		local DmgInfo = DamageInfo()
		DmgInfo:SetDamage(cvars.Number("zp_breath_damage", 5))
		DmgInfo:SetDamageType(DMG_DROWNRECOVER)
		self:TakeDamageInfo(DmgInfo)
	elseif Breath > self:GetMaxBreath() then
		Breath = self:GetMaxBreath()
	end
	self.Breath = Breath

	net.Start("SendBreath")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteFloat(Breath)
	net.Broadcast()
end
function PLAYER:GetBreath()
	return self.Breath or 100
end
function PLAYER:SetMaxBreath(MaxBreath)
	self.MaxBreath = MaxBreath

	net.Start("SendMaxBreath")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteFloat(MaxBreath)
	net.Broadcast()
end
function PLAYER:GetMaxBreath()
	return self.MaxBreath or 100
end
---------------------------Breath---------------------------
-------------------------Nightvision------------------------
function PLAYER:SetNightvision(Nightvision)
	self.Nightvision = Nightvision

	if self:Alive() and self:IsHuman() then
		if RoundManager:IsRealisticMod() then
			if Nightvision then
				self:EmitSound(NIGHTVISION_ON_SOUND, 75, 100, 0.25)
			elseif not self:NightvisionIsOn() then
				self:EmitSound(NIGHTVISION_OFF_SOUND, 75, 100, 0.25)
			end
		else
			if Nightvision then
				ZP.SendSound(self, NIGHTVISION_ON_SOUND)
			elseif not self:NightvisionIsOn() then
				ZP.SendSound(self, NIGHTVISION_OFF_SOUND)
			end
		end
	end
	net.Start("SendNightvision")
		net.WriteBool(Nightvision)
	net.Send(self)
end
function PLAYER:NightvisionIsOn()
	return self.Nightvision
end
-------------------------Nightvision------------------------
---------------------------Weapons--------------------------
function PLAYER:GiveWeapon(Weap)
	Weap:GiveWeapon(self)
end
function PLAYER:SetPrimaryWeapon(PrimaryWeapon)
	self.PrimaryWeapon = PrimaryWeapon
	if PrimaryWeapon then
		if not self:GetPrimaryWeaponGiven() then
			self:GiveWeapon(PrimaryWeapon)
			self:SetPrimaryWeaponGiven(true)
		end
	end
end
function PLAYER:GetPrimaryWeapon()
	return self.PrimaryWeapon
end

function PLAYER:GetInventoryPrimaryWeapon()
	local PrimaryWeapons = WeaponManager:GetPrimaryWeapons()

	local InvWeapons = self:GetWeapons()
	for i = 1, #InvWeapons do
		local wep = InvWeapons[i]
		if PrimaryWeapons[wep:GetClass()] then
			return wep
		end
	end

	return nil
end

function PLAYER:GetInventorySecondaryWeapon()
	local SecondaryWeapons = WeaponManager:GetSecondaryWeapons()

	local InvWeapons = self:GetWeapons()
	for i = 1, #InvWeapons do
		local wep = InvWeapons[i]
		if SecondaryWeapons[wep:GetClass()] then
			return wep
		end
	end

	return nil
end

function PLAYER:GetInventoryMeleeWeapon()
	local MeleeWeapons = WeaponManager:GetMeleeWeapons()

	local InvWeapons = self:GetWeapons()
	for i = 1, #InvWeapons do
		local wep = InvWeapons[i]
		if MeleeWeapons[wep:GetClass()] then
			return wep
		end
	end

	return nil
end

function PLAYER:SetSecondaryWeapon(SecondaryWeapon)
	self.SecondaryWeapon = SecondaryWeapon
	if SecondaryWeapon then
		if not self:GetSecondaryWeaponGiven() then
			self:GiveWeapon(SecondaryWeapon)
			self:SetSecondaryWeaponGiven(true)
		end
	end
end
function PLAYER:GetSecondaryWeapon()
	return self.SecondaryWeapon
end
function PLAYER:SetPrimaryWeaponGiven(PrimaryWeaponGiven)
	self.PrimaryWeaponGiven = PrimaryWeaponGiven
	self:SetNW2Bool("ZPPrimaryWeaponGiven", PrimaryWeaponGiven and true or false)
end
function PLAYER:GetPrimaryWeaponGiven()
	return self.PrimaryWeaponGiven or false
end
function PLAYER:SetSecondaryWeaponGiven(SecondaryWeaponGiven)
	self.SecondaryWeaponGiven = SecondaryWeaponGiven
	self:SetNW2Bool("ZPSecondaryWeaponGiven", SecondaryWeaponGiven and true or false)
end
function PLAYER:GetSecondaryWeaponGiven()
	return self.SecondaryWeaponGiven or false
end
function PLAYER:SetMeleeWeapon(MeleeWeapon)
	self.MeleeWeapon = MeleeWeapon
	if MeleeWeapon then
		if not self:GetMeleeWeaponGiven() then
			self:GiveWeapon(MeleeWeapon)
			self:SetMeleeWeaponGiven(true)
		end
	end
end
function PLAYER:GetMeleeWeapon()
	return self.MeleeWeapon
end
function PLAYER:SetMeleeWeaponGiven(MeleeWeaponGiven)
	self.MeleeWeaponGiven = MeleeWeaponGiven
	self:SetNW2Bool("ZPMeleeWeaponGiven", MeleeWeaponGiven and true or false)
end
function PLAYER:GetMeleeWeaponGiven()
	return self.MeleeWeaponGiven or false
end
function PLAYER:SetChosenPrimaryInRound(Chosen)
	self.ChosenPrimaryInRound = Chosen and true or false
	self:SetNW2Bool("ZPChosenPrimaryInRound", self.ChosenPrimaryInRound)
end
function PLAYER:SetChosenSecondaryInRound(Chosen)
	self.ChosenSecondaryInRound = Chosen and true or false
	self:SetNW2Bool("ZPChosenSecondaryInRound", self.ChosenSecondaryInRound)
end
function PLAYER:SetChosenMeleeInRound(Chosen)
	self.ChosenMeleeInRound = Chosen and true or false
	self:SetNW2Bool("ZPChosenMeleeInRound", self.ChosenMeleeInRound)
end
function PLAYER:HasChosenPrimaryInRound()
	return self.ChosenPrimaryInRound and true or false
end
function PLAYER:HasChosenSecondaryInRound()
	return self.ChosenSecondaryInRound and true or false
end
function PLAYER:HasChosenMeleeInRound()
	return self.ChosenMeleeInRound and true or false
end
---------------------------Weapons--------------------------
---------------------------Move-----------------------------
function PLAYER:SetLastMove(LastMove)
	self.LastMove = LastMove
end
function PLAYER:GetLastMove()
	return self.LastMove or CurTime() + 1
end
function PLAYER:MoveSpectateID(Move, Players)
	local Count = #Players
	if Count < 1 then return end

	local ID = self.SpectateID
	if not ID or ID < 1 or ID > Count then
		ID = (Move < 0) and Count or 1
	else
		ID = ((ID - 1 + Move) % Count) + 1
	end
	self.SpectateID = ID

	local Target = Players[ID]
	if not IsValid(Target) then return end

	self:SpectateEntity(Target)
	self:SetupHands(Target)

	if self:GetObserverMode() == OBS_MODE_ROAMING then
		self:SetPos(Target:EyePos())
		self:SetEyeAngles(Target:EyeAngles())
	end
end
function PLAYER:GetSpectateID()
	return self.SpectateID or 1
end
function PLAYER:SetAuxGravity(AuxGravity)
	self.AuxGravity = AuxGravity
end
function PLAYER:GetAuxGravity()
	return self.AuxGravity or 1
end
---------------------------Move-----------------------------
-------------------------Infection--------------------------
function PLAYER:Infect(SilentInfection)
	local ZombieClass = self:GetNextZombieClass()
	if ZombieClass then
		self:SetZombieClass(ZombieClass)
	end

	local HoldingWeapon = self:GetActiveWeapon()
	if IsValid(HoldingWeapon) then
		self:DropWeapon(HoldingWeapon)
	end

	self:SetTeam(TEAM_ZOMBIES)
	self:StripWeapons()
	self:ResetZombieAllowedWeapons()

	local ZombieClass
	if(self:IsBot()) then
		local ZombieClasses = ClassManager:GetZombieClasses()
		local ClassList = {}
		for _, class in pairs(ZombieClasses) do
			ClassList[#ClassList + 1] = class
		end
		if #ClassList > 0 then
			ZombieClass = ClassList[math.random(#ClassList)]
			self:SetZombieClass(ZombieClass)
		end
	else
		ZombieClass = self:GetZombieClass()
	end

	if not ZombieClass then
		ClassManager:EnsureClasses()
		ZombieClass = ClassManager:GetZPClass("DefaultZombie", TEAM_ZOMBIES)
		if ZombieClass then
			self:SetZombieClass(ZombieClass)
		end
	end
	if not ZombieClass then return end

	if ZombieClass.Scale then
		self:SetModelScale(ZombieClass.Scale, 0)
	end
	if self.FirstZombie then
		self:SetMaxHealth(ZombieClass.MaxHealth * 1.25)
		self:SetHealth(ZombieClass.MaxHealth * 1.25)
	else
		self:SetMaxHealth(ZombieClass.MaxHealth)
		self:SetHealth(ZombieClass.MaxHealth)
	end

	self:SetArmor(0)
	self:SetWalkSpeed(ZombieClass.Speed)
	self:SetRunSpeed(cvars.Bool("zp_zombie_should_run", true) and ZombieClass.RunSpeed or ZombieClass.Speed)
	self:SetCrouchedWalkSpeed(ZombieClass.CrouchSpeed)
	self:SetAuxGravity(ZombieClass.Gravity)
	self:SetMaxBreath(ZombieClass.Breath)
	self:SetBreath(ZombieClass.Breath)
	self:SetJumpPower(ZombieClass.JumpPower)
	self:SetDamageAmplifier(ZombieClass.DamageAmplifier)
	self:SetFootstep((RoundManager:IsRealisticMod() or cvars.Bool("zp_zombie_footstep", false)) and ZombieClass.Footstep)
	if self:FlashlightIsOn() then
		self:Flashlight(false)
	end
	self:AllowFlashlight(false)

	self:SetModel(ZombieClass.PModel)
	self:SetupHands()

	for _, v in player.Iterator() do
		if v:GetObserverTarget() == self then
			v:SetupHands(self)
		end
	end

	ZombieClass:WeaponGive(self)

	if(not SilentInfection) then
		self:EmitSound(InfectionSounds[math.random(#InfectionSounds)])
	end

	local Ability = ZombieClass.Ability
	if Ability then
		self:SetMaxAbilityPower(Ability.MaxAbilityPower)
		self:SetAbilityPower(Ability.MaxAbilityPower)

		ZP.SendPopupMessage(self, "NoticeHasHability")
	else
		self:SetMaxAbilityPower(-1)
		self:SetAbilityPower(-1)
	end

	self:ScreenFade(SCREENFADE.IN, Color(0, 255, 0, 128), 0.3, 0)
	for _, v in player.Iterator() do
		if v:GetObserverTarget() == self then
			v:ScreenFade(SCREENFADE.IN, Color(0, 255, 0, 128), 0.3, 0)
		end
	end
	if cvars.Bool("zp_zombie_screen_filter", true) then
		self:SetScreenFilter(Color(255, 0, 0, 2))
	end
	if RoundManager:GetRoundState() == ROUND_PLAYING then
		local curtimer = RoundManager:GetTime()
		RoundManager:SetTimer(curtimer + 20, function() RoundManager:EndRound(HUMANWIN_TIMEOUT) end) -- for everyInfected
		net.Start("ZPTimerEvent")
		net.WriteUInt(2, 2)
		net.Broadcast()
	end
end
function PLAYER:MakeHuman()
	local HumanClass = self:GetNextHumanClass()
	if HumanClass then
		self:SetHumanClass(HumanClass)
	end

	self:SetTeam(TEAM_HUMANS)
	self:StripWeapons()
	self:RemoveAllAmmo()

	local HumanClass
	if(self:IsBot()) then
		local HumanClasses = ClassManager:GetHumanClasses()
		local ClassList = {}
		for _, class in pairs(HumanClasses) do
			ClassList[#ClassList + 1] = class
		end
		if #ClassList > 0 then
			HumanClass = ClassList[math.random(#ClassList)]
			self:SetHumanClass(HumanClass)
		end
	else
		HumanClass = self:GetHumanClass()
	end

	if not HumanClass then
		ClassManager:EnsureClasses()
		HumanClass = ClassManager:GetZPClass("DefaultHuman", TEAM_HUMANS)
		if HumanClass then
			self:SetHumanClass(HumanClass)
		end
	end
	if not HumanClass then return end

	self:SetMaxHealth(HumanClass.MaxHealth)
	if HumanClass.Armor then
		self:SetArmor(HumanClass.Armor)
	end
	if HumanClass.Scale then
		self:SetModelScale(HumanClass.Scale, 0)
	end
	self:SetHealth(HumanClass.MaxHealth)
	self:SetWalkSpeed(HumanClass.Speed)
	self:SetRunSpeed(HumanClass.RunSpeed)
	self:SetCrouchedWalkSpeed(HumanClass.CrouchSpeed)
	self:SetAuxGravity(HumanClass.Gravity)
	self:SetJumpPower(HumanClass.JumpPower)
	self:SetModel(self.ChosenPM or HumanClass.PModel)
	self:SetMaxBreath(HumanClass.Breath)
	self:SetBreath(HumanClass.Breath)
	self:SetMaxBatteryCharge(HumanClass.Battery)
	self:SetDamageAmplifier(HumanClass.DamageAmplifier)
	self:SetFootstep(HumanClass.Footstep)
	self:AllowFlashlight(true)
	self:SetupHands()
	for _, v in player.Iterator() do
		if v:GetObserverTarget() == self then
			v:SetupHands(self)
		end
	end
	self:SetPrimaryWeaponGiven(false)
	self:SetSecondaryWeaponGiven(false)
	self:SetMeleeWeaponGiven(false)
	self:Extinguish()
	self:SetCanZoom(false)

	self:SetNW2Bool("ZPHasBloodSucking", false)

	self.FirstZombie = false -- i think this wont resets and somebody can get addition hp, lame sanity check

	if not self:IsBot() then
		if self:GetPrimaryWeapon() then
			self:GiveWeapon(self:GetPrimaryWeapon())
			self:SetPrimaryWeaponGiven(true)
		end

		if self:GetSecondaryWeapon() then
			self:GiveWeapon(self:GetSecondaryWeapon())
			self:SetSecondaryWeaponGiven(true)
		end
		if self:GetMeleeWeapon() then
			self:GiveWeapon(self:GetMeleeWeapon())
			self:SetMeleeWeaponGiven(true)
		end

	else
		local PrimaryWeapons = WeaponManager:GetWeaponsTableByWeaponType(WEAPON_PRIMARY)
		local WeaponList = {}
		for _, weapon in pairs(PrimaryWeapons) do
			WeaponList[#WeaponList + 1] = weapon
		end
		if #WeaponList > 0 then
			self:GiveWeapon(WeaponList[math.random(#WeaponList)])
		end
	end

	local Ability = HumanClass.Ability
	if Ability then
		self:SetMaxAbilityPower(Ability.MaxAbilityPower)
		self:SetAbilityPower(Ability.MaxAbilityPower)

		--SendPopupMessage(self, "NoticeHasHability")
	else
		self:SetMaxAbilityPower(-1)
		self:SetAbilityPower(-1)
	end

	if cvars.Bool("zp_zombie_screen_filter", true) then
		self:SetScreenFilter(nil)
	end
end
function PLAYER:SetDamageAmplifier(DamageAmplifier)
	self.DamageAmplifier = DamageAmplifier
end
function PLAYER:GetDamageAmplifier()
	return self.DamageAmplifier or 1
end
function PLAYER:Cure()
	self:ScreenFade(SCREENFADE.IN, Color(0, 0, 255, 128), 0.3, 0)
	for _, v in player.Iterator() do
		if v:GetObserverTarget() == self then
			v:ScreenFade(SCREENFADE.IN, Color(0, 0, 255, 128), 0.3, 0)
		end
	end
	self:MakeHuman()
	self:EmitSound(CureSounds[math.random(#CureSounds)])
end
function PLAYER:MakeNemesis()
	self:Infect()
	local HealthMode = cvars.Number("zp_nemesis_health_mode", 0)

	if HealthMode == 1 then
		local Health = self:Health() + RoundManager:CountHumansAlive() * cvars.Number("zp_nemesis_health_player", 500)
		self:SetHealth(Health)
		self:SetMaxHealth(Health)
	elseif HealthMode == 2 then
		self:SetHealth(cvars.Number("zp_nemesis_health", 3000))
		self:SetMaxHealth(cvars.Number("zp_nemesis_health", 3000))
	else
		self:SetHealth(NemesisClass.Health)
		self:SetMaxHealth(NemesisClass.Health)
	end
	if not cvars.Bool("zp_nemesis_earn", false) then
		self:SetWalkSpeed(NemesisClass.Speed)
		self:SetRunSpeed(NemesisClass.RunSpeed)
		self:SetCrouchedWalkSpeed(NemesisClass.CrouchedSpeed)
		self:SetAuxGravity(NemesisClass.Gravity)
	end
	if not cvars.Bool("zp_nemesis_override_player_mode", false) then
		self:SetModel(NemesisClass.PlayerModel)
		self:SetupHands()
		for _, v in player.Iterator() do
			if v:GetObserverTarget() == self then
				v:SetupHands(self)
			end
		end
	end
	self:SetFootstep(true)
	self:SetDamageAmplifier(cvars.Number("zp_nemesis_damage", 10))
	self:SetLight(NEMESIS_COLOR)
	self:SetNemesis(true)
end
function PLAYER:SetNemesis(Nemesis)
	self.Nemesis = Nemesis
	net.Start("SendNemesis")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteBool(Nemesis)
	net.Broadcast()
end
function PLAYER:IsNemesis()
	return self.Nemesis
end
function PLAYER:MakeSurvivor()
	local HealthMode = cvars.Number("zp_survivor_health_mode", 1)

	if HealthMode == 1 then
		self:SetHealth(self:Health() + RoundManager:CountZombiesAlive() * cvars.Number("zp_survivor_health_player", 30))
	elseif HealthMode == 2 then
		self:SetHealth(cvars.Number("zp_survivor_health", 3000))
	else
		self:SetHealth(SurvivorClass.Health)
	end
	if not cvars.Bool("zp_survivor_earn", false) then
		self:SetWalkSpeed(SurvivorClass.Speed)
		self:SetRunSpeed(SurvivorClass.RunSpeed)
		self:SetCrouchedWalkSpeed(SurvivorClass.CrouchedSpeed)
		self:SetAuxGravity(SurvivorClass.Gravity)
	end
	if not cvars.Bool("zp_survivor_override_player_mode", false) then
		self:SetModel(SurvivorClass.PlayerModel)
		self:SetupHands()
		for _, v in player.Iterator() do
			if v:GetObserverTarget() == self then
				v:SetupHands(self)
			end
		end
	end
	self:SetFootstep(false)
	self:SetDamageAmplifier(math.Round(player.GetCount() / 2) or 5)
	self:SetLight(SURVIVOR_COLOR)
	self:SetSurvivor(true)--=-

	local primary = self:GetInventoryPrimaryWeapon()
	if IsValid(primary) then
		self:DropNamedWeapon(primary:GetClass())
	end

    local Weap = self:GetWeapon("weapon_ff_m249")
    if not IsValid(Weap) then
        local WeaponTable = WeaponManager:FindWeaponByWeaponId("weapon_ff_m249", WEAPON_PRIMARY)
        if WeaponTable then
            self:GiveWeapon(WeaponTable)
        end
    end

end
function PLAYER:SetSurvivor(Survivor)
	self.Survivor = Survivor
	net.Start("SendSurvivor")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteBool(Survivor)
	net.Broadcast()
end

function PLAYER:SaveInventory()

    local inv = {}
    local ammo = {}

    local InvWeapons = self:GetWeapons()
    for i = 1, #InvWeapons do
    	local wep = InvWeapons[i]
        inv[#inv + 1] = {
            class = wep:GetClass(),
            clip1 = wep:Clip1(),
            clip2 = wep:Clip2(),
        }

        local at1 = wep:GetPrimaryAmmoType()
        local at2 = wep:GetSecondaryAmmoType()

        if at1 > 0 and not ammo[at1] then
            ammo[at1] = self:GetAmmoCount(at1)
        end
        if at2 > 0 and not ammo[at2] then
            ammo[at2] = self:GetAmmoCount(at2)
        end
    end

    local active = self:GetActiveWeapon()
    self.SavedInventory = inv
    self.SavedAmmo = ammo
    self.SavedActiveWeapon = IsValid(active) and active:GetClass() or nil


	self.SavedArmor = self:Armor()

end

function PLAYER:IsSurvivor()
	return self.Survivor
end
function PLAYER:IsHuman()
	return self:Team() == TEAM_HUMANS
end
function PLAYER:IsZombie()
	return self:Team() == TEAM_ZOMBIES
end
-------------------------Infection--------------------------
-------------------------EmitSound--------------------------
function PLAYER:ZPEmitSound(SoundPath, DelayTime, Force)
	if SoundPath then
		if self:ZPCanEmitSound() or Force then
			self.ZPEmit = CurTime() + DelayTime
			self:EmitSound(SoundPath)
		end
	end
end
function PLAYER:ZPCanEmitSound()
	return CurTime() > (self.ZPEmit or 0)
end
-------------------------EmitSound--------------------------
-----------------------Special Lights-----------------------
function PLAYER:SetLight(Light)
	net.Start("SendLight")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteBool(not not Light)
		if Light then
			net.WriteColor(Light)
		end
	net.Broadcast()
	self.Light = Light
end
function PLAYER:GetLight()
	return self.Light
end
-----------------------Special Lights-----------------------
-----------------------Screen Filter------------------------
function PLAYER:SetScreenFilter(ScreenFilter)
	net.Start("SendScreenFilter")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteBool(not not ScreenFilter)
		if ScreenFilter then
			net.WriteColor(ScreenFilter)
		end
	net.Broadcast()

	self.ScreenFilter = ScreenFilter
end
-----------------------Screen Filter------------------------
-----------------------Player Points------------------------
function PLAYER:AddPoints(PointsToAdd)
	self:SetPoints(self:GetPoints() + PointsToAdd)
end
function PLAYER:RemovePoints(PointsToRemove)
	self:SetPoints(self:GetPoints() - PointsToRemove)
end
function PLAYER:SetPoints(Points)
	net.Start("SendPoints")
		net.WriteString(PlayerManager:GetPlayerID(self))
		net.WriteInt(Points, 32)
	net.Broadcast()
	self.Points = Points
end
function PLAYER:GetPoints()
	return self.Points or 0
end
-----------------------Player Points------------------------
net.Receive("SendVoice", function(len, ply)
	ply:SetTalking(net.ReadBool())
end)

util.AddNetworkString("SendAmmoPacks")
util.AddNetworkString("SendBatteryCharge")
util.AddNetworkString("SendMaxBatteryCharge")
util.AddNetworkString("SendZombieClass")
util.AddNetworkString("SendHumanClass")
util.AddNetworkString("SendNemesis")
util.AddNetworkString("SendSurvivor")
util.AddNetworkString("SendNightvision")
util.AddNetworkString("SendVoice")
util.AddNetworkString("SendLight")
util.AddNetworkString("SendFoostep")
util.AddNetworkString("SendAbilityPower")
util.AddNetworkString("SendMaxAbilityPower")
util.AddNetworkString("SendBreath")
util.AddNetworkString("SendMaxBreath")
util.AddNetworkString("SendScreenFilter")
util.AddNetworkString("SendPoints")