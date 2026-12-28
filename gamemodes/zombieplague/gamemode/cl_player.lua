local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES
local NIGHTVISION_COLOR = ZP.NIGHTVISION_COLOR
local PlayerManager = ZP.PlayerManager
local Dictionary = ZP.Dictionary

local PLAYER = FindMetaTable("Player")

function PLAYER:SetAmmoPacks(AmmoPacks)
	self.AmmoPacks = AmmoPacks
end
function PLAYER:GetAmmoPacks()
	return self.AmmoPacks or 0
end
function PLAYER:SetBattery(Battery)
	self.Battery = Battery
end
function PLAYER:GetBattery()
	return self.Battery or self:GetMaxBatteryCharge()
end
function PLAYER:SetMaxBatteryCharge(MaxCharge)
	self.MaxCharge = MaxCharge
end
function PLAYER:GetMaxBatteryCharge()
	return self.MaxCharge or 100
end
function PLAYER:SetZombieClass(ZombieClass)
	self.ZombieClass = ZombieClass
end
function PLAYER:GetZombieClass()
	return self.ZombieClass or ""
end
function PLAYER:SetHumanClass(HumanClass)
	self.HumanClass = HumanClass
end
function PLAYER:GetHumanClass()
	return self.HumanClass or ""
end
function PLAYER:SetNemesis(Nemesis)
	self.Nemesis = Nemesis
end
function PLAYER:IsNemesis()
	return self.Nemesis
end
function PLAYER:SetSurvivor(Survivor)
	self.Survivor = Survivor
end
function PLAYER:IsSurvivor()
	return self.Survivor
end
function PLAYER:IsZombie()
	return self:Team() == TEAM_ZOMBIES
end
function PLAYER:IsHuman()
	return self:Team() == TEAM_HUMANS
end
function PLAYER:GetZPClass()
	if self:IsNemesis() then
		return Dictionary:GetPhrase("Nemesis")
	end
	if self:IsSurvivor() then
		return Dictionary:GetPhrase("Survivor")
	end
	if self:Team() == TEAM_ZOMBIES then
		return Dictionary:GetPhrase(self:GetZombieClass())
	end
	if self:Team() == TEAM_HUMANS then
		return Dictionary:GetPhrase(self:GetHumanClass())
	end
	return ""
end
local Nightvision = false
function ZP.SetNightvision(TNightvision)
	Nightvision = TNightvision
end
function ZP.IsNightvisionOn()
	return Nightvision
end
function PLAYER:GetNightvisionColor()
	if self:IsNemesis() then
		return Color(255, 0, 0)
	end
	if self:IsSurvivor() then
		return Color(0, 0, 255)
	end
	return NIGHTVISION_COLOR
end
function PLAYER:SetLight(Light)
	self.Light = Light
end
function PLAYER:GetLight()
	return self.Light
end
function PLAYER:SetFootstep(Footstep)
	self.Footstep = Footstep
end
function PLAYER:GetFootstep()
	return self.Footstep
end

function PLAYER:SetAbilityPower(AbilityPower)
	self.AbilityPower = AbilityPower
end
function PLAYER:GetAbilityPower()
	return self.AbilityPower or -1
end

function PLAYER:SetMaxAbilityPower(MaxAbilityPower)
	self.MaxAbilityPower = MaxAbilityPower
end
function PLAYER:GetMaxAbilityPower()
	return self.MaxAbilityPower or -1
end

function PLAYER:SetBreath(Breath)
	self.Breath = Breath
end
function PLAYER:GetBreath()
	return self.Breath or 100
end

function PLAYER:SetMaxBreath(MaxBreath)
	self.MaxBreath = MaxBreath
end
function PLAYER:GetMaxBreath()
	return self.MaxBreath or 100
end

function PLAYER:SetScreenFilter(ScreenFilter)
	self.ScreenFilter = ScreenFilter
end
function PLAYER:GetScreenFilter()
	return self.ScreenFilter
end

function PLAYER:SetPoints(Points)
	self.Points = Points
end
function PLAYER:GetPoints()
	return self.Points or 0
end

hook.Add("PlayerStartVoice", "ZPStartTalking", function(ply)
	if ply == LocalPlayer() then
		net.Start("SendVoice")
			net.WriteBool(true)
		net.SendToServer()
	end
end)
hook.Add("PlayerEndVoice", "ZPStartTalking", function(ply)
	if ply == LocalPlayer() then
		net.Start("SendVoice")
			net.WriteBool(false)
		net.SendToServer()
	end
end)

