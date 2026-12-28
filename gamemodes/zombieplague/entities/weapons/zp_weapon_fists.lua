local ZP = ZombiePlague
local ZombieKnifeSound = ZP.ZombieKnifeSound
local CurTime = CurTime
local IsValid = IsValid
local math_random = math.random
local math_sin = math.sin
local math_cos = math.cos
local math_pi = math.pi

AddCSLuaFile()
AddCSLuaFile( "sck_base.lua" )

SWEP.PrintName = "Fists"
SWEP.Author = "Kilburn, robotboy655, MaxOfS2D & Tenrys"
SWEP.Purpose = "Well we sure as hell didn't use guns! We would just wrestle Hunters to the ground with our bare hands! I used to kill ten, twenty a day, just using my fists."

SWEP.Slot = 0
SWEP.SlotPos = 4

SWEP.Spawnable = true

SWEP.HoldType = "fist"
SWEP.ViewModelFOV = 56.273082305835
SWEP.ViewModelFlip = false
SWEP.ViewModel = "models/weapons/c_arms.mdl"
SWEP.WorldModel = ""
SWEP.ShowViewModel = true
SWEP.ShowWorldModel = true
SWEP.UseHands = true

SWEP.AutoSwitchTo		= true
SWEP.AutoSwitchFrom		= false 

SWEP.ViewModelBoneMods = {
	["ValveBiped.Bip01_L_Finger0"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(12.311, -26.784, 7.52) },
	["ValveBiped.Bip01_L_Finger1"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(5.535, 50.969, 0.675) },
	["ValveBiped.Bip01_L_Finger11"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 48.8, 0) },
	["ValveBiped.Bip01_L_Finger12"] = { scale = Vector(1, 1, 1), pos = Vector(0, -0.04, 0), angle = Angle(0, 23.672, 0) },
	["ValveBiped.Bip01_L_Finger2"] = { scale = Vector(1.022, 1.022, 1.022), pos = Vector(0, 0, 0), angle = Angle(-10.415, 65.099, 0.236) },
	["ValveBiped.Bip01_L_Finger21"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(21.551, 30.054, -9.232) },
	["ValveBiped.Bip01_L_Finger22"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(4.621, 30.701, 8.498) },
	["ValveBiped.Bip01_L_Finger3"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 76.262, 0) },
	["ValveBiped.Bip01_L_Finger31"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 49.701, 4.351) },
	["ValveBiped.Bip01_L_Finger32"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 32.025, 0) },
	["ValveBiped.Bip01_L_Finger4"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(7.208, 56.693, 21.952) },
	["ValveBiped.Bip01_L_Finger41"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 49.712, 0) },
	["ValveBiped.Bip01_L_Forearm"] = { scale = Vector(1, 1, 1), pos = Vector(0, -0.958, 0), angle = Angle(0, 0, 0) },
	["ValveBiped.Bip01_R_Finger0"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(12.149, -26.233, 7.982) },
	["ValveBiped.Bip01_R_Finger1"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(5.615, 51.426, 0.635) },
	["ValveBiped.Bip01_R_Finger11"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(11.587, 69.687, 14.793) },
	["ValveBiped.Bip01_R_Finger12"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 21.071, 0) },
	["ValveBiped.Bip01_R_Finger2"] = { scale = Vector(1, 1, 1), pos = Vector(-0.448, -0.639, -0.122), angle = Angle(-4.88, 87.93, -5.908) },
	["ValveBiped.Bip01_R_Finger21"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(1.117, 37.095, 29.277) },
	["ValveBiped.Bip01_R_Finger3"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, 56.18, 0) },
	["ValveBiped.Bip01_R_Finger31"] = { scale = Vector(1, 1, 1), pos = Vector(0.029, 0.27, 0), angle = Angle(-14.379, 21.146, 0) },
	["ValveBiped.Bip01_R_Finger32"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(21.138, 53.455, -5.802) },
	["ValveBiped.Bip01_R_Finger4"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(-11.704, 87.561, -18.453) },
	["ValveBiped.Bip01_R_Forearm"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(0, -0.901, -80.368) },
	["ValveBiped.Bip01_R_Hand"] = { scale = Vector(1, 1, 1), pos = Vector(0, 0, 0), angle = Angle(17.379, 4.131, 75.835) }
}

