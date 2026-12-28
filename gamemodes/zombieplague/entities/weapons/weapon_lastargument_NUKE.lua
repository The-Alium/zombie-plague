
SWEP.PrintName          = "NUKE"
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

SWEP.MaxDamage           = 2000

SWEP.SelfDamage          = 2100

SWEP.FuseTime            = 1.5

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

SWEP.HoldType = "melee"
SWEP.ViewModelFOV = 70
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/c_stunstick.mdl"
SWEP.WorldModel = "models/weapons/c_stunstick.mdl"
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = true
SWEP.UseHands = true
SWEP.ViewModelBoneMods = {}

SWEP.SCKMaterials = {}

SWEP.IronSightsPos = Vector(-1.784, 2.029, 0)
SWEP.IronSightsAng = Vector(3.407, 0, 0)

SWEP.VElements = {
	["NUKE"] = { type = "Model", model = "models/props_phx/ww2bomb.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(0.56, 1.045, -10.023), angle = Angle(-87.029, -6.476, 6.696), size = Vector(0.5, 0.5, 0.5), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}

SWEP.WElements = {
	["NUKE"] = { type = "Model", model = "models/props_phx/ww2bomb.mdl", bone = "ValveBiped.Bip01_R_Hand", rel = "", pos = Vector(-0.11, 0.833, -13.986), angle = Angle(-87.029, -6.476, 6.696), size = Vector(0.755, 0.755, 0.755), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} },
	["NUKE_SPINE"] = { type = "Model", model = "models/props_phx/ww2bomb.mdl", bone = "ValveBiped.Bip01_Spine4", rel = "", pos = Vector(-0.11, 6.318, 3.297), angle = Angle(150.088, -6.476, 6.696), size = Vector(0.644, 0.644, 0.644), color = Color(255, 255, 255, 255), surpresslightning = false, bonemerge = false, highrender = false, nocull = false, material = "", skin = 0, bodygroup = {} }
}



SWEP.AlwaysShowWorldModel = true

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

    local tr = util.TraceLine( {
		start = owner:GetShootPos(),
		endpos = owner:GetShootPos() + owner:GetAimVector() * 100,
		filter = owner
	} )

    if tr.Hit then

        timer.Simple(self.FuseTime, function()
            if not IsValid(self) or not IsValid(owner) then return end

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

	if CLIENT and self.WElements and self.WElements["NUKE_SPINE"] then
        self.WElements["NUKE_SPINE"].hide = true
    end

	return true

end

local BaseHolster = SWEP.Holster

function SWEP:Holster()
    if CLIENT and self.WElements and self.WElements["NUKE_SPINE"] then
        self.WElements["NUKE_SPINE"].hide = false
    end
    return BaseHolster( self )
end

function SWEP:SecondaryAttack()
end
