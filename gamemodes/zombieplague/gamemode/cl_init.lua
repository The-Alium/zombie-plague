include("shared.lua")

local ZP = ZombiePlague
local RoundManager = ZP.RoundManager
local PlayerManager = ZP.PlayerManager

do
	local ScrW = ScrW
	local ScrH = ScrH
	local math_min = math.min
	local math_floor = math.floor
	local scaleMul = math_min(ScrW(), ScrH()) / 100

	function ZP.Scale(value)
		return math_floor(value * scaleMul + 0.5)
	end

	hook.Add("OnScreenSizeChanged", "ZP_UIScale", function()
		scaleMul = math_min(ScrW(), ScrH()) / 100
	end)
end

ZP.RNDX = include("rndx.lua")
local RNDX = ZP.RNDX
if RNDX and RNDX.SetDefaultShape then
	RNDX.SetDefaultShape(RNDX.SHAPE_IOS)
end
local IsValid = IsValid
include("cl_roundmanager.lua")
include("cl_particlemanager.lua")
include("cl_message.lua")
include("cl_player.lua")
include("cl_language.lua")
include("cl_hud.lua")
include("cl_menu.lua")
include("cl_keymanager.lua")
include("cl_derma.lua")
include("cl_scoreboard.lua")
include("cl_voice_zp.lua")
include("cl_killfeed.lua")
include("cl_targetid.lua")
include("cl_motd.lua")
include("cl_taunts.lua")

function GM:PlayerFootstep(ply)
	return not ply:GetFootstep() -- Since true = no footsteps, false = footsteps
end
net.Receive("SendServerStatus", function()
	local Info = net.ReadTable()
	RoundManager:SetTimer(Info.Timer)
	RoundManager:SetRoundState(Info.RoundState)
	RoundManager:SetRound(Info.Round)
	for k = 1, #Info.Players do
		local TempPly = Info.Players[k]
		local ply = PlayerManager:DiscoverPlayerByTextID(TempPly.ID)
		if IsValid(ply) then
			ply:SetMaxBatteryCharge(TempPly.Battery)
			ply:SetAmmoPacks(TempPly.AmmoPacks)
			ply:SetZombieClass(TempPly.ZombieClass)
			ply:SetHumanClass(TempPly.HumanClass)
			ply:SetLight(TempPly.Light)
			ply:SetFootstep(TempPly.Footstep)
			ply:SetAbilityPower(TempPly.AbilityPower)
			ply:SetMaxAbilityPower(TempPly.MaxAbilityPower)
		end
	end
end)

local cv_fov = GetConVar("fov_desired")

function GM:CalcView(ply, origin, angles, fov, znear, zfar)
    if not IsValid(ply) then return end
    if ply.IsPlayingTaunt and ply:IsPlayingTaunt() then return end
    if ZP.isEndGame then return end

    local Vehicle = ply:GetVehicle()
    local Weapon  = ply:GetActiveWeapon()

    local view = {
        origin = origin,
        angles = angles,
        fov = fov,
        znear = znear,
        zfar = zfar,
        drawviewer = false
    }

    if IsValid(Vehicle) then return hook.Run("CalcVehicleView", Vehicle, ply, view) end
    if drive.CalcView(ply, view) then return view end
    player_manager.RunClass(ply, "CalcView", view)

    if ply:GetObserverMode() == OBS_MODE_IN_EYE then
        local curFov = cv_fov and cv_fov:GetInt() or 90
        local defFov = cv_fov and tonumber(cv_fov:GetDefault()) or 75
        if view.fov >= defFov then
            view.fov = curFov
        end
    end

    if IsValid(Weapon) and Weapon.CalcView then
        local w_origin, w_angles, w_fov = Weapon:CalcView(ply, Vector(view.origin), Angle(view.angles), view.fov)
        view.origin = w_origin or view.origin
        view.angles = w_angles or view.angles
        view.fov    = w_fov or view.fov
    end

    return view
end

hook.Add("HUDDrawPickupHistory", "removepickuphistory", function()
	return true
end)
hook.Add("InitPostEntity", "PlayerRdy", function()
	if not file.Exists("zombieplague", "DATA") then
		file.CreateDir("zombieplague")
	end
	net.Start("RequestServerStatus")
	net.SendToServer()
end)

hook.Add("NetworkEntityCreated", "ZP_CustomRagdollPlayerColor", function(ent)
	if ent:GetClass() == "prop_ragdoll" then
		ent.GetPlayerColor = function(self)
			return self:GetNW2Vector("PlayerColor", Vector(1, 1, 1))
		end
	end
end)
