HUD_TOP = 1
HUD_CENTER = 2
HUD_BOTTOM = 3
HUD_LEFT = 4
HUD_RIGHT = 5

local COLOR_BG = Color(0, 0, 0, 150)
local COLOR_BAR_BG = Color(0, 0, 0, 197)
local COLOR_SHADOW = Color(0, 0, 0, 150)
local RADAR_UPDATE = Color(0, 255, 0)
local COLOR_NEUTRAL = Color(255, 238, 0, 150)
local COLOR_GREEN_GRENADE = Color(0, 255, 90)

local BASE_W, BASE_H = 1920, 1080

local ScrW_cache, ScrH_cache = ScrW(), ScrH()
local uiScale = 1
local panelW, panelH, barH, fillH

local function S(value)
	return math.floor(value * uiScale + 0.5)
end

local hide = {
	CHudHealth = true,
	CHudBattery = true,
	CHudAmmo = true,
	CHudSecondaryAmmo = true,
}

-- Dictionary загружается позже этого файла, поэтому перевод берём при первом вызове в HUDPaint
local TimeTranslation = nil

local function DrawHealthIcon(x, y, w, h, col)
	local sz1 = math.floor(h * 0.45)
	local sz2 = math.floor(h * 0.15)
	local cx = x + math.floor(w * 0.2)
	local cy = y + math.floor(h * 0.35)

	draw.RoundedBox(1, cx - sz1/2, cy - sz2/2, sz1, sz2, col)
	draw.RoundedBox(1, cx - sz2/2, cy - sz1/2, sz2, sz1, col)
end

local shieldPoly = { {}, {}, {}, {}, {} }
local innerPoly = { {}, {}, {}, {}, {} }

local function DrawArmorIcon(x, y, w, h, col)
	local sz = math.floor(h * 0.45)
	local cx = x + math.floor(w * 0.2)
	local cy = y + math.floor(h * 0.35)

	shieldPoly[1].x, shieldPoly[1].y = cx - sz/2, cy - sz/2
	shieldPoly[2].x, shieldPoly[2].y = cx + sz/2, cy - sz/2
	shieldPoly[3].x, shieldPoly[3].y = cx + sz/2, cy + sz * 0.1
	shieldPoly[4].x, shieldPoly[4].y = cx,        cy + sz/2
	shieldPoly[5].x, shieldPoly[5].y = cx - sz/2, cy + sz * 0.1

	surface.SetDrawColor(col)
	draw.NoTexture()
	surface.DrawPoly(shieldPoly)

	local gap = math.floor(sz * 0.15)
	innerPoly[1].x, innerPoly[1].y = cx - sz/2 + gap, cy - sz/2 + gap
	innerPoly[2].x, innerPoly[2].y = cx + sz/2 - gap, cy - sz/2 + gap
	innerPoly[3].x, innerPoly[3].y = cx + sz/2 - gap, cy + sz * 0.1
	innerPoly[4].x, innerPoly[4].y = cx,              cy + sz/2 - gap * 1.2
	innerPoly[5].x, innerPoly[5].y = cx - sz/2 + gap, cy + sz * 0.1

	surface.SetDrawColor(COLOR_SHADOW)
	surface.DrawPoly(innerPoly)
end

local function DrawAPIcon(x, y, w, h, col)
	local szW = math.floor(h * 0.3)
	local szH = math.floor(h * 0.4)
	local cx = x + math.floor(w * 0.2)
	local cy = y + math.floor(h * 0.35)
	local offset = S(5)

	draw.RoundedBox(S(2), cx - szW/2 + offset, cy - szH/2 - offset, szW, szH, col)
	draw.RoundedBox(S(2), cx - szW/2, cy - szH/2, szW, szH, Color(col.r * 0.7, col.g * 0.7, col.b * 0.7))
end

local function DrawAmmoIcon(x, y, w, h, col)
	local szW = math.floor(h * 0.12)
	local szH = math.floor(h * 0.3)
	local cx = x + math.floor(w * 0.2)
	local cy = y + math.floor(h * 0.35)
	local spacing = szW + S(4)

	for i = 0, 2 do
		local bx = cx + i * spacing
		draw.RoundedBox(S(2), bx - szW/2, cy - szH/2, szW, szH, col)
	end
