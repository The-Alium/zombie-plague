local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES
local Dictionary = ZP.Dictionary
local RoundManager = ZP.RoundManager
local RNDX = ZP.RNDX
local Scale = ZP.Scale
local LocalPlayer = LocalPlayer
local IsValid = IsValid
local ScrW = ScrW
local ScrH = ScrH
local math_floor = math.floor
local math_max = math.max
local math_min = math.min
local player_Iterator = player.Iterator
local TEAM_SPECTATOR = TEAM_SPECTATOR
local surface_SetFont = surface.SetFont
local surface_GetTextSize = surface.GetTextSize
local draw_SimpleText = draw.SimpleText

local function CountTeamPlayers(Team)
    local count = 0
    for _, ply in player_Iterator() do
        if ply:Team() == Team then
            count = count + 1
        end
    end
    return count
end

local function CountAllPlayers()
    local count = 0
    for _ in player_Iterator() do
        count = count + 1
    end
    return count
end

local ScrWidth, ScrHeight = 880, 640

local COLOR_BG = Color(10, 12, 10, 232)
local COLOR_SHOP = Color(14, 16, 12, 236)
local COLOR_EDGE = Color(230, 226, 214, 32)
local COLOR_TEXT = Color(230, 226, 214, 255)
local COLOR_MUTED = Color(168, 162, 148, 230)
local COLOR_ROW = Color(255, 255, 255, 8)
local COLOR_ROW_HOVER = Color(255, 255, 255, 20)
local COLOR_SHADOW = Color(0, 0, 0, 120)
local COLOR_DEAD = Color(168, 162, 148, 170)
local COLOR_CREDIT = Color(206, 176, 112, 255)
local COLOR_CREDIT_DIM = Color(206, 176, 112, 120)
local COLOR_HAIR = Color(230, 226, 214, 22)
local HUMANS_COLOR = ZP.HUMANS_COLOR
local ZOMBIES_COLOR = ZP.ZOMBIES_COLOR

local function Phrase(key, fallback)
    local text = Dictionary:GetPhrase(key)
    if not text or text == "" or text == key then
        return fallback
    end
    return text
end

local function Ellipsize(text, font, maxW)
    text = tostring(text or "")
    surface_SetFont(font)
    if surface_GetTextSize(text) <= maxW then
        return text
    end

    local ell = "..."
    local ellW = surface_GetTextSize(ell)
    if maxW <= ellW then
        return ell
    end

    local function Prefix(str, chars)
        if chars <= 0 then return "" end
        local i, count = 1, 0
        while count < chars do
            local c = string.byte(str, i)
            if not c then return str end
            if c < 128 then
                i = i + 1
            elseif c < 224 then
                i = i + 2
            elseif c < 240 then
                i = i + 3
            else
                i = i + 4
            end
            count = count + 1
        end
        return string.sub(str, 1, i - 1)
    end

    local len = (utf8 and utf8.len and utf8.len(text)) or #text
    while len > 0 do
        len = len - 1
        local cut = Prefix(text, len)
        if surface_GetTextSize(cut) + ellW <= maxW then
            return cut .. ell
        end
    end
    return ell
end

local function UpdateScoreboardMetrics()
    ScrWidth = Scale(81.48)
    ScrHeight = math_min(Scale(70.37), ScrH() - Scale(4.44))

    surface.CreateFont("ZPScoreTitle", {
        font = "Roboto",
        size = Scale(2.04),
        weight = 700,
        extended = true,
    })

    surface.CreateFont("ZPScoreText", {
        font = system.IsLinux() and "DejaVu Sans" or "Tahoma",
        size = Scale(system.IsLinux() and 1.3 or 1.2),
        weight = 500,
        extended = true,
    })

    surface.CreateFont("ZPScoreSmall", {
        font = "Roboto",
        size = Scale(1.2),
        weight = 600,
        extended = true,
    })

    surface.CreateFont("ZPScoreKey", {
        font = "Roboto",
        size = Scale(1.11),
        weight = 700,
        extended = true,
    })
end

UpdateScoreboardMetrics()

local ScoreBoardManager = {
    CompPosX = 20,
    CompPosY = 20,
    UpdateComponents = {},
    RoundsLeft = "",
    ShopItems = {},
    WeaponItems = {primary = {}, secondary = {}, melee = {}},
    WeaponReady = {primary = false, secondary = false, melee = false},
    WeaponCategory = "primary",
    SaveWeapon = false,
    TabHeld = false,
    ShopReady = false,
}

ZP.ScoreBoardManager = ScoreBoardManager

local function PaintPlate(w, h, radius, fill)
    RNDX.DrawShadows(radius, 0, 0, w, h, COLOR_SHADOW, Scale(1.48), Scale(2.04))
    RNDX.Draw(radius, 0, 0, w, h, fill)
    RNDX.DrawOutlined(radius, 0, 0, w, h, COLOR_EDGE, math_max(1, Scale(0.09)))
end

local function CanUseShop()
    local ply = LocalPlayer()
    if not IsValid(ply) then return false end
    if not ply:Alive() then return false end
    if ply:Team() == TEAM_SPECTATOR then return false end
    if ply.IsNemesis and ply:IsNemesis() then return false end
    if ply.IsSurvivor and ply:IsSurvivor() then return false end
    if string.StartWith(game.GetMap(), "ze_") and ply:Team() == TEAM_HUMANS then return false end
    return true
end

local function IsLivingHuman(ply)
    if not IsValid(ply) then return false end
    if not ply:Alive() then return false end
    if ply.IsHuman and ply:IsHuman() then return true end
    return ply:Team() == TEAM_HUMANS
end

local function CanBuyWeaponCategory(category)
    local ply = LocalPlayer()
    if not IsLivingHuman(ply) then return false end
    if ply.IsSurvivor and ply:IsSurvivor() then return false end
    if ply.IsNemesis and ply:IsNemesis() then return false end

    local given, chosen
    if category == "primary" then
        given = ply:GetPrimaryWeaponGiven()
        chosen = ply:HasChosenPrimaryInRound()
    elseif category == "secondary" then
        given = ply:GetSecondaryWeaponGiven()
        chosen = ply:HasChosenSecondaryInRound()
    else
        given = ply:GetMeleeWeaponGiven()
        chosen = ply:HasChosenMeleeInRound()
    end

    if not given then return true end
    return RoundManager:IsAllowLateWeaponChoice() and not chosen
end

