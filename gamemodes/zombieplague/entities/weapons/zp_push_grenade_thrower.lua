--AddCSLuaFile("sck_base.lua")

local ZP = ZombiePlague
local EXPLODE_ON_HIT_MODE = ZP.EXPLODE_ON_HIT_MODE
local ARM_ON_HIT_MODE = ZP.ARM_ON_HIT_MODE
local TIME_MODE = ZP.TIME_MODE
local Dictionary = ZP.Dictionary

include( "sck_base.lua" )

SWEP.PrintName			= "Push Grenade"
SWEP.Author			= "DenDi85"
SWEP.Instructions		= "Pushes an enemy"
SWEP.Base = "weapon_base"
SWEP.Spawnable = true
SWEP.AdminOnly = true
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

SWEP.AutoSwitchTo		= false
SWEP.AutoSwitchFrom		= false

SWEP.Weight			= 0

SWEP.Slot			= 1
SWEP.SlotPos			= 5

SWEP.AlternateSounds = {
	"weapons/bugbait/bugbait_squeeze1.wav",
	"weapons/bugbait/bugbait_squeeze2.wav",
	"weapons/bugbait/bugbait_squeeze3.wav"
}


SWEP.HoldType = "grenade"
SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/c_bugbait.mdl"
SWEP.WorldModel = "models/shells/shell_9mm.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = true
SWEP.UseHands = true
SWEP.ViewModelBoneMods = {
	["ValveBiped.cube"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(28.35, 47.351, -35.538) },
	["ValveBiped.cube1"] = { scale = Vector(1.028, 1.028, 1.028), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.cube2"] = { scale = Vector(0.932, 0.932, 0.932), pos = Vector(-3.322, -0.35, 0), angle = Angle(-169.272, 0, 0) },
	["ValveBiped.cube3"] = { scale = Vector(0.01, 0.01, 0.01), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}

SWEP.SCKMaterials = {}

SWEP.IronSightsPos = Vector(-0.28, 0, 0)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.VElements = {
	["models/Gibs/Antlion_gib_Large_2.mdl"] = { type = "Model", model = "models/Gibs/Antlion_gib_Large_2.mdl", bone = "ValveBiped.cube3", rel = "", pos = Vector(0.716, -1.603, -1.136), angle = Angle(-61.987, 2.505, 92.477), size = Vector(0.143, 0.143, 0.143), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "models/headcrab/allinonebacup2", skin = 0, bodygroup = {} },
	["models/gibs/antlion_worker_gibs_head.mdl"] = { type = "Model", model = "models/gibs/antlion_worker_gibs_head.mdl", bone = "ValveBiped.cube3", rel = "", pos = Vector(-1.662, 0.082, 3.146), angle = Angle(-57.514, 14.241, -84.535), size = Vector(0.15, 0.15, 0.15), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} },
	["models/weapons/w_eq_fraggrenade.mdl"] = { type = "Model", model = "models/weapons/w_eq_fraggrenade.mdl", bone = "ValveBiped.cube3", rel = "", pos = Vector(0.8, 3.99, 0), angle = Angle(38.007, -171.035, 83.41), size = Vector(1.368, 1.368, 1.368), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "models/vortigaunt/vortigaunt_base", skin = 0, bodygroup = {} }
}

SWEP.WElements = {
	["models/Gibs/Antlion_gib_Large_2.mdl"] = { type = "Model", model = "models/Gibs/Antlion_gib_Large_2.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(2.156, 3.367, -1.791), angle = Angle(-89.127, -39.158, 67.831), size = Vector(0.143, 0.143, 0.143), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "models/headcrab/allinonebacup2", skin = 0, bodygroup = {} },
	["models/gibs/antlion_worker_gibs_head.mdl"] = { type = "Model", model = "models/gibs/antlion_worker_gibs_head.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(1.761, -2.422, 0.489), angle = Angle(-5.291, -85.486, -178.877), size = Vector(0.163, 0.163, 0.163), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} },
	["models/weapons/w_eq_fraggrenade.mdl"] = { type = "Model", model = "models/weapons/w_eq_fraggrenade.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(2.15, 0.749, 3.575), angle = Angle(-0.191, 84.096, 180), size = Vector(1.368, 1.368, 1.368), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "models/vortigaunt/vortigaunt_base", skin = 0, bodygroup = {} }
}

local BaseInitialize = SWEP.Initialize

function SWEP:Initialize()

	self.ID = "InfectionGrenade" .. CurTime()
	self:SetHoldType("grenade")

	self.ProjectileMode = TIME_MODE
	self.ProjectileDelay = 2

	self:SetHoldType( self.HoldType )

	BaseInitialize( self )

end

--[[ function SWEP:Initialize()

		if CLIENT then

		-- Create a new table for every weapon instance
		self.VElements = table.FullCopy( self.VElements )
		self.WElements = table.FullCopy( self.WElements )
		self.ViewModelBoneMods = table.FullCopy( self.ViewModelBoneMods )

		self:CreateModels(self.VElements) -- create viewmodels
		self:CreateModels(self.WElements) -- create worldmodels

		-- init view model bone build function
		if IsValid(self:GetOwner()) then
			local vm = self:GetOwner():GetViewModel()
			if IsValid(vm) then
				self:ResetBonePositions(vm)

				-- Necrossin: Beware, this is old and terrible! Please use PostDrawViewModel and stuff to handle this

				-- Init viewmodel visibility
				if (self.ShowViewModel == nil or self.ShowViewModel) then
					vm:SetColor(Color(255,255,255,255))
				else
					-- we set the alpha to 1 instead of 0 because else ViewModelDrawn stops being called
					vm:SetColor(Color(255,255,255,1))
					-- ^ stopped working in GMod 13 because you have to do Entity:SetRenderMode(1) for translucency to kick in
					-- however for some reason the view model resets to render mode 0 every frame so we just apply a debug material to prevent it from drawing
					vm:SetMaterial("Debug/hsv")
				end
			end
		end

	end

end ]]
function SWEP:PrimaryAttack()
	if not self:CanPrimaryAttack() then return end

	self:SendWeaponAnim(ACT_VM_THROW)
	if IsValid(self:GetOwner()) then
		self:GetOwner():SetAnimation(PLAYER_ATTACK1)
	end
	self:ShootGrenade(false)

	if SERVER then
		timer.Create(self:WeaponReloadIdentifier(), 0.3, 1, function()
			if IsValid(self) and IsValid(self:GetOwner()) then
				if self:Clip1() <= 0 then
					self:GetOwner():StripWeapon(self:GetClass())
				else
					self:SendWeaponAnim(ACT_VM_IDLE)
				end
			end
		end)
	end
end

function SWEP:SecondaryAttack()
	if not self:CanPrimaryAttack() then return end

	self:SendWeaponAnim(ACT_VM_THROW)
	if IsValid(self:GetOwner()) then
		self:GetOwner():SetAnimation(PLAYER_ATTACK1)
	end
	self:ShootGrenade(true)

	if SERVER then
		timer.Create(self:WeaponReloadIdentifier(), 0.3, 1, function()
			if IsValid(self) and IsValid(self:GetOwner()) then
				if self:Clip1() <= 0 then
					self:GetOwner():StripWeapon(self:GetClass())
				else
					self:SendWeaponAnim(ACT_VM_IDLE)
				end
			end
		end)
	end
end

function SWEP:Reload()
	return true
end

-- Thanks https://wiki.facepunch.com/gmod/Chair_Throwing_Gun
function SWEP:ShootGrenade(weak)
	local Owner = self:GetOwner()

	if weak == nil then weak = false end

	if not Owner:IsValid() then return end

	if CLIENT then return end

	local Ent = ents.Create("zp_push_grenade")
	Ent:SetOwner(Owner)

	if not Ent:IsValid() then return end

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
	if not Phys:IsValid() then
		Ent:Remove()
		return
	end
	
	local power = 100
	if weak == false then power = power * 10 end
	Aimvec:Mul(power)
	--Aimvec:Add(VectorRand(-10, 10))
	Phys:ApplyForceCenter( Aimvec )

	self:TakePrimaryAmmo(1)
end

function SWEP:WeaponReloadIdentifier()
	return self.ID .. "Reload"
end

function SWEP:Deploy()
	local owner = self:GetOwner()
	if IsValid(owner) and CurTime() < owner:GetNW2Float("ZP_NoAutoSwitchTime", 0) then
		return false
	end

	if SERVER then
		if self:Clip1() == 0 and not self.Reloading then
			self:Remove()
		end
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
	timer.Remove(self:WeaponReloadIdentifier())

	return true
end