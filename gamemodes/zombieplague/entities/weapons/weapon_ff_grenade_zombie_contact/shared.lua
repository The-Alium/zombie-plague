if (SERVER) then
  
	AddCSLuaFile()
	SWEP.Weight 			= 5
	SWEP.AutoSwitchTo 		= false
	SWEP.AutoSwitchFrom 		= false
end



SWEP.PrintName 			= "Green Zombie Grenade"
SWEP.Slot 				= 3
SWEP.SlotPos 			= 1
SWEP.DrawAmmo 			= true
SWEP.ViewModelFOV			= 60
SWEP.ViewModelFlip		= false
SWEP.CSMuzzleFlashes		= false
SWEP.IconLetter 			= "Q"
SWEP.IsZombieWep = true
-- SWEP.ViewModelFlip = true
-- SWEP.ViewModelFOV = 90

SWEP.Base 					= "weapon_ff_grenade"

SWEP.HoldType				= "grenade"


SWEP.Spawnable 				= true
SWEP.AdminSpawnable 			= true

SWEP.ViewModel 				= "models/weapons/cstrike/c_eq_smokegrenade.mdl"
SWEP.WorldModel 			= "models/weapons/w_eq_smokegrenade.mdl"
SWEP.UseHands				= true

SWEP.Primary.ClipSize 			= -1
SWEP.Primary.DefaultClip 		= 1
SWEP.Primary.Automatic 			= false
SWEP.Primary.Ammo 			= "smoke"
SWEP.Primary.MaxAmmo 				= 1
SWEP.Primary.MaxAmmoExt 				= 2

function SWEP:GetGrenadeName()
   return "grenade_zombie_contact"
end