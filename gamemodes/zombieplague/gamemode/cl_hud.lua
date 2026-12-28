
local ZP = ZombiePlague
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES
local HUMANS_COLOR = ZP.HUMANS_COLOR
local ZOMBIES_COLOR = ZP.ZOMBIES_COLOR
local HUD_CENTER = ZP.HUD_CENTER
local HUD_BOTTOM = ZP.HUD_BOTTOM
local HUD_LEFT = ZP.HUD_LEFT
local HUD_RIGHT = ZP.HUD_RIGHT
local RoundManager = ZP.RoundManager
local HudManager = ZP.HudManager
local Dictionary = ZP.Dictionary
local RNDX = ZP.RNDX
local Scale = ZP.Scale
local IsNightvisionOn = ZP.IsNightvisionOn

local LocalPlayer = LocalPlayer
local IsValid = IsValid
local CurTime = CurTime
local FrameTime = FrameTime
local DynamicLight = DynamicLight
local ProjectedTexture = ProjectedTexture
local ScrW = ScrW
local ScrH = ScrH
local Color = Color
local Lerp = Lerp
local math_abs = math.abs
local math_max = math.max
local math_min = math.min
local math_floor = math.floor
local math_Approach = math.Approach
local math_Clamp = math.Clamp
local math_sqrt = math.sqrt
local math_ceil = math.ceil
local draw_SimpleText = draw.SimpleText
local draw_DrawText = draw.DrawText
local draw_NoTexture = draw.NoTexture
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawRect = surface.DrawRect
local surface_DrawPoly = surface.DrawPoly
local surface_SetFont = surface.SetFont
local surface_GetTextSize = surface.GetTextSize
local surface_DrawLine = surface.DrawLine
local player_Iterator = player.Iterator
local string_format = string.format
local table_remove = table.remove
local table_Empty = table.Empty
local cam_PushModelMatrix = cam.PushModelMatrix
local cam_PopModelMatrix = cam.PopModelMatrix

local COLOR_BG = Color(10, 12, 10, 214)
local COLOR_BAR_BG = Color(8, 10, 8, 200)
local COLOR_SHADOW = Color(0, 0, 0, 150)
local COLOR_PANEL_EDGE = Color(230, 226, 214, 28)
local COLOR_LABEL = Color(186, 180, 166, 230)
local COLOR_PAPER = Color(230, 226, 214, 255)
local RADAR_UPDATE = Color(0, 255, 0)
local COLOR_NEUTRAL = Color(255, 238, 0, 220)
local COLOR_SHADOW_DROP = Color(0, 0, 0, 90)

local ScrW_cache, ScrH_cache = ScrW(), ScrH()
local panelW, panelH

local hide = {
	CHudHealth = true,
	CHudBattery = true,
	CHudAmmo = true,
	CHudSecondaryAmmo = true,
}

local function DrawPanel(x, y, w, h, radius)
	RNDX.DrawShadows(radius, x, y, w, h, COLOR_SHADOW_DROP, Scale(1.11), Scale(1.67))
	RNDX.Draw(radius, x, y, w, h, COLOR_BG)
	RNDX.DrawOutlined(radius, x, y, w, h, COLOR_PANEL_EDGE, math_max(1, Scale(0.09)))
end

local function DrawHealthIcon(x, y, w, h, col)
	local sz1 = math_floor(h * 0.38)
	local sz2 = math_max(2, math_floor(h * 0.12))
	local cx = x + math_floor(w * 0.16)
	local cy = y + math_floor(h * 0.62)

	RNDX.Draw(1, cx - sz1 / 2, cy - sz2 / 2, sz1, sz2, col)
	RNDX.Draw(1, cx - sz2 / 2, cy - sz1 / 2, sz2, sz1, col)
end

local shieldPoly = { {}, {}, {}, {}, {} }
local innerPoly = { {}, {}, {}, {}, {} }

