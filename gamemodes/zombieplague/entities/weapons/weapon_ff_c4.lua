AddCSLuaFile()

local CurTime = CurTime
local IsValid = IsValid

SWEP.Base = "weapon_ff_base"
SWEP.PrintName			= "C4"
SWEP.DrawAmmo 			= false
SWEP.DrawCrosshair 		= false
SWEP.ViewModelFOV		= 65
SWEP.ViewModelFlip		= false
SWEP.CSMuzzleFlashes	= false
SWEP.Spawnable				= true
SWEP.IsC4 				= true
SWEP.Slot				= 4
SWEP.SlotPos			= 1
SWEP.IconLetter		= "I"
SWEP.Category 			= "[FF] Counter-Strike: Source Weapons"

SWEP.HoldType			= "slam"

SWEP.Spawnable				= true
SWEP.AdminSpawnable			= true

SWEP.ViewModel 				= Model("models/weapons/cstrike/c_c4.mdl")
SWEP.WorldModel 			= Model("models/weapons/w_c4.mdl")
SWEP.UseHands				= true

SWEP.Weight					= 5
SWEP.AutoSwitchTo				= false
SWEP.AutoSwitchFrom			= false

SWEP.Primary.ClipSize			= -1
SWEP.Primary.Damage			= 100
SWEP.Primary.DefaultClip		= -1
SWEP.Primary.Automatic			= false
SWEP.Primary.Ammo			= "none"


SWEP.Secondary.ClipSize			= -1
SWEP.Secondary.DefaultClip		= -1
SWEP.Secondary.Damage			= 100
SWEP.Secondary.Automatic		= false

SWEP.PlantingTime = 3
SWEP.BombTime = 40

SWEP.StripOnChangeTeam = true

local BaseClass = baseclass.Get("weapon_ff_base")

/*---------------------------------------------------------
Initialize
---------------------------------------------------------*/
function SWEP:Initialize()
	self:SetWeaponHoldType( self.HoldType )

	if SERVER then
		self:AddForcePVS()
	end
end


function SWEP:OnSetupDataTables()
	self:NetworkVar("Int", self.NetworkVarIntCount + 1, "BombStatePlanting")
	self:NetworkVar("Int", self.NetworkVarIntCount + 2, "BombStateTime")

	self:NetworkVar("Float", self.NetworkVarIntFloat + 1, "BombEndTime")

	self.NetworkVarIntCount = self.NetworkVarIntCount + 2
	self.NetworkVarIntFloat = self.NetworkVarIntFloat + 1
end

/*---------------------------------------------------------
Deploy
---------------------------------------------------------*/
function SWEP:Deploy()
	local ply = self:GetOwner()

	self.Weapon:SendWeaponAnim( ACT_VM_DRAW )
	self.Weapon:SetNextPrimaryFire(CurTime() + 1)

	self:SetBombStatePlanting(0)
	self:SetBombStateTime(0)

	return true
end

function SWEP:Holster()
	local ply = self:GetOwner()

	BaseClass.Holster(self)

	if IsValid(ply) then
		if ply:GetNW2Bool("BombPlanting", false) then
			ply:SetNW2Bool("BombPlanting", false)
		end

		if ply.bombProgressBar then
			ply:SetNW2Float("FFProgressBar", -1)
   		 	ply:SetNW2Float("FFProgressBarStart", -1)
			ply.bombProgressBar = nil
		end
	end

	return true
end

function SWEP:Think()
	local ply = self:GetOwner()
	BaseClass.Think(self)

	if SERVER then
		if self:GetBombStatePlanting() ~= 0 then
			if not ply:GetNW2Bool("BombPlanting", false) or hook.Run("DoBombPlant", ply, self) == false then
				self:SetBombStatePlanting(0)
				self:SetBombStateTime(0)

				self:SendWeaponAnim(ACT_VM_IDLE)

				if ply:GetNW2Bool("BombPlanting", false) ~= false then
					ply:SetNW2Bool("BombPlanting", false)
				end

				return
			end

			if CurTime() >= self:GetBombEndTime() then
				local bomb = self:CreateBomb()
				if IsValid(bomb) then
					bomb:EmitSound("weapons/c4/c4_plant.wav")
				end
				self:Remove()

				if ply.LastWeapon then
					ply:LastWeapon()
				else
					ply:ConCommand("lastinv")
				end

				return
			end

			self.NextBeepSound = self.NextBeepSound or 0

			if self:GetBombStatePlanting() == 1 and CurTime() > self.NextBeepSound then
				local rp = RecipientFilter()
				rp:AddAllPlayers()
				rp:RemovePlayer(ply)

				ply:EmitSound("weapons/c4/c4_click.wav", 75, 100, 1, CHAN_ITEM, 0, 0, rp)
				self.NextBeepSound = CurTime() + 0.3
			end

			if CurTime() >= self:GetBombStateTime() then
				if self:GetBombStatePlanting() == 1 then
					local seq = self:SelectWeightedSequence(ACT_VM_SECONDARYATTACK)
					local len = self:SequenceDuration( seq )
					self:SetBombStateTime(CurTime() + len)
					self:SetBombStatePlanting(2)

					self:SendWeaponAnim(ACT_VM_SECONDARYATTACK)
				end
			end
		elseif ply:GetNW2Bool("BombPlanting", false) and self:GetBombStatePlanting() == 0 then
			self:SetBombStateTime(CurTime() + len)
			self:SetBombStatePlanting(1)
		end

	end

end

