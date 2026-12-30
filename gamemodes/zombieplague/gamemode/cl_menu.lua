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

MMenu = {Options = {}, Page = 1, NetworkString = "", Active = false, BindBlockUntil = 0}

hook.Add("PlayerBindPress", "ZPMenuBlockWeaponSlots", function(ply, bind)
	if not MMenu.Active and RealTime() >= MMenu.BindBlockUntil then return end

	if string.match(string.lower(bind), "^slot%d+$") then
		return true
	end
end)

function CreateMenu()
	MMenu.ZPOptions = {Options = {}}

	function MMenu.ZPOptions:AddLine(Description, PressFunction, PressKey)
		local Option = {
			Description = Description,
			PressFunction = PressFunction,
			PressKey = PressKey
		}
		table.insert(MMenu.ZPOptions.Options, Option)
	end
	function MMenu.ZPOptions:Clear()
		MMenu.ZPOptions.Options = {}
		MMenu.ZPOptions.FixedOptions = {}
		MMenu.ZPOptions.BiggestTextSize = 0
	end

	function MMenu:RemoveHooks()
		hook.Remove("Think", "ZPMenuKeyListener")
		hook.Remove("HUDPaint", "ChooseMenu")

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

		for _, Key in ipairs(NumpadKeys) do
			KeyWasDown[Key] = input.IsKeyDown(Key)
		end

		hook.Add("Think", "ZPMenuKeyListener", function()
			local Pressed
			for _, Key in ipairs(NumpadKeys) do
				local IsDown = input.IsKeyDown(Key)
				if IsDown and not KeyWasDown[Key] and not Pressed then
					Pressed = Key
				end
				KeyWasDown[Key] = IsDown
			end

			if not Pressed then return end
			if gui.IsGameUIVisible() or LocalPlayer():IsTyping() then return end

			for k, Option in ipairs(MMenu.ZPOptions.Options) do
				if Option.PressKey == Pressed then
					Option:PressFunction(7 * (MMenu.Page - 1) + k)
					break
				end
			end
		end)
	end

	function MMenu:UpdateOptions(Options, FixedOptions)
		if table.Count(Options) > 0 then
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
		if table.Count(MMenu.Options) <= 8 and table.Count(MMenu.FixedOptions or {}) == 0 then
			MaxOptions = 8
		elseif MMenu.NetworkString == "PMsMenu" then
			MaxOptions = 8
		end
		local TotalOptionsAvailable = MaxOptions - table.Count(MMenu.FixedOptions or {})

		local PgJump = TotalOptionsAvailable * (MMenu.Page - 1)
		local i = 1
		while(i < (TotalOptionsAvailable + 1) && MMenu.Options[PgJump + i]) do
			MMenu.ZPOptions:AddLine(i .. " - " .. MMenu.Options[PgJump + i].Name, MMenu.Options[PgJump + i].Function, NumpadKeys[i])
			i = i + 1
		end

		i = 1
		for k, FixedOption in pairs(MMenu.FixedOptions) do
			local Key = 8 - i
			local PressFunction = function()
				MMenu:GetPressFunction(FixedOption)()

				MMenu:SetPage(Page)
			end
			MMenu.ZPOptions:AddLine(Key .. " - " .. MMenu:GetFormatedText(FixedOption), PressFunction, NumpadKeys[Key])

			i = i + 1
		end

		if MMenu.Page > 1 then
			MMenu.ZPOptions:AddLine(
				"8 - " .. Dictionary:GetPhrase("MenuBack"),
				function()
					MMenu:SetPage(MMenu.Page - 1)
				end,
				NumpadKeys[8]
			)
		end

		if MMenu.Page < math.ceil(table.Count(MMenu.Options) / TotalOptionsAvailable) then
			MMenu.ZPOptions:AddLine(
				"9 - " .. Dictionary:GetPhrase("MenuNext"),
				function()
					MMenu:SetPage(MMenu.Page + 1)
				end,
				NumpadKeys[9]
			)
		end

		MMenu.ZPOptions:AddLine(
			"0 - " .. Dictionary:GetPhrase("MenuClose"),
			function()
				MMenu:Close()
			end,
			NumpadKeys[10]
		)

		hook.Add("HUDPaint", "ChooseMenu", function()
			local MenuOptions = HudManager:GetComponentConfig("Menu")
			local SizePerOption = 20
			local TotalOptions = table.Count(MMenu.ZPOptions.Options)

			surface.SetFont(MenuOptions.Font)
			local BiggestTextSize = 0

			for i, Option in pairs(MMenu.ZPOptions.Options) do
				local TextSize = surface.GetTextSize(Option.Description)

				if TextSize > BiggestTextSize then
					BiggestTextSize = TextSize
				end
			end

			local Width = BiggestTextSize + 20
			local Height = ((TotalOptions * SizePerOption) + 15)
			local XPos, YPos = HudManager:CalculatePos(MenuOptions.XPos, MenuOptions.YPos, Width, Height, 20, 20)

			HudManager:CreateBox(2, 10, MenuOptions.Border, MenuOptions.Body, XPos, YPos - 10, Width, Height)

			for i, Option in pairs(MMenu.ZPOptions.Options) do
				draw.DrawText(Option.Description, MenuOptions.Font, XPos + 10, YPos + ((i - 1) * SizePerOption), MenuOptions.Text, TEXT_ALIGN_LEFT)
			end
		end)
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
function OpenWeaponMenu()
	local Options = {}
	table.insert(Options, {Order = 1, Name = Dictionary:GetPhrase("MenuPrimaryWeaponChoose"), Function = function() net.Start("RequestPrimaryWeaponMenu") net.SendToServer() MMenu:RemoveHooks() end})
	table.insert(Options, {Order = 2, Name = Dictionary:GetPhrase("MenuSecondaryWeaponChoose"), Function = function() net.Start("RequestSecondaryWeaponMenu") net.SendToServer() MMenu:RemoveHooks() end})
	table.insert(Options, {Order = 3, Name = Dictionary:GetPhrase("MenuMeleeWeaponChoose"), Function = function() net.Start("RequestMeleeWeaponMenu") net.SendToServer() MMenu:RemoveHooks() end})

	MMenu:UpdateOptions(Options, {})
