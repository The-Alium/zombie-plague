SWEP.PrintName             = "Shield"
SWEP.Spawnable             = false
SWEP.AdminSpawnable        = false

SWEP.Slot                  = 3
SWEP.SlotPos               = 3

SWEP.Primary.ClipSize      = 200
SWEP.Primary.DefaultClip   = 200
SWEP.Primary.Automatic     = false
SWEP.Primary.Ammo          = ""

SWEP.Secondary.ClipSize    = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic   = false
SWEP.Secondary.Ammo        = ""

SWEP.ShieldMaxHealth       = 200
SWEP.ShieldDamageTaken     = 0
SWEP.ShieldMaterialName    = "sck_doorshield_shelvesmetal"

if CLIENT then
	SWEP.DrawWeaponInfoBox = false

	local shieldMaterial

	function SWEP:GetShieldMaterial()
		if not shieldMaterial then
			shieldMaterial = CreateMaterial(self.ShieldMaterialName, "VertexLitGeneric", {
				["$basetexture"]          = "models/props/cs_office/shelves_metal",
				["$basetexturetransform"] = "center 0.5 0.5 scale 0.74 1.10 rotate 180 translate 1.58 0.96",
				["$model"]                = 1,
			})
		end
		return shieldMaterial
	end
end

SWEP.HoldType = "duel"
SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/c_physcannon.mdl"
SWEP.WorldModel = "models/shells/shell_57.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = true
SWEP.UseHands = false
SWEP.ViewModelBoneMods = {
	["Base"] = { scale = Vector(0.01, 0.01, 0.01), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["Base_A"] = { scale = Vector(0.101, 0.101, 0.101), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["Doodad_4"] = { scale = Vector(0.01, 0.01, 0.01), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["Prong_A"] = { scale = Vector(0.01, 0.01, 0.01), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["Prong_B"] = { scale = Vector(0.01, 0.01, 0.01), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) }
}

SWEP.SCKMaterials = {}

SWEP.IronSightsPos = Vector(0, 0, 0)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.VElements = {
	["element_name"] = { type = "Model", model = "models/props_doors/door03_slotted_left.mdl", bone = "Base", rel = "", pos = Vector(0.826, -5.211, -32.883), angle = Angle(90.779, -90.036, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = true, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

SWEP.WElements = {
	["element_name"] = { type = "Model", model = "models/props_doors/door03_slotted_left.mdl", bone = "ValveBiped.Bip01_L_Hand", rel = "", pos = Vector(3.372, 0.415, -1.71), angle = Angle(0.67, -171.901, 0), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

include("sck_base.lua")

local BaseInitialize = SWEP.Initialize

function SWEP:Initialize()
	self:SetHoldType(self.HoldType)

	self.ShieldDamageTaken = 0

	if CLIENT then
		self:GetShieldMaterial()
		self.WElements["element_name"].material = self.ShieldMaterialName
	end

	BaseInitialize(self)

	if SERVER then
		self:SetupShieldHook()
	end
end

function SWEP:Holster()

	if CLIENT and IsValid(self:GetOwner()) then
		local vm = self:GetOwner():GetViewModel()
		if IsValid(vm) then
			self:ResetBonePositions(vm)
		end
	end

	return true
end

function SWEP:Deploy()
	if CLIENT then
		self:GetShieldMaterial()

		local vm = self.Owner:GetViewModel()
		if IsValid(vm) then
			vm:SetMaterial(self.ShieldMaterialName)
		end
	end

	return true
end

function SWEP:SetupShieldHook()
	local hookName = "SCK_DoorShield_" .. self:EntIndex()
	self.ShieldHookName = hookName

	hook.Add("EntityTakeDamage", hookName, function(target, dmginfo)
		if not IsValid(self) then
			hook.Remove("EntityTakeDamage", hookName)
			return
		end

		if not IsValid(target) or not target:IsPlayer() then return end
		if target:GetActiveWeapon() ~= self then return end -- щит захищає, лише коли активно тримається в руках

		local attacker = dmginfo:GetAttacker()
		local sourcePos

		if attacker:IsPlayer() and attacker:Team() == target:Team() then return end

		if IsValid(attacker) and attacker:IsPlayer() then
			sourcePos = attacker:GetPos()
		elseif dmginfo:GetDamagePosition() and dmginfo:GetDamagePosition() ~= vector_origin then
			sourcePos = dmginfo:GetDamagePosition()
		else
			local force = dmginfo:GetDamageForce()
			if force:LengthSqr() > 0 then
				sourcePos = target:GetPos() - force:GetNormalized() * 64
			else
				sourcePos = target:GetPos() - target:GetForward() * 64 -- невідомо звідки - вважаємо спереду
			end
		end

		local toSource = sourcePos - target:GetPos()
		toSource.z = 0
		if toSource:LengthSqr() < 1 then return end
		toSource:Normalize()

		local forward = target:GetForward()
		forward.z = 0
		forward:Normalize()

		local dot = forward:Dot(toSource)
		local dmg = dmginfo:GetDamage()

		if dot > 0 then
			dmginfo:SetDamage(0)

			self:TakePrimaryAmmo(math.ceil(dmg/2.5))
			self:SparkEffect(target)
			self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)
			if self:Clip1() <= 0 then
				self:BreakShield(target)
			end

			return true
		end
	end)
end

function SWEP:SparkEffect(target)
	local pos = target:GetPos() + Vector(0, 0, 40) - target:GetForward() * 10

	local ed = EffectData()
	ed:SetOrigin(pos)
	ed:SetNormal(target:GetForward())
	ed:SetMagnitude(1)
	ed:SetScale(1)
	util.Effect("Sparks", ed)

	target:EmitSound("physics/metal/metal_solid_impact_bullet1.wav", 45)
end

function SWEP:BreakShield(owner)
	if not IsValid(self) then return end

	local ed = EffectData()
	ed:SetOrigin(owner:GetPos() + Vector(0, 0, 40))
	ed:SetMagnitude(2)
	ed:SetScale(2)
	util.Effect("Sparks", ed)

	owner:EmitSound("physics/wood/wood_crate_break1.wav", 80, 90)

	if self.ShieldHookName then
		hook.Remove("EntityTakeDamage", self.ShieldHookName)
	end

	if IsValid(owner) then
		owner:StripWeapon(self:GetClass())
	end
end

function SWEP:OnRemove()
	if SERVER and self.ShieldHookName then
		hook.Remove("EntityTakeDamage", self.ShieldHookName)
	end

	self:Holster()
end

function SWEP:PrimaryAttack()
	self:SetNextPrimaryFire(CurTime() + 0.2)
end

function SWEP:SecondaryAttack()
end
