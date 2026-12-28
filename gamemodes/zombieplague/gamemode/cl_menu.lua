local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local HudManager = ZP.HudManager
local MMenu = ZP.MMenu
local Dictionary = ZP.Dictionary
local RNDX = ZP.RNDX
local Scale = ZP.Scale
local LocalPlayer = LocalPlayer
local RealTime = RealTime
local input_IsKeyDown = input.IsKeyDown
local gui_IsGameUIVisible = gui.IsGameUIVisible
local surface_SetFont = surface.SetFont
local surface_GetTextSize = surface.GetTextSize
local table_Count = table.Count
local math_ceil = math.ceil
local math_floor = math.floor
local math_max = math.max
local IsValid = IsValid

local NumpadKeys = {
	KEY_1,
	KEY_2,
	KEY_3,
	KEY_4,
	KEY_5,
	KEY_6,
	KEY_7,
	KEY_8,
	KEY_9,
	KEY_0,
}

local KeyWasDown = {}

local function UpdateMenuMetrics()
	surface.CreateFont("ZPMenuTitle", {
		font = "Roboto",
		size = math_max(14, Scale(1.67)),
		weight = 700,
		antialias = true,
	})
	surface.CreateFont("ZPMenuRow", {
		font = "Roboto",
		size = math_max(13, Scale(1.48)),
		weight = 500,
		antialias = true,
	})
	surface.CreateFont("ZPMenuKey", {
		font = "Roboto",
		size = math_max(12, Scale(1.3)),
		weight = 700,
		antialias = true,
	})
end

UpdateMenuMetrics()
hook.Add("OnScreenSizeChanged", "ZPMenuMetrics", UpdateMenuMetrics)

local COLOR_BG = Color(10, 12, 10, 230)
local COLOR_EDGE = Color(230, 226, 214, 32)
local COLOR_ROW = Color(255, 255, 255, 10)
local COLOR_ROW_HOVER = Color(255, 255, 255, 22)
local COLOR_KEY = Color(230, 226, 214, 28)
local COLOR_TEXT = Color(230, 226, 214, 255)
local COLOR_MUTED = Color(168, 162, 148, 230)
local COLOR_SHADOW = Color(0, 0, 0, 110)

do
	local init = {Options = {}, Page = 1, NetworkString = "", Active = false, BindBlockUntil = 0}
	local _zp_dst = ZombiePlague.MMenu
	for _zp_k, _zp_v in pairs(init) do
		_zp_dst[_zp_k] = _zp_v
	end
end

hook.Add("PlayerBindPress", "ZPMenuBlockWeaponSlots", function(ply, bind)
	if not MMenu.Active and RealTime() >= MMenu.BindBlockUntil then return end

	if string.match(string.lower(bind), "^slot%d+$") then
		return true
	end
end)

local function KeyLabel(key)
	if key == KEY_0 then return "0" end
	if key >= KEY_1 and key <= KEY_9 then
		return tostring(key - KEY_1 + 1)
	end
	return "?"
end

local function DestroyMenuPanel()
	if IsValid(MMenu.Panel) then
		MMenu.Panel:Remove()
	end
	MMenu.Panel = nil
end

