local MainMenu = nil
local BGColor = Color(0, 0, 0, 190)
local MainColor = Color(255,176,0)
local MainColorTransparent = Color(255,176,0,100)
local localply = LocalPlayer()
IsOpenedMOTD = false

local MMContent = {}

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
local CTRanodm = "vgui/gfx/vgui/ct_random"

local fonttables = {}

local BASE_W, BASE_H = 1920, 1080

local function GetUIScale()
    return math.min(ScrW() / BASE_W, ScrH() / BASE_H)
end

local function S(value)
    return math.floor(value * GetUIScale() + 0.5)
end

local function BuildFont(data)
    local tbl = table.Copy(data)
    tbl.size = math.max(12, S(BASE_H * data.size))
    surface.CreateFont(data.name, tbl)
end

function CreateFont(name, tbl)

    tbl.name = name
    local fonttable = table.Copy(tbl)
    fonttables[ #fonttables + 1 ] = fonttable
    BuildFont(fonttable)
end

local function CloseMM()

    IsOpenedMOTD = false
    if IsValid(MainMenu) then
        MainMenu:Close()
    end
end

local function SelectPM(model)
    net.Start("SetPM")
        net.WriteString(model)
    net.SendToServer()
    CloseMM()
    net.Start("RequestSpectator")
    net.SendToServer()
end

CreateFont( "TahomaGmod", {
	font = "Tahoma", -- On Windows/macOS, use the font-name which is shown to you by your operating system Font Viewer. On Linux, the font-name *may* work, but using the file name is more reliable
	extended = true,
	size = 0.02,
	weight = 600,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
} )

CreateFont( "TahomaGmodSmall", {
	font = "Tahoma", -- On Windows/macOS, use the font-name which is shown to you by your operating system Font Viewer. On Linux, the font-name *may* work, but using the file name is more reliable
	extended = true,
	size = 0.02,
	weight = 600,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
} )

CreateFont( "ZPMenuTitle", {
	font = "Helvetica",
	extended = true,
	size = 32 / 1080,
	weight = 800,
} )

local function CreatePMButton(Parent, w, h, PMData, numberOfPM)
    local button = vgui.Create("DButton", Parent)
    local modelName = Dictionary:GetPhrase(PMData.Name)
    button:SetSize(w, h)
    button:SetText(" " .. numberOfPM .. ". " .. modelName)
    button:SetFont("TahomaGmod")
    button:SetTextColor(MainColor)
    button:SetContentAlignment(4)
    button:DockPadding(S(5), 0, 0, 0)

    button.DoClick = function()
    end

    button.Paint = function(self, w, h)
        RNDX.DrawOutlined(1, 0, 0, w, h, Color(255,176,0,100), math.max(1, S(1)))

        if self:IsHovered() then
            RNDX.Draw(1, 0, 0, w, h, Color(255,176,0,100))
        end
    end

    return button
end

local function OpenMM()
    if IsValid(MainMenu) then return end

    IsOpenedMOTD = true

    local menuW = S(1345)
    local headerH = S(108)
    local gapH = math.max(1, S(2))
    local bodyH = S(866)
    local menuH = headerH + gapH + bodyH
    MainMenu = vgui.Create("DFrame")
    MainMenu:SetSize(menuW, menuH)
    MainMenu:Center()
    MainMenu:SetTitle("")
    MainMenu:SetDraggable(false)
    MainMenu:ShowCloseButton(false)
    MainMenu:MakePopup()

    MainMenu.OnKeyCodePressed = function(self, key)

        if IsValid(self.PMSelectContent) and self.PMSelectContent:IsVisible() then
            local num = NumKeyMap[key]
            if num and self.SortedPMs and self.SortedPMs[num] then
                SelectPM(self.SortedPMs[num].Model)
                return
            end
        end
        if key == KEY_ENTER or key == KEY_SPACE then
            if IsValid(self.motdButton) and self.motdButton:IsVisible() then
                self.motdButton.Paint = function(btn, w, h)
                    RNDX.DrawOutlined(1, 0, 0, w, h, Color(255,176,0,100), math.max(1, S(2)))
                    RNDX.Draw(1, 0, 0, w, h, Color(255,176,0,100))
                end
                if IsValid(self.motdContent) and IsValid(self.PMSelectContent) then
                    self.motdContent:Hide()
                    self.PMSelectContent:Show()
                end
            end
        end
    end

    MainMenu.Paint = function(self, w, h)
        if RNDX and type(RNDX.Draw) == "function" then
            RNDX.Draw(S(20), 0, 0, w, headerH, BGColor, RNDX.NO_BL + RNDX.NO_BR)
            RNDX.Draw(S(20), 0, headerH + gapH, w, bodyH, BGColor, RNDX.NO_TL + RNDX.NO_TR)
        else
            draw.RoundedBoxEx(S(16), 0, 0, w, headerH, BGColor, true, true, false, false)
            draw.RoundedBoxEx(S(16), 0, headerH + gapH, w, bodyH, BGColor, false, false, true, true)
        end
    end

    local title = vgui.Create("DLabel", MainMenu)
    title:SetText(GetHostName())
    title:SetFont("ZPMenuTitle")
    title:SetTextColor(MainColor)
    title:SizeToContents()
    title:SetPos(S(20), (headerH - title:GetTall()) / 2)

    local contentX, contentY = S(16), headerH + gapH + S(20)
    local contentW, contentH = menuW - S(40), bodyH - S(40)

--[[     local closebutton = vgui.Create("DButton", MainMenu)
    closebutton:SetText("X")
    closebutton:SetSize(scrW * 0.05, scrH * 0.041)
    closebutton:SetPos(menuW - closebutton:GetWide() - 16, (headerH - title:GetTall()) / 2)
    closebutton:SetFont("TahomaGmod")
    closebutton:SetTextColor(MainColor)

    closebutton.DoClick = function()
        CloseMM()
        --motdContent:Hide()
    end ]]

    local PMSelectContent = vgui.Create("DPanel", MainMenu)
    PMSelectContent:SetPos(contentX, contentY)
    PMSelectContent:SetSize(contentW, contentH)
    PMSelectContent.Paint = function(self, w, h)
        --RNDX.DrawOutlined(1, 0, 0, w, h, Color(255,140,0,165), 1)
    end

    MainMenu.PMSelectContent = PMSelectContent

    local PMPictureFrame = vgui.Create("DPanel", PMSelectContent)
    PMPictureFrame:SetSize(S(576), S(432))
    PMPictureFrame:SetPos(contentW - PMPictureFrame:GetWide() - S(65), S(70))
    PMPictureFrame.Paint = function(self, w, h)
        RNDX.Draw(1, 0, 0, w, h, Color(0,0,0,175))
        RNDX.DrawOutlined(1, 0, 0, w, h, Color(255,140,0,165), math.max(1, S(1)))
    end


    local PMDesctiptionPanel = vgui.Create("DPanel", PMSelectContent)
    PMDesctiptionPanel:SetSize(S(595), S(144))
    PMDesctiptionPanel:SetPos(PMPictureFrame:GetX(), PMPictureFrame:GetY() + PMPictureFrame:GetTall() + S(22))
    PMDesctiptionPanel.Paint = function(self, w, h) end

    local PMDescription = vgui.Create("DLabel", PMDesctiptionPanel)
    PMDescription:SetFont("TahomaGmod")
    PMDescription:Dock(FILL)
    PMDescription:SetTextColor(Color(255,176,0,100))
    PMDescription:SetWrap(true)
    PMDescription:SetAutoStretchVertical(true)
    PMDescription:SetText("")

    local PMButtonsAll = vgui.Create("DIconLayout", PMSelectContent)
    PMButtonsAll:SetSize(S(672), contentH)
    PMButtonsAll:SetPos(S(69), S(70))
    PMButtonsAll:SetSpaceX(S(10))
    PMButtonsAll:SetSpaceY(S(11))
    PMButtonsAll.Paint = function(self, w, h)
        --RNDX.Draw(1, 0, 0, w, h, Color(255,255,255,175))
    end

    local PMImagePanel = vgui.Create("DImage", PMPictureFrame)
    PMImagePanel:Dock(FILL)
    PMImagePanel:DockMargin(S(2), S(2), S(2), S(2))

    local sortedPMs = {}
    for k, v in pairs(NativePM.PMs) do
        table.insert(sortedPMs, v)
    end

    for k, v in pairs(AdditionalPM.PMs) do
        if file.Exists(v.Model, "GAME") and PMValidationTable[k] == true then
            table.insert(sortedPMs, v)
        end
    end
    table.SortByMember(sortedPMs, "Order", true)

    MainMenu.PMSelectContent = PMSelectContent
    MainMenu.SortedPMs = sortedPMs

    local buttonWidth = S(480)
    if #sortedPMs > 8 then
        buttonWidth = S(240)
    end

    for k, v in ipairs(sortedPMs) do
        local btn = CreatePMButton(PMButtonsAll, buttonWidth, S(45), v, k)

        btn.OnCursorEntered = function(self)
            if IsValid(PMImagePanel) then
                if not v.Preview:IsError() then
                    PMImagePanel:SetMaterial(v.Preview)
                else
                        PMImagePanel:SetImage(v.IsCT and "vgui/gfx/vgui/ct_random" or "vgui/gfx/vgui/t_random")
                end
            end
            PMDescription:SetText(Dictionary:GetPhrase(v.Description))
        end

        btn.DoClick = function()
            SelectPM(v.Model)
        end

        PMButtonsAll:Add(btn)
    end

    local motdContent = vgui.Create("DPanel", MainMenu)
    motdContent:SetPos(contentX, contentY)
    motdContent:SetSize(contentW, contentH)
    motdContent.Paint = function(self, w, h)
        --RNDX.DrawOutlined(16, 0, 0, w, h, Color(255,140,0,165), 1)
    end

    MainMenu.motdContent = motdContent

    local motd = vgui.Create("DPanel", motdContent)
    motd:SetSize(S(1080), S(540))
    motd:SetPos(S(130), S(69))
    motd.Paint = function(self, w, h)
        RNDX.Draw(S(2), 0, 0, w, h, Color(0,0,0))
    end

    local motdDescription = vgui.Create("DLabel", motd)
    motdDescription:SetFont("TahomaGmodSmall")
    motdDescription:Dock(FILL)
    motdDescription:DockMargin(S(5), S(10), S(10), S(10))
    motdDescription:SetTextColor(Color(255,176,0,100))
    motdDescription:SetWrap(true)
    motdDescription:SetAutoStretchVertical(true)
    motdDescription:SetText(Dictionary:GetPhrase("MOTDDescription"))

    local motdButton = vgui.Create("DButton", motdContent)
    MainMenu.motdButton = motdButton
    motdButton:SetText("OK")
    motdButton:SetSize(S(288), S(44))
    motdButton:SetPos(S(130), S(628))
    motdButton:SetFont("TahomaGmod")
    motdButton:SetTextColor(MainColor)

    motdButton.Paint = function(self, w, h)
        RNDX.DrawOutlined(1, 0, 0, w, h, Color(255,176,0,100), math.max(1, S(2)))

        if self:IsHovered() then
            RNDX.Draw(1, 0, 0, w, h, Color(255,176,0,100))
        end
    end

    motdButton.DoClick = function()
        --CloseMM()
        motdContent:Hide()
        PMSelectContent:Show()
    end
    PMSelectContent:Hide()

end

hook.Add("OnScreenSizeChanged", "ZPMenuRescale", function()
    for i = 1, #fonttables do
        BuildFont(fonttables[i])
    end

    if not IsValid(MainMenu) then return end

    local onPMSelect = IsValid(MainMenu.PMSelectContent) and MainMenu.PMSelectContent:IsVisible()

    MainMenu:Remove()
    MainMenu = nil
    OpenMM()

    if onPMSelect then
        MainMenu.motdContent:Hide()
        MainMenu.PMSelectContent:Show()
    end
end)

hook.Add("PlayerButtonDown", "ToggleMyVGUIMenu", function(ply, button)
    if ply ~= LocalPlayer() then return end

    if IsValid(MainMenu) then
        local keyName = input.GetKeyName(button)
        if keyName == "ENTER" or keyName == "SPACE" then
            if IsValid(MainMenu.motdButton) then
                MainMenu.motdButton.Paint = function(self, w, h)
                    RNDX.DrawOutlined(1, 0, 0, w, h, Color(255,176,0,100), math.max(1, S(2)))
                    RNDX.Draw(1, 0, 0, w, h, Color(255,176,0,100))
                end
            end
            timer.Simple(0.1, function()
                net.Start("SetPM")
                    net.WriteString(NativePM.PMs.PMSAS.Model)
                net.SendToServer()
                CloseMM()
                net.Start("RequestSpectator")
                net.SendToServer()
            end)
        end
    end
end)

net.Receive("AdditionalPMs", function(len, ply) --Actually, I am ashamed of that.
    PMValidationTable = net.ReadTable()
    OpenMM()
end)

hook.Add("InitPostEntity", "OpenMMOnStart", function()
    net.Start("RequestAdditionalPMs")
    net.SendToServer()
end)