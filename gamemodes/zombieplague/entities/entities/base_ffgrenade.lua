AddCSLuaFile()
ENT.Type = "anim"
ENT.PrintName = "Defuse kit"
ENT.Author = "denomito"
ENT.Spawnable = false
ENT.Model = Model("models/weapons/w_eq_fraggrenade_thrown.mdl")
ENT.SoundBounce = Sound("SmokeGrenade.Bounce")
ENT.DefaultTimer = 2
ENT.GrenadeRange = 400
ENT.ISFFGrenade = true
ENT.Damage = 99

if SERVER then
    local stop_epsilon = 0.03
    local function PhysicsClipVelocity(in_, normal, out, overbounce)
        local backoff = in_:DotProduct(normal) * overbounce
        local change = 0

        for i = 1 , 3 do
            change = normal[i] * backoff
            out[i] = in_[i] - change
            if out[i] > -stop_epsilon and out[i] < stop_epsilon then
                out[i] = 0
            end
        end
    end

    local function IsStandable(pOther)
        return pOther:GetSolid() == SOLID_BSP or pOther:GetSolid() == SOLID_VPHYSICS or pOther:GetSolid() == SOLID_BBOX
    end

    function ENT:Initialize()
        if self.Model then
            self:SetModel(self.Model)
        end
        self:PhysicsInit(SOLID_VPHYSICS)
        self:SetMoveType(MOVETYPE_VPHYSICS)
        self:SetSolid(SOLID_BBOX)
        self:SetMoveType(MOVETYPE_FLYGRAVITY)
        self.hit = false
        self.oldPos = self:GetPos()

        self:OnSpawn()
    end

    function ENT:Touch2() end
    function ENT:Touch()
        local length = self:GetTrueSpeed()

        local mins = self:OBBMins()
        local maxs = self:OBBMaxs()

        local startpos = self:GetPos() -- Origin point for the trace
        local dir = self:GetUp() -- Direction for the trace, as a unit vector

        local tr = util.TraceEntity({
            start = startpos,
            endpos = startpos - Vector(5, 5, 5),
            filter = self
        }, self)

        if tr.Hit ~= self.hit then
            self.hit = tr.Hit
            if self.hit then
                -- self:EmitSound(self.SoundBounce)
            end
        elseif length >= 50 and CurTime() >= (self.NextBounce or 0) then
            -- self:EmitSound(self.SoundBounce)
            self.NextBounce = CurTime() + 0.5
        end

        self:Touch2()
    end

    function ENT:EndTouch2() end
    function ENT:EndTouch(...) self:EndTouch2(...) end

    function ENT:ResolveFlyCollisionCustom(trace , vecVelocity)
        local breakthrough = false

        if IsValid(trace.Entity) then
            if trace.Entity:GetClass() == "func_breakable" or trace.Entity:GetClass() == "func_breakable_surf" or (trace.Entity:GetClass() == "prop_physics" and trace.Entity:Health() ~= 0) then
                breakthrough = true
            end
        end

        if breakthrough then
            local info = DamageInfo()
            info:SetAttacker(self)
            info:SetInflictor(self)
            info:SetDamageForce(vecVelocity)
            info:SetDamagePosition(self:GetPos())
            info:SetDamageType(DMG_CLUB)
            info:SetDamage(10)
            trace.Entity:DispatchTraceAttack(info , trace , vecVelocity)

            if trace.Entity:Health() <= 0 then
                self:SetVelocity(vecVelocity)
                return
            end
        end

        local flTotalElasticity = self:GetFriction() / 2
        local vecAbsVelocity = Vector()
        PhysicsClipVelocity(self:GetVelocity(), trace.Normal, vecAbsVelocity, 2)
        vecAbsVelocity = vecAbsVelocity * flTotalElasticity
        vecVelocity = vecAbsVelocity + self:GetVelocity()

        local flSpeedSqr = vecVelocity:DotProduct(vecVelocity)
        if trace.Normal.z > 0.7 then
            local pEntity = trace.Entity

            self:SetVelocity(vecAbsVelocity)
            if flSpeedSqr < 600 then
                if IsStandable(pEntity) then
                    self:SetGroundEntity(pEntity)
                end

                self:SetVelocity(Vector())
                self:SetLocalAngularVelocity(Angle())
            end
        else
            if flSpeedSqr < 600 then
                self:SetVelocity(Vector())
                self:SetLocalAngularVelocity(Angle())
            else
                self:SetVelocity(vecAbsVelocity)
            end
        end

        return flSpeedSqr
    end

    function ENT:StartTouch2() end
    function ENT:StartTouch(otherent)
        local speed = self:ResolveFlyCollisionCustom(self:GetTouchTrace() , self:GetVelocity())
        self:StartTouch2(otherent)

        local newSpeed = self:GetTrueSpeed()
        local ct = CurTime()
        if newSpeed >= 50 and ct >= ( self.NextBounceSound or 0 ) then
            self:EmitSound(self.SoundBounce)

            self.NextBounceSound = ct + 0.3
        end
    end

    function ENT:OnSpawn()
        timer.Simple(self.DefaultTimer, function()
            if IsValid(self) then
                self:Explode()
            end
        end)
    end


    function ENT:Explode()
        local effectdata = EffectData()
        effectdata:SetOrigin(self.Entity:GetPos())
        util.Effect("Explosion", effectdata)

        local dmginfo = DamageInfo()
        dmginfo:SetAttacker(self:GetOwner())
        dmginfo:SetInflictor(self)
        dmginfo:SetDamage(self.Damage)
        dmginfo:SetDamageType(DMG_BLAST)
        dmginfo:SetDamageForce(Vector())

        util.BlastDamageInfo(dmginfo, self:GetPos(), self.GrenadeRange)

        -- if not (cv_defaultDamageForce and cv_defaultDamageForce:GetBool()) then
        --  local pos = self:WorldSpaceCenter()

        --  for _, v in player.Iterator() do
        --      local plyPos = v:WorldSpaceCenter()
        --      if v:Alive() and pos:DistToSqr(plyPos) <= dist then
        --          local direction = (plyPos - pos):GetNormalized()
        --          local force = direction * 100
        --          v:SetVelocity(force)
        --      end
        --  end
        -- end

        self:Remove()
    end

    function ENT:GetTrueSpeed()
        return self.speed or 0
    end

    function ENT:Think2() end
    function ENT:Think()
        if CurTime() >= (self.nextCheckSpeed or 0) then
            local pos = self:GetPos()
            local oldPos = self.oldPos

            local deltaX = pos.x - oldPos.x
            local deltaY = pos.y - oldPos.y
            local deltaZ = pos.z - oldPos.z

            local speed = math.sqrt(deltaX^2 + deltaY^2 + deltaZ^2)

            self.speed = speed
            self.oldPos = Vector(pos.x, pos.y, pos.z)

            self.nextCheckSpeed = CurTime() + 0.1
        end

        self:Think2()
    end

    hook.Add("EntityTakeDamage", "ffgreanade", function(target, dmginfo)
        local inf = dmginfo:GetInflictor()

        if IsValid(inf) and dmginfo:IsExplosionDamage() and inf.ISFFGrenade then
            local minDamage = inf.MinimalDamage
            local maxDamage = inf.MaximumDamage
            local dmg = dmginfo:GetDamage()

            if minDamage and dmg < minDamage then
                dmginfo:SetDamage(minDamage)
            end

            if maxDamage and dmg > maxDamage then
                dmginfo:SetDamage(maxDamage)
            end
        end
    end)
else
    function ENT:Draw()
        self:DrawModel()
    end

end
