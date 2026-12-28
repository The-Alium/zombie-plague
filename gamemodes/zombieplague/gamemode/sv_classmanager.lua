local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES
local WARNING_MESSAGE = ZP.WARNING_MESSAGE
local ZOMBIE_KNIFE = ZP.ZOMBIE_KNIFE
local PUSH_GRENADE = ZP.PUSH_GRENADE
local Utils = ZP.Utils
local Commands = ZP.Commands
local ClassManager = ZP.ClassManager

do
	local ClassManager = ZombiePlague.ClassManager
	ClassManager.ZombieClasses = ClassManager.ZombieClasses or {}
	ClassManager.HumanClasses = ClassManager.HumanClasses or {}
end
function ClassManager:SearchClasses()
	self.ZombieClasses = self.ZombieClasses or {}
	self.HumanClasses = self.HumanClasses or {}

	local ZPClass = ClassManager:NewZombieClass()
	ZPClass.Order = 0
	ClassManager:AddZPClass("DefaultZombie", ZPClass, TEAM_ZOMBIES)

	ZPClass = ClassManager:NewHumanClass()
	ZPClass.Order = 0
	ClassManager:AddZPClass("DefaultHuman", ZPClass, TEAM_HUMANS)
end
function ClassManager:EnsureClasses()
	if not self.HumanClasses or not self.HumanClasses.DefaultHuman or not self.ZombieClasses or not self.ZombieClasses.DefaultZombie then
		self:SearchClasses()
	end
end
function ClassManager:GetZombieClasses()
	return ClassManager.ZombieClasses
end
function ClassManager:GetHumanClasses()
	return ClassManager.HumanClasses
end

function ClassManager:CreateClassAbility(DrainOnActivation, ActivationAction, ResetAction, ResetDelay)
	local Ability = {
		DrainOnActivation = DrainOnActivation,
		Drain = 60,
		MaxAbilityPower = 60
	}
	function Ability:UseAction(ply)
		ActivationAction(ply)

		if ResetAction then
			local ResetTime = ResetDelay or (Ability.Drain - 10)
			ply:SetAbilityTimer("ZPClassAbility", ResetTime, function()
				ResetAction(ply)
			end)
		end
	end
	function Ability:CanUseAbility()
		return true
	end

	return Ability
end
local ZPTeamClasses = {}
function ClassManager:AddZPClass(ClassID, ZPClass, TeamID)
	if ZombieClass or (TeamID == TEAM_HUMANS or TeamID == TEAM_ZOMBIES) then
		ZPTeamClasses = (TeamID == TEAM_HUMANS) and ClassManager.HumanClasses or ClassManager.ZombieClasses
		ZPTeamClasses[ClassID] = ZPClass

		resource.AddFile(ZPClass.PModel)
	else
		Utils:Print(WARNING_MESSAGE, "Invalid ZP class: " .. ClassID)
	end
