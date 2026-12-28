AddCSLuaFile()
SWEP.Base 				= "weapon_ff_knife"
SWEP.PrintName 			= "Zombie Claw"
SWEP.ViewModelFOV 		= 60
SWEP.Spawnable			= true
SWEP.Slot				= 2
SWEP.SlotPos			= 1
SWEP.ViewModel			= "models/weapons/arms/c_carrier.mdl"
SWEP.WorldModel			= ""
SWEP.HoldType 			= "fist"
SWEP.Slot = 0

local snd = table.Copy(sound.GetProperties("Weapon_Knife.Slash"))
snd.name = "Zombie.Slash"
snd.sound = {
    "zombie/zombi_swing_1.wav",
    "zombie/zombi_swing_2.wav",
    "zombie/zombi_swing_3.wav",
}
sound.Add(snd)

local snd = table.Copy(sound.GetProperties("Weapon_Knife.Hitwall"))
snd.name = "Zombie.Wall"
snd.sound = {
    "zombie/zombi_wall_1.wav",
    "zombie/zombi_wall_2.wav",
    "zombie/zombi_wall_3.wav",
}
sound.Add(snd)

local snd = table.Copy(sound.GetProperties("Weapon_Knife.Hit"))
snd.name = "Zombie.Hit"
snd.sound = {
    "zombie/zombi_attack_1.wav",
    "zombie/zombi_attack_2.wav",
    "zombie/zombi_attack_3.wav",
}
sound.Add(snd)

SWEP.MissSound 				= Sound("Zombie.Slash")
SWEP.WallSound 				= Sound("Zombie.Wall")
SWEP.HitSound 				= Sound("Zombie.Hit")
SWEP.DeploySound 			= nil

SWEP.Primary.Dist 			= 55
SWEP.Secondary.Dist 			= 58

function SWEP:Deploy() 
	local vm = self:GetOwner():GetViewModel()
	vm:SendViewModelMatchingSequence( vm:LookupSequence( "draw" ) )
	vm:SetPlaybackRate(1)
end

function SWEP:PostKnifePrimaryAttack() 
	local anim = "misscenter1"
	if self:GetRightAttack() then
		anim = "misscenter2"
	end
	self:SetRightAttack(not self:GetRightAttack())

	local vm = self:GetOwner():GetViewModel()
	vm:SendViewModelMatchingSequence( vm:LookupSequence( anim ) )

	self.Weapon:SetNextPrimaryFire( CurTime() + 0.4 )
	self.Weapon:SetNextSecondaryFire( CurTime() + 1 )
end

function SWEP:PostKnifeSecondaryAttack() 
	local anim = "hitkill1"
	local vm = self:GetOwner():GetViewModel()
	vm:SendViewModelMatchingSequence( vm:LookupSequence( anim ) )

	self.Weapon:SetNextPrimaryFire( CurTime() + 0.4 )
	self.Weapon:SetNextSecondaryFire( CurTime() + 1 )
end

function SWEP:OnSetupDataTables() 
	self.NetworkVarIntBool = self.NetworkVarIntBool + 1
	self:NetworkVar("Bool", self.NetworkVarIntBool, "RightAttack")
end

-- SWEP.KnifeAnimPrimary = ACT_VM_HITCENTER
-- SWEP.KnifeAnimSecondary = ACT_VM_MISSCENTER

-- SWEP.KnifeAnimHit =	ACT_VM_HITCENTER2

SWEP.IsZombieWep = true
SWEP.IsZombieInfectedWep = true
SWEP.NotAllowDrop = true

function SWEP:MedalOnFrag() 
	-- attacker:AddMedal(MEDAL_KNIFE)
end