local function ReadPlayerPayload()
	return PlayerManager:DiscoverPlayerByTextID(net.ReadString())
end

net.Receive("SendAmmoPacks", function()
	local ply = ReadPlayerPayload()
	local packs = net.ReadInt(32)
	if IsValid(ply) then
		ply:SetAmmoPacks(packs)
	end
end)
net.Receive("SendBatteryCharge", function()
	local ply = ReadPlayerPayload()
	local battery = net.ReadFloat()
	if IsValid(ply) then
		ply:SetBattery(battery)
	end
end)
net.Receive("SendMaxBatteryCharge", function()
	local ply = ReadPlayerPayload()
	local maxCharge = net.ReadFloat()
	if IsValid(ply) then
		ply:SetMaxBatteryCharge(maxCharge)
	end
end)
net.Receive("SendZombieClass", function()
	local ply = ReadPlayerPayload()
	local className = net.ReadString()
	if IsValid(ply) then
		ply:SetZombieClass(className)
	end
end)
net.Receive("SendHumanClass", function()
	local ply = ReadPlayerPayload()
	local className = net.ReadString()
	if IsValid(ply) then
		ply:SetHumanClass(className)
	end
end)
net.Receive("SendNemesis", function()
	local ply = ReadPlayerPayload()
	local isNemesis = net.ReadBool()
	if IsValid(ply) then
		ply:SetNemesis(isNemesis)
	end
end)
net.Receive("SendSurvivor", function()
	local ply = ReadPlayerPayload()
	local isSurvivor = net.ReadBool()
	if IsValid(ply) then
		ply:SetSurvivor(isSurvivor)
	end
end)
net.Receive("SendFoostep", function()
	local ply = ReadPlayerPayload()
	local footstep = net.ReadBool()
	if IsValid(ply) then
		ply:SetFootstep(footstep)
	end
end)
net.Receive("SendNightvision", function()
	ZP.SetNightvision(net.ReadBool())
end)
net.Receive("SendLight", function()
	local ply = ReadPlayerPayload()
	local hasLight = net.ReadBool()
	local light = hasLight and net.ReadColor() or nil
	if IsValid(ply) then
		ply:SetLight(light)
	end
end)
net.Receive("SendAbilityPower", function()
	local ply = ReadPlayerPayload()
	local power = net.ReadInt(16)
	if IsValid(ply) then
		ply:SetAbilityPower(power)
	end
end)
net.Receive("SendMaxAbilityPower", function()
	local ply = ReadPlayerPayload()
	local maxPower = net.ReadInt(16)
	if IsValid(ply) then
		ply:SetMaxAbilityPower(maxPower)
	end
end)
net.Receive("SendBreath", function()
	local ply = ReadPlayerPayload()
	local breath = net.ReadFloat()
	if IsValid(ply) then
		ply:SetBreath(breath)
	end
end)
net.Receive("SendMaxBreath", function()
	local ply = ReadPlayerPayload()
	local maxBreath = net.ReadFloat()
	if IsValid(ply) then
		ply:SetMaxBreath(maxBreath)
	end
end)
net.Receive("SendScreenFilter", function()
	local ply = ReadPlayerPayload()
	local hasFilter = net.ReadBool()
	local filter = hasFilter and net.ReadColor() or nil
	if IsValid(ply) then
		ply:SetScreenFilter(filter)
	end
end)
net.Receive("SendPoints", function()
	local ply = ReadPlayerPayload()
	local points = net.ReadInt(32)
	if IsValid(ply) then
		ply:SetPoints(points)
	end
end)

net.Receive("PlayerFlinchNet", function()
	
	local permission = net.ReadBool()
	if permission then
		local ply = net.ReadEntity()
		if not IsValid( ply ) then return end

		local anims = {
			ACT_FLINCH_HEAD,
			ACT_FLINCH_STOMACH,
			ply:GetSequenceActivity(ply:LookupSequence("flinch_shoulder_l")),
			ply:GetSequenceActivity(ply:LookupSequence("flinch_shoulder_r")),
			ply:GetSequenceActivity(ply:LookupSequence("flinch_01")),
			ply:GetSequenceActivity(ply:LookupSequence("flinch_02"))
		}
		
		ply:AnimRestartGesture(GESTURE_SLOT_FLINCH, anims[math.random(#anims)], true)

		
	end


end)