SWEP.SCKMaterials = {}

SWEP.IronSightsPos = Vector(0, 2, -2.69)
SWEP.IronSightsAng = Vector(0.717, 5, 0)

SWEP.VElements = {
}

SWEP.WElements = {
}

SWEP.Damage = 20

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = true
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = true
SWEP.Secondary.Ammo = "none"

SWEP.DrawAmmo = false

SWEP.HitDistance = 40

local HitSound = Sound( "Flesh.ImpactHard" )

local ArmorHitSound = Sound( "player/bhit_helmet-1.wav" )

local PUNCH_DURATION = 0.4

local WINDUP_FRAC = 0.3

--[[
	Структура каждого удара — две фазы:

	windup  (замах)  — кисть отводится назад и в сторону, пальцы чуть разжимаются
	strike  (удар)   — кисть резко летит вперёд со скручиванием "царапания"

	ang = Angle(pitch, yaw, roll)  — дельта угла относительно базового ViewModelBoneMods
	pos = Vector(x, y, z)          — дельта позиции
--]]
local PunchData = {

	["fists_left"] = {
		windup = {
			["ValveBiped.Bip01_L_Hand"] = {
				ang = Angle( -25, 80, -30 ),   -- кисть отводится назад-влево
				pos = Vector( -2.5, 0, 0 ),
			},
			["ValveBiped.Bip01_L_Finger1"] = {
				ang = Angle( 0, 0, 15 ),        -- пальцы слегка расходятся
				pos = Vector( 0, 0, 0 ),
			},
			["ValveBiped.Bip01_L_Finger2"] = {
				ang = Angle( 0, 0, 12 ),
				pos = Vector( 0, 0, 0 ),
			},
			["ValveBiped.Bip01_L_Forearm"] = {
				ang = Angle( -30, -10, 0 ),
				pos = Vector( -2, 3, 0 ),
			},
		},
		strike = {
			["ValveBiped.Bip01_L_Hand"] = {
				ang = Angle( 30, -40, 40 ),     -- резкий бросок вперёд со скручиванием
				pos = Vector( 3, 0, -0.5 ),
			},
			["ValveBiped.Bip01_L_Finger1"] = {
				ang = Angle( 0, 0, -20 ),       -- пальцы царапают — сжимаются с перебором
				pos = Vector( 0, 0, 0 ),
			},
			["ValveBiped.Bip01_L_Finger2"] = {
				ang = Angle( 0, 0, -18 ),
				pos = Vector( 0, 0, 0 ),
			},
			["ValveBiped.Bip01_L_Finger3"] = {
				ang = Angle( 0, 0, -15 ),
				pos = Vector( 0, 0, 0 ),
			},
			["ValveBiped.Bip01_L_Forearm"] = {
				ang = Angle( 30, -20, 0 ),
				pos = Vector( 0, 0, 0 ),
			},
		},
	},

	["fists_right"] = {
		windup = {
			["ValveBiped.Bip01_R_Hand"] = {
				ang = Angle( -25, -20, 30 ),
				pos = Vector( -2.5, 0, 0 ),
			},
			["ValveBiped.Bip01_R_Finger1"] = {
				ang = Angle( 0, 0, -15 ),
				pos = Vector( 0, 0, 0 ),
			},
			["ValveBiped.Bip01_R_Finger2"] = {
				ang = Angle( 0, 0, -12 ),
				pos = Vector( 0, 0, 0 ),
			},
			["ValveBiped.Bip01_R_Forearm"] = {
				ang = Angle( 15, 0, 0 ),
				pos = Vector( 0, 0, 0 ),
			},
		},
		strike = {
			["ValveBiped.Bip01_R_Hand"] = {
				ang = Angle( 30, 10, -40 ),
				pos = Vector( 3, 0, -0.5 ),
			},
			["ValveBiped.Bip01_R_Finger1"] = {
				ang = Angle( 0, 0, 20 ),
				pos = Vector( 0, 0, 0 ),
			},
			["ValveBiped.Bip01_R_Finger2"] = {
				ang = Angle( 0, 0, 18 ),
				pos = Vector( 0, 0, 0 ),
			},
			["ValveBiped.Bip01_R_Finger3"] = {
				ang = Angle( 0, 0, 15 ),
				pos = Vector( 0, 0, 0 ),
			},
			["ValveBiped.Bip01_R_Forearm"] = {
				ang = Angle( -30, 0, 0 ),
				pos = Vector( 0, 0, 0 ),
			},
		},
	},
}