local function DrawArmorIcon(x, y, w, h, col)
	local sz = math_floor(h * 0.38)
	local cx = x + math_floor(w * 0.16)
	local cy = y + math_floor(h * 0.62)

	shieldPoly[1].x, shieldPoly[1].y = cx - sz/2, cy - sz/2
	shieldPoly[2].x, shieldPoly[2].y = cx + sz/2, cy - sz/2
	shieldPoly[3].x, shieldPoly[3].y = cx + sz/2, cy + sz * 0.1
	shieldPoly[4].x, shieldPoly[4].y = cx,        cy + sz/2
	shieldPoly[5].x, shieldPoly[5].y = cx - sz/2, cy + sz * 0.1

	surface_SetDrawColor(col)
	draw_NoTexture()
	surface_DrawPoly(shieldPoly)

	local gap = math_floor(sz * 0.15)
	innerPoly[1].x, innerPoly[1].y = cx - sz/2 + gap, cy - sz/2 + gap
	innerPoly[2].x, innerPoly[2].y = cx + sz/2 - gap, cy - sz/2 + gap
	innerPoly[3].x, innerPoly[3].y = cx + sz/2 - gap, cy + sz * 0.1
	innerPoly[4].x, innerPoly[4].y = cx,              cy + sz/2 - gap * 1.2
	innerPoly[5].x, innerPoly[5].y = cx - sz/2 + gap, cy + sz * 0.1

	surface_SetDrawColor(COLOR_SHADOW)
	surface_DrawPoly(innerPoly)
end

local function DrawAmmoIcon(x, y, w, h, col)
	local szW = math_max(3, math_floor(h * 0.1))
	local szH = math_floor(h * 0.26)
	local cx = x + math_floor(w * 0.14)
	local cy = y + math_floor(h * 0.62)
	local spacing = szW + Scale(0.37)

	for i = 0, 2 do
		local bx = cx + i * spacing
		RNDX.Draw(Scale(0.18), bx - szW / 2, cy - szH / 2, szW, szH, col)
	end
end

local textScaleMatrix = Matrix()