end
function OpenZPMenu()
	if IsOpenedMOTD then return end
	local Options = {}
--[[ 	table.insert(Options, {Order = 1, Name = Dictionary:GetPhrase("MenuZombieChoose"), Function = function() net.Start("RequestZombieMenu") net.SendToServer() MMenu:RemoveHooks() end})
	table.insert(Options, {Order = 2, Name = Dictionary:GetPhrase("MenuHumanChoose"), Function = function() net.Start("RequestHumanMenu") net.SendToServer() MMenu:RemoveHooks() end}) ]]
	table.insert(Options, {Order = 3, Name = Dictionary:GetPhrase("MenuWeaponChoose"), Function = OpenWeaponMenu})

	local HideExtraItems = string.StartWith(game.GetMap(), "ze_") and LocalPlayer():Team() == TEAM_HUMANS

	if LocalPlayer():Team() ~= TEAM_SPECTATOR and not HideExtraItems then
		table.insert(Options, {Order = 4, Name = Dictionary:GetPhrase("MenuExtraItemChoose"), Function = function() net.Start("RequestExtraItemMenu") net.SendToServer() MMenu:RemoveHooks() end})
	end
	table.insert(Options, {Order = 5, Name = (LocalPlayer():Team() ~= TEAM_SPECTATOR and Dictionary:GetPhrase("MenuSpectator") or Dictionary:GetPhrase("MenuNonSpectator")), Function = function() net.Start("RequestSpectator") net.SendToServer() MMenu:RemoveHooks() end})
	--table.insert(Options, {Order = 6, Name = Dictionary:GetPhrase("MenuPlayerModelChoose"), Function = function() net.Start("RequestPlayerModelMenu") net.SendToServer() MMenu:RemoveHooks() end})
--[[ 	table.insert(Options, {
		Name = Dictionary:GetPhrase("MenuCredit"),
		Function = function()
			gui.OpenURL("https://github.com/Nicholas-Fuchs/zombieplague/blob/develop/credits.md")
		end,
		Order = 1000
	}) ]]

	MMenu:UpdateOptions(Options, {})
end
function GenerateMenuOption(Name, Function, Order)
	return {
		Name = Name,
		Function = function(ID)
			Function(ID)
			MMenu:RemoveHooks()
		end,
		Order = Order
	}
end
net.Receive("OpenZPMenu", function() end )
net.Receive("OpenBackMenu", function()
	MMenu.NetworkString = net.ReadString()
	local ReceivedOptions = net.ReadTable()
	local HasFixedOptions = net.ReadBool()
	local FixedOptions = {}
	if HasFixedOptions then
		FixedOptions = net.ReadTable()
	end

	local MenuOptions = {}

	for ID, ReceivedOption in pairs(ReceivedOptions) do
		local Description = ReceivedOption.Description

		if ReceivedOption.PhraseKeys then
			for k, PhraseKey in pairs(ReceivedOption.PhraseKeys) do
				Description = string.Replace(Description, PhraseKey, Dictionary:GetPhrase(PhraseKey))
			end
		end

		if ReceivedOption.PhraseValues then
			for ValueToReplace, Value in pairs(ReceivedOption.PhraseValues) do
				Description = string.Replace(Description, "{" .. ValueToReplace .. "}", tostring(Value))
			end
		end

		table.insert(MenuOptions, {Name = Description, Order = ReceivedOption.Order, Function = function()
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
		end})
	end

	table.sort(MenuOptions, function(a, b) return a.Order < b.Order end)
	MMenu:UpdateOptions(MenuOptions, FixedOptions)
end)

CreateMenu()
