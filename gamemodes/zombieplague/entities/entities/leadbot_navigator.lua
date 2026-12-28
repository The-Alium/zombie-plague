if SERVER then AddCSLuaFile() end

local IsValid = IsValid
local CurTime = CurTime
local IsEntity = IsEntity
local math_cos = math.cos
local math_pi = math.pi

ENT.Base = "base_nextbot"
ENT.Type = "nextbot"

function ENT:Initialize()
    if CLIENT then return end

    self:SetModel("models/player.mdl")
    self:SetNoDraw(true)
    self:SetSolid(SOLID_NONE)
    self:AddFlags(FL_NOTARGET)
    self:SetFOV(270)

    self.loco:SetGravity(0)

    self:SetHealth(1000000)
    self:SetMaxHealth(1000000)

    self.P = Path("Follow")
    self.P:SetMinLookAheadDistance(0)
    self.P:SetGoalTolerance(20)

    self.PosGen = nil
    self.NextJump = -1
    self.NextDuck = 0
    self.cur_segment = 2
    self.Target = nil
    self.LastSegmented = 0
    self.ForgetTarget = 0
    self.NextScan = 0
    self.NextFlee = 0
    self.AttackTime = 0
    self.CombatPosture = "stand"
    self.Fleeing = false
    self.NextCenter = 0
    self.LookAt = Angle(0, 0, 0)
    self.LookAtTime = 0
    self.goalPos = Vector(0, 0, 0)
    self.strafeAngle = 0
    self.nextStuckJump = 0
end

function ENT:BodyUpdate() end

function ENT:Think()
    if CLIENT then return end

    local owner = self:GetOwner()

    if IsValid(owner) then
        self:SetPos(owner:GetPos())
    end

    self.loco:SetVelocity(vector_origin)

    self:NextThink(CurTime() + 0.05)

    return true
end

function ENT:ChasePos()
    self.P:Compute(self, self.PosGen)

    if not self.P:IsValid() then
        coroutine.wait(0.5)
        return
    end

    while self.P:IsValid() do
        if self.PosGen then
            self.P:Compute(self, self.PosGen)
            self.cur_segment = 2
        end

        coroutine.wait(1)
        coroutine.yield()
    end
end

function ENT:OnInjured() return false end
function ENT:OnKilled() return false end
function ENT:IsNPC() return false end
function ENT:OnTakeDamage() return true end
function ENT:Health() return 1000000 end

local function PointWithinViewAngle(pos, targetpos, lookdir, fov)
    pos = targetpos - pos
    local diff = lookdir:Dot(pos)
    local lenSqr = pos:LengthSqr()

    if fov >= 0 then
        if diff < 0 then return false end
        return diff * diff > lenSqr * fov * fov
    else
        if diff >= 0 then return true end
        return diff * diff < lenSqr * fov * fov
    end
end

function ENT:InFOV(pos, fov)
    local owner = self:GetOwner()
    if not IsValid(owner) then return false end

    if IsEntity(pos) then
        if PointWithinViewAngle(owner:EyePos(), pos:WorldSpaceCenter(), owner:GetAimVector(), fov) then
            return true
        end
        return PointWithinViewAngle(owner:EyePos(), pos:EyePos(), owner:GetAimVector(), fov)
    end

    return PointWithinViewAngle(owner:EyePos(), pos, owner:GetAimVector(), fov)
end

function ENT:CanSee(ply, fov)
    if not IsValid(ply) then return false end

    if ply:GetPos():DistToSqr(self:GetPos()) > self:GetMaxVisionRange() * self:GetMaxVisionRange() then
        return false
    end

    fov = (fov == nil) or fov

    if fov and not self:InFOV(ply, math_cos(0.5 * (self:GetFOV() or 90) * math_pi / 180)) then
        return false
    end

    local owner = self:GetOwner()
    if not IsValid(owner) then return false end

    if ply:GetPos():DistToSqr(self:GetPos()) <= 6400 then return true end

    local filter = {owner, self}

    for _, p in player.Iterator() do
        if p ~= ply then filter[#filter + 1] = p end
    end

    return util.QuickTrace(owner:EyePos(), ply:EyePos() - owner:EyePos(), filter).Entity == ply
end

function ENT:RunBehaviour()
    while true do
        if self.PosGen then
            self:ChasePos()
        end

        coroutine.yield()
    end
end
