local ZP = ZombiePlague
local Dictionary = ZP.Dictionary
local RNDX = ZP.RNDX
local Scale = ZP.Scale

local LocalPlayer = LocalPlayer
local IsValid = IsValid
local ScrW = ScrW
local ScrH = ScrH
local math_max = math.max
local math_floor = math.floor
local draw_SimpleText = draw.SimpleText
local surface_SetDrawColor = surface.SetDrawColor
local surface_DrawRect = surface.DrawRect
local string_gsub = string.gsub

local MainMenu = nil
ZombiePlague.IsOpenedMOTD = false

local COLOR_DIM = Color(0, 0, 0, 188)
local COLOR_BG = Color(10, 12, 10, 236)
local COLOR_EDGE = Color(230, 226, 214, 32)
local COLOR_TEXT = Color(230, 226, 214, 255)
local COLOR_MUTED = Color(168, 162, 148, 230)
local COLOR_ROW = Color(255, 255, 255, 10)
local COLOR_ROW_HOVER = Color(255, 255, 255, 22)
local COLOR_KEY = Color(230, 226, 214, 28)
local COLOR_SHADOW = Color(0, 0, 0, 120)
local COLOR_PREVIEW = Color(6, 8, 6, 255)
local COLOR_GRIP = Color(230, 226, 214, 70)

local NativePM = { PMs =
	{
		["PMPhoenix"] = { Order = 1, Name = "PMPhoenix", Model = "models/player/phoenix.mdl", Description = "PhoenixDescription", Preview = Material( "motdIcons/phoenix.jpg", "noclamp smooth" ), IsCT = false },
		["PMElite"] = { Order = 2, Name = "PMElite", Model = "models/player/leet.mdl", Description = "EliteDescription", Preview = Material( "motdIcons/leet.jpg", "noclamp smooth" ), IsCT = false },
		["PMArctic"] = { Order = 3, Name = "PMArctic", Model = "models/player/arctic.mdl", Description = "ArcticDescription", Preview = Material( "motdIcons/arctic.jpg", "noclamp smooth" ), IsCT = false },
		["PMGuerrilla"] = { Order = 4, Name = "PMGuerrilla", Model = "models/player/guerilla.mdl", Description = "GuerrillaDescription", Preview = Material( "motdIcons/guerrilla.jpg", "noclamp smooth" ), IsCT = false },
		["PMSEAL"] = { Order = 5, Name = "PMSEAL", Model = "models/player/urban.mdl", Description = "SEALDescription", Preview = Material( "motdIcons/urban.jpg", "noclamp smooth" ), IsCT = true },
		["PMGSG9"] = { Order = 6, Name = "PMGSG9", Model = "models/player/riot.mdl", Description = "GSG9Description", Preview = Material( "motdIcons/gsg9.jpg", "noclamp smooth" ), IsCT = true },
		["PMSAS"] = { Order = 7, Name = "PMSAS", Model = "models/player/gasmask.mdl", Description = "SASDescription", Preview = Material( "motdIcons/sas.jpg", "noclamp smooth" ), IsCT = true },
		["PMGIGN"] = { Order = 8, Name = "PMGIGN", Model = "models/player/swat.mdl", Description = "GIGNDescription", Preview = Material( "motdIcons/gign.jpg", "noclamp smooth" ), IsCT = true },
	},
}

