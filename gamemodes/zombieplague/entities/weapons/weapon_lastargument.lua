
local ZP = ZombiePlague
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES

SWEP.PrintName          = "Detonator"
SWEP.Spawnable          = false
SWEP.AdminSpawnable     = false

SWEP.Slot               = 2
SWEP.SlotPos            = 1

SWEP.Primary.ClipSize   = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic  = false
SWEP.Primary.Ammo       = ""

SWEP.Secondary.ClipSize  = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo     = ""

SWEP.BlastRadius         = 400

SWEP.MaxDamage           = 1600

SWEP.SelfDamage          = 1700

SWEP.FuseTime            = 0.2

SWEP.BlastForce          = 600

SWEP.DamageType          = DMG_BLAST

SWEP.DestroyAfterUse     = true

SWEP.DetonationPending  = false
SWEP.LastUseTime        = 0

if CLIENT then
    surface.CreateFont( "CSSIcon", { font = "csd", weight = "500", size = ScreenScale( 45 ), antialiasing = true, additive = true, blursize = 1, scanlines = 2 })
    SWEP.IconLetter = "I"
    SWEP.IconScaleH = 0.2
    SWEP.DrawWeaponInfoBox = false

    function SWEP:DrawWeaponSelection( x, y, wide, tall, alpha )

        if self.IconLetter then
            draw.SimpleText( self.IconLetter, "CSSIcon", x + ( wide * 0.55 ), y + ( tall * 0.2 ), Color(255, 251, 0), TEXT_ALIGN_CENTER )
        else
            BaseClass.DrawWeaponSelection( self, x, y, wide, tall, alpha )
        end
    end
end

SWEP.HoldType = "slam"
SWEP.ViewModelFOV = 66.706016314358
SWEP.ViewModelFlip = true
SWEP.ViewModel = "models/weapons/c_slam.mdl"
SWEP.WorldModel = "models/weapons/w_c4.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = true

SWEP.AlwaysShowWorldModel = true