include( "sck_base.lua" )

local BaseInitialize = SWEP.Initialize

function SWEP:Initialize()

	self:SetHoldType( "fist" )

	BaseInitialize( self )

end


function SWEP:SetupDataTables()

	self:NetworkVar( "Float", 0, "NextMeleeAttack" )
	self:NetworkVar( "Float", 1, "NextIdle" )
	self:NetworkVar( "Int", 2, "Combo" )

	self:NetworkVar( "Float", 3, "NetPunchTime" )
	self:NetworkVar( "Bool", 0, "NetPunchIsLeft" )

end


function SWEP:UpdateNextIdle()

	local vm = self.Owner:GetViewModel()
	self:SetNextIdle( CurTime() + vm:SequenceDuration() / vm:GetPlaybackRate() )

end

-- ВАЖНО: PrimaryAttack/SecondaryAttack — предсказываемые (predicted) хуки,
-- движок вызывает их БЕЗ аргументов, в т.ч. при re-prediction (пересимуляции
-- недавних кадров при рассинхроне клиент/сервер). Раньше сторона удара
-- передавалась параметром right через self:PrimaryAttack(true) из
-- SecondaryAttack — при re-prediction движок вызывал PrimaryAttack() напрямую,
-- параметр терялся, и удар "фиста" переигрывался как fists_left вместо
-- fists_right (или наоборот), что выглядело как зеркальная/инвертированная
-- анимация. Особенно часто это било у только что законнектившихся игроков,
-- т.к. в первые секунды после коннекта jitter/ping-спайки увеличивают частоту
-- re-prediction. Теперь сторона определяется явно в каждом хуке отдельно —
-- никаких доп. аргументов, которые движок может "потерять".
function SWEP:DoPunch( anim )

	self.Owner:SetAnimation( PLAYER_ATTACK1 )

	local vm = self.Owner:GetViewModel()
	vm:SendViewModelMatchingSequence( vm:LookupSequence( anim ) )

	self:UpdateNextIdle()
	self:SetNextMeleeAttack( CurTime() + 0.2 )

	self:SetNextPrimaryFire( CurTime() + 0.4 )
	self:SetNextSecondaryFire( CurTime() + 0.4 )

	-- IsFirstTimePredicted() — true только для реального, "живого" прогона
	-- этого predicted-хука, и false для всех повторных re-prediction
	-- пересимуляций одного и того же тика. Без этой проверки на клиентах с
	-- высоким/нестабильным пингом движок мог вызывать DoPunch несколько раз
	-- подряд за один физический удар (при перемотке недавних тиков), каждый
	-- раз заново ставя self._punchAnim.startTime = CurTime(). А CurTime()
	-- во время re-prediction — это НЕ реальное текущее время, а время того
	-- исторического тика, который движок пересчитывает — оно скачет назад
	-- и вперёд. Из-за этого frac в GetPunchProgress считался от "плавающей"
	-- точки отсчёта, и анимация могла показывать фазу strike вместо windup
	-- (или наоборот) — выглядело как зеркальная/инвертированная анимация,
	-- и чем выше пинг — тем чаще и заметнее. Звук по той же причине мог
	-- дублироваться на высоком пинге.
	if ( CLIENT and IsFirstTimePredicted() ) then
		self._punchAnim = {
			startTime = RealTime(),
			duration  = PUNCH_DURATION,
			animName  = anim,
		}

		local Snd = table.Random( ZombieKnifeSound )
		if Snd then
			self:EmitSound( Snd )
		end
	elseif ( SERVER ) then
		-- СЕРВЕР сообщает всем клиентам, что произошел удар
		self:SetNetPunchTime( CurTime() )
		self:SetNetPunchIsLeft( anim == "fists_left" )

		local Snd = table.Random( ZombieKnifeSound )
		if Snd then
			self:EmitSound( Snd )
		end
	end

end

function SWEP:PrimaryAttack()

	self:DoPunch( "fists_left" )

end

function SWEP:SecondaryAttack()

	self:DoPunch( "fists_right" )

end

