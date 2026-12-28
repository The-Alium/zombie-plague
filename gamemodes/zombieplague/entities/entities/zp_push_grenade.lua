local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local EXPLODE_ON_HIT_MODE = ZP.EXPLODE_ON_HIT_MODE

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "zp_grenade_base"
ENT.PrintName = "Zombie Plague Push Grenade"
ENT.Author = "The Fire Fuchs"
ENT.Category = "Zombie Plague"
ENT.Mode = EXPLODE_ON_HIT_MODE

function ENT:Initialize()
	self.BaseClass.Initialize(self)

	self:SetModel("models/weapons/w_eq_fraggrenade.mdl")
	self:SetMaterial("models/vortigaunt/vortigaunt_base")
	self:SetModelScale(1.5)

	if SERVER then
		local color = Color(255, 255, 100)
		self.Trail = util.SpriteTrail(self, 0, color, true, 5, 1, 1, 1 / (15 + 1) * 0.5, "trails/plasma")

		local phys = self:GetPhysicsObject()
		phys:SetMass(1)
		phys:SetDamping(0,13)
	end
end

function ENT:Explode()
	local Ply = self:GetOwner()
	local pos = self:GetPos()
	local radius = 200
	local force = 485

	self:EmitSound("weapons/physcannon/energy_sing_explosion2.wav", 100, 100, 1, CHAN_WEAPON)

	local effectdata = EffectData()
	effectdata:SetOrigin(pos)
	util.Effect("zp_push_smoke", effectdata)

	-- Push players
	if SERVER then
		local NearbyEnts = ents.FindInSphere(pos, radius)
		for i = 1, #NearbyEnts do
			local ent = NearbyEnts[i]
			if IsValid(ent) and ent:IsPlayer() and ent:Alive() then
				if ent:Team() == TEAM_HUMANS or ent == Ply then
					local dir = (ent:GetPos() - pos):GetNormalized()
					dir.z = math.max(dir.z, 1) 
					dir = dir:GetNormalized()
					
					ent:SetVelocity(dir * force)
				end
			end
		end
	end

	self:Remove()
end

function ENT:OnHit()
	if not self.Armed then
		self:EmitSound("weapons/bugbait/bugbait_impact3.wav")
	end
end