end

-- Состояние отдельно для каждой иконки гранаты
local grenade_state = { end_seen = 0, start_local = 0 }
local grenade_green_state = { end_seen = 0, start_local = 0 }

---@param cx number
---@param cy number
---@param size number
---@param col Color
local function DrawGrenadeIcon( cx, cy, size, col )
	local body_r = size * 0.2
	local body_y = cy + size * 0.08

	RNDX.DrawCircle( cx, body_y, body_r * 2, col )
	RNDX.Draw( S( 2 ), cx - size * 0.08, body_y - body_r - size * 0.1, size * 0.16, size * 0.12, col )
	RNDX.Draw( S( 2 ), cx + size * 0.06, body_y - body_r - size * 0.14, size * 0.06, size * 0.2, col )
end

---@param ply Player
---@param col Color
---@param x number
---@param hp_y number
---@param nw_name string
---@param state table
local function DrawGrenadeRespawn( ply, col, x, hp_y, nw_name, state )
	local size = panelH
	local bar_gap = S( 7 )
	local total_h = size + bar_gap + barH
	local y = hp_y - S( 10 ) - total_h
	local cx = x + size / 2
	local cy = y + size / 2

	local end_time = ply:GetNW2Float( nw_name, 0 )
	local fraction = 0

	if end_time > 0 then
		if end_time ~= state.end_seen then
			state.end_seen = end_time
			state.start_local = CurTime()
		end

		local duration = end_time - state.start_local

		if duration > 0 then
			fraction = math.Clamp( ( CurTime() - state.start_local ) / duration, 0, 1 )
		end
	else
		state.end_seen = 0
	end

	draw.RoundedBox( S( 6 ), x, y, size, size, COLOR_BG )

	DrawGrenadeIcon( cx, cy, size, col )

	local bar_y = y + size + bar_gap
	draw.RoundedBox( S( 2 ), x, bar_y, size, barH, COLOR_BAR_BG )

	local fill_w = math.max( 0, ( size - S( 15 ) ) * fraction )
	if fill_w > 0 then
		draw.RoundedBox( 0, x + S( 7 ), bar_y + S( 5 ), fill_w, fillH, col )
	end
end

local textScaleMatrix = Matrix()

