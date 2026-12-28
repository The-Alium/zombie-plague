local ZP = ZombiePlague
local EXPLODE_ON_HIT_MODE = ZP.EXPLODE_ON_HIT_MODE
local ARM_ON_HIT_MODE = ZP.ARM_ON_HIT_MODE
local TIME_MODE = ZP.TIME_MODE
local Dictionary = ZP.Dictionary

SWEP.PrintName			= "Infection Grenade"
SWEP.Author			= "The Fire Fuchs"
SWEP.Instructions		= "Infects an enemy"
SWEP.Base = "weapon_base"
SWEP.Spawnable = true
SWEP.AdminOnly = true
SWEP.UseHands = true
SWEP.DrawAmmo			= true
SWEP.DrawCrosshair		= true

SWEP.Primary.ClipSize		= 1
SWEP.Primary.DefaultClip	= 1
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo		= "GrenadeHL1"

SWEP.Secondary.ClipSize		= -1
SWEP.Secondary.DefaultClip	= -1
SWEP.Secondary.Automatic	= false
SWEP.Secondary.Ammo		= "none"

SWEP.Weight			= 5
SWEP.AutoSwitchTo		= false
SWEP.AutoSwitchFrom		= false

SWEP.Slot			= 5
SWEP.SlotPos			= 5

SWEP.ViewModel			= "models/weapons/c_bugbait.mdl"
SWEP.WorldModel			= "models/weapons/w_bugbait.mdl"

SWEP.AlternateSounds = {
	"weapons/bugbait/bugbait_squeeze1.wav",
	"weapons/bugbait/bugbait_squeeze2.wav",
	"weapons/bugbait/bugbait_squeeze3.wav"
}

function SWEP:Initialize()
	self.ID = "InfectionGrenade" .. CurTime()
	self:SetHoldType("grenade")

	self.Thrown = false

	self.ProjectileMode = TIME_MODE
	self.ProjectileDelay = 2.5
	timer.Create("SetIdle" .. CurTime(), 0.1, 1, function()
		if IsValid(self) then
			self:SendWeaponAnim(ACT_VM_IDLE)
		end
	end)
end

function SWEP:CanPrimaryAttack()
	return self:Clip1() > 0 and not self.Thrown
end

function SWEP:PrimaryAttack()
	if not self:CanPrimaryAttack() then return end

	self.Thrown = true
	self:TakePrimaryAmmo(1)
	self:SetNextPrimaryFire(CurTime() + 1)
	self:SetNextSecondaryFire(CurTime() + 1)

	self:SendWeaponAnim(ACT_VM_THROW)
	if IsValid(self:GetOwner()) then
		self:GetOwner():SetAnimation(PLAYER_ATTACK1)
	end

	if SERVER then
		if not self:ShootGrenade() then
			-- Nothing was actually thrown: give the grenade back
			self.Thrown = false
			self:SetClip1(self.Primary.ClipSize)
			self:SetNextPrimaryFire(CurTime() + 0.5)
			return
		end

		timer.Create(self:WeaponStripIdentifier(), 0.3, 1, function()
			if not IsValid(self) then return end

			local Owner = self:GetOwner()
			if IsValid(Owner) then
				Owner:StripWeapon(self:GetClass())
			else
				self:Remove()
			end
		end)
	end
end

function SWEP:SecondaryAttack()
--[[ 	if not self.Reloading then
		self.ProjectileMode = (self.ProjectileMode + 1) % 3

		self.Weapon:SendWeaponAnim(ACT_VM_SECONDARYATTACK)

		if CLIENT then
			local RandomSound, k = table.Random(self.AlternateSounds)
			self:EmitSound(RandomSound)

			if self.ProjectileMode == EXPLODE_ON_HIT_MODE then
				notification.AddLegacy(Dictionary:GetPhrase("ZPGrenadeExplodeOnHit"), NOTIFY_GENERIC, 5)
			elseif self.ProjectileMode == ARM_ON_HIT_MODE then
				local FormatedString = string.format(Dictionary:GetPhrase("ZPGrenadeArmOnHit"), self.ProjectileDelay)
				notification.AddLegacy(FormatedString, NOTIFY_GENERIC, 5)
			elseif self.ProjectileMode == TIME_MODE then
				local FormatedString = string.format(Dictionary:GetPhrase("ZPGrenadeTimeMode"), self.ProjectileDelay)
				notification.AddLegacy(FormatedString, NOTIFY_GENERIC, 5)
			end
		end
	end ]]

	return true
end

function SWEP:Reload()
	-- No reloading once the grenade is thrown
	if self.Thrown then return end

	local Owner = self:GetOwner()
	if not IsValid(Owner) then return end
	if (self:Clip1() == self.Primary.ClipSize or Owner:GetAmmoCount(self.Primary.Ammo) <= 0) then return end
	local TimeToReload = 2

	self.Reloading = true
	self:SetNextPrimaryFire(CurTime() + TimeToReload)
	self:DefaultReload(ACT_VM_DRAW)
	timer.Create(self:WeaponReloadIdentifier(), TimeToReload, 1, function()
		if IsValid(self) then
			self.Reloading = false
		end
	end)
end

-- Thanks https://wiki.facepunch.com/gmod/Chair_Throwing_Gun
-- Server only. Returns true if the grenade was actually thrown.
-- (Taking the ammo is now done in PrimaryAttack, not here.)
function SWEP:ShootGrenade()
	if CLIENT then return false end

	local Owner = self:GetOwner()
	if not IsValid(Owner) then return false end

	local Ent = ents.Create("zp_infection_grenade")
	if not IsValid(Ent) then return false end

	Ent:SetOwner(Owner)
	Ent:SetMode(self.ProjectileMode)
	Ent:SetExplosionDelay(self.ProjectileDelay)
	if self.ProjectileMode == TIME_MODE then
		Ent:Arm()
	end

	local Aimvec = Owner:GetAimVector()
	local Pos = Aimvec * 2
	Pos:Add(Owner:EyePos())
	Ent:SetPos(Pos)
	Ent:Spawn()

	local Phys = Ent:GetPhysicsObject()
	if not IsValid(Phys) then
		Ent:Remove()
		return false
	end

	Aimvec:Mul(1050)
	--Aimvec:Add(VectorRand(-10, 10))
	Phys:ApplyForceCenter( Aimvec )

	return true
end

function SWEP:WeaponReloadIdentifier()
	return self.ID .. "Reload"
end

function SWEP:WeaponStripIdentifier()
	return self.ID .. "Strip"
end

function SWEP:Deploy()
	if self:Clip1() == 0 and not self.Reloading and not self.Thrown then
		self:Reload()
	end

	timer.Create("SetIdle" .. CurTime(), 0.1, 1, function()
		if IsValid(self) then
			self:SendWeaponAnim(ACT_VM_IDLE)
		end
	end)

	return true
end

function SWEP:Holster()
	self.Reloading = false
	-- Only the reload timer is removed; the strip timer must keep running
	-- so a thrown grenade is always removed even if the player switches weapon.
	timer.Remove(self:WeaponReloadIdentifier())

	return true
end
