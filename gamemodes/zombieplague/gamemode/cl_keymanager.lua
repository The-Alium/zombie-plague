local ZP = ZombiePlague
local KeyManager = ZP.KeyManager
local LocalPlayer = LocalPlayer
local IsValid = IsValid
local CurTime = CurTime
local input_IsKeyDown = input.IsKeyDown
local gui_IsConsoleVisible = gui.IsConsoleVisible
local pairs = pairs

do
	local init = {Keys = {}, EventGroups = {}, TemporaryKeys = {}, SaveFileName = "zombieplague/keybinding.json", LastPress = 0, PressingKeyList = {}}
	local _zp_dst = ZombiePlague.KeyManager
	for _zp_k, _zp_v in pairs(init) do
		_zp_dst[_zp_k] = _zp_v
	end
end

function KeyManager:SetKeyGroup(GroupID, KeyGroup)
    self.Keys[GroupID] = KeyGroup
end
function KeyManager:GetEvent(EventID)
    for GroupID, EventGroup in pairs(self.EventGroups) do
        if EventGroup[EventID] then
            return EventGroup[EventID]
        end
    end

    return nil
end
function KeyManager:AddEvent(EventGroup, EventID, EventName, EventAction, DefaultKey)
    local Event = self:GetEvent(EventID)

    if not Event then
        if not self.EventGroups[EventGroup] then
            self.EventGroups[EventGroup] = {}
        end
        self.EventGroups[EventGroup][EventID] = {
            Name = EventName,
            Action = EventAction,
            DefaultKey = DefaultKey
        }
    else
        print("Could not add event: '" .. EventID .. "', duplicated ID!")
    end
end
function KeyManager:GetEventGroup(GroupID)
    return self.EventGroups[GroupID]
end
function KeyManager:GetEventGroups()
    return self.EventGroups
end
function KeyManager:GetKeys()
    return self.Keys
end
function KeyManager:GetKeysByGroupID(GroupID)
    return self.Keys[GroupID]
end
function KeyManager:Save()
    return true
end
function KeyManager:Load()
	self.Keys = self:LoadDefault()
	self:Save()
end
function KeyManager:ResetGroup(GroupID)
    self.Keys[GroupID] = {}
    for EventID, Event in pairs(self.EventGroups[GroupID]) do
        self.Keys[GroupID][EventID] = Event.DefaultKey
    end

    self:Save()
end
function KeyManager:LoadDefault()
    local Keys = {}
    for GroupID, Group in pairs(self.EventGroups) do
        Keys[GroupID] = {}
        for EventID, Event in pairs(Group) do
            Keys[GroupID][EventID] = Event.DefaultKey
        end
    end

    return Keys
end

hook.Add("Think", "KeyManagerHook", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    -- If player in console then he didn't accidentally activate some features in gamemode
    if not ply:IsTyping() and not gui_IsConsoleVisible() then
        if CurTime() >= KeyManager.LastPress then
            for GroupID, Group in pairs(KeyManager.Keys) do
                for EventID, Key in pairs(Group) do
                    if input_IsKeyDown(Key) then
                        if not KeyManager.PressingKeyList[Key] then
                            KeyManager.LastPress = CurTime() + 0.2
                            KeyManager.PressingKeyList[Key] = true

                            KeyManager:GetEvent(EventID):Action()
                        end
                    else
                        KeyManager.PressingKeyList[Key] = nil
                    end
                end
            end
        end
    end
end)

KeyManager:AddEvent("ZombiePlagueActions", "NightVisionToggle", "KeyBindingNightVisionToggle", function()
    net.Start("RequestNightvision")
    net.SendToServer()
end, KEY_N)
KeyManager:AddEvent("ZombiePlagueActions", "DropWeapon", "KeyBindingDropWeapon", function()
    RunConsoleCommand("+drop")
end, KEY_G)
KeyManager:AddEvent("ZombiePlagueActions", "RequestAbility", "KeyBindingRequestAbility", function()
    net.Start("RequestAbility")
    net.SendToServer()
end, KEY_NONE)
KeyManager:AddEvent("ZombiePlagueMenu", "ZPMenu", "KeyBindingOpenZPMenu", function()
    ZP.OpenZPMenu()
end, KEY_M)
KeyManager:AddEvent("ZombiePlagueMenu_F1", "ZPMenu_F1", "KeyBindingOpenZPMenuOnF1", function()
    ZP.OpenZPMenu()
end, KEY_F1)
KeyManager:AddEvent("ZombiePlagueMenu", "OpenHumanClass", "KeyBindingOpenHumanMenu", function()
    net.Start("RequestHumanMenu")
    net.SendToServer()
end, KEY_NONE)
KeyManager:AddEvent("ZombiePlagueMenu", "OpenZombieClass", "KeyBindingOpenZombieMenu", function()
    net.Start("RequestZombieMenu")
    net.SendToServer()
end, KEY_NONE)
KeyManager:AddEvent("ZombiePlagueMenu", "OpenWeaponsMenu", "KeyBindingOpenWeaponsMenu", function()
    ZP.OpenWeaponMenu()
end, KEY_NONE)
KeyManager:AddEvent("ZombiePlagueMenu", "OpenExtraItemsMenu", "KeyBindingOpenExtreItemsMenu", function()
    local ScoreBoardManager = ZP.ScoreBoardManager
    if not ScoreBoardManager or not ScoreBoardManager.TabHeld or not IsValid(ScoreBoardManager.ScoreBoard) then
        return
    end

    net.Start("RequestExtraItemMenu")
    net.SendToServer()
end, KEY_B)

KeyManager:Load()