local function BuildMenuPanel()
	DestroyMenuPanel()
	UpdateMenuMetrics()

	local options = MMenu.ZPOptions.Options
	local rowH = Scale(3.33)
	local pad = Scale(1.11)
	local headerH = Scale(4.07)
	local width = Scale(25.93)

	surface_SetFont("ZPMenuRow")
	for i = 1, #options do
		local textW = surface_GetTextSize(options[i].Description)
		width = math_max(width, textW + Scale(6.67))
	end

	local height = headerH + (#options * rowH) + pad
	local panel = vgui.Create("DPanel")
	MMenu.Panel = panel
	panel:SetSize(width, height)
	panel:SetPos(Scale(2.22), math_floor(ScrH() / 2 - height / 2))
	panel:MakePopup()
	panel:SetKeyboardInputEnabled(false)
	panel:SetMouseInputEnabled(true)

	panel.Paint = function(_, w, h)
		RNDX.DrawShadows(Scale(1.11), 0, 0, w, h, COLOR_SHADOW, Scale(1.48), Scale(2.04))
		RNDX.Draw(Scale(1.11), 0, 0, w, h, COLOR_BG)
		RNDX.DrawOutlined(Scale(1.11), 0, 0, w, h, COLOR_EDGE, math_max(1, Scale(0.09)))
		draw.SimpleText("Zombie Plague", "ZPMenuTitle", Scale(1.48), headerH / 2, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(Dictionary:GetPhrase("MenuClose"), "ZPMenuKey", w - Scale(1.48), headerH / 2, COLOR_MUTED, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	for i = 1, #options do
		local option = options[i]
		local btn = vgui.Create("DButton", panel)
		btn:SetText("")
		btn:SetPos(Scale(0.74), headerH + (i - 1) * rowH)
		btn:SetSize(width - Scale(1.48), rowH - Scale(0.37))
		btn.DoClick = function()
			option:PressFunction(7 * (MMenu.Page - 1) + i)
		end
		btn.Paint = function(self, w, h)
			RNDX.Draw(Scale(0.74), 0, 0, w, h, self:IsHovered() and COLOR_ROW_HOVER or COLOR_ROW)
			local keySize = Scale(2.22)
			RNDX.Draw(Scale(0.56), Scale(0.56), (h - keySize) / 2, keySize, keySize, COLOR_KEY)
			draw.SimpleText(KeyLabel(option.PressKey), "ZPMenuKey", Scale(0.56) + keySize / 2, h / 2, COLOR_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(option.Description, "ZPMenuRow", Scale(3.7), h / 2, COLOR_TEXT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end

function ZP.CreateMenu()
	MMenu.ZPOptions = {Options = {}}

	function MMenu.ZPOptions:AddLine(Description, PressFunction, PressKey)
		local Option = {
			Description = Description,
			PressFunction = PressFunction,
			PressKey = PressKey
		}
		MMenu.ZPOptions.Options[#MMenu.ZPOptions.Options + 1] = Option
	end
	function MMenu.ZPOptions:Clear()
		MMenu.ZPOptions.Options = {}
		MMenu.ZPOptions.FixedOptions = {}
		MMenu.ZPOptions.BiggestTextSize = 0
	end

	function MMenu:RemoveHooks()
		hook.Remove("Think", "ZPMenuKeyListener")
		hook.Remove("HUDPaint", "ChooseMenu")
		DestroyMenuPanel()

		MMenu.Active = false
		MMenu.BindBlockUntil = RealTime() + 0.3
	end

	function MMenu:Close()
		MMenu.ZPOptions:Clear()
		MMenu:RemoveHooks()
		MMenu.BindBlockUntil = 0
	end

	function MMenu:StartKeyListener()
		MMenu.Active = true

		for i = 1, #NumpadKeys do
			local Key = NumpadKeys[i]
			KeyWasDown[Key] = input_IsKeyDown(Key)
		end

		hook.Add("Think", "ZPMenuKeyListener", function()
			local Pressed
			for i = 1, #NumpadKeys do
				local Key = NumpadKeys[i]
				local IsDown = input_IsKeyDown(Key)
				if IsDown and not KeyWasDown[Key] and not Pressed then
					Pressed = Key
				end
				KeyWasDown[Key] = IsDown
			end

			if not Pressed then return end
			if gui_IsGameUIVisible() or LocalPlayer():IsTyping() then return end

			for k = 1, #MMenu.ZPOptions.Options do
				local Option = MMenu.ZPOptions.Options[k]
				if Option.PressKey == Pressed then
					Option:PressFunction(7 * (MMenu.Page - 1) + k)
					break
				end
			end
		end)
	end

	function MMenu:UpdateOptions(Options, FixedOptions)
		if table_Count(Options) > 0 then
			MMenu.Options = Options
			MMenu.FixedOptions = FixedOptions

			MMenu:SetPage(1)
			MMenu:StartKeyListener()
		else
			notification.AddLegacy(Dictionary:GetPhrase("MenuNoOptionsAvailableNow"), NOTIFY_GENERIC, 5)
		end
	end

	function MMenu:SetPage(Page)
		hook.Remove("HUDPaint", "ChooseMenu")
		MMenu.Page = Page
		MMenu.ZPOptions:Clear()

		local MaxOptions = 7
		if table_Count(MMenu.Options) <= 8 and table_Count(MMenu.FixedOptions or {}) == 0 then
			MaxOptions = 8
		elseif MMenu.NetworkString == "PMsMenu" then
			MaxOptions = 8
		end
		local TotalOptionsAvailable = MaxOptions - table_Count(MMenu.FixedOptions or {})

		local PgJump = TotalOptionsAvailable * (MMenu.Page - 1)
		local i = 1
		while(i < (TotalOptionsAvailable + 1) and MMenu.Options[PgJump + i]) do
			MMenu.ZPOptions:AddLine(MMenu.Options[PgJump + i].Name, MMenu.Options[PgJump + i].Function, NumpadKeys[i])
			i = i + 1
		end

		i = 1
		for k, FixedOption in pairs(MMenu.FixedOptions) do
			local Key = 8 - i
			local PressFunction = function()
				MMenu:GetPressFunction(FixedOption)()

				MMenu:SetPage(Page)
			end
			MMenu.ZPOptions:AddLine(MMenu:GetFormatedText(FixedOption), PressFunction, NumpadKeys[Key])

			i = i + 1
		end

		if MMenu.Page > 1 then
			MMenu.ZPOptions:AddLine(
				Dictionary:GetPhrase("MenuBack"),
				function()
					MMenu:SetPage(MMenu.Page - 1)
				end,
				NumpadKeys[8]
			)
		end

		if MMenu.Page < math_ceil(table_Count(MMenu.Options) / TotalOptionsAvailable) then
			MMenu.ZPOptions:AddLine(
				Dictionary:GetPhrase("MenuNext"),
				function()
					MMenu:SetPage(MMenu.Page + 1)
				end,
				NumpadKeys[9]
			)
		end

		MMenu.ZPOptions:AddLine(
			Dictionary:GetPhrase("MenuClose"),
			function()
				MMenu:Close()
			end,
			NumpadKeys[10]
		)

		BuildMenuPanel()
	end
	function MMenu:GetFormatedText(FixedOption)
		local DescribeText = Dictionary:GetPhrase(FixedOption.DescribeText)
		if FixedOption.Type == "Boolean" then
			return DescribeText .. " " .. (FixedOption.Value and Dictionary:GetPhrase("PopupYes") or Dictionary:GetPhrase("PopupNo"))
		end

		return string.format(DescribeText, FixedOption.Value)
	end
	function MMenu:GetPressFunction(FixedOption)
		if FixedOption.Type == "Boolean" then
			return function()
				FixedOption.Value = not FixedOption.Value
			end
		end

		return function()
			local NewValue = FixedOption.Value + FixedOption.IncrementValue

			if NewValue > FixedOption.MaxValue then
				NewValue = FixedOption.MinValue
			elseif NewValue < FixedOption.MinValue then
				NewValue = FixedOption.MaxValue
			end

			FixedOption.Value = NewValue
		end
	end
end
function ZP.OpenWeaponMenu()
	-- Weapon choice lives on the TAB scoreboard.
end
function ZP.OpenZPMenu()
	if ZP.IsOpenedMOTD then return end
	local Options = {}
	Options[#Options + 1] = {Order = 5, Name = (LocalPlayer():Team() ~= TEAM_SPECTATOR and Dictionary:GetPhrase("MenuSpectator") or Dictionary:GetPhrase("MenuNonSpectator")), Function = function() net.Start("RequestSpectator") net.SendToServer() MMenu:RemoveHooks() end}

	MMenu:UpdateOptions(Options, {})
end
function ZP.GenerateMenuOption(Name, Function, Order)
	return {
		Name = Name,
		Function = function(ID)
			Function(ID)
			MMenu:RemoveHooks()
		end,
		Order = Order
	}
end
net.Receive("OpenZPMenu", ZP.OpenZPMenu)
net.Receive("OpenBackMenu", function()
	MMenu.NetworkString = net.ReadString()
	local ReceivedOptions = net.ReadTable()
	local HasFixedOptions = net.ReadBool()
	local FixedOptions = {}
	if HasFixedOptions then
		FixedOptions = net.ReadTable()
	end

	local function TranslateOption(ReceivedOption)
		local Description = tostring((ReceivedOption and ReceivedOption.Description) or "")

		if ReceivedOption and ReceivedOption.PhraseKeys then
			for k = 1, #ReceivedOption.PhraseKeys do
				local PhraseKey = ReceivedOption.PhraseKeys[k]
				Description = string.Replace(Description, PhraseKey, Dictionary:GetPhrase(PhraseKey))
			end
		end

		if ReceivedOption and ReceivedOption.PhraseValues then
			for ValueToReplace, Value in pairs(ReceivedOption.PhraseValues) do
				Description = string.Replace(Description, "{" .. ValueToReplace .. "}", tostring(Value))
			end
		end

		return Description
	end

	local WeaponMenuNets = {
		SendPrimaryWeapon = "primary",
		SendSecondaryWeapon = "secondary",
		SendMeleeWeapon = "melee",
	}

	-- Weapon and extra-item buying live on the TAB scoreboard, never the left-side menu.
	if WeaponMenuNets[MMenu.NetworkString] then
		if MMenu.Active then
			MMenu:RemoveHooks()
		end
		local WeaponItems = {}
		for ID, ReceivedOption in pairs(ReceivedOptions or {}) do
			local Name = TranslateOption(ReceivedOption)
			local ShortName = string.match(Name, "^(.-)%s+%-%s+")
			if ShortName and ShortName ~= "" then
				Name = ShortName
			end
			if Name == "" then
				Name = tostring(ID)
			end
			WeaponItems[#WeaponItems + 1] = {
				ID = ID,
				Name = Name,
				Order = tonumber(ReceivedOption and ReceivedOption.Order) or 100,
				Net = MMenu.NetworkString,
			}
		end
		table.sort(WeaponItems, function(a, b)
			if a.Order == b.Order then
				return tostring(a.Name) < tostring(b.Name)
			end
			return a.Order < b.Order
		end)

		if ZP.ScoreBoardManager and ZP.ScoreBoardManager.ReceiveWeaponItems then
			ZP.ScoreBoardManager:ReceiveWeaponItems(WeaponMenuNets[MMenu.NetworkString], WeaponItems)
		end
		return
	end

	if MMenu.NetworkString == "BuyExtraItem" then
		if MMenu.Active then
			MMenu:RemoveHooks()
		end
		local ShopItems = {}
		for ID, ReceivedOption in pairs(ReceivedOptions) do
			local Description = TranslateOption(ReceivedOption)
			local Price = tonumber(string.match(ReceivedOption.Description or "", "(%d+)%s*$")) or 0
			local Name = Description
			if ReceivedOption.PhraseKeys and ReceivedOption.PhraseKeys[1] then
				Name = Dictionary:GetPhrase(ReceivedOption.PhraseKeys[1])
			end

			ShopItems[#ShopItems + 1] = {
				ID = ID,
				Name = Name,
				Price = Price,
				Order = ReceivedOption.Order or 100,
			}
		end

		table.sort(ShopItems, function(a, b) return a.Order < b.Order end)

		if ZP.ScoreBoardManager and ZP.ScoreBoardManager.ReceiveShopItems then
			ZP.ScoreBoardManager:ReceiveShopItems(ShopItems)
		end
		return
	end

	local MenuOptions = {}

	for ID, ReceivedOption in pairs(ReceivedOptions) do
		local Description = TranslateOption(ReceivedOption)

		MenuOptions[#MenuOptions + 1] = {Name = Description, Order = ReceivedOption.Order, Function = function()
			MMenu:RemoveHooks()
			net.Start(MMenu.NetworkString)
				net.WriteString(ID)
				net.WriteBool(HasFixedOptions)
				if HasFixedOptions then
					local SendFixedOptions = {}
					for k, FixedOption in pairs(FixedOptions) do
						SendFixedOptions[k] = {Value = FixedOption.Value}
					end

					net.WriteTable(SendFixedOptions)
				end
			net.SendToServer()
		end}
	end

	table.sort(MenuOptions, function(a, b) return a.Order < b.Order end)
	MMenu:UpdateOptions(MenuOptions, FixedOptions)
end)

ZP.CreateMenu()
