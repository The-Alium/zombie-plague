local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES
local HUMANS_COLOR = ZP.HUMANS_COLOR
local ZOMBIES_COLOR = ZP.ZOMBIES_COLOR
local RNDX = ZP.RNDX
local Scale = ZP.Scale

local LocalPlayer = LocalPlayer
local IsValid = IsValid
local ScrW = ScrW
local ScrH = ScrH
local math_floor = math.floor
local surface_SetFont = surface.SetFont
local surface_GetTextSize = surface.GetTextSize
local draw_SimpleText = draw.SimpleText
local tostring = tostring
local OBS_MODE_NONE = OBS_MODE_NONE

local COLOR_BG = Color(10, 12, 10, 200)
local COLOR_PAPER = Color(230, 226, 214, 255)
local FONT = "ZPHudChip"

local ScrW_cache, ScrH_cache = ScrW(), ScrH()
local padX, padY, gap, radius, yOff

local cachedEnt
local cachedNick = ""
local cachedNickW, cachedNickH = 0, 0
local cachedHp = -1
local cachedHpText = "0"
local cachedHpW = 0
local cachedTeam
local cachedColor = COLOR_PAPER

local function UpdateMetrics()
	ScrW_cache, ScrH_cache = ScrW(), ScrH()
	padX = Scale(0.93)
	padY = Scale(0.46)
	gap = Scale(0.93)
	radius = Scale(0.56)
	yOff = Scale(3.15)
	cachedEnt = nil
end

UpdateMetrics()
hook.Add("OnScreenSizeChanged", "ZPTargetID_Metrics", UpdateMetrics)

function GM:HUDDrawTargetID()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end
	if not ply:Alive() or ply:GetObserverMode() ~= OBS_MODE_NONE then return end

	local trace = ply:GetEyeTrace()
	if not trace.HitNonWorld then return end

	local ent = trace.Entity
	if not IsValid(ent) or not ent:IsPlayer() then return end

	local nick = ent:Nick()
	if ent ~= cachedEnt or nick ~= cachedNick then
		cachedEnt = ent
		cachedNick = nick
		surface_SetFont(FONT)
		cachedNickW, cachedNickH = surface_GetTextSize(nick)
		cachedHp = -1
		cachedTeam = nil
	end

	local hp = ent:Health()
	if hp < 0 then hp = 0 end
	if hp ~= cachedHp then
		cachedHp = hp
		cachedHpText = tostring(hp)
		surface_SetFont(FONT)
		cachedHpW = surface_GetTextSize(cachedHpText)
	end

	local team = ent:Team()
	if team ~= cachedTeam then
		cachedTeam = team
		if team == TEAM_ZOMBIES then
			cachedColor = ZOMBIES_COLOR
		elseif team == TEAM_HUMANS then
			cachedColor = HUMANS_COLOR
		else
			cachedColor = COLOR_PAPER
		end
	end

	local boxW = padX * 2 + cachedNickW + gap + cachedHpW
	local boxH = padY * 2 + cachedNickH
	local x = math_floor((ScrW_cache - boxW) * 0.5)
	local y = math_floor(ScrH_cache * 0.5 + yOff)
	local midY = y + boxH * 0.5

	RNDX.Draw(radius, x, y, boxW, boxH, COLOR_BG)
	draw_SimpleText(nick, FONT, x + padX, midY, cachedColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw_SimpleText(cachedHpText, FONT, x + boxW - padX, midY, COLOR_PAPER, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