function SWEP:DealDamage()

	local anim = self:GetSequenceName( self.Owner:GetViewModel():GetSequence() )

	self.Owner:LagCompensation( true )

	local tr = util.TraceLine( {
		start = self.Owner:GetShootPos(),
		endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * self.HitDistance,
		filter = self.Owner,
		mask = MASK_SHOT_HULL
	} )

	if ( not IsValid( tr.Entity ) ) then
		tr = util.TraceHull( {
			start = self.Owner:GetShootPos(),
			endpos = self.Owner:GetShootPos() + self.Owner:GetAimVector() * self.HitDistance,
			filter = self.Owner,
			mins = Vector( -10, -10, -8 ),
			maxs = Vector( 10, 10, 8 ),
			mask = MASK_SHOT_HULL
		} )
	end

	if ( tr.Hit and not ( game.SinglePlayer() and CLIENT ) ) then
		if tr.Entity:IsPlayer() and tr.Entity:Armor() > 0 then
			self:EmitSound( ArmorHitSound )
			self:EmitSound( HitSound )
		else
			self:EmitSound( HitSound )
		end
	end

	local hit = false

	if ( SERVER and IsValid( tr.Entity ) and ( tr.Entity:IsNPC() or tr.Entity:IsPlayer() or tr.Entity:Health() > 0 ) ) then
		local dmginfo = DamageInfo()

		local attacker = self.Owner
		if ( not IsValid( attacker ) ) then attacker = self end
		dmginfo:SetAttacker( attacker )

		dmginfo:SetInflictor( self )
		dmginfo:SetDamage( self.Damage )

		if ( anim == "fists_left" ) then
			dmginfo:SetDamageForce( self.Owner:GetRight() * 4912 + self.Owner:GetForward() * 9998 )
		elseif ( anim == "fists_right" ) then
			dmginfo:SetDamageForce( self.Owner:GetRight() * -4912 + self.Owner:GetForward() * 9989 )
		end

		tr.Entity:TakeDamageInfo( dmginfo )
		hit = true
	end

	if ( SERVER and IsValid( tr.Entity ) ) then
		local phys = tr.Entity:GetPhysicsObject()
		if ( IsValid( phys ) ) then
			phys:ApplyForceOffset( self.Owner:GetAimVector() * 80 * phys:GetMass(), tr.HitPos )
		end
	end

	if ( SERVER ) then
		if hit then
			self:SetCombo( self:GetCombo() + 1 )
		else
			self:SetCombo( 0 )
		end
	end

	self.Owner:LagCompensation( false )

end

function SWEP:OnDrop()
	self:Remove()
end

function SWEP:Deploy()

	local speed = GetConVarNumber( "sv_defaultdeployspeed" )

	local vm = self.Owner:GetViewModel()
	vm:SendViewModelMatchingSequence( vm:LookupSequence( "fists_draw" ) )
	vm:SetPlaybackRate( speed )

	self:SetNextPrimaryFire( CurTime() + vm:SequenceDuration() / speed )
	self:SetNextSecondaryFire( CurTime() + vm:SequenceDuration() / speed )
	self:UpdateNextIdle()

	if ( SERVER ) then
		self:SetCombo( 0 )
	end

	return true

end

function SWEP:Think()

	local vm = self.Owner:GetViewModel()
	local curtime = CurTime()
	local idletime = self:GetNextIdle()

	if ( idletime > 0 and curtime > idletime ) then
		vm:SendViewModelMatchingSequence( vm:LookupSequence( "fists_idle_0" .. math_random( 1, 2 ) ) )
		self:UpdateNextIdle()
	end

	local meleetime = self:GetNextMeleeAttack()

	if ( meleetime > 0 and curtime > meleetime ) then
		self:DealDamage()
		self:SetNextMeleeAttack( 0 )
	end

	if ( SERVER and curtime > self:GetNextPrimaryFire() + 0.1 ) then
		self:SetCombo( 0 )
	end

end

