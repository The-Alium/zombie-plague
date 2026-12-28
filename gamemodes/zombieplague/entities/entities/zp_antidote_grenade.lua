local ZP = ZombiePlague
local HUMANS_COLOR = ZP.HUMANS_COLOR
local EXPLODE_ON_HIT_MODE = ZP.EXPLODE_ON_HIT_MODE
local RoundManager = ZP.RoundManager
local InfectionManager = ZP.InfectionManager
local ParticleEffectManager = ZP.ParticleEffectManager

AddCSLuaFile()

ENT.Type = "anim"
ENT.Base = "zp_grenade_base"
ENT.PrintName = "Zombie Plague Antidote Grenade"
ENT.Author = "The Fire Fuchs"
ENT.Category = "Zombie Plague"
ENT.Mode = EXPLODE_ON_HIT_MODE

function ENT:Initialize()
	self.BaseClass.Initialize(self)

	self:SetModel("models/Items/battery.mdl")
end

function ENT:Explode()
	local Ply = self:GetOwner()
	self:EmitSound("items/medshot4.wav")
	ParticleEffectManager:EmitExplosion(50, HUMANS_COLOR, self:GetPos())

	if not RoundManager:IsSpecialRound() and not RoundManager:LastZombie() then
		local AliveZombies = RoundManager:GetAliveZombies()
		for Key = 1, #AliveZombies do
			local AliveZombie = AliveZombies[Key]
			if #RoundManager:GetAliveZombies() == 1 then break end
			if self:Visible(AliveZombie) and self:GetPos():DistToSqr(AliveZombie:GetPos()) <= 20000 and not AliveZombie:IsNemesis() then
				InfectionManager:Cure(AliveZombie, Ply)
				Ply:GiveAmmoPacks(cvars.Number("zp_ap_cure_zombie", 3))
			end
		end
	end

	self:Remove()
end

function ENT:OnHit()
	if not self.Armed then
		self:EmitSound("weapons/shotgun/shotgun_empty.wav")
	end
end