end
function ClassManager:GetZPClass(ID, TeamID)
	ClassManager:EnsureClasses()
	local classes = (TeamID == TEAM_HUMANS) and ClassManager.HumanClasses or ClassManager.ZombieClasses
	if classes[ID] then return classes[ID] end

	local list = {}
	for _, class in pairs(classes) do
		list[#list + 1] = class
	end
	if #list == 0 then
		for _, class in pairs(ZPTeamClasses) do
			list[#list + 1] = class
		end
	end
	if #list == 0 then return nil end
	return list[math.random(#list)]
end
function ClassManager:SetZPClass(ply, ClassID, TeamID)
	if TeamID == TEAM_HUMANS then
		ply:SetHumanClass(ClassManager:GetHumanClass(ClassID))
	else
		ply:SetZombieClass(ClassManager:GetZombieClass(ClassID))
	end
end
function ClassManager:NewHumanClass()
	return {Name = "HumanDefaultClassName",
		Description = "HumanDefaultClassDescription",
		MaxHealth = 100,
		Armor = 0,
		PModel = Model"models/player/gasmask.mdl",
		Speed = 215,
		RunSpeed = 100,
		CrouchSpeed = 0.3,
		Gravity = 1,
		Battery = 100,
		Breath = 100,
		JumpPower = 200,
		Footstep = true,
		DamageAmplifier = 1,
		FallFunction = function()return true end,
		ShouldBeEnabled = function()return true end,
		Order = 100
	}
end
function ClassManager:NewZombieClass()
	local ZombieClass = {Name = "ZombieDefaultClassName",
		Description = "ZombieDefaultClassDescription",
		MaxHealth = 2000,
		PModel = Model"models/player/zombie_classic.mdl",
		Speed = 250,
		RunSpeed = 100,
		CrouchSpeed = 0.3,
		Gravity = 1,
		Breath = 100,
		Footstep = true,
		JumpPower = 220,
		DamageAmplifier = 1,
		FallFunction = function()return true end,
		ShouldBeEnabled = function()return true end,
		Order = 100
	}
	function ZombieClass:WeaponGive(ply)
		ply:Give(ZOMBIE_KNIFE)
		ply:Give(PUSH_GRENADE)
		--ply:SelectWeapon(ZOMBIE_KNIFE)
--[[ 		timer.Simple(0, function()
			if IsValid(ply) then
				ply:SelectWeapon(ZOMBIE_KNIFE)
			end
    	end) ]]
	end
	return ZombieClass
end
function ClassManager:OpenZPClassMenu(ply, IsHuman)
--[[ 	local Pretty = {}
	local ZPClasses = IsHuman and ClassManager:GetHumanClasses() or ClassManager:GetZombieClasses()

	for ZPClassID, ZPClass in pairs(ZPClasses) do
		Pretty[ZPClassID] = {
			Description = ZPClass.Name .. " - " .. ZPClass.Description,
			PhraseKeys = {ZPClass.Name, ZPClass.Description},
			Order = ZPClass.Order
		}
	end

	net.Start("OpenBackMenu")
		net.WriteString(IsHuman and "SendHumanClass" or "SendZombieClass")
		net.WriteTable(Pretty)
		net.WriteBool(false)
	net.Send(ply) ]]
end
net.Receive("RequestAbility", function(len, ply)
	if ply:Alive() and ply:Team() ~= TEAM_SPECTATOR then
		local Ability = ply:GetZPClass().Ability
		if Ability then
			if not (ply:IsNemesis() or ply:IsSurvivor()) then
					if Ability:CanUseAbility() then
						if ply:GetAbilityPower() >= Ability.Drain then
							if Ability.DrainOnActivation then
								ply:DrainAbilityPower(Ability.Drain)
							end
							Ability:UseAction(ply)
						else
							ZP.SendPopupMessage(ply, "NoticeNotEnoughAbilityPower")
						end
					else
						ZP.SendPopupMessage(ply, "NoticeNotAllowed")
					end
				else
					ZP.SendPopupMessage(ply, "NoticeSpecialClassNotAllowed")
				end
			else
				ZP.SendPopupMessage(ply, "NoticeNoAbility")
			end
		else
			ZP.SendPopupMessage(ply, "NoticeIsNotAlive")
		end
end)
net.Receive("SendHumanClass", function(len, ply)
	ply:SetNextHumanClass(ClassManager:GetZPClass(net.ReadString(), TEAM_HUMANS))
end)
net.Receive("SendZombieClass", function(len, ply)
	ply:SetNextZombieClass(ClassManager:GetZPClass(net.ReadString(), TEAM_ZOMBIES))
end)
Commands:AddCommand("zombies", "Open zombie class menu.", function(ply, args)
	ClassManager:OpenZPClassMenu(ply, false)
end)
Commands:AddCommand("humans", "Open human class menu.", function(ply, args)
	ClassManager:OpenZPClassMenu(ply, true)
end)
net.Receive("RequestZombieMenu", function(len, ply)
	ClassManager:OpenZPClassMenu(ply, false)
end)
net.Receive("RequestHumanMenu", function(len, ply)
	ClassManager:OpenZPClassMenu(ply, true)
end)

util.AddNetworkString("RequestZombieMenu")
util.AddNetworkString("RequestHumanMenu")
util.AddNetworkString("RequestAbility")
util.AddNetworkString("SendHumanClass")
util.AddNetworkString("SendZombieClass")