if CLIENT then

	function SWEP:GetPunchProgress()
		if not self._punchAnim then return 0, 0, nil end

		-- RealTime() здесь принципиально важен: этот расчёт идёт в
		-- ViewModelDrawn (чисто рендер-хук, не predicted), и startTime
		-- тоже теперь в RealTime() — обе стороны должны быть в одной
		-- временной шкале, не зависящей от перемотки predicted-тиков.
		local frac = ( RealTime() - self._punchAnim.startTime ) / self._punchAnim.duration
		if frac >= 1 then
			self._punchAnim = nil
			return 0, 0, nil
		end

		local animName = self._punchAnim.animName
		local windupT, strikeT

		if frac < WINDUP_FRAC then
			local t = frac / WINDUP_FRAC
			windupT = math_sin( t * math_pi / 2 )
			strikeT = 0
		else

			local t = ( frac - WINDUP_FRAC ) / ( 1 - WINDUP_FRAC )
			windupT = math_cos( t * math_pi / 2 )
			strikeT = math_sin( t * math_pi )
		end

		return windupT, strikeT, animName
	end

	function SWEP:ApplyPunchBoneDeltas( vm )
		local windupT, strikeT, animName = self:GetPunchProgress()
		if not animName then return end

		local data = PunchData[ animName ]
		if not data then return end
		local boneDeltas = {}

		if data.windup then
			for boneName, delta in pairs( data.windup ) do
				boneDeltas[ boneName ] = boneDeltas[ boneName ] or { ang = Angle(0,0,0), pos = Vector(0,0,0) }
				boneDeltas[ boneName ].ang = boneDeltas[ boneName ].ang + delta.ang * windupT
				boneDeltas[ boneName ].pos = boneDeltas[ boneName ].pos + delta.pos * windupT
			end
		end

		if data.strike then
			for boneName, delta in pairs( data.strike ) do
				boneDeltas[ boneName ] = boneDeltas[ boneName ] or { ang = Angle(0,0,0), pos = Vector(0,0,0) }
				boneDeltas[ boneName ].ang = boneDeltas[ boneName ].ang + delta.ang * strikeT
				boneDeltas[ boneName ].pos = boneDeltas[ boneName ].pos + delta.pos * strikeT
			end
		end
		for boneName, delta in pairs( boneDeltas ) do
			local bone = vm:LookupBone( boneName )
			if not bone then continue end

			vm:ManipulateBoneAngles( bone,
				vm:GetManipulateBoneAngles( bone ) + delta.ang )

			if delta.pos:LengthSqr() > 0 then
				vm:ManipulateBonePosition( bone,
					vm:GetManipulateBonePosition( bone ) + delta.pos )
			end
		end
	end

	function SWEP:GetViewModelPosition( pos, ang )
		if not self.IronSightsPos and not self.IronSightsAng then return pos, ang end

		-- Смещаем позицию вдоль осей вьюмодели
		if self.IronSightsPos then
			pos = pos
				+ ang:Forward() * self.IronSightsPos.x
				+ ang:Right()   * self.IronSightsPos.y
				+ ang:Up()      * self.IronSightsPos.z
		end

		-- Добавляем угловое смещение
		if self.IronSightsAng then
			ang = Angle(
				ang.p + self.IronSightsAng.x,
				ang.y + self.IronSightsAng.y,
				ang.r + self.IronSightsAng.z
			)
		end

		return pos, ang
	end

	local BaseViewModelDrawn = SWEP.ViewModelDrawn

	SWEP.LastNetPunchTime = 0 -- Переменная для отслеживания новых ударов

	local BaseViewModelDrawn = SWEP.ViewModelDrawn

	function SWEP:ViewModelDrawn()

		BaseViewModelDrawn( self )

		local owner = self:GetOwner()
		if not IsValid(owner) then return end

		local ply = LocalPlayer()

		-- ЛОГИКА ДЛЯ НАБЛЮДАТЕЛЯ
		-- Если мы зритель, смотрим от 1-го лица и наша цель - владелец этого оружия
		if ply:GetObserverMode() == OBS_MODE_IN_EYE and ply:GetObserverTarget() == owner then
			
			local netTime = self:GetNetPunchTime()

			-- Если сервер прислал новое время удара
			if netTime ~= self.LastNetPunchTime and netTime > 0 then
				self.LastNetPunchTime = netTime
				
				-- Запускаем анимацию для клиента-наблюдателя
				self._punchAnim = {
					startTime = RealTime(),
					duration  = PUNCH_DURATION,
					animName  = self:GetNetPunchIsLeft() and "fists_left" or "fists_right",
				}
			end
		end

		local vm = owner:GetViewModel()
		if IsValid( vm ) then
			self:ApplyPunchBoneDeltas( vm )
		end

	end

end