local function GetBuyableWeaponCategories()
    local cats = {}
    if CanBuyWeaponCategory("primary") then
        cats[#cats + 1] = {id = "primary", label = Phrase("ScoreBoardPrimary", "Primary")}
    end
    if CanBuyWeaponCategory("secondary") then
        cats[#cats + 1] = {id = "secondary", label = Phrase("ScoreBoardSecondary", "Secondary")}
    end
    if CanBuyWeaponCategory("melee") then
        cats[#cats + 1] = {id = "melee", label = Phrase("ScoreBoardMelee", "Melee")}
    end
    return cats
end

local function WeaponBuySignature()
    local cats = GetBuyableWeaponCategories()
    local ids = {}
    for i = 1, #cats do
        ids[i] = cats[i].id
    end
    return table.concat(ids, ",")
end

local function EnsureBuyableWeaponCategory()
    if CanBuyWeaponCategory(ScoreBoardManager.WeaponCategory) then return end
    local cats = GetBuyableWeaponCategories()
    ScoreBoardManager.WeaponCategory = cats[1] and cats[1].id or "primary"
end

local function CanChooseWeapons()
    return CanBuyWeaponCategory("primary")
        or CanBuyWeaponCategory("secondary")
        or CanBuyWeaponCategory("melee")
end

local function ShopPanelHeight()
    if CanChooseWeapons() then
        return Scale(25.93)
    end
    return Scale(21.85)
end

local function CanShowBuyMenu()
    return CanUseShop() or CanChooseWeapons()
end

local function CreditsLabel()
    return Phrase("AP", "Credits")
end

local function IsLocalSpectating()
    local ply = LocalPlayer()
    return IsValid(ply) and ply:Team() == TEAM_SPECTATOR
end

local function SpectateActionLabel()
    if IsLocalSpectating() then
        return Phrase("ScoreBoardJoin", "Join")
    end
    return Phrase("ScoreBoardSpectate", "Spectate")
end

local function RequestSpectateToggle()
    local now = CurTime()
    if (ScoreBoardManager.NextSpectateToggle or 0) > now then return end
    ScoreBoardManager.NextSpectateToggle = now + 0.6
    net.Start("RequestSpectator")
    net.SendToServer()
end

local function RebuildScoreboardLayout()
    timer.Simple(0, function()
        if not ScoreBoardManager.TabHeld or not IsValid(ScoreBoardManager.ScoreBoard) then return end
        if ScoreBoardManager.ShopVisible == CanShowBuyMenu() then return end

        local tabHeld = ScoreBoardManager.TabHeld
        ScoreBoardManager.UpdateComponents = {}
        timer.Destroy("ScoreBoardUpdater")
        ScoreBoardManager:ClosePlayerMenu()
        ScoreBoardManager.ScoreBoard:Remove()
        ScoreBoardManager.ScoreBoard = nil
        ScoreBoardManager.ScBoard = nil
        ScoreBoardManager.Scroll = nil
        ScoreBoardManager.Footer = nil
        ScoreBoardManager.SpectateBtn = nil
        ScoreBoardManager.TabHeld = tabHeld
        ScoreBoardManager:CreateScoreboard()
    end)
end

local function LocalCredits()
    local ply = LocalPlayer()
    return IsValid(ply) and ply.GetAmmoPacks and ply:GetAmmoPacks() or 0
end

local function RequestShopItems()
    if CanUseShop() then
        net.Start("RequestExtraItemMenu")
        net.SendToServer()
    else
        ScoreBoardManager.ShopItems = {}
        ScoreBoardManager.ShopReady = false
    end

    local ply = LocalPlayer()
    if IsLivingHuman(ply) and not (ply.IsSurvivor and ply:IsSurvivor()) and not (ply.IsNemesis and ply:IsNemesis()) then
        net.Start("RequestPrimaryWeaponMenu")
        net.SendToServer()
        net.Start("RequestSecondaryWeaponMenu")
        net.SendToServer()
        net.Start("RequestMeleeWeaponMenu")
        net.SendToServer()
    else
        ScoreBoardManager.WeaponItems = {primary = {}, secondary = {}, melee = {}}
        ScoreBoardManager.WeaponReady = {primary = false, secondary = false, melee = false}
    end
end

local function BuyShopItem(item)
    if not item then return end
    if not ScoreBoardManager.TabHeld then return end
    net.Start("BuyExtraItem")
        net.WriteString(item.ID)
    net.SendToServer()
    timer.Simple(0.2, function()
        if ScoreBoardManager.TabHeld and IsValid(ScoreBoardManager.ScoreBoard) then
            RequestShopItems()
        end
    end)
end

local function ChooseWeapon(item)
    if not item or not ScoreBoardManager.TabHeld then return end
    net.Start(item.Net)
        net.WriteString(item.ID)
        net.WriteBool(true)
        net.WriteTable({ShouldSaveWeapon = {Value = ScoreBoardManager.SaveWeapon}})
    net.SendToServer()
    timer.Simple(0.2, function()
        if ScoreBoardManager.TabHeld then
            RequestShopItems()
        end
    end)
end

local function StyleScroll(scroll)
    local bar = scroll:GetVBar()
    bar:SetWide(Scale(0.46))
    bar:SetHideButtons(true)
    bar.Paint = function() end
    bar.btnUp.Paint = function() end
    bar.btnDown.Paint = function() end
    bar.btnGrip.Paint = function(_, w, h)
        RNDX.Draw(Scale(0.18), 0, 0, w, h, Color(230, 226, 214, 70))
    end
end

local function ShopLayoutMode()
    local extras = CanUseShop()
    local weapons = CanChooseWeapons()
    if extras and weapons then return "both" end
    if weapons then return "weapons" end
    return "extras"
end

function ScoreBoardManager:ClosePlayerMenu()
    hook.Remove("Think", "ZPScoreboardPlayerMenu")
    if IsValid(self.PlayerMenu) then
        self.PlayerMenu:Remove()
    end
    self.PlayerMenu = nil
end

function ScoreBoardManager:OpenPlayerMenu(ply)
    if not IsValid(ply) or not self.TabHeld then return end
    self:ClosePlayerMenu()

    local items = {}
    local isSelf = ply == LocalPlayer()
    if not isSelf then
        items[#items + 1] = {
            label = ply:IsMuted() and Phrase("ScoreBoardUnmute", "Unmute") or Phrase("ScoreBoardMute", "Mute"),
            run = function()
                if IsValid(ply) then
                    ply:SetMuted(not ply:IsMuted())
                end
            end,
        }
    end
    items[#items + 1] = {
        label = Phrase("ScoreBoardCopyName", "Copy nickname"),
        run = function()
            if not IsValid(ply) then return end
            SetClipboardText(ply:Name() or "")
            chat.AddText(COLOR_TEXT, Phrase("ScoreBoardCopied", "Copied") .. "  " .. (ply:Name() or ""))
        end,
    }
    items[#items + 1] = {
        label = Phrase("ScoreBoardCopySteamID", "Copy SteamID"),
        run = function()
            if not IsValid(ply) then return end
            local value = ply:SteamID() or "BOT"
            SetClipboardText(value)
            chat.AddText(COLOR_TEXT, Phrase("ScoreBoardCopied", "Copied") .. "  " .. value)
        end,
    }
    items[#items + 1] = {
        label = Phrase("ScoreBoardCopySteamID64", "Copy SteamID64"),
        run = function()
            if not IsValid(ply) then return end
            local value = ply:SteamID64() or ""
            SetClipboardText(value)
            chat.AddText(COLOR_TEXT, Phrase("ScoreBoardCopied", "Copied") .. "  " .. value)
        end,
    }
    if not ply:IsBot() then
        items[#items + 1] = {
            label = Phrase("ScoreBoardOpenProfile", "Open Steam profile"),
            run = function()
                if IsValid(ply) then
                    ply:ShowProfile()
                end
            end,
        }
    end

    local rowH = Scale(2.59)
    local pad = Scale(0.74)
    local width = Scale(18.15)
    local height = pad * 2 + #items * rowH
    local mx, my = gui.MousePos()
    local x = math_min(mx, ScrW() - width - Scale(0.74))
    local y = math_min(my, ScrH() - height - Scale(0.74))
    x = math_max(Scale(0.74), x)
    y = math_max(Scale(0.74), y)

    local menu = vgui.Create("DPanel")
    menu:SetSize(width, height)
    menu:SetPos(x, y)
    menu:SetDrawOnTop(true)
    menu:MakePopup()
    menu:SetKeyboardInputEnabled(false)
    menu.Paint = function(_, w, h)
        PaintPlate(w, h, Scale(0.93), COLOR_BG)
    end

    for i = 1, #items do
        local item = items[i]
        local btn = vgui.Create("DButton", menu)
        btn:SetText("")
        btn:SetPos(pad, pad + (i - 1) * rowH)
        btn:SetSize(width - pad * 2, rowH)
        btn:SetCursor("hand")
        btn.DoClick = function()
            item.run()
            ScoreBoardManager:ClosePlayerMenu()
        end
        btn.Paint = function(self, w, h)
            if self:IsHovered() then
                RNDX.Draw(Scale(0.56), 0, 0, w, h, COLOR_ROW_HOVER)
            end
            draw_SimpleText(item.label, "ZPScoreText", Scale(0.93), h / 2, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end
    end

    menu.OnRemove = function()
        if ScoreBoardManager.TabHeld and IsValid(ScoreBoardManager.ScoreBoard) then
            ScoreBoardManager.ScoreBoard:MakePopup()
            ScoreBoardManager.ScoreBoard:SetKeyboardInputEnabled(false)
        end
    end

    self.PlayerMenu = menu

    local leftWasDown = input.IsMouseDown(MOUSE_LEFT)
    local rightWasDown = input.IsMouseDown(MOUSE_RIGHT)
    hook.Add("Think", "ZPScoreboardPlayerMenu", function()
        if not ScoreBoardManager.TabHeld or not IsValid(ScoreBoardManager.PlayerMenu) then
            ScoreBoardManager:ClosePlayerMenu()
            return
        end

        local leftDown = input.IsMouseDown(MOUSE_LEFT)
        local rightDown = input.IsMouseDown(MOUSE_RIGHT)
        if (leftDown and not leftWasDown) or (rightDown and not rightWasDown) then
            local cx, cy = gui.MousePos()
            local px, py = ScoreBoardManager.PlayerMenu:GetPos()
            local pw, ph = ScoreBoardManager.PlayerMenu:GetSize()
            local inside = cx >= px and cy >= py and cx <= px + pw and cy <= py + ph
            if not inside then
                ScoreBoardManager:ClosePlayerMenu()
            end
        end
        leftWasDown = leftDown
        rightWasDown = rightDown
    end)
end

function ScoreBoardManager:CreateScoreboard()
    if IsValid(self.ScBoard) then return end
    UpdateScoreboardMetrics()
    self.CompPosX = Scale(1.85)
    self.CompPosY = Scale(1.48)

    local ScoreBoard = vgui.Create("DFrame")
    self.ScBoard = ScoreBoard
    ScoreBoard:SetDraggable(false)
    ScoreBoard:ShowCloseButton(false)
    ScoreBoard:SetDeleteOnClose(true)
    ScoreBoard:SetTitle("")
    ScoreBoard:SetSize(ScrWidth, ScrHeight)
    ScoreBoard:Center()
    ScoreBoard:SetKeyboardInputEnabled(false)

    function ScoreBoard:Paint(Width, Height)
        PaintPlate(Width, self.BoardH or Height, Scale(1.3), COLOR_BG)
    end

    local Header = vgui.Create("DPanel", ScoreBoard)
    Header:SetPos(Scale(1.48), Scale(1.3))
    Header:SetSize(ScrWidth - Scale(2.96), Scale(4.82))
    Header.Paint = function(_, w, h)
        local mapName = game.GetMap() or ""
        local roundType = RoundManager:GetRoundType()
        local roundLabel = roundType ~= "" and Dictionary:GetPhrase(roundType) or Dictionary:GetPhrase("RoundSimpleName")
        draw_SimpleText(roundLabel, "ZPScoreTitle", 0, Scale(0.56), COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw_SimpleText(mapName, "ZPScoreSmall", 0, Scale(2.96), COLOR_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local roundsText = ""
        if ScoreBoardManager.RoundsLeft ~= "" then
            if ScoreBoardManager.RoundsLeft == 0 then
                roundsText = Dictionary:GetPhrase("ScoreBoardLastRound")
            else
                roundsText = Dictionary:GetPhrase("ScoreBoardRoundsLeft") .. ScoreBoardManager.RoundsLeft
            end
        end
        if roundsText ~= "" then
            draw_SimpleText(roundsText, "ZPScoreSmall", w, h / 2, COLOR_MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end
    end

    local showShop = ScoreBoardManager.TabHeld and CanShowBuyMenu()
    local ShopH = showShop and ShopPanelHeight() or 0
    local ShopGap = showShop and Scale(1.11) or 0
    local BoardH = ScrHeight - ShopH - ShopGap
    ScoreBoard.BoardH = BoardH
    ScoreBoard.ShopY = BoardH + ShopGap
    ScoreBoard.ShopH = ShopH
    ScoreBoard:SetSize(ScrWidth, ScrHeight)

    local listTop = Scale(6.85)
    local footerH = Scale(3.33)
    local listH = BoardH - listTop - footerH - Scale(0.93)

    local Scroll = vgui.Create("DScrollPanel", ScoreBoard)
    Scroll:SetPos(0, listTop)
    Scroll:SetSize(ScrWidth, listH)
    function Scroll:Paint() end
    StyleScroll(Scroll)

    local spectateJoin = Phrase("ScoreBoardJoin", "Join")
    local spectateLeave = Phrase("ScoreBoardSpectate", "Spectate")
    surface_SetFont("ZPScoreSmall")
    local spectateW = math_max(surface_GetTextSize(spectateJoin), surface_GetTextSize(spectateLeave)) + Scale(1.85)
    local spectateH = Scale(2.22)

    local Footer = vgui.Create("DPanel", ScoreBoard)
    Footer:SetPos(Scale(1.48), BoardH - footerH - Scale(0.74))
    Footer:SetSize(ScrWidth - Scale(2.96), footerH)
    Footer.Paint = function(_, w, h)
        surface.SetDrawColor(COLOR_HAIR)
        surface.DrawRect(0, 0, w, 1)

        local counts = {
            {value = CountAllPlayers(), label = Phrase("ScoreBoardFooterPlayers", "Players"), color = COLOR_TEXT},
            {value = CountTeamPlayers(TEAM_HUMANS), label = Phrase("ScoreBoardFooterSurvivors", "Survivors"), color = HUMANS_COLOR},
            {value = CountTeamPlayers(TEAM_ZOMBIES), label = Phrase("ScoreBoardFooterZombies", "Zombies"), color = ZOMBIES_COLOR},
        }
        local y = h / 2 + Scale(0.09)
        local x = 0
        local valueGap = Scale(0.46)
        local groupGap = Scale(1.11)
        local maxX = w - spectateW - Scale(1.48)

        for i = 1, #counts do
            local item = counts[i]
            local valueText = tostring(item.value)
            surface_SetFont("ZPScoreTitle")
            local valueW = surface_GetTextSize(valueText)
            surface_SetFont("ZPScoreSmall")
            local labelW = surface_GetTextSize(item.label)
            local nextX = x + valueW + valueGap + labelW
            if nextX > maxX then break end

            draw_SimpleText(valueText, "ZPScoreTitle", x, y, item.color, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
            draw_SimpleText(item.label, "ZPScoreSmall", x + valueW + valueGap, y, COLOR_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            x = nextX
            if i < #counts then
                x = x + groupGap
                surface.SetDrawColor(COLOR_HAIR)
                surface.DrawRect(x, y - Scale(0.65), 1, Scale(1.3))
                x = x + groupGap + 1
            end
        end
    end

    local SpectateBtn = vgui.Create("DButton", Footer)
    SpectateBtn:SetText("")
    SpectateBtn:SetSize(spectateW, spectateH)
    SpectateBtn:SetPos(Footer:GetWide() - spectateW, math_floor((footerH - spectateH) / 2))
    SpectateBtn:SetCursor("hand")
    SpectateBtn.DoClick = RequestSpectateToggle
    SpectateBtn.Paint = function(self, w, h)
        local joining = IsLocalSpectating()
        local hovered = self:IsHovered()
        RNDX.Draw(Scale(0.56), 0, 0, w, h, hovered and COLOR_ROW_HOVER or COLOR_ROW)
        draw_SimpleText(SpectateActionLabel(), "ZPScoreSmall", w / 2, h / 2, (joining or hovered) and COLOR_TEXT or COLOR_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    self.Scroll = Scroll
    self.Footer = Footer
    self.SpectateBtn = SpectateBtn
    self.ScoreBoard = ScoreBoard
    self.ShopVisible = showShop
    self.ShopPanel = nil
    self.ShopBoxes = nil

    ScoreBoardManager:FillScroll(Scroll)

    if showShop then
        ScoreBoardManager:CreateShopPanel(ScoreBoard, BoardH + ShopGap, ShopH)
        RequestShopItems()
        timer.Simple(0.35, function()
            if not ScoreBoardManager.TabHeld or not IsValid(ScoreBoardManager.ScoreBoard) then return end
            local ready = ScoreBoardManager.WeaponReady or {}
            if CanChooseWeapons() and not (ready.primary and ready.secondary and ready.melee) then
                RequestShopItems()
            end
        end)
    end

    ScoreBoardManager:AddComponentToListening(Scroll, function()
            return Scroll.TotalHumans ~= CountTeamPlayers(TEAM_HUMANS) or
            Scroll.TotalZombies ~= CountTeamPlayers(TEAM_ZOMBIES) or
            Scroll.TotalSpectators ~= CountTeamPlayers(TEAM_SPECTATOR)
        end,
        function()
            ScoreBoardManager:FillScroll(Scroll)
        end
    )

    ScoreBoardManager:AddComponentToListening(ScoreBoard, function()
            local show = ScoreBoardManager.TabHeld and CanShowBuyMenu()
            return ScoreBoardManager.ShopVisible ~= show
                or ScoreBoardManager.ShopMode ~= ShopLayoutMode()
                or ScoreBoardManager.WeaponBuySignature ~= WeaponBuySignature()
                or (show and (not ScoreBoardManager.ShopBoxes or not IsValid(ScoreBoardManager.ShopBoxes[1])))
        end,
        function()
            if not ScoreBoardManager.TabHeld or not IsValid(ScoreBoardManager.ScoreBoard) then return end
            local show = CanShowBuyMenu()
            if ScoreBoardManager.ShopVisible ~= show then
                RebuildScoreboardLayout()
                return
            end
            if show then
                ScoreBoardManager:CreateShopPanel(
                    ScoreBoardManager.ScoreBoard,
                    ScoreBoardManager.ScoreBoard.ShopY or ((ScoreBoardManager.ScoreBoard.BoardH or ScrHeight) + Scale(1.11)),
                    ScoreBoardManager.ScoreBoard.ShopH or ShopPanelHeight()
                )
            else
                ScoreBoardManager:ClearShopBoxes()
            end
        end
    )

    ScoreBoard:MakePopup()
    ScoreBoard:SetKeyboardInputEnabled(false)

    local localPly = LocalPlayer()
    ScoreBoard.LocalTeam = IsValid(localPly) and localPly:Team() or TEAM_SPECTATOR
    ScoreBoard.LocalAlive = IsValid(localPly) and localPly:Alive() or false
    ScoreBoard.Think = function(self)
        if not ScoreBoardManager.TabHeld then return end

        local ply = LocalPlayer()
        if not IsValid(ply) then return end

        local teamId = ply:Team()
        local alive = ply:Alive()
        if self.LocalTeam == teamId and self.LocalAlive == alive then return end
        self.LocalTeam = teamId
        self.LocalAlive = alive

        local show = CanShowBuyMenu()
        if ScoreBoardManager.ShopVisible ~= show then
            RebuildScoreboardLayout()
            return
        end

        if IsValid(ScoreBoardManager.Scroll) then
            ScoreBoardManager:FillScroll(ScoreBoardManager.Scroll)
        end
    end

    timer.Create("ScoreBoardUpdater", 1, 0, function()
        for k = #ScoreBoardManager.UpdateComponents, 1, -1 do
            local ComponentUpdate = ScoreBoardManager.UpdateComponents[k]
            if not IsValid(ComponentUpdate.Component) then
                table.remove(ScoreBoardManager.UpdateComponents, k)
            elseif ComponentUpdate:ShouldUpdateFunction() then
                ComponentUpdate:UpdateFunction()
            end
        end
    end)

end

function ScoreBoardManager:ClearShopBoxes()
    if self.ShopBoxes then
        for i = 1, #self.ShopBoxes do
            if IsValid(self.ShopBoxes[i]) then
                self.ShopBoxes[i]:Remove()
            end
        end
    end
    self.ShopBoxes = nil
    self.ShopPanel = nil
end

function ScoreBoardManager:CreateShopPanel(ScoreBoard, ShopY, ShopH)
    self:ClearShopBoxes()

    local mode = ShopLayoutMode()
    self.ShopMode = mode
    self.WeaponBuySignature = WeaponBuySignature()
    EnsureBuyableWeaponCategory()
    local gap = Scale(1.11)
    local boxes = {}

    local function MakeBox(x, w, title, showCredits)
        local box = vgui.Create("DPanel", ScoreBoard)
        box:SetPos(x, ShopY)
        box:SetSize(w, ShopH)
        box.Title = title
        box.Paint = function(_, bw, bh)
            PaintPlate(bw, bh, Scale(1.11), COLOR_SHOP)
            if box.Title and box.Title ~= "" then
                draw_SimpleText(box.Title, "ZPScoreTitle", Scale(1.48), Scale(1.11), COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            end
            if showCredits then
                draw_SimpleText(CreditsLabel() .. ": " .. LocalCredits(), "ZPScoreSmall", bw - Scale(1.48), Scale(1.67), COLOR_CREDIT, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
            end
        end
        boxes[#boxes + 1] = box
        return box
    end

    local function AttachScroll(box, top)
        local scroll = vgui.Create("DScrollPanel", box)
        scroll:SetPos(Scale(0.93), top)
        scroll:SetSize(box:GetWide() - Scale(1.85), ShopH - top - Scale(0.93))
        scroll.Paint = function() end
        StyleScroll(scroll)
        box.Scroll = scroll
        return scroll
    end

    if mode == "both" then
        local boxW = math_floor((ScrWidth - gap) / 2)
        local weapons = MakeBox(0, boxW, Phrase("ScoreBoardShopWeapons", "Weapons"), false)
        local extras = MakeBox(boxW + gap, boxW, Phrase("MenuExtraItemChoose", "Extra items"), true)
        self:BuildWeaponControls(weapons, ShopH)
        AttachScroll(weapons, Scale(7.59))
        AttachScroll(extras, Scale(4.07))
    elseif mode == "weapons" then
        local weapons = MakeBox(0, ScrWidth, Phrase("ScoreBoardShopWeapons", "Weapons"), false)
        self:BuildWeaponControls(weapons, ShopH)
        AttachScroll(weapons, Scale(7.59))
    else
        local extras = MakeBox(0, ScrWidth, Phrase("MenuExtraItemChoose", "Extra items"), true)
        AttachScroll(extras, Scale(4.07))
    end

    self.ShopBoxes = boxes
    self.ShopPanel = boxes[1]
    self:FillShopPanel()
end

function ScoreBoardManager:BuildWeaponControls(box, ShopH)
    EnsureBuyableWeaponCategory()
    local cats = GetBuyableWeaponCategories()

    local saveLabel = Phrase("ScoreBoardSave", "Save") .. ":"
    surface_SetFont("ZPScoreSmall")
    local saveLabelW = surface_GetTextSize(saveLabel)
    local saveValueW = math_max(surface_GetTextSize(Phrase("PopupYes", "Yes")), surface_GetTextSize(Phrase("PopupNo", "No")))
    local saveW = Scale(0.74) + saveLabelW + Scale(0.93) + saveValueW + Scale(0.74)
    local save = vgui.Create("DButton", box)
    save:SetText("")
    save:SetPos(box:GetWide() - Scale(1.48) - saveW, Scale(1.11))
    save:SetSize(saveW, Scale(2.22))
    save:SetCursor("hand")
    save.DoClick = function()
        ScoreBoardManager.SaveWeapon = not ScoreBoardManager.SaveWeapon
    end
    save.Paint = function(_, w, h)
        local on = ScoreBoardManager.SaveWeapon
        RNDX.Draw(Scale(0.56), 0, 0, w, h, on and COLOR_ROW_HOVER or COLOR_ROW)
        draw_SimpleText(saveLabel, "ZPScoreSmall", Scale(0.74), h / 2, on and COLOR_TEXT or COLOR_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw_SimpleText(on and Phrase("PopupYes", "Yes") or Phrase("PopupNo", "No"), "ZPScoreSmall", w - Scale(0.74), h / 2, on and COLOR_CREDIT or COLOR_MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    local catCount = math_max(#cats, 1)
    local btnW = math_floor((box:GetWide() - Scale(2.96) - Scale(0.74) * (catCount - 1)) / catCount)
    for i = 1, #cats do
        local cat = cats[i]
        local btn = vgui.Create("DButton", box)
        btn:SetText("")
        btn:SetPos(Scale(0.93) + (i - 1) * (btnW + Scale(0.74)), Scale(4.07))
        btn:SetSize(btnW, Scale(2.41))
        btn:SetCursor("hand")
        btn.DoClick = function()
            ScoreBoardManager.WeaponCategory = cat.id
            ScoreBoardManager:FillShopPanel()
        end
        btn.Paint = function(self, w, h)
            local active = ScoreBoardManager.WeaponCategory == cat.id
            RNDX.Draw(Scale(0.56), 0, 0, w, h, active and COLOR_ROW_HOVER or COLOR_ROW)
            if active then
                RNDX.Draw(Scale(0.09), Scale(0.74), h - Scale(0.28), w - Scale(1.48), Scale(0.18), COLOR_TEXT)
            end
            draw_SimpleText(cat.label, "ZPScoreSmall", w / 2, h / 2 - (active and Scale(0.09) or 0), active and COLOR_TEXT or COLOR_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

local function AddShopNote(scroll, text)
    local row = scroll:Add("DPanel")
    row:Dock(TOP)
    row:SetTall(Scale(2.59))
    row.Paint = function(_, w, h)
        draw_SimpleText(text, "ZPScoreText", Scale(0.93), h / 2, COLOR_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end

local function AddShopButton(scroll, label, enabled, onClick, trailing, trailingColor)
    local btn = scroll:Add("DButton")
    btn:SetText("")
    btn:Dock(TOP)
    btn:DockMargin(0, 0, Scale(0.37), 0)
    btn:SetTall(Scale(2.59))
    btn:SetCursor(enabled and "hand" or "arrow")
    btn.DoClick = function()
        if enabled then
            onClick()
        end
    end
    btn.Paint = function(self, w, h)
        if self:IsHovered() and enabled then
            RNDX.Draw(Scale(0.46), 0, 0, w, h, COLOR_ROW_HOVER)
        end

        local textColor = enabled and COLOR_TEXT or COLOR_DEAD
        local nameX = Scale(0.93)

        local trail = trailing and tostring(trailing) or ""
        local trailW = 0
        if trail ~= "" then
            surface_SetFont("ZPScoreKey")
            trailW = surface_GetTextSize(trail) + Scale(1.11)
        end

        local name = Ellipsize(label, "ZPScoreText", w - nameX - trailW - Scale(0.74))
        draw_SimpleText(name, "ZPScoreText", nameX, h / 2, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if trail ~= "" then
            draw_SimpleText(trail, "ZPScoreKey", w - Scale(0.93), h / 2, trailingColor or textColor, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
        end

        surface.SetDrawColor(COLOR_HAIR)
        surface.DrawRect(Scale(0.56), h - 1, w - Scale(1.11), 1)
    end
end

function ScoreBoardManager:FillShopPanel()
    local boxes = self.ShopBoxes
    if not boxes or not IsValid(boxes[1]) then return end
    local buySignature = WeaponBuySignature()
    if (self.ShopMode ~= ShopLayoutMode() or self.WeaponBuySignature ~= buySignature) and IsValid(self.ScoreBoard) then
        self:CreateShopPanel(self.ScoreBoard, self.ScoreBoard.ShopY or ((self.ScoreBoard.BoardH or ScrHeight) + Scale(1.11)), self.ScoreBoard.ShopH or ShopPanelHeight())
        return
    end

    for i = 1, #boxes do
        if IsValid(boxes[i]) and IsValid(boxes[i].Scroll) then
            boxes[i].Scroll:Clear()
        end
    end

    local ap = LocalCredits()
    local extras = self.ShopItems or {}
    local weapons = (self.WeaponItems and self.WeaponItems[self.WeaponCategory]) or {}
    local weaponsReady = self.WeaponReady and self.WeaponReady[self.WeaponCategory]

    local function FillWeapons(scroll)
        if not CanBuyWeaponCategory(self.WeaponCategory) then
            AddShopNote(scroll, Phrase("ScoreBoardNoWeapons", "No weapons available"))
            return
        end
        if #weapons == 0 then
            AddShopNote(scroll, weaponsReady and Phrase("ScoreBoardNoWeapons", "No weapons available") or Phrase("ScoreBoardLoading", "Loading"))
            return
        end
        for i = 1, #weapons do
            local item = weapons[i]
            AddShopButton(scroll, item.Name, true, function()
                ChooseWeapon(item)
            end)
        end
    end

    local function FillExtras(scroll, startIndex, endIndex)
        if not self.ShopReady then
            AddShopNote(scroll, Phrase("ScoreBoardLoading", "Loading"))
            return
        end
        if #extras == 0 then
            if startIndex == 1 then
                AddShopNote(scroll, Phrase("ScoreBoardNoItems", "No items available"))
            end
            return
        end
        for i = startIndex, endIndex do
            local item = extras[i]
            if item then
                local canBuy = ap >= (item.Price or 0)
                AddShopButton(scroll, item.Name, canBuy, function()
                    BuyShopItem(item)
                end, tostring(item.Price or 0), canBuy and COLOR_CREDIT or COLOR_CREDIT_DIM)
            end
        end
    end

    if self.ShopMode == "both" then
        FillWeapons(boxes[1].Scroll)
        FillExtras(boxes[2].Scroll, 1, #extras)
    elseif self.ShopMode == "weapons" then
        FillWeapons(boxes[1].Scroll)
    else
        FillExtras(boxes[1].Scroll, 1, #extras)
    end
end

function ScoreBoardManager:ReceiveShopItems(items)
    self.ShopItems = items or {}
    self.ShopReady = true

    if not self.TabHeld or not IsValid(self.ScoreBoard) then
        return
    end

    if (not self.ShopBoxes or not IsValid(self.ShopBoxes[1])) and CanShowBuyMenu() then
        self:CreateShopPanel(self.ScoreBoard, self.ScoreBoard.ShopY or ((self.ScoreBoard.BoardH or ScrHeight) + Scale(1.11)), self.ScoreBoard.ShopH or ShopPanelHeight())
    else
        self:FillShopPanel()
    end
end

function ScoreBoardManager:ReceiveWeaponItems(category, items)
    self.WeaponItems = self.WeaponItems or {primary = {}, secondary = {}, melee = {}}
    self.WeaponReady = self.WeaponReady or {primary = false, secondary = false, melee = false}
    self.WeaponItems[category] = items or {}
    self.WeaponReady[category] = true

    if not self.TabHeld or not IsValid(self.ScoreBoard) then
        return
    end

    if (not self.ShopBoxes or not IsValid(self.ShopBoxes[1])) and CanShowBuyMenu() then
        self:CreateShopPanel(self.ScoreBoard, self.ScoreBoard.ShopY or ((self.ScoreBoard.BoardH or ScrHeight) + Scale(1.11)), self.ScoreBoard.ShopH or ShopPanelHeight())
    else
        self:FillShopPanel()
    end
end

function ScoreBoardManager:FillScroll(Scroll)
    self.CompPosY = 0
    Scroll:Clear()

    Scroll.TotalHumans = CountTeamPlayers(TEAM_HUMANS)
    Scroll.TotalZombies = CountTeamPlayers(TEAM_ZOMBIES)
    Scroll.TotalSpectators = CountTeamPlayers(TEAM_SPECTATOR)

    if Scroll.TotalHumans > 0 then
        ScoreBoardManager:AddComponent(ScoreBoardManager:CreateTeamPlayerTable(TEAM_HUMANS), Scale(1.3))
    end
    if Scroll.TotalZombies > 0 then
        ScoreBoardManager:AddComponent(ScoreBoardManager:CreateTeamPlayerTable(TEAM_ZOMBIES), Scale(1.3))
    end
    if Scroll.TotalSpectators > 0 then
        ScoreBoardManager:AddComponent(ScoreBoardManager:CreateTeamPlayerTable(TEAM_SPECTATOR), 0)
    end
end

function ScoreBoardManager:CreateTeamPlayerTable(Team)
    local TitleText = ScoreBoardManager:GetTeamName(Team)

    local DTeamPanel = vgui.Create("DPanel")
    DTeamPanel.Paint = function() end
    DTeamPanel.TotalComponentHeight = 0
    function DTeamPanel:AddComponent(Component, PaddingBottom)
        Component:SetPos(0, self.TotalComponentHeight)
        self:Add(Component)
        local W, H = Component:GetSize()
        self.TotalComponentHeight = self.TotalComponentHeight + H + (PaddingBottom or 0)
    end

    ScoreBoardManager:FillTable(DTeamPanel, TitleText, Team)

    return DTeamPanel
end

function ScoreBoardManager:GetTeamName(Team)
    if Team == TEAM_HUMANS then
        return Dictionary:GetPhrase("ScoreBoardTitleHumans")
    end

    if Team == TEAM_ZOMBIES then
        return Dictionary:GetPhrase("ScoreBoardTitleZombies")
    end

    return Dictionary:GetPhrase("ScoreBoardTitleSpectators")
end

local function ColumnLayout(lineW)
    local pad = Scale(0.93)
    local pingW = Scale(5.18)
    local statusW = Scale(9.26)
    local deathW = Scale(6.67)
    local pointW = Scale(6.67)
    local pingX = lineW - pad - pingW
    local statusX = pingX - statusW
    local deathX = statusX - deathW
    local pointX = deathX - pointW
    local nameX = pad
    local nameW = pointX - nameX - Scale(0.74)
    return {
        nameX = nameX,
        nameW = nameW,
        pointX = pointX,
        pointW = pointW,
        deathX = deathX,
        deathW = deathW,
        statusX = statusX,
        statusW = statusW,
        pingX = pingX,
        pingW = pingW,
    }
end

function ScoreBoardManager:FillTable(Table, TitleText, Team)
    Table.TotalPlayers = CountTeamPlayers(Team)
    Table.TotalComponentHeight = 0
    Table:Clear()

    local TeamColor = team.GetColor(Team)
    if Team == TEAM_HUMANS then TeamColor = HUMANS_COLOR end
    if Team == TEAM_ZOMBIES then TeamColor = ZOMBIES_COLOR end

    local lineW = ScrWidth - (self.CompPosX * 2)
    local cols = ColumnLayout(lineW)

    local DTitle = vgui.Create("DPanel")
    DTitle:SetSize(lineW, Scale(2.41))
    DTitle.Paint = function(_, w, h)
        draw_SimpleText(TitleText, "ZPScoreTitle", 0, h / 2, TeamColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
    Table:AddComponent(DTitle)

    local Header = vgui.Create("DPanel")
    Header:SetSize(lineW, Scale(2.04))
    Header.Paint = function(_, w, h)
        draw_SimpleText(Dictionary:GetPhrase("ScoreBoardHeaderName"), "ZPScoreSmall", cols.nameX, h / 2, COLOR_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw_SimpleText(Ellipsize(Dictionary:GetPhrase("ScoreBoardHeaderPoints"), "ZPScoreSmall", cols.pointW), "ZPScoreSmall", cols.pointX + cols.pointW / 2, h / 2, COLOR_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw_SimpleText(Ellipsize(Dictionary:GetPhrase("ScoreBoardHeaderDeaths"), "ZPScoreSmall", cols.deathW), "ZPScoreSmall", cols.deathX + cols.deathW / 2, h / 2, COLOR_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw_SimpleText(Ellipsize(Dictionary:GetPhrase("ScoreBoardHeaderStatus"), "ZPScoreSmall", cols.statusW), "ZPScoreSmall", cols.statusX + cols.statusW / 2, h / 2, COLOR_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw_SimpleText(Ellipsize(Dictionary:GetPhrase("ScoreBoardHeaderPing"), "ZPScoreSmall", cols.pingW), "ZPScoreSmall", cols.pingX + cols.pingW / 2, h / 2, COLOR_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        surface.SetDrawColor(TeamColor.r, TeamColor.g, TeamColor.b, 90)
        surface.DrawRect(0, h - 1, w, 1)
    end
    Table:AddComponent(Header, Scale(0.18))

    local PlayersSorted = {}
    local playerCount = 0
    for _, ply in player_Iterator() do
        if IsValid(ply) and ply:Team() == Team then
            playerCount = playerCount + 1
            PlayersSorted[playerCount] = ply
        end
    end

    table.sort(PlayersSorted, function(PlyA, PlyB) return PlyA:GetPoints() > PlyB:GetPoints() end)

    for i = 1, #PlayersSorted do
        local ply = PlayersSorted[i]
        if ply and IsValid(ply) then
            Table:AddComponent(ScoreBoardManager:CreatePlayerRow(ply, TeamColor, cols, lineW), 0)
        end
    end

    Table:SetSize(lineW, Table.TotalComponentHeight)
end

function ScoreBoardManager:CreatePlayerRow(ply, TeamColor, cols, lineW)
    local row = vgui.Create("DButton")
    row:SetSize(lineW, Scale(2.59))
    row:SetText("")
    row:SetCursor("hand")
    row.DoClick = function() end
    row.DoRightClick = function()
        if IsValid(ply) then
            ScoreBoardManager:OpenPlayerMenu(ply)
        end
    end
    row.OnMousePressed = function(self, mouseCode)
        if mouseCode == MOUSE_RIGHT and IsValid(ply) then
            ScoreBoardManager:OpenPlayerMenu(ply)
            return
        end
        DButton.OnMousePressed(self, mouseCode)
    end
    row.Paint = function(self, w, h)
        if not IsValid(ply) then return end

        local localPly = ply == LocalPlayer()
        local alive = ply:Alive() or ply:Team() == TEAM_SPECTATOR
        local nameColor = alive and TeamColor or COLOR_DEAD
        local statColor = alive and COLOR_TEXT or COLOR_DEAD

        if self:IsHovered() then
            RNDX.Draw(Scale(0.46), 0, 0, w, h, COLOR_ROW_HOVER)
        elseif localPly then
            RNDX.Draw(Scale(0.46), 0, 0, w, h, COLOR_ROW)
        end

        if localPly then
            RNDX.Draw(Scale(0.09), 0, Scale(0.56), Scale(0.28), h - Scale(1.11), TeamColor)
        end

        local name = ply:Name() or ""
        local muteMark = (ply ~= LocalPlayer() and ply:IsMuted()) and ("  " .. Phrase("ScoreBoardMuted", "muted")) or ""
        surface_SetFont("ZPScoreText")
        local muteW = muteMark ~= "" and surface_GetTextSize(muteMark) or 0
        local shown = Ellipsize(name, "ZPScoreText", cols.nameW - muteW)
        draw_SimpleText(shown, "ZPScoreText", cols.nameX, h / 2, nameColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        if muteMark ~= "" then
            local nameW = surface_GetTextSize(shown)
            draw_SimpleText(muteMark, "ZPScoreSmall", cols.nameX + nameW, h / 2, COLOR_MUTED, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        local status
        if ply:Team() == TEAM_SPECTATOR then
            status = Dictionary:GetPhrase("ScoreBoardStatusSpectating")
        elseif ply:Alive() then
            status = Dictionary:GetPhrase("ScoreBoardStatusAlive")
        else
            status = Dictionary:GetPhrase("ScoreBoardStatusDead")
        end

        draw_SimpleText(tostring(ply:GetPoints() or 0), "ZPScoreText", cols.pointX + cols.pointW / 2, h / 2, statColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw_SimpleText(tostring(ply:Deaths() or 0), "ZPScoreText", cols.deathX + cols.deathW / 2, h / 2, statColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw_SimpleText(Ellipsize(status, "ZPScoreText", cols.statusW), "ZPScoreText", cols.statusX + cols.statusW / 2, h / 2, statColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw_SimpleText(tostring(ply:Ping() or 0), "ZPScoreText", cols.pingX + cols.pingW / 2, h / 2, statColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    return row
end

function ScoreBoardManager:AddSpace(SpaceSize)
    self.CompPosY = self.CompPosY + SpaceSize
end

function ScoreBoardManager:AddComponent(Component, Padding)
    Component:SetPos(self.CompPosX, self.CompPosY)

    self.Scroll:Add(Component)

    local W, H = Component:GetSize()

    ScoreBoardManager:AddSpace(H + Padding)
end

function ScoreBoardManager:AddComponentToListening(Component, ShouldUpdateFunction, UpdateFunction)
    ScoreBoardManager.UpdateComponents[#ScoreBoardManager.UpdateComponents + 1] = {
        Component = Component,
        ShouldUpdateFunction = ShouldUpdateFunction,
        UpdateFunction = UpdateFunction
    }
end

function GM:ScoreboardShow()
    ScoreBoardManager.TabHeld = true
    ScoreBoardManager:CreateScoreboard()
end

function GM:ScoreboardHide()
    ScoreBoardManager.TabHeld = false
    ScoreBoardManager.UpdateComponents = {}
    timer.Destroy("ScoreBoardUpdater")
    ScoreBoardManager:ClosePlayerMenu()

    if IsValid(ScoreBoardManager.ScoreBoard) then
        ScoreBoardManager.ScoreBoard:Close()
    end
    ScoreBoardManager.ScoreBoard = nil
    ScoreBoardManager.ScBoard = nil
    ScoreBoardManager.Scroll = nil
    ScoreBoardManager.Footer = nil
    ScoreBoardManager.SpectateBtn = nil
    ScoreBoardManager.ShopVisible = false
    ScoreBoardManager.ShopPanel = nil
    ScoreBoardManager.ShopBoxes = nil
end

hook.Add("PlayerBindPress", "ZPScoreboardBlockWeaponSlots", function(ply, bind)
    if not IsValid(ScoreBoardManager.ScoreBoard) then return end
    if string.match(string.lower(bind), "^slot%d+$") then
        return true
    end
end)

hook.Add("OnScreenSizeChanged", "ZPScoreboardRescale", function()
    UpdateScoreboardMetrics()

    if not IsValid(ScoreBoardManager.ScoreBoard) then return end

    local tabHeld = ScoreBoardManager.TabHeld
    ScoreBoardManager.UpdateComponents = {}
    ScoreBoardManager:ClosePlayerMenu()
    ScoreBoardManager.ScoreBoard:Remove()
    ScoreBoardManager.ScoreBoard = nil
    ScoreBoardManager.ScBoard = nil
    ScoreBoardManager.Footer = nil
    ScoreBoardManager.SpectateBtn = nil
    ScoreBoardManager.TabHeld = tabHeld
    ScoreBoardManager:CreateScoreboard()
end)

ZombiePlague.isEndGame = false
ZombiePlague.endCameraPos = nil
ZombiePlague.endCameraAng = nil

net.Receive("EndGameScoreboard", function()
    local hasCam = net.ReadBool()
    if hasCam then
        ZombiePlague.endCameraPos = net.ReadVector()
        ZombiePlague.endCameraAng = net.ReadAngle()
        ZombiePlague.isEndGame = true
    end

    ScoreBoardManager:CreateScoreboard()
end)

hook.Add("CalcView", "AAA_ZPEndGameCamera", function(ply, origin, angles, fov)
    if ZP.isEndGame and ZP.endCameraPos and ZP.endCameraAng then
        return {
            origin = ZP.endCameraPos,
            angles = ZP.endCameraAng,
            fov = fov,
            drawviewer = true
        }
    end
end)

net.Receive("SendRoundsLeft", function()
    local RoundsLeft = net.ReadInt(8)
    ScoreBoardManager.RoundsLeft = RoundsLeft
end)