local AdditionalPM = { PMs =
	{
		["PMPhoenix_Alt"] = { Order = 9, Name = "PMPhoenix_Alt", Model = "models/player/alt_phoenix.mdl", Description = "PhoenixAltDescription", Preview = Material( "motdIcons/phoenix_alt.jpg", "noclamp smooth" ), IsCT = false },
		["PMYakudza"] = { Order = 10, Name = "PMYakudza", Model = "models/player/akunin.mdl", Description = "YakudzaDescription", Preview = Material( "motdIcons/yakudza.jpg", "noclamp smooth" ), IsCT = false },
		["PMArctic_Alt"] = { Order = 11, Name = "PMArctic_Alt", Model = "models/player/arctic_alt.mdl", Description = "ArcticAltDescription", Preview = Material( "motdIcons/arctic_alt.jpg", "noclamp smooth" ), IsCT = false },
		["PMGuerrilla_Alt"] = { Order = 12, Name = "PMGuerrilla_Alt", Model = "models/player/midwest_millitia.mdl", Description = "GuerrillaAltDescription", Preview = Material( "motdIcons/guerrilla_alt.jpg", "noclamp smooth" ), IsCT = false },
		["PMSeparatist"] = { Order = 13, Name = "PMSeparatist", Model = "models/east_separ/east_separatist.mdl", Description = "SeparatistDescription", Preview = Material( "motdIcons/separ.jpg", "noclamp smooth" ), IsCT = false },
		["PMCommander"] = { Order = 14, Name = "PMCommander", Model = "models/player/ct_commander.mdl", Description = "CommanderDescription", Preview = Material( "motdIcons/commander.jpg", "noclamp smooth" ), IsCT = true },
		["PMGSG9_Alt"] = { Order = 15, Name = "PMGSG9_Alt", Model = "models/player/arctic_swat.mdl", Description = "GSG9AltDescription", Preview = Material( "motdIcons/gsg9_alt.jpg", "noclamp smooth" ), IsCT = true },
		["PMSAS_Alt"] = { Order = 16, Name = "PMSAS_Alt", Model = "models/player/ct_alt_sas.mdl", Description = "SASAltDescription", Preview = Material( "motdIcons/sas_alt.jpg", "noclamp smooth" ), IsCT = true },
		["PMSpetsnaz"] = { Order = 17, Name = "PMSpetsnaz", Model = "models/player/ct_spetsnaz.mdl", Description = "SpetsnazDescription", Preview = Material( "motdIcons/spetsnaz.jpg", "noclamp smooth" ), IsCT = true },
		["PMNOCS"] = { Order = 18, Name = "PMNOCS", Model = "models/player/nocs.mdl", Description = "NOCSDescription", Preview = Material( "motdIcons/nocs.jpg", "noclamp smooth" ), IsCT = true },
		["PMHatsuneMiku"] = { Order = 19, Name = "PMHatsuneMiku", Model = "models/vocaloid/hatsune_miku_v3/hatsune_miku_v3_player.mdl", Description = "HatsuneMikuDescription", Preview = Material( "motdIcons/hatsunemiku.jpg", "noclamp smooth" ), IsCT = true },
		["PMUmbrellaUnit"] = { Order = 20, Name = "PMUmbrellaUnit", Model = "models/player/umbrella_corp_zp.mdl", Description = "UmbrellaUnitDescription", Preview = Material( "motdIcons/umbrella.jpg", "noclamp smooth" ), IsCT = true },
	},
}

local NumKeyMap = {
	[KEY_1] = 1, [KEY_2] = 2, [KEY_3] = 3, [KEY_4] = 4, [KEY_5] = 5,
	[KEY_6] = 6, [KEY_7] = 7, [KEY_8] = 8, [KEY_9] = 9,
	[KEY_PAD_1] = 1, [KEY_PAD_2] = 2, [KEY_PAD_3] = 3, [KEY_PAD_4] = 4, [KEY_PAD_5] = 5,
	[KEY_PAD_6] = 6, [KEY_PAD_7] = 7, [KEY_PAD_8] = 8, [KEY_PAD_9] = 9,
}

local PMValidationTable = {}
local TRandom = "vgui/gfx/vgui/t_random"
local CTRandom = "vgui/gfx/vgui/ct_random"

local function Phrase(key, fallback)
	local text = Dictionary:GetPhrase(key)
	if not text or text == "" or text == key then
		return fallback
	end
	return text
end

local function NormalizeText(text)
	return string_gsub(text or "", "\\n", "\n")
end

local function UpdateMotdFonts()
	surface.CreateFont("ZPMotdTitle", {
		font = "Roboto",
		size = math_max(18, Scale(2.22)),
		weight = 700,
		antialias = true,
		extended = true,
	})
	surface.CreateFont("ZPMotdBody", {
		font = "Roboto",
		size = math_max(14, Scale(1.48)),
		weight = 500,
		antialias = true,
		extended = true,
	})
	surface.CreateFont("ZPMotdRow", {
		font = "Roboto",
		size = math_max(13, Scale(1.39)),
		weight = 600,
		antialias = true,
		extended = true,
	})
	surface.CreateFont("ZPMotdKey", {
		font = "Roboto",
		size = math_max(12, Scale(1.2)),
		weight = 700,
		antialias = true,
	})
end

UpdateMotdFonts()

local function PaintPlate(w, h)
	local radius = Scale(1.11)
	RNDX.DrawShadows(radius, 0, 0, w, h, COLOR_SHADOW, Scale(1.48), Scale(2.04))
	RNDX.Draw(radius, 0, 0, w, h, COLOR_BG)
	RNDX.DrawOutlined(radius, 0, 0, w, h, COLOR_EDGE, math_max(1, Scale(0.09)))
end

local function StyleScroll(scroll)
	local bar = scroll:GetVBar()
	bar:SetWide(Scale(0.46))
	bar:SetHideButtons(true)
	bar.Paint = function() end
	bar.btnUp.Paint = function() end
	bar.btnDown.Paint = function() end
	bar.btnGrip.Paint = function(_, w, h)
		RNDX.Draw(Scale(0.18), 0, 0, w, h, COLOR_GRIP)
	end
end