local vec_up = Vector( 0, 0, 32768 )
function SWEP:CreateBomb()
	local ply = self:GetOwner()

	if IsValid(ply) then
		local filter_tbl = {}

		for _, v in player.Iterator() do
			filter_tbl[#filter_tbl + 1] = v
		end

		local FoundEnts = ents.FindByClass("prop_physics*")
		for i = 1, #FoundEnts do
			local v = FoundEnts[i]
			filter_tbl[#filter_tbl + 1] = v
		end

		for _, v in ents.Iterator() do
			if not v:IsWeapon() then continue end

			filter_tbl[#filter_tbl + 1] = v
		end

		local trace = { }
		trace.start = ply:GetPos()
		-- trace.mins = Vector(-4, -4, -4)
		-- trace.maxs = Vector(4, 4, 4)
		trace.endpos = trace.start - vec_up
		trace.mask = MASK_ALL
		trace.filter = filter_tbl

		local tr = util.TraceLine( trace )

		local ent = ents.Create("ff_planted_bomb")
		ent:SetPos(tr.HitPos)
		ent:SetAngles(Angle(0, ply:GetAngles().y, 0))
		ent:Spawn()
		ent:StartBomb(hook.Run("GetBombTime", ent, self) or ent.DefaultBombTime)
		ent.Planter = ply
		ply:SetNW2Bool("BombPlanting", false)

		hook.Run("BombPlanted", self, ply, ent)
		return ent
	end
end

function SWEP:CheckPlanting()
	local ply = self:GetOwner()
	if hook.Run("FFWeaponDoFire", self) == false then
		return false
	end

	if hook.Run("DoBombPlant", ply, self) == false then return false end
	if not ply:OnGround() then return false end

	return true
end

/*---------------------------------------------------------
PrimaryAttack
---------------------------------------------------------*/
function SWEP:PrimaryAttack()
	local ply = self:GetOwner()

	if hook.Run("FFWeaponDoFire", self) == false then
		return false
	end

	if not SERVER then return end

	if self.Planting then
		return
	end
	local curTime = CurTime()

	if not self:CheckPlanting() then return end

	self:SendWeaponAnim(ACT_VM_PRIMARYATTACK)

	local seq = self:SelectWeightedSequence(ACT_VM_PRIMARYATTACK)
	local len = self:SequenceDuration( seq )

	self:SetBombStateTime(curTime + len)
	self:SetBombStatePlanting(1)

	self.NextBeepSound = curTime + 1

	local bombEndTime = curTime + self.PlantingTime

	self:SetBombEndTime(bombEndTime)

	ply:FFCreateProgressBar(bombEndTime,
	function(ply)
		local wep = ply:GetActiveWeapon()

		if not IsValid(wep) then
			return false
		end

		if not wep.IsC4 then
			return false
		end

		if wep:GetBombStatePlanting() == 0 then
			return false
		end
	end, -- check
	function() end, -- succ
	function() end) -- fail

	-- ply:SetNW2Float("FFProgressBar", self.PlantingTime)
    -- ply:SetNW2Float("FFProgressBarStart", curTime)
    -- ply.bombProgressBar = true

	ply:SetNW2Bool("BombPlanting", true)

	self:SetNextPrimaryFire(curTime + 0.3)
end



/*---------------------------------------------------------
Reload
---------------------------------------------------------*/
function SWEP:Reload()

	return false
end

/*---------------------------------------------------------
OnRemove
---------------------------------------------------------*/
function SWEP:OnRemove()
	return true
end


/*---------------------------------------------------------
ShootEffects
---------------------------------------------------------*/
function SWEP:ShootEffects()

end

function SWEP:OnDrop()
	self:SetCollisionGroup(COLLISION_GROUP_WEAPON)
end

hook.Add("Move", "NoMoveBomb", function(ply, mv)
	local wep = ply:GetActiveWeapon()
	local ent = ply:GetNW2Entity("BombDefusing", false)
	if IsValid(wep) and wep.IsC4 then
		if ply:GetNW2Bool("BombPlanting", false) then
			mv:SetMaxSpeed(0)
			mv:SetMaxClientSpeed(0)
		end
	end
end)

hook.Add("KeyRelease", "NoMoveBomb", function(ply, key)
	if key == IN_ATTACK then
		ply:SetNW2Bool("BombPlanting", false)
	end
end)

if SERVER then
	concommand.Add("+bomb", function(ply)
		if not ply:GetNW2Bool("BombPlanting", false) then
			ply.LastChangeWeaponC4 = ply.LastChangeWeaponC4 or 0

			if CurTime() - ply.LastChangeWeaponC4 <= 0.3 and ply.LastChangeWeaponC4 ~= 0 then
				return
			end

			ply.LastChangeWeaponC4 = CurTime()

			local wep = ply:GetActiveWeapon()

			if IsValid(wep) and wep.IsC4 then
				if hook.Run("DoBombPlant", ply, wep) == false then
					return
				end

				wep:PrimaryAttack()
				ply.BombLastWep = nil
			else
				ply.BombLastWep = wep
				local wep = ply:GetWeapon("weapon_ff_c4")
				if IsValid(wep) then
					if hook.Run("DoBombPlant", ply, wep) == false then
						return
					end

					ply:SelectWeapon(wep:GetClass())
					wep:PrimaryAttack()
				end
			end
		end
	end)

	concommand.Add("-bomb", function(ply)
		ply:SetNW2Bool("BombPlanting", false)

		local wep = ply.BombLastWep

		if IsValid(wep) and ply:HasWeapon(wep:GetClass()) then
			ply:SelectWeapon(wep:GetClass())
		end
	end)
end