SWEP.UseHands = true
SWEP.ViewModelBoneMods = {
	["Slam_base"] = { scale = Vector(0.01, 0.01, 0.01), pos = Vector(0, 0, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Finger0"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0.144, -9.705, 0) },
	["ValveBiped.Bip01_R_Finger02"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(-2.584, 8.872, 0) }
}

SWEP.SCKMaterials = {}

SWEP.IronSightsPos = Vector(0, 0, 0)
SWEP.IronSightsAng = Vector(0, 0, 0)

SWEP.VElements = {
	["c4"] = { type = "Model", model = "models/weapons/cstrike/c_c4.mdl", bone = "Slam_base", rel = "", pos = Vector(11.8, 72.923, 8.931), angle = Angle(46.729, 157.71001, -83.096), size = Vector(0.706, 0.706, 0.706), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = true, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

SWEP.WElements = {
	["bomba"] = { type = "Model", model = "models/dav0r/tnt/tnt.mdl", bone = "ValveBiped.Bip01_Spine4", rel = "", pos = Vector(-10.682, 7.09, 0.742), angle = Angle(94.737, 180, -1.396), size = Vector(0.627, 0.627, 0.627), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} },
	["bomba+"] = { type = "Model", model = "models/dav0r/tnt/tnt.mdl", bone = "ValveBiped.Bip01_Spine4", rel = "", pos = Vector(-10.121, 5.958, 5.925), angle = Angle(94.737, 180, -1.396), size = Vector(0.627, 0.627, 0.627), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} },
	["bomba++"] = { type = "Model", model = "models/dav0r/tnt/tnt.mdl", bone = "ValveBiped.Bip01_Spine4", rel = "", pos = Vector(-11.163, 5.723, -5.007), angle = Angle(94.737, 180, -1.396), size = Vector(0.627, 0.627, 0.627), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

include( "sck_base.lua" )

local BaseInitialize = SWEP.Initialize

function SWEP:Initialize()

	self:SetHoldType( self.HoldType )

	BaseInitialize( self )

end

function SWEP:PrimaryAttack()

    if self.DetonationPending then return end

    self.DetonationPending = true
    self.LastUseTime = CurTime()

    local owner = self:GetOwner()
    if not IsValid(owner) then return end

    local vm = owner:GetViewModel()
    vm:SendViewModelMatchingSequence( vm:LookupSequence( "throw_detonate" ) )
	vm:SetPlaybackRate( 1 )

    self:GetOwner():AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_TAUNT_ZOMBIE, true)

    if SERVER then
        owner:EmitSound("buttons/blip1.wav", 75, 120)

        timer.Simple(self.FuseTime, function()
            if not IsValid(self) or not IsValid(owner) then return end

            if owner:Team() == TEAM_ZOMBIES then return end

            local pos = owner:GetPos() + Vector(0, 0, 32)

            local effectData = EffectData()
            effectData:SetOrigin(pos)
            effectData:SetMagnitude(self.BlastRadius / 100)
            effectData:SetScale(self.BlastRadius / 50)
            effectData:SetRadius(self.BlastRadius)
            util.Effect("Explosion", effectData, true, true)

            sound.Play("weapon_AWP.Single", pos, 145, 1)
            sound.Play("ambient/explosions/exp1.wav", pos, 145, 80)

            local NearbyEnts = ents.FindInSphere(pos, self.BlastRadius)
            for i = 1, #NearbyEnts do
            	local ent = NearbyEnts[i]
                if not IsValid(ent) then continue end

                if ent == owner then continue end

                if not ent:IsNPC() and not ent:IsPlayer() then continue end

                local dist     = pos:Distance(ent:GetPos())
                local falloff  = 1 - (dist / self.BlastRadius)
                local damage   = self.MaxDamage * falloff

                local dmgInfo = DamageInfo()
                dmgInfo:SetDamage(damage)
                dmgInfo:SetAttacker(owner)
                dmgInfo:SetInflictor(self)
                dmgInfo:SetDamageType(self.DamageType)
                dmgInfo:SetDamagePosition(pos)

                local dir = (ent:GetPos() - pos):GetNormalized()
                dmgInfo:SetDamageForce(dir * self.BlastForce * falloff)

                ent:TakeDamageInfo(dmgInfo)
            end

            if self.SelfDamage > 0 then
                local newHp = owner:Health() - self.SelfDamage
                local deathPos = owner:GetPos()

                if newHp <= 0 then
                    local deathPos = owner:GetPos()
                    local plyModel = owner:GetModel()
                    local plySkin = owner:GetSkin()
                    local plyPlayerColor = owner:GetPlayerColor()
                    local plyRenderColor = owner:GetColor()

                    owner:Kill()

                    timer.Simple(0, function()
                        if not IsValid(owner) then return end

                        local customRagdoll = ents.Create("prop_ragdoll")
                        if not IsValid(customRagdoll) then return end

                        customRagdoll:SetModel(plyModel)
                        customRagdoll:SetPos(deathPos)
                        customRagdoll:SetAngles(owner:GetAngles())
                        customRagdoll:SetSkin(plySkin)
                        customRagdoll:SetCollisionGroup(COLLISION_GROUP_WEAPON)
                        if plyRenderColor then
                            customRagdoll:SetColor(plyRenderColor)
                        end
                        if plyPlayerColor then
                            customRagdoll:SetNW2Vector("PlayerColor", plyPlayerColor)
                            customRagdoll.GetPlayerColor = function() return plyPlayerColor end
                        end
                        customRagdoll:Spawn()
                        customRagdoll:Activate()

                        local physCount = customRagdoll:GetPhysicsObjectCount()

                        for i = 0, physCount - 1 do
                            local phys = customRagdoll:GetPhysicsObjectNum(i)
                            if IsValid(phys) then
                                phys:Wake()
                                local bonePos = phys:GetPos()
                                local dir     = (bonePos - pos):GetNormalized()
                                local dist    = bonePos:Distance(pos)
                                local falloff = math.max(0, 1 - (dist / 400))
                                phys:ApplyForceCenter(dir * 400 * falloff * 20)
                            end
                        end
                        SafeRemoveEntityDelayed(customRagdoll, 10)

                        if IsValid(owner) then
                            owner:SpectateEntity(customRagdoll)
                            owner:SetObserverMode(OBS_MODE_CHASE)
                            owner:SpectateEntity(customRagdoll)
                        end
                        local nativeRagdoll = owner:GetRagdollEntity()
                        if IsValid(nativeRagdoll) then
                            nativeRagdoll:SetNoDraw(true)
                            SafeRemoveEntityDelayed(nativeRagdoll, 0.1)
                        end
                    end)
                end
            end

            if self.DestroyAfterUse and IsValid(self) then
                self:Remove()
            else
                self.DetonationPending = false
            end
        end)
    end
end


function SWEP:Deploy()

	local speed = GetConVarNumber( "sv_defaultdeployspeed" )

	local vm = self.Owner:GetViewModel()
    --PrintTable(vm:GetSequenceList())
    vm:SendViewModelMatchingSequence( vm:LookupSequence( "detonator_throw_draw" ) )
	vm:SetPlaybackRate( speed )

	self:SetNextPrimaryFire( CurTime() + vm:SequenceDuration() / speed )
	self:SetNextSecondaryFire( CurTime() + vm:SequenceDuration() / speed )

	return true

end
function SWEP:SecondaryAttack()
end
