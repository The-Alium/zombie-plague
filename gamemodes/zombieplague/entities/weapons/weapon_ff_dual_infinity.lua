AddCSLuaFile()
SWEP.Base 				= "weapon_ff_base"
SWEP.PrintName			= "Dual Infinity Final"
SWEP.Author				= "denomito"
SWEP.Slot				= 1
SWEP.SlotPos			= 1
SWEP.AutoSwitchTo			= true
SWEP.AutoSwitchFrom			= true
SWEP.HoldType 			= "duel"
SWEP.Spawnable				= true
SWEP.ViewModel			= Model("models/weapons/c_pist_infinityex2.mdl")
SWEP.WorldModel			= Model("models/weapons/w_pist_infinityex2_red.mdl")
SWEP.ViewModelOffsetPos = Vector(0.5, 5, 0)
SWEP.Category 			= "[FF] Counter-Strike: Source Weapons"
SWEP.KillfeedIcon 				= "weapons/icons/dual.png"
SWEP.CSMuzzleX = true
SWEP.SoundTableAuto = {
	{
		time = 0.066668599378318,
		song = {"Weapon_Infinityex2.Clipout"},
	},

	{
		time = 1.5315362839028,
		song = {"Weapon_Infinityex2.Clipin"},
	},

	{
		time = 2.6649172694888,
		song = {"Weapon_Infinityex2.Clipin"},
	},

	{
		time = 3.6316140585113,
		song = {"Weapon_Infinityex2.Clipon"},
	},
}

SWEP.IconLetter = "s"
SWEP.KillIconAddFont = {"CSKillIcons", SWEP.IconLetter, color_white, 0.5}

SWEP.Primary.Sound			= Sound( "Weapon_Infinityex2.Fire" )
SWEP.Primary.Damage			= 38
SWEP.Primary.DamageMin		= 26
SWEP.Primary.NumShots		= 1
SWEP.Primary.ClipSize		= 40
SWEP.Primary.DefaultClip	= SWEP.Primary.ClipSize * 4
SWEP.Primary.MaxAmmoExt		= SWEP.Primary.ClipSize * 6
SWEP.Primary.Automatic		= false
SWEP.Primary.Ammo			= "ammo_9x19"
SWEP.Primary.RPM 			= 600
SWEP.Primary.PunchScale		= 0.05
-- SWEP.ResetFireShotsTime		= 0.04
SWEP.ArmorScale				= .76
SWEP.ViewModelFOV 			= 100

SWEP.ShellModel 			= 0

SWEP.PenetrationMax 			= 2
SWEP.PenetrationPower 			= 16

SWEP.HitGroupScale  = {
    [HITGROUP_HEAD] = 2.5,    [HITGROUP_LEFTLEG] = .8,
    [HITGROUP_RIGHTLEG] = .8,
    [HITGROUP_LEFTARM] = 1,
    [HITGROUP_RIGHTARM] = 1,
}

SWEP.Primary.MaxViewPunch 		= Angle(-0.5, -5, 0)
SWEP.Primary.UsePatternPunch 	= true
SWEP.Primary.PatternPunch		= {
	Angle(-0.3, 0, 0),

}

SWEP.MoveAddSpreadAir = 0.08
SWEP.MoveAddSpreadCrouch = 0
SWEP.MoveAddSpreadSlowWalk = 0
SWEP.MoveAddSpreadWalk = 0.01
SWEP.MoveAddSpreadSprinting = 0

SWEP.Primary.AddSpeadPerShot 	= 0.01
SWEP.Primary.MaxSpread 			= 0.01

function SWEP:GetShellAttachment()
	return self:GetIsLeftBarrel() and "1" or "4"
end

function SWEP:MuzzleFlash()
--[[     local data = EffectData( )
    data:SetFlags( 0 )
    data:SetEntity( self:GetOwner( ):GetViewModel( ))
    data:SetAttachment( self:GetIsLeftBarrel() and 0 or 2 )
    data:SetScale( 1 )

    if ( self.CSMuzzleX ) then
        util.Effect( "CS_MuzzleFlash_X", data )
    else
        util.Effect( "CS_MuzzleFlash", data )
    end ]]
end

function SWEP:PrimaryAttack()
	local ply = self:GetOwner()
	local isleft = self:GetIsLeftBarrel()
	local _, _, x, y = self:GetDir()

	dir = LocalToWorld(Vector(0, x + (not isleft and -0.01 or 0.01), y), Angle(), ply:GetAimVector(), ply:GetAngles())

	self:Attack1(dir, nil, nil, nil, nil, self:GetAkimboAttackAnim())

	-- if IsFirstTimePredicted() then
		self:SetIsLeftBarrel( not isleft )
	-- end
end


sound.Add({
	name = "Weapon_Infinityex2.fire",
	channel = CHAN_WEAPON,
	volume = 1.0,
	level = 140,
	pitch = {95, 105},
	sound = "^weapons/infinityex2/fire.wav"
})

sound.Add({
	name = "Weapon_Infinityex2.draw",
	channel = CHAN_WEAPON,
	volume = 1.0,
	level = 75,
	pitch = {95, 105},
	sound = "weapons/infinityex2/draw.wav"
})

sound.Add({
	name = "Weapon_Infinityex2.clipin",
	channel = CHAN_ITEM,
	volume = 1.0,
	level = 75,
	pitch = {95, 105},
	sound = "weapons/infinityex2/clipin.wav"
})

sound.Add({
	name = "Weapon_Infinityex2.clipout",
	channel = CHAN_ITEM,
	volume = 1.0,
	level = 75,
	pitch = {95, 105},
	sound = "weapons/infinityex2/clipout.wav"
})

sound.Add({
	name = "Weapon_Infinityex2.clipon",
	channel = CHAN_ITEM,
	volume = 1.0,
	level = 75,
	pitch = {95, 105},
	sound = "weapons/infinityex2/clipon.wav"
})