local function DrawStatPanel(x, y, w, h, title, value, fraction, color, iconDrawFunc, hideBar)
	draw.RoundedBox(S(6), x, y, w, h, COLOR_BG)

	if iconDrawFunc then iconDrawFunc(x, y, w, h, color) end

	local titleOffset = math.floor(h * 0.35)
	local textX = x + math.floor(w * 0.1)

	if title ~= "" then
		draw.SimpleText(title, "ZPHudTitle2", textX, y + h + S(5) - titleOffset, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local valueStr = tostring(value)
	surface.SetFont("HudDefaultCustom")
	local textW = surface.GetTextSize(valueStr)

	local maxTextW = w * 0.55

	local textRightX = x + w - S(15)
	local textMidY = y + h / 2

	if textW > maxTextW then
		local scale = maxTextW / textW

		textScaleMatrix:Identity()
		textScaleMatrix:Translate(Vector(textRightX, textMidY, 0))
		textScaleMatrix:Scale(Vector(scale, scale, 1))
		textScaleMatrix:Translate(Vector(-textRightX, -textMidY, 0))

		cam.PushModelMatrix(textScaleMatrix)
			draw.SimpleText(valueStr, "HudDefaultCustom", textRightX, textMidY, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		cam.PopModelMatrix()
	else
		draw.SimpleText(valueStr, "HudDefaultCustom", textRightX, textMidY, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	if not hideBar then
		local barY = y + h + S(7)
		draw.RoundedBox(S(2), x, barY, w, barH, COLOR_BAR_BG)

		local fillW = math.max(0, (w - S(15)) * math.Clamp(fraction, 0, 1))
		draw.RoundedBox(0, x + S(7), barY + S(5), fillW, fillH, color)
	end
end

local TIMER_TEXT_OFFSET_Y = -3
local COLON_OFFSET_Y = 4

local function DrawTimerColon(cx, cy, color)
	local size = math.max(3, S(10))
	local radius = size / 2
	local spacing = S(9)
	local lineStep = 2
	local alpha = color.a or 255
	local lineColor = Color(color.r, color.g, color.b, alpha * 0.9)
	local gapColor = Color(color.r, color.g, color.b, alpha * 0.3)

	local left = math.floor(cx - radius)
	local right = math.ceil(cx + radius)

	for side = -1, 1, 2 do
		local y = cy + side * spacing
		local top = math.floor(y - radius)

		for row = 0, size - 1 do
			local rowColor = (row % lineStep == 0) and lineColor or gapColor
			render.SetScissorRect(left, top + row, right, top + row + 1, true)
			RNDX.DrawCircle(cx, y, size, rowColor)
		end
	end

	render.SetScissorRect(0, 0, 0, 0, false)
end

local function DrawTimer(timerValue, color)
	local minutes = string.format("%02d", math.floor(timerValue / 60))
	local seconds = string.format("%02d", timerValue % 60)

	local timerW = S(140)
	local timerH = math.floor(panelH * 0.7)
	local timerX = math.floor(ScrW_cache / 2 - timerW / 2)
	local timerY = ScrH_cache - panelH

	draw.RoundedBox(S(6), timerX, timerY, timerW, timerH, COLOR_BG)

	local midX = timerX + math.floor(timerW / 2)
	local midY = timerY + math.floor(timerH / 2) + S(TIMER_TEXT_OFFSET_Y)
	local gap = S(11)

	draw.SimpleText(minutes, "HudDefaultCustom", midX - gap, midY, color, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.SimpleText(seconds, "HudDefaultCustom", midX + gap, midY, color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	DrawTimerColon(midX, midY + S(COLON_OFFSET_Y), color)
end

local function DrawRadarBackground(x, y, radius, color)
	RNDX.DrawCircle(x, y, radius * 2, COLOR_BAR_BG)
	RNDX.DrawCircleOutlined(x, y, radius * 2, color, math.max(1, S(2)))

	surface.SetDrawColor(color.r, color.g, color.b, 100)
	surface.DrawLine(x - radius, y, x + radius, y)
	surface.DrawLine(x, y - radius, x, y + radius)
end

local nextradarUpdate = 0
local lastRadarUpdate = 0

local radarTargets = {}
local visibleDots = {}

local function DrawRadar(x, y, radius, bgColor, localply, radarDetection, updateTime)
	DrawRadarBackground(x, y, radius, bgColor)

	local radarDetectionSqr = radarDetection * radarDetection
	local dotsize = math.max(4, S(8)) -- 12 previous

	updateTime = updateTime or 3
	local safeUpdateTime = math.max(updateTime, 0.01)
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

		table.Empty(radarTargets)

		for k, v in player.Iterator() do
			if v == localply or not v:Alive() then continue end
			if v:Team() == TEAM_SPECTATOR then continue end

			local diff = v:GetPos() - currentMyPos
			local dist = diff:Length2DSqr()

			if dist < radarDetectionSqr then
				local dotColor = (v:Team() == TEAM_ZOMBIES) and (ZOMBIES_COLOR or Color(255, 0, 0)) or (HUMANS_COLOR or Color(0, 200, 255))
				local realDistance = math.sqrt(dist)
				local triggerProgress = math.Clamp(realDistance / radarDetection, 0, 1)

				table.insert(radarTargets, {
					pos = v:GetPos(),
					color = dotColor,
					trigger = triggerProgress
				})
			end
		end
	end

	local timePassed = CurTime() - lastRadarUpdate
	local progress = math.Clamp(timePassed / safeUpdateTime, 0, 1)

	for i = #radarTargets, 1, -1 do
		local target = radarTargets[i]

		if progress >= target.trigger then
			table.insert(visibleDots, {
				pos = target.pos,
				color = target.color,
				hitTime = CurTime()
			})

			table.remove(radarTargets, i)
		end
	end

	local scanRadius = radius * progress
	local scanAlpha = (1 - progress) * 255
	local scanColor = Color(RADAR_UPDATE.r, RADAR_UPDATE.g, RADAR_UPDATE.b, scanAlpha)

	RNDX.DrawCircleOutlined(x, y, scanRadius * 2, scanColor, math.max(1, S(2)))

	for i = #visibleDots, 1, -1 do
		local dot = visibleDots[i]

		local timeSinceHit = CurTime() - dot.hitTime
		local alphaRatio = 1 - (timeSinceHit / safeUpdateTime)

		if alphaRatio <= 0 then
			table.remove(visibleDots, i)
		else
			local currentAlpha = math.Clamp(alphaRatio * 255, 0, 255)
			local fadedDotColor = Color(dot.color.r, dot.color.g, dot.color.b, currentAlpha)

			local drawX, drawY = WorldToRadar(dot.pos)

			local dx = drawX - x
			local dy = drawY - y
			if (dx * dx + dy * dy) <= (radius * radius) then
				RNDX.DrawCircle(drawX, drawY, dotsize, fadedDotColor)
			end
		end
	end
end

local function UpdateHUDMetrics()
	ScrW_cache, ScrH_cache = ScrW(), ScrH()
	uiScale = math.min(ScrW_cache / BASE_W, ScrH_cache / BASE_H)

	panelW, panelH = S(213), S(67)
	barH, fillH = S(20), S(9)

	surface.CreateFont("HudDefaultCustom", {
		font = "HalfLife2",
		size = math.max(16, S(48)),
		weight = 300,
		blursize = 1,
		scanlines = 2,
		antialias = true,
		additive = true,
	})

	surface.CreateFont("ZPHudTitle2", {
		font = "Verdana",
		size = math.max(12, S(21)),
		weight = 900,
		antialias = true,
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
	local ply = localPly:Alive() and localPly or localPly:GetObserverTarget()
	local hudcolor
	if IsValid(ply) and ply:IsPlayer() and ply:Alive() then
		hudcolor = (ply:Team() == TEAM_ZOMBIES) and (ZOMBIES_COLOR or Color(255, 0, 0)) or (HUMANS_COLOR or Color(0, 200, 255))
	end

	local realTimerValue = RoundManager:GetTimer() or 0
	animTimerValue = realTimerValue

	if IsOpenedMOTD then return end

	if localPly:GetObserverMode() ~= 0 then

		local bandH = math.floor(ScrH_cache / 8)

		RNDX.Draw(0, 0, 0, ScrW_cache, bandH, Color(0,0,0,200))
		RNDX.Draw(0, 0, ScrH_cache - bandH, ScrW_cache, bandH, Color(0,0,0,200))

		local textY = ScrH_cache - bandH + bandH / 2
		local target = localPly:GetObserverTarget()

		if IsValid(target) and target:IsPlayer() then
			local targethp = target:Health()
			local nickhp = target:Nick() .. "(" .. targethp .. ")"
			surface.SetFont("ZPHudTitle2")
			surface.SetTextColor(hudcolor or Color(255, 255, 255))
			local len = surface.GetTextSize(nickhp)
			surface.SetTextPos(ScrW_cache / 2 - len / 2, textY)
			surface.DrawText(nickhp)
		end

		local timeStr = string.FormattedTime(math.ceil(animTimerValue), "%02i : %02i")
		local drawColor = COLOR_NEUTRAL
		if timerEventEndTime > CurTime() then
			local fraction = (timerEventEndTime - CurTime()) / 1.0
			drawColor = Color(
				Lerp(fraction, COLOR_NEUTRAL.r, timerEventColor.r),
				Lerp(fraction, COLOR_NEUTRAL.g, timerEventColor.g),
				Lerp(fraction, COLOR_NEUTRAL.b, timerEventColor.b),
				COLOR_NEUTRAL.a
			)
		end

		TimeTranslation = TimeTranslation or Dictionary:GetPhrase("SpectatorTime")
		local label = TimeTranslation .. timeStr
		surface.SetFont("ZPHudTitle2")
		surface.SetTextColor(drawColor)
		local labelW = surface.GetTextSize(label)
		surface.SetTextPos(math.min(ScrW_cache - ScrW_cache / 10, ScrW_cache - labelW - S(20)), textY)
		surface.DrawText(label)

		return
	end

	local ply = localPly:Alive() and localPly or localPly:GetObserverTarget()
	if not IsValid(ply) then return end
	local hudcolor = (ply:Team() == TEAM_ZOMBIES) and (ZOMBIES_COLOR or Color(255, 0, 0)) or (HUMANS_COLOR or Color(0, 200, 255))

	local filter = ply:GetScreenFilter()
	if filter then
		draw.RoundedBox(0, 0, 0, ScrW_cache, ScrH_cache, filter)
	end

	local margin = S(30)
	local spacing = S(20)
	local hpX = margin
	local hpY = ScrH_cache - panelH - S(45)

	local maxHp = math.max(ply:GetMaxHealth(), 100)
	DrawStatPanel(hpX, hpY, panelW, panelH, "Health", ply:Health(), ply:Health() / maxHp, hudcolor, DrawHealthIcon)

	local nextX = hpX + panelW + spacing

	local armor = ply:Armor()
	if armor > 0 then
		DrawStatPanel(nextX, hpY, panelW, panelH, "Armor", armor, math.Clamp(armor / 100, 0, 1), hudcolor, DrawArmorIcon)
		nextX = nextX + panelW + spacing
	end

	if ply.GetAmmoPacks then
		local apW = math.floor(panelW * 0.75)
		local apH = math.floor(panelH * 0.75)

		DrawStatPanel(nextX, hpY + panelH - apH, apW, apH, "AP", ply:GetAmmoPacks() or 0, 1, hudcolor, DrawAPIcon, true)
	end

	local wpn = ply:GetActiveWeapon()
	if IsValid(wpn) then
		local clip = wpn:Clip1()
		local maxClip = wpn:GetMaxClip1()
		local ammoType = wpn:GetPrimaryAmmoType()
		local reserve = ply:GetAmmoCount(ammoType)

		if clip >= 0 or (ammoType ~= -1 and reserve > 0) then
			local ammoText, fraction = tostring(reserve), 1
			if clip >= 0 then
				ammoText = clip .. " / " .. maxClip
				fraction = (maxClip and maxClip > 0) and (clip / maxClip) or 1
			end

			local ammoX = ScrW_cache - panelW - margin
			DrawStatPanel(ammoX, hpY, panelW, panelH, "Ammo", ammoText, fraction, hudcolor, DrawAmmoIcon)
		end
	end

	if ply:Team() == TEAM_ZOMBIES then
		local grenade_x = ScrW_cache - margin - panelH

		DrawGrenadeRespawn( ply, hudcolor, grenade_x, hpY, "zp.PushGrenadeRespawn", grenade_state )

		DrawGrenadeRespawn( ply, COLOR_GREEN_GRENADE, grenade_x - panelH - S( 10 ), hpY, "zp.PushGrenadeRespawnGreen", grenade_green_state )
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
		DrawTimer(math.ceil(animTimerValue), drawColor)
	end

	local radius = S(108)
	local radarY = S(130)
	local radarDetection = 2000 --1000 previous
	DrawRadar(margin + radius, radarY, radius, hudcolor, localPly, radarDetection, 1.5)

end)

hook.Add("Think", "ZPSpecialLights", function()
	local localPly = LocalPlayer()

	if IsNightvisionOn and IsNightvisionOn() then
		local dlight = DynamicLight(localPly:EntIndex())
		if dlight then
			local NColor = localPly:GetNightvisionColor() or color_white
			dlight.pos = localPly:GetShootPos()
			dlight.r, dlight.g, dlight.b = NColor.r, NColor.g, NColor.b
			dlight.brightness, dlight.Decay, dlight.Size, dlight.DieTime = 2, 1000, 750, CurTime() + 1
		end
	end

	for _, ply in ipairs(player.GetAll()) do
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

HudManager = {HUDConfig = {}, SaveFileName = "zombieplague/hudconfig.json", HudComponents = {}}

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
	table.insert(self.HudComponents, HudComponent)
end

function HudManager:CreateTextDisplayBox(TextProperties, BorderSize, CornerRadius, BorderColor, BodyColor, XPosEnum, YPosEnum)
	local Text = TextProperties.Text
	local TextFont = TextProperties.TextFont
	local TextColor = TextProperties.TextColor
	local TextMargin = TextProperties.TextMargin or 0

	local Width, Height = HudManager:CalculateTextSize(Text, TextFont)
	local XPosition, YPosition = self:CalculatePos(XPosEnum, YPosEnum, Width, Height, S(20), S(20))
	local DrawXPosition = (XPosition or (ScrW() / 2  - (Width / 2) - TextMargin))
	local DrawYPosition = (YPosition or (ScrH() / 2 - (Height / 2) - TextMargin))
	local ExtraMarginSize = TextMargin * 2

	HudManager:CreateBox(BorderSize, CornerRadius, BorderColor, BodyColor, DrawXPosition, DrawYPosition, Width + ExtraMarginSize, Height + ExtraMarginSize)

	draw.DrawText(Text, TextFont, DrawXPosition + TextMargin, DrawYPosition + TextMargin, TextColor, TEXT_ALIGN_LEFT)
end

function HudManager:CreateBox(BorderSize, CornerRadius, BorderColor, BodyColor, XPosition, YPosition, Width, Height)
	if BorderSize > 0 and BorderColor.a > 0 then
		draw.RoundedBox(CornerRadius, XPosition, YPosition, Width, Height, BorderColor)

		Width = Width - (BorderSize * 2)
		Height = Height - (BorderSize * 2)
		XPosition = XPosition + BorderSize
		YPosition = YPosition + BorderSize
	end

	if BodyColor.a > 0 then
		draw.RoundedBox(CornerRadius, XPosition, YPosition, Width, Height, BodyColor)
	end
end

function HudManager:CalculateTextSize(Text, TextFont)
	surface.SetFont(TextFont)

	return surface.GetTextSize(Text)
end

function HudManager:CalculatePos(XPosENum, YPosEnum, Width, Height, BorderX, BorderY)
	local BorderX = BorderX or 0
	local BorderY = BorderY or 0

	local XPos = BorderX
	local YPos = BorderY

	if XPosENum == HUD_CENTER then
		XPos = (ScrW() / 2) - (Width / 2)
	elseif XPosENum == HUD_RIGHT then
		XPos = ScrW() - Width - BorderX
	end

	if YPosEnum == HUD_CENTER then
		YPos = (ScrH() / 2) - (Height / 2)
	elseif YPosEnum == HUD_BOTTOM then
		YPos = ScrH() - Height - BorderY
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

do
	local CountDownSound = {
	    "zombieplague_de/timer/one.wav",
	    "zombieplague_de/timer/two.wav",
	    "zombieplague_de/timer/three.wav",
	    "zombieplague_de/timer/four.wav",
	    "zombieplague_de/timer/five.wav",
	    "zombieplague_de/timer/six.wav",
	    "zombieplague_de/timer/seven.wav",
	    "zombieplague_de/timer/eight.wav",
	    "zombieplague_de/timer/nine.wav",
	    "zombieplague_de/timer/ten.wav",
	}
	CountDownSound[ 20 ] = "zombieplague_de/timer/20secremain.wav"

	local last_time_sound
	hook.Add( "Tick", "zp.Tick", function()
		if RoundManager:GetRoundState() == ROUND_CHOOSING_ZOMBIES then
			local time = math.ceil( RoundManager:GetTimer() )
			local snd = CountDownSound[ time ]

			if snd ~= nil and time ~= last_time_sound then
				surface.PlaySound( snd )

				last_time_sound = time
			end
		end
	end )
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