local function CloseMM()
	ZombiePlague.IsOpenedMOTD = false
	if IsValid(MainMenu) then
		MainMenu:Remove()
	end
	MainMenu = nil
end

local function SelectPM(model)
	net.Start("SetPM")
		net.WriteString(model)
	net.SendToServer()
	CloseMM()
	net.Start("RequestSpectator")
	net.SendToServer()
end

local function ShowPMSelect(menu)
	if not IsValid(menu) then return end
	if IsValid(menu.motdContent) then menu.motdContent:Hide() end
	if IsValid(menu.PMSelectContent) then menu.PMSelectContent:Show() end
	menu.OnPMSelect = true
end

local function OpenMM()
	if IsValid(MainMenu) then return end

	UpdateMotdFonts()
	ZombiePlague.IsOpenedMOTD = true

	local overlay = vgui.Create("DPanel")
	MainMenu = overlay
	overlay:SetSize(ScrW(), ScrH())
	overlay:SetPos(0, 0)
	overlay:MakePopup()
	overlay:SetKeyboardInputEnabled(true)
	overlay.Paint = function(_, w, h)
		surface_SetDrawColor(COLOR_DIM)
		surface_DrawRect(0, 0, w, h)
	end

	local sortedPMs = {}
	for _, v in pairs(NativePM.PMs) do
		sortedPMs[#sortedPMs + 1] = v
	end
	for k, v in pairs(AdditionalPM.PMs) do
		if file.Exists(v.Model, "GAME") and PMValidationTable[k] == true then
			sortedPMs[#sortedPMs + 1] = v
		end
	end
	table.SortByMember(sortedPMs, "Order", true)
	overlay.SortedPMs = sortedPMs

	local briefW, briefH = Scale(62), Scale(42)
	local selectW, selectH = Scale(92), Scale(62)
	local pad = Scale(1.67)
	local headerH = Scale(4.44)

	local motdContent = vgui.Create("DPanel", overlay)
	overlay.motdContent = motdContent
	motdContent:SetSize(briefW, briefH)
	motdContent:SetPos(math_floor((ScrW() - briefW) * 0.5), math_floor((ScrH() - briefH) * 0.5))
	motdContent.Paint = function(_, w, h)
		PaintPlate(w, h)
		draw_SimpleText("Zombie Plague", "ZPMotdTitle", pad, headerH * 0.5, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw_SimpleText(GetHostName() or "", "ZPMotdKey", w - pad, headerH * 0.5, COLOR_MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local briefScroll = vgui.Create("DScrollPanel", motdContent)
	briefScroll:SetPos(pad, headerH)
	briefScroll:SetSize(briefW - pad * 2, briefH - headerH - Scale(5.18))
	StyleScroll(briefScroll)

	local briefText = vgui.Create("DLabel", briefScroll)
	briefText:SetFont("ZPMotdBody")
	briefText:SetTextColor(COLOR_TEXT)
	briefText:SetWrap(true)
	briefText:SetAutoStretchVertical(true)
	briefText:SetText(NormalizeText(Phrase("MOTDDescription", "You are playing Zombie Plague")))
	briefText:Dock(TOP)
	briefText:DockMargin(0, Scale(0.74), Scale(0.74), 0)

	local nextBtn = vgui.Create("DButton", motdContent)
	overlay.motdButton = nextBtn
	nextBtn:SetText("")
	nextBtn:SetSize(Scale(14.8), Scale(3.15))
	nextBtn:SetPos(briefW - pad - nextBtn:GetWide(), briefH - pad - nextBtn:GetTall())
	nextBtn.DoClick = function()
		ShowPMSelect(overlay)
	end
	nextBtn.Paint = function(self, w, h)
		RNDX.Draw(Scale(0.56), 0, 0, w, h, self:IsHovered() and COLOR_ROW_HOVER or COLOR_ROW)
		draw_SimpleText(Phrase("MenuNext", "Next"), "ZPMotdRow", w * 0.5, h * 0.5, COLOR_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local PMSelectContent = vgui.Create("DPanel", overlay)
	overlay.PMSelectContent = PMSelectContent
	PMSelectContent:SetSize(selectW, selectH)
	PMSelectContent:SetPos(math_floor((ScrW() - selectW) * 0.5), math_floor((ScrH() - selectH) * 0.5))
	PMSelectContent.Paint = function(_, w, h)
		PaintPlate(w, h)
		draw_SimpleText(Phrase("MenuPlayerModelChoose", "Player models"), "ZPMotdTitle", pad, headerH * 0.5, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	PMSelectContent:Hide()

	local listW = Scale(32)
	local previewX = pad + listW + Scale(1.48)
	local previewW = selectW - previewX - pad
	local previewH = math_floor(previewW * 0.75)
	local bodyY = headerH
	local bodyH = selectH - headerH - pad

	local list = vgui.Create("DScrollPanel", PMSelectContent)
	list:SetPos(pad, bodyY)
	list:SetSize(listW, bodyH)
	StyleScroll(list)

	local preview = vgui.Create("DPanel", PMSelectContent)
	preview:SetPos(previewX, bodyY)
	preview:SetSize(previewW, previewH)
	preview.Paint = function(_, w, h)
		RNDX.Draw(Scale(0.74), 0, 0, w, h, COLOR_PREVIEW)
	end

	local PMImagePanel = vgui.Create("DImage", preview)
	PMImagePanel:Dock(FILL)
	PMImagePanel:DockMargin(Scale(0.18), Scale(0.18), Scale(0.18), Scale(0.18))

	local nameLabel = vgui.Create("DLabel", PMSelectContent)
	nameLabel:SetFont("ZPMotdTitle")
	nameLabel:SetTextColor(COLOR_TEXT)
	nameLabel:SetPos(previewX, bodyY + previewH + Scale(0.93))
	nameLabel:SetSize(previewW, Scale(2.4))
	nameLabel:SetText("")

	local descScroll = vgui.Create("DScrollPanel", PMSelectContent)
	descScroll:SetPos(previewX, bodyY + previewH + Scale(3.52))
	descScroll:SetSize(previewW, bodyH - previewH - Scale(3.52))
	StyleScroll(descScroll)

	local PMDescription = vgui.Create("DLabel", descScroll)
	PMDescription:SetFont("ZPMotdBody")
	PMDescription:SetTextColor(COLOR_MUTED)
	PMDescription:SetWrap(true)
	PMDescription:SetAutoStretchVertical(true)
	PMDescription:SetText("")
	PMDescription:Dock(TOP)

	local function ShowPreview(pm)
		if not pm then return end
		if IsValid(PMImagePanel) then
			if pm.Preview and not pm.Preview:IsError() then
				PMImagePanel:SetMaterial(pm.Preview)
			else
				PMImagePanel:SetImage(pm.IsCT and CTRandom or TRandom)
			end
		end
		nameLabel:SetText(Phrase(pm.Name, pm.Name))
		PMDescription:SetText(NormalizeText(Phrase(pm.Description, "")))
		overlay.HoveredPM = pm
	end

	local rowH = Scale(3.15)
	for i = 1, #sortedPMs do
		local pm = sortedPMs[i]
		local btn = list:Add("DButton")
		btn:SetText("")
		btn:Dock(TOP)
		btn:DockMargin(0, 0, Scale(0.56), Scale(0.37))
		btn:SetTall(rowH)
		btn.DoClick = function()
			SelectPM(pm.Model)
		end
		btn.OnCursorEntered = function()
			ShowPreview(pm)
		end
		btn.Paint = function(self, w, h)
			local active = overlay.HoveredPM == pm or self:IsHovered()
			RNDX.Draw(Scale(0.56), 0, 0, w, h, active and COLOR_ROW_HOVER or COLOR_ROW)
			local keySize = Scale(2.04)
			if i <= 9 then
				RNDX.Draw(Scale(0.46), Scale(0.46), (h - keySize) * 0.5, keySize, keySize, COLOR_KEY)
				draw_SimpleText(tostring(i), "ZPMotdKey", Scale(0.46) + keySize * 0.5, h * 0.5, COLOR_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw_SimpleText(Phrase(pm.Name, pm.Name), "ZPMotdRow", Scale(3.15), h * 0.5, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			else
				draw_SimpleText(Phrase(pm.Name, pm.Name), "ZPMotdRow", Scale(0.93), h * 0.5, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			end
		end
	end

	if sortedPMs[1] then
		ShowPreview(sortedPMs[1])
	end

	overlay.OnKeyCodePressed = function(self, key)
		if self.OnPMSelect then
			local num = NumKeyMap[key]
			if num and self.SortedPMs and self.SortedPMs[num] then
				SelectPM(self.SortedPMs[num].Model)
			end
			return
		end

		if key == KEY_ENTER or key == KEY_SPACE or key == KEY_PAD_ENTER then
			ShowPMSelect(self)
		end
	end
end

hook.Add("OnScreenSizeChanged", "ZPMenuRescale", function()
	UpdateMotdFonts()

	if not IsValid(MainMenu) then return end

	local onPMSelect = MainMenu.OnPMSelect
	MainMenu:Remove()
	MainMenu = nil
	OpenMM()

	if onPMSelect then
		ShowPMSelect(MainMenu)
	end
end)

net.Receive("AdditionalPMs", function()
	PMValidationTable = net.ReadTable()
	OpenMM()
end)

hook.Add("InitPostEntity", "OpenMMOnStart", function()
	net.Start("RequestAdditionalPMs")
	net.SendToServer()
end)
