local ZP = ZombiePlague
local EXPLODE_ON_HIT_MODE = ZP.EXPLODE_ON_HIT_MODE
local ARM_ON_HIT_MODE = ZP.ARM_ON_HIT_MODE

AddCSLuaFile()


ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Zombie Plague Base Grenade"
ENT.Author = "The Fire Fuchs"
ENT.Category = "Zombie Plague"
ENT.Mode = EXPLODE_ON_HIT_MODE

ENT.CountSound =  {
	"weapons/bugbait/bugbait_squeeze1.wav",
	"weapons/bugbait/bugbait_squeeze2.wav",
	"weapons/bugbait/bugbait_squeeze3.wav"
}

function ENT:Initialize()
    local Self = self
    self:SetModel("models/Items/grenadeAmmo.mdl")
    self:PhysicsInit(SOLID_VPHYSICS)
    self:SetMoveType(MOVETYPE_VPHYSICS)
    self:SetSolid(SOLID_VPHYSICS)
    self:SetExplosionDelay(0)

end
function ENT:PhysicsCollide(Data, Phys)
    if self.Mode == EXPLODE_ON_HIT_MODE then
        self:Explode()
    elseif self.Mode == ARM_ON_HIT_MODE then
        self:OnHit()
        self:Arm()
    end
end
function ENT:SetMode(Mode)
    self.Mode = Mode
end
function ENT:SetExplosionDelay(ExplosionDelay)
    self.ExplosionDelay = ExplosionDelay
end
function ENT:OnHit()
end
function ENT:GetExplosionDelay()
    return self.ExplosionDelay
end
function ENT:Explode()
    self:Remove()
end
function ENT:Arm()
    self.Armed = true

    local TimerID = "ZPGrenade" .. self:EntIndex()

    if not self.Timer then
        local explodeDelay = self:GetExplosionDelay()
        if not explodeDelay or explodeDelay <= 0 then
            explodeDelay = 3
        end

        timer.Create(TimerID .. "_explode", explodeDelay, 1, function()
            if IsValid(self) then
                self:Explode()
            end
        end)

        local delay = math.max(0.2, math.min(1.0, explodeDelay / 4))
        timer.Create(TimerID .. "_beep", delay, 0, function()
            if not IsValid(self) then
                timer.Remove(TimerID .. "_beep")
                return
            end

            local timeLeft = timer.TimeLeft(TimerID .. "_explode")
            if not timeLeft or timeLeft <= 0.15 then
                timer.Remove(TimerID .. "_beep")
                return
            end

            self:EmitSound(self.CountSound[3], 100, math.random(60,120))

            delay = delay * 0.75
            if delay < 0.1 then delay = 0.1 end

            timer.Adjust(TimerID .. "_beep", delay, 0)
        end)

        self.Timer = TimerID
    end
end

-- Make sure to clean up timers when the grenade is removed!
function ENT:OnRemove()
    if self.Timer then
        timer.Remove(self.Timer .. "_explode")
        timer.Remove(self.Timer .. "_beep")
    end
end

if SERVER then
    function ENT:Think()
       if not self.FirstThink then
          self:PhysWake()
          self.FirstThink = true
          self.Think = nil
       end
    end
end