local function DrawStatPanel(x, y, w, h, title, value, color, iconDrawFunc)
	DrawPanel(x, y, w, h, Scale(0.93))

	if title ~= "" then
		draw_SimpleText(title, "ZPHudLabel", x + Scale(1.3), y + Scale(1.11), COLOR_LABEL, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	if iconDrawFunc then iconDrawFunc(x, y, w, h, color) end

	local valueStr = tostring(value)
	surface_SetFont("HudDefaultCustom")
	local textW = surface_GetTextSize(valueStr)

	local maxTextW = w * 0.52
	local textRightX = x + w - Scale(1.3)
	local textMidY = y + h * 0.64

	if textW > maxTextW then
		local scale = maxTextW / textW

		textScaleMatrix:Identity()
		textScaleMatrix:Translate(Vector(textRightX, textMidY, 0))
		textScaleMatrix:Scale(Vector(scale, scale, 1))
		textScaleMatrix:Translate(Vector(-textRightX, -textMidY, 0))

		cam_PushModelMatrix(textScaleMatrix)
			draw_SimpleText(valueStr, "HudDefaultCustom", textRightX, textMidY, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		cam_PopModelMatrix()
	else
		draw_SimpleText(valueStr, "HudDefaultCustom", textRightX, textMidY, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

local function DrawChip(x, y, w, h, text, color)
	DrawPanel(x, y, w, h, math_floor(h / 2))
	draw_SimpleText(text, "ZPHudChip", x + w / 2, y + h / 2, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local TIMER_TEXT_OFFSET_Y = -0.19
local COLON_OFFSET_Y = 0.28

local function DrawTimerColon(cx, cy, color)
	local size = math_max(3, Scale(0.46))
	local spacing = Scale(0.65)

	RNDX.DrawCircle(cx, cy - spacing, size, color)
	RNDX.DrawCircle(cx, cy + spacing, size, color)
end

local function DrawTimer(timerValue, color)
	local minutes = string_format("%02d", math_floor(timerValue / 60))
	local seconds = string_format("%02d", timerValue % 60)

	local timerW = Scale(13.7)
	local timerH = Scale(4.82)
	local timerX = math_floor(ScrW_cache / 2 - timerW / 2)
	local timerY = Scale(1.48)

	DrawPanel(timerX, timerY, timerW, timerH, Scale(1.11))

	local midX = timerX + math_floor(timerW / 2)
	local midY = timerY + math_floor(timerH / 2) + Scale(TIMER_TEXT_OFFSET_Y)
	local gap = Scale(1.02)

	draw_SimpleText(minutes, "HudDefaultCustom", midX - gap, midY, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw_SimpleText(seconds, "HudDefaultCustom", midX + gap, midY, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	DrawTimerColon(midX, midY + Scale(COLON_OFFSET_Y), color)
end

local function DrawSpectatorTimer(timerValue, color, bandH)
	draw_SimpleText(string_format("%02d:%02d", math_floor(timerValue / 60), timerValue % 60), "ZPHudSpectate", ScrW_cache * 0.5, bandH * 0.5, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function DrawRadarBackground(x, y, radius, color)
	RNDX.DrawCircle(x, y, radius * 2, COLOR_BAR_BG)
	RNDX.DrawCircleOutlined(x, y, radius * 2, color, math_max(1, Scale(0.18)))

	surface_SetDrawColor(color.r, color.g, color.b, 100)
	surface_DrawLine(x - radius, y, x + radius, y)
	surface_DrawLine(x, y - radius, x, y + radius)
end

local nextradarUpdate = 0
local lastRadarUpdate = 0

local radarTargets = {}
local visibleDots = {}

local function DrawRadar(x, y, radius, bgColor, localply, radarDetection, updateTime)
	DrawRadarBackground(x, y, radius, bgColor)

	local radarDetectionSqr = radarDetection * radarDetection
	local dotsize = math_max(4, Scale(0.74)) -- 12 previous

	updateTime = updateTime or 3
	local safeUpdateTime = math_max(updateTime, 0.01)
	localply = localply or LocalPlayer()
	if not IsValid(localply) then return end

	local currentMyPos = localply:GetPos()
	local currentMyAng = localply:GetAngles()

	local forwardY = currentMyAng:Forward()
	local rightX = currentMyAng:Right()

	forwardY.z = 0; forwardY:Normalize()
	rightX.z = 0; rightX:Normalize()

	local function WorldToRadar(targetPos)
		local diff = targetPos - currentMyPos
		local relX = diff:Dot(rightX)
		local relY = diff:Dot(forwardY)

		local drawX = x + (relX / radarDetection) * radius
		local drawY = y - (relY / radarDetection) * radius
		return drawX, drawY
	end

	if nextradarUpdate <= CurTime() then

		lastRadarUpdate = CurTime()
		nextradarUpdate = CurTime() + updateTime

		table_Empty(radarTargets)

		for k, v in player_Iterator() do
			if v == localply or not v:Alive() then continue end
			if v:Team() == TEAM_SPECTATOR then continue end

			local diff = v:GetPos() - currentMyPos
			local dist = diff:Length2DSqr()

			if dist < radarDetectionSqr then
				local teamColor = (v:Team() == TEAM_ZOMBIES) and ZOMBIES_COLOR or HUMANS_COLOR
				local dotColor = Color(teamColor.r, teamColor.g, teamColor.b, 255)
				local realDistance = math_sqrt(dist)
				local triggerProgress = math_Clamp(realDistance / radarDetection, 0, 1)

				radarTargets[#radarTargets + 1] = {
					pos = v:GetPos(),
					color = dotColor,
					trigger = triggerProgress
				}
			end
		end
	end

	local timePassed = CurTime() - lastRadarUpdate
	local progress = math_Clamp(timePassed / safeUpdateTime, 0, 1)

	for i = #radarTargets, 1, -1 do
		local target = radarTargets[i]

		if progress >= target.trigger then
			visibleDots[#visibleDots + 1] = {
				pos = target.pos,
				color = target.color,
				hitTime = CurTime()
			}

			table_remove(radarTargets, i)
		end
	end

	local scanRadius = radius * progress
	local scanAlpha = (1 - progress) * 255
	RADAR_UPDATE.a = scanAlpha
	local scanColor = RADAR_UPDATE

	RNDX.DrawCircleOutlined(x, y, scanRadius * 2, scanColor, math_max(1, Scale(0.18)))

	for i = #visibleDots, 1, -1 do
		local dot = visibleDots[i]

		local timeSinceHit = CurTime() - dot.hitTime
		local alphaRatio = 1 - (timeSinceHit / safeUpdateTime)

		if alphaRatio <= 0 then
			table_remove(visibleDots, i)
		else
			local currentAlpha = math_Clamp(alphaRatio * 255, 0, 255)
			dot.color.a = currentAlpha

			local drawX, drawY = WorldToRadar(dot.pos)

			local dx = drawX - x
			local dy = drawY - y
			if (dx * dx + dy * dy) <= (radius * radius) then
				RNDX.DrawCircle(drawX, drawY, dotsize, dot.color)
			end
		end
	end
end

local function UpdateHUDMetrics()
	ScrW_cache, ScrH_cache = ScrW(), ScrH()

	panelW, panelH = Scale(18.15), Scale(6.67)

	surface.CreateFont("HudDefaultCustom", {
		font = "HalfLife2",
		size = math_max(16, Scale(3.89)),
		weight = 300,
		blursize = 1,
		scanlines = 2,
		antialias = true,
		additive = true,
	})

	surface.CreateFont("ZPHudTitle2", {
		font = "Verdana",
		size = math_max(12, Scale(1.67)),
		weight = 900,
		antialias = true,
	})

	surface.CreateFont("ZPHudLabel", {
		font = "Roboto",
		size = math_max(11, Scale(1.3)),
		weight = 600,
		antialias = true,
	})

	surface.CreateFont("ZPHudChip", {
		font = "Roboto",
		size = math_max(12, Scale(1.48)),
		weight = 700,
		antialias = true,
	})

	surface.CreateFont("ZPHudSpectate", {
		font = "Roboto",
		size = math_max(18, Scale(2.96)),
		weight = 700,
		antialias = true,
		extended = true,
	})
end

UpdateHUDMetrics()
hook.Add("OnScreenSizeChanged", "HUDZombiePlague_Metrics", UpdateHUDMetrics)
hook.Add("HUDShouldDraw", "HideHUD", function(name)
	if hide[name] then return false end
end)

local animTimerValue = 0
local timerEventColor = Color(255, 255, 255)
local timerEventEndTime = 0

net.Receive("ZPTimerEvent", function()
	local eventType = net.ReadUInt(2)
	timerEventEndTime = CurTime() + 1.0
	if eventType == 1 then
		timerEventColor = Color(0, 255, 0)
	elseif eventType == 2 then
		timerEventColor = Color(255, 255, 0)
	elseif eventType == 3 then
		timerEventColor = Color(255, 0, 0)
	end
end)

hook.Add("HUDPaint", "HUDZombiePlague", function()
	local localPly = LocalPlayer()
	if not IsValid(localPly) then return end
	local ply = localPly:Alive() and localPly or localPly:GetObserverTarget()
	local hudcolor
	if IsValid(ply) and ply:IsPlayer() and ply:Alive() then
		hudcolor = (ply:Team() == TEAM_ZOMBIES) and (ZOMBIES_COLOR or Color(255, 0, 0)) or (HUMANS_COLOR or Color(0, 200, 255))
	end

	local realTimerValue = RoundManager:GetTimer() or 0
	local diff = math_abs(realTimerValue - animTimerValue)
	if diff > 1.0 then
		local speed = math_max(10, diff * 2)
		animTimerValue = math_Approach(animTimerValue, realTimerValue, FrameTime() * speed)
	else
		animTimerValue = realTimerValue
	end

	if ZP.IsOpenedMOTD then return end

	if localPly:GetObserverMode() ~= 0 then

		local bandH = Scale(7.22)
		RNDX.Draw(0, 0, 0, ScrW_cache, bandH, Color(0, 0, 0, 150))
		RNDX.Draw(0, 0, ScrH_cache - bandH, ScrW_cache, bandH, Color(0, 0, 0, 150))

		local drawColor = COLOR_PAPER
		if timerEventEndTime > CurTime() then
			local fraction = (timerEventEndTime - CurTime()) / 1.0
			drawColor = Color(
				Lerp(fraction, COLOR_NEUTRAL.r, timerEventColor.r),
				Lerp(fraction, COLOR_NEUTRAL.g, timerEventColor.g),
				Lerp(fraction, COLOR_NEUTRAL.b, timerEventColor.b),
				255
			)
		end

		if animTimerValue > 0 then
			DrawSpectatorTimer(math_ceil(animTimerValue), drawColor, bandH)
		end

		local target = localPly:GetObserverTarget()
		if IsValid(target) and target:IsPlayer() then
			draw_SimpleText(target:Nick() or "", "ZPHudSpectate", ScrW_cache * 0.5, ScrH_cache - bandH * 0.5, hudcolor or COLOR_PAPER, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end

		return
	end

	local ply = localPly:Alive() and localPly or localPly:GetObserverTarget()
	if not IsValid(ply) then return end
	local hudcolor = (ply:Team() == TEAM_ZOMBIES) and (ZOMBIES_COLOR or Color(255, 0, 0)) or (HUMANS_COLOR or Color(0, 200, 255))

	local filter = ply:GetScreenFilter()
	if filter then
		surface_SetDrawColor(filter)
		surface_DrawRect(0, 0, ScrW_cache, ScrH_cache)
	end

	local margin = Scale(2.22)
	local spacing = Scale(1.11)
	local hpX = margin
	local hpY = ScrH_cache - panelH - margin
	local chipH = Scale(2.96)
	local chipY = hpY - chipH - Scale(0.93)

	DrawStatPanel(hpX, hpY, panelW, panelH, Dictionary:GetPhrase("ClassHealth") ~= "ClassHealth" and Dictionary:GetPhrase("ClassHealth") or "Health", ply:Health(), hudcolor, DrawHealthIcon)

	local nextX = hpX + panelW + spacing

	local armor = ply:Armor()
	if armor > 0 then
		DrawStatPanel(nextX, hpY, panelW, panelH, "Armor", armor, hudcolor, DrawArmorIcon)
		nextX = nextX + panelW + spacing
	end

	local chipX = hpX
	if IsNightvisionOn and IsNightvisionOn() and localPly:Alive() then
		local nvColor = localPly:GetNightvisionColor() or Color(0, 255, 0)
		local nvW = Scale(5.93)
		DrawChip(chipX, chipY, nvW, chipH, "NV", nvColor)
		chipX = chipX + nvW + Scale(0.74)
	end

	local wpn = ply:GetActiveWeapon()
	if IsValid(wpn) then
		local clip = wpn:Clip1()
		local maxClip = wpn:GetMaxClip1()
		local ammoType = wpn:GetPrimaryAmmoType()
		local reserve = ply:GetAmmoCount(ammoType)

		if clip >= 0 or (ammoType ~= -1 and reserve > 0) then
			local ammoText = tostring(reserve)
			if clip >= 0 then
				ammoText = clip .. " / " .. maxClip
			end

			local ammoX = ScrW_cache - panelW - margin
			DrawStatPanel(ammoX, hpY, panelW, panelH, "Ammo", ammoText, hudcolor, DrawAmmoIcon)
		end
	end

	if animTimerValue > 0 then
		local drawColor = hudcolor
		if timerEventEndTime > CurTime() then
			local fraction = (timerEventEndTime - CurTime()) / 1.0
			drawColor = Color(
				Lerp(fraction, hudcolor.r, timerEventColor.r),
				Lerp(fraction, hudcolor.g, timerEventColor.g),
				Lerp(fraction, hudcolor.b, timerEventColor.b),
				hudcolor.a or 255
			)
		end
		DrawTimer(math_ceil(animTimerValue), drawColor)
	end

	local radius = Scale(6.67)
	local radarY = Scale(8.89)
	local radarDetection = 2000 --1000 previous
	DrawRadar(margin + radius, radarY, radius, hudcolor, localPly, radarDetection, 1.5)

end)

local NVLight

local function DestroyNightvisionLight()
	if IsValid(NVLight) then
		NVLight:Remove()
	end
	NVLight = nil
end

local function UpdateNightvisionLight(ply)
	if not IsValid(NVLight) then
		NVLight = ProjectedTexture()
		if not IsValid(NVLight) then return end

		NVLight:SetTexture("effects/flashlight001")
		NVLight:SetNearZ(8)
		NVLight:SetFarZ(1100)
		NVLight:SetFOV(95)
		NVLight:SetEnableShadows(false)
		NVLight:SetBrightness(4)
	end

	local nColor = ply:GetNightvisionColor() or color_white
	NVLight:SetColor(nColor)
	NVLight:SetPos(ply:EyePos())
	NVLight:SetAngles(ply:EyeAngles())
	NVLight:Update()
end

hook.Add("Think", "ZPSpecialLights", function()
	local localPly = LocalPlayer()
	if not IsValid(localPly) then
		DestroyNightvisionLight()
		return
	end

	if IsNightvisionOn and IsNightvisionOn() and localPly:Alive() then
		UpdateNightvisionLight(localPly)
	else
		DestroyNightvisionLight()
	end

	for _, ply in player_Iterator() do
		local NColor = ply.GetLight and ply:GetLight()
		if NColor then
			local dlight = DynamicLight(ply:EntIndex())
			if dlight then
				dlight.pos = ply:GetPos()
				dlight.r, dlight.g, dlight.b = NColor.r, NColor.g, NColor.b
				dlight.brightness, dlight.Decay, dlight.Size, dlight.DieTime = 2, 1000, 250, CurTime() + 0.5
			end
		end
	end
end)

hook.Add("ShutDown", "ZPNightvisionLightCleanup", DestroyNightvisionLight)

do
	local init = {HUDConfig = {}, SaveFileName = "zombieplague/hudconfig.json", HudComponents = {}}
	local _zp_dst = ZombiePlague.HudManager
	for _zp_k, _zp_v in pairs(init) do
		_zp_dst[_zp_k] = _zp_v
	end
end

function HudManager:CreateHudInfo(HudComponentID, TextFunction, InfoFunction, ShouldRenderFunction)
	local HudComponent = {HudComponentID = HudComponentID}
	function HudComponent:TextFunction(ply)
		return TextFunction(ply)
	end
	function HudComponent:InfoFunction(ply)
		return InfoFunction(ply)
	end
	function HudComponent:ShouldRenderFunction(ply)
		return ShouldRenderFunction(ply)
	end
	self.HudComponents[#self.HudComponents + 1] = HudComponent
end

function HudManager:CreateTextDisplayBox(TextProperties, BorderSize, CornerRadius, BorderColor, BodyColor, XPosEnum, YPosEnum)
	local Text = TextProperties.Text
	local TextFont = TextProperties.TextFont
	local TextColor = TextProperties.TextColor
	local TextMargin = TextProperties.TextMargin or 0

	local Width, Height = HudManager:CalculateTextSize(Text, TextFont)
	local XPosition, YPosition = self:CalculatePos(XPosEnum, YPosEnum, Width, Height, Scale(1.85), Scale(1.85))
	local DrawXPosition = (XPosition or (ScrW_cache / 2  - (Width / 2) - TextMargin))
	local DrawYPosition = (YPosition or (ScrH_cache / 2 - (Height / 2) - TextMargin))
	local ExtraMarginSize = TextMargin * 2

	HudManager:CreateBox(BorderSize, CornerRadius, BorderColor, BodyColor, DrawXPosition, DrawYPosition, Width + ExtraMarginSize, Height + ExtraMarginSize)

	draw_DrawText(Text, TextFont, DrawXPosition + TextMargin, DrawYPosition + TextMargin, TextColor, TEXT_ALIGN_LEFT)
end

function HudManager:CreateBox(BorderSize, CornerRadius, BorderColor, BodyColor, XPosition, YPosition, Width, Height)
	if BorderSize > 0 and BorderColor and BorderColor.a > 0 then
		RNDX.Draw(CornerRadius, XPosition, YPosition, Width, Height, BorderColor)

		Width = Width - (BorderSize * 2)
		Height = Height - (BorderSize * 2)
		XPosition = XPosition + BorderSize
		YPosition = YPosition + BorderSize
	end

	if BodyColor and BodyColor.a > 0 then
		RNDX.Draw(CornerRadius, XPosition, YPosition, Width, Height, BodyColor)
	end
end

function HudManager:CalculateTextSize(Text, TextFont)
	surface_SetFont(TextFont)

	return surface_GetTextSize(Text)
end

function HudManager:CalculatePos(XPosENum, YPosEnum, Width, Height, BorderX, BorderY)
	local BorderX = BorderX or 0
	local BorderY = BorderY or 0

	local XPos = BorderX
	local YPos = BorderY

	if XPosENum == HUD_CENTER then
		XPos = (ScrW_cache / 2) - (Width / 2)
	elseif XPosENum == HUD_RIGHT then
		XPos = ScrW_cache - Width - BorderX
	end

	if YPosEnum == HUD_CENTER then
		YPos = (ScrH_cache / 2) - (Height / 2)
	elseif YPosEnum == HUD_BOTTOM then
		YPos = ScrH_cache - Height - BorderY
	end

	return XPos, YPos
end

function HudManager:GetConfig(Component, Name)
	return self.HUDConfig[Component][Name]
end

function HudManager:GetComponentConfig(Component)
	return self.HUDConfig[Component]
end

function HudManager:LoadHudInformation()
	self.HUDConfig.Menu = self:CreateHudComponentInfo(HUD_LEFT, HUD_CENTER)
	self.HUDConfig.Status = self:CreateHudComponentInfo(HUD_LEFT, HUD_BOTTOM)
	self.HUDConfig.Timer = self:CreateHudComponentInfo(HUD_CENTER, HUD_BOTTOM)
end

function HudManager:Save()
end

function HudManager:CreateHudComponentInfo(XPos, YPos)
	return {
		Border = Color(0, 0, 0, 144),
		Body = Color(0, 0, 0, 144),
		Text = Color(255, 255, 255, 255),
		Font = "Trebuchet18",
		XPos = XPos,
		YPos = YPos
	}
end

HudManager:LoadHudInformation()
--[[ HudManager:CreateHudInfo("HUDZPSpectatingPlayer", function()
	return Dictionary:GetPhrase("HUDSpectatingPlayer")
end, function(ply)
	return ply:Name()
end, function()
	return not LocalPlayer():Alive()
end)
HudManager:CreateHudInfo("HUDZPClass", function()
	return Dictionary:GetPhrase("ClassClass")
end, function(ply)
	return ply:GetZPClass()
end, function()
	return true
end)
HudManager:CreateHudInfo("HUDHealth", function()
	return Dictionary:GetPhrase("ClassHealth")
end, function(ply)
	return ply:Health()
end, function()
	return true
end)
HudManager:CreateHudInfo("HUDArmor", function()
	return Dictionary:GetPhrase("ClassArmor")
end, function(ply)
	return ply:Armor()
end, function(ply)
	return ply:Armor() > 0
end)
HudManager:CreateHudInfo("HUDOxygenLevel", function()
	return Dictionary:GetPhrase("ClassOxygenLevel")
end, function(ply)
	return string.format("%.2f", (ply:GetBreath() / ply:GetMaxBreath()) * 100) .. "%"
end, function(ply)
	return ply:GetBreath() < ply:GetMaxBreath()
end)
HudManager:CreateHudInfo("HUDBattery", function()
	return Dictionary:GetPhrase("ClassBattery")
end, function(ply)
	return string.format("%.2f", (ply:GetBattery() / ply:GetMaxBatteryCharge()) * 100) .. "%"
end, function(ply)
	return ply:GetBattery() < ply:GetMaxBatteryCharge()
end)
HudManager:CreateHudInfo("HUDAbilityPower", function()
	return Dictionary:GetPhrase("ClassAbilityPower")
end, function(ply)
	return string.format("%.2f", (ply:GetAbilityPower() / ply:GetMaxAbilityPower()) * 100) .. "%"
end, function(ply)
	return ply:GetAbilityPower() < ply:GetMaxAbilityPower()
end)

HudManager:CreateHudInfo("HUDAP", function()
	return Dictionary:GetPhrase("AP")
end, function(ply)
	return ply:GetAmmoPacks()
end, function()
	return true
end) ]]