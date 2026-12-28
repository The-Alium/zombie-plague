local ZP = ZombiePlague
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES
local HUMANS_COLOR = ZP.HUMANS_COLOR
local ZOMBIES_COLOR = ZP.ZOMBIES_COLOR
local RNDX = ZP.RNDX
local Scale = ZP.Scale

local PANEL = {}
local PlayerVoicePanels = {}

local function CreateVoiceFont()
	surface.CreateFont("GModVoiceNotify", {
		font = "Roboto",
		size = math.max(12, Scale(1.48)),
		weight = 600,
		antialias = true,
	})
end

CreateVoiceFont()

local function TeamVoiceColor(ply)
	if not IsValid(ply) then return HUMANS_COLOR end
	if ply:Team() == TEAM_ZOMBIES then
		return ZOMBIES_COLOR
	end
	return hook.Run("GetTeamColor", ply) or HUMANS_COLOR
end

function PANEL:Init()
	self.LabelName = vgui.Create("DLabel", self)
	self.LabelName:Dock(FILL)

	self.Avatar = vgui.Create("AvatarImage", self)
	self.Avatar:Dock(LEFT)

	self.Color = color_transparent

	self:ApplyScale()
	self:Dock(BOTTOM)
end

function PANEL:ApplyScale()
	local avatarSize = Scale(2.59)
	local padding = Scale(0.56)
	local margin = Scale(0.37)

	self.LabelName:SetFont("GModVoiceNotify")
	self.LabelName:DockMargin(Scale(0.74), 0, Scale(0.37), Scale(0.56))
	self.Avatar:SetSize(avatarSize, avatarSize)

	self:SetSize(Scale(21.11), avatarSize + padding * 2 + Scale(0.37))
	self:DockPadding(padding, padding, padding, padding)
	self:DockMargin(margin, margin, margin, margin)

	if IsValid(self.ply) then
		self.Avatar:SetPlayer(self.ply, avatarSize > 32 and 64 or 32)
	end

	self:InvalidateLayout()
end

function PANEL:Setup(ply)
	self.ply = ply
	self.LabelName:SetText(ply:Nick())
	self.Avatar:SetPlayer(ply, Scale(2.59) > 32 and 64 or 32)

	self.Color = TeamVoiceColor(ply)
	self.LabelName:SetColor(self.Color)

	self:InvalidateLayout()
end

function PANEL:ChangeColor(ply)
	self.Color = TeamVoiceColor(ply)
	self.LabelName:SetColor(self.Color)
end

function PANEL:Paint(w, h)
	if not IsValid(self.ply) then self:Remove() return end

	local teamColor = self.Color or TeamVoiceColor(self.ply)
	local volume = math.Clamp(self.ply:VoiceVolume() or 0, 0, 1)

	RNDX.DrawShadows(Scale(0.74), 0, 0, w, h, Color(0, 0, 0, 90), Scale(0.93), Scale(1.3))
	RNDX.Draw(Scale(0.74), 0, 0, w, h, Color(10, 12, 10, 214))
	RNDX.DrawOutlined(Scale(0.74), 0, 0, w, h, Color(teamColor.r, teamColor.g, teamColor.b, 90), math.max(1, Scale(0.09)))

	local meterH = math.max(2, Scale(0.28))
	local meterPad = Scale(0.74)
	local meterW = w - meterPad * 2
	RNDX.Draw(meterH / 2, meterPad, h - meterH - Scale(0.46), meterW, meterH, Color(255, 255, 255, 28))
	if volume > 0 then
		RNDX.Draw(meterH / 2, meterPad, h - meterH - Scale(0.46), math.max(meterH, meterW * volume), meterH, Color(teamColor.r, teamColor.g, teamColor.b, 230))
	end

	if IsValid(self.ply) then
		self.LabelName:SetText(self.ply:Nick())
	end

	if self.fadeAnim then
		self.fadeAnim:Run()
	end
end

function PANEL:FadeOut(anim, delta, data)
	if anim.Finished then
		if IsValid(PlayerVoicePanels[self.ply]) then
			PlayerVoicePanels[self.ply]:Remove()
			PlayerVoicePanels[self.ply] = nil
			return
		end

		return
	end

	self:SetAlpha(255 - (255 * delta))
end

derma.DefineControl("VoiceNotify", "", PANEL, "DPanel")

function GM:PlayerStartVoice(ply)
	if not IsValid(g_VoicePanelList) then return end

	GAMEMODE:PlayerEndVoice(ply)

	if IsValid(PlayerVoicePanels[ply]) then
		if PlayerVoicePanels[ply].fadeAnim then
			PlayerVoicePanels[ply].fadeAnim:Stop()
			PlayerVoicePanels[ply].fadeAnim = nil
		end

		PlayerVoicePanels[ply]:SetAlpha(255)

		return
	end

	if not IsValid(ply) then return end

	local pnl = g_VoicePanelList:Add("VoiceNotify")
	pnl:Setup(ply)

	PlayerVoicePanels[ply] = pnl
end

local function VoiceClean()
	for k, v in pairs(PlayerVoicePanels) do
		if not IsValid(k) then
			GAMEMODE:PlayerEndVoice(k)
		end
	end
end
timer.Create("VoiceClean", 10, 0, VoiceClean)

function GM:PlayerEndVoice(ply)
	if IsValid(PlayerVoicePanels[ply]) and IsValid(ply) then
		if PlayerVoicePanels[ply].fadeAnim then return end

		PlayerVoicePanels[ply].fadeAnim = Derma_Anim("FadeOut", PlayerVoicePanels[ply], PlayerVoicePanels[ply].FadeOut)
		PlayerVoicePanels[ply].fadeAnim:Start(2)

		PlayerVoicePanels[ply]:ChangeColor(ply)
	else
		if IsValid(PlayerVoicePanels[ply]) then
			PlayerVoicePanels[ply]:Remove()
		end
		PlayerVoicePanels[ply] = nil
	end
end

local function LayoutVoiceList()
	if not IsValid(g_VoicePanelList) then return end

	local width = Scale(21.11)

	g_VoicePanelList:SetPos(ScrW() - width - Scale(2.22), ScrH() * 0.14)
	g_VoicePanelList:SetSize(width, ScrH() * 0.7)
end

local function CreateVoiceVGUI()
	g_VoicePanelList = vgui.Create("DPanel")

	g_VoicePanelList:ParentToHUD()
	LayoutVoiceList()
	g_VoicePanelList:SetPaintBackground(false)
end

hook.Add("InitPostEntity", "CreateVoiceVGUI", CreateVoiceVGUI)

hook.Add("OnScreenSizeChanged", "RescaleVoiceVGUI", function()
	CreateVoiceFont()
	LayoutVoiceList()

	for _, pnl in pairs(PlayerVoicePanels) do
		if IsValid(pnl) then pnl:ApplyScale() end
	end
end)
