AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "zp_grenade_base"
ENT.PrintName = "Zombie Plague Infection Grenade"
ENT.Author = "The Fire Fuchs"
ENT.Category = "Zombie Plague"
ENT.Mode = EXPLODE_ON_HIT_MODE

local EXPLODE_RADIUS_SQR = 20000
local EXPLODE_RADIUS = math.sqrt(EXPLODE_RADIUS_SQR)

local SLAM_CLASSES = {
	["npc_satchel"] = true,
	["npc_tripmine"] = true,
}

local function GetSlamOwner(slam)
	local owner = slam:GetOwner()
	if IsValid(owner) then return owner end

	for _, var in ipairs({"m_hOwner", "m_hThrower"}) do
		local v = slam:GetInternalVariable(var)
		if IsValid(v) then return v end
	end

	return nil
end

local function DetonateSlam(slam, fallbackAttacker)
	if not IsValid(slam) then return end

	local pos = slam:GetPos()
	local owner = GetSlamOwner(slam)
	local attacker = IsValid(owner) and owner or fallbackAttacker

	local fx = EffectData()
	fx:SetOrigin(pos)
	util.Effect("Explosion", fx, true, true)

	util.BlastDamage(slam, IsValid(attacker) and attacker or slam, pos, 200, 150)
	slam:Remove()
end

function ENT:Initialize()
	self.BaseClass.Initialize(self)

	self:SetModel("models/weapons/w_bugbait.mdl")

	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)

	if SERVER then
		local color = Color(0, 130, 0)
		self.Trail = util.SpriteTrail(self, 0, color, true, 5, 1, 1, 1 / (15 + 1) * 0.5, "trails/plasma")
	end
end

function ENT:Explode()
	local Ply = self:GetOwner()
	local pos = self:GetPos()

	self:EmitSound("weapons/bugbait/bugbait_impact1.wav",100, 50, 1,CHAN_AUTO, SND_NOFLAGS, 12)
	self:EmitSound("hl1/ambience/port_suckin1.wav",100, 150, 1,CHAN_AUTO, SND_NOFLAGS, 12)
	self:EmitSound("physics/nearmiss/whoosh_huge2.wav",100, 50, 1,CHAN_AUTO, SND_NOFLAGS, 12)
	ParticleEffectManager:EmitExplosion(50, Color(0, 130, 0), pos)

	for Key, AliveHuman in pairs(RoundManager:GetAliveHumans()) do
		if self:Visible(AliveHuman) && pos:DistToSqr(AliveHuman:GetPos()) <= EXPLODE_RADIUS_SQR and !AliveHuman:IsSurvivor() then
			if !RoundManager:LastHuman() && !RoundManager:IsSpecialRound() then
				InfectionManager:Infect(AliveHuman, Ply)
			else
				AliveHuman:TakeDamage(10000, Ply, self)
			end
		end
	end

	for _, ent in ipairs(ents.FindInSphere(pos, EXPLODE_RADIUS)) do
		if SLAM_CLASSES[ent:GetClass()] then
			DetonateSlam(ent, Ply)
		end
	end

	self:Remove()
end

function ENT:OnHit()
	if !self.Armed then
		self:EmitSound("weapons/bugbait/bugbait_impact3.wav")
	end
end
