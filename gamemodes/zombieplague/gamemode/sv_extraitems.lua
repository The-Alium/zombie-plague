local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local HUMANWIN_TIMEOUT = ZP.HUMANWIN_TIMEOUT
local ROUND_PLAYING = ZP.ROUND_PLAYING
local ITEM_ZOMBIE = ZP.ITEM_ZOMBIE
local WARNING_MESSAGE = ZP.WARNING_MESSAGE
local RoundManager = ZP.RoundManager
local ExtraItemsManager = ZP.ExtraItemsManager
local Utils = ZP.Utils
local Commands = ZP.Commands

do
	local ExtraItemsManager = ZombiePlague.ExtraItemsManager
	ExtraItemsManager.ZombiesExtraItems = ExtraItemsManager.ZombiesExtraItems or {}
	ExtraItemsManager.HumansExtraItems = ExtraItemsManager.HumansExtraItems or {}
	ExtraItemsManager.PostRoundEvents = ExtraItemsManager.PostRoundEvents or {}
end
function ExtraItemsManager:EnsureItems()
	if #self.HumansExtraItems == 0 and #self.ZombiesExtraItems == 0 then
		self:Search()
	end
end
function ExtraItemsManager:Search()
	self.ZombiesExtraItems = {}
	self.HumansExtraItems = {}
	local Files = Utils:RecursiveFileSearch("zombieplague/gamemode/extraitems", ".lua")
	if Files then
		for k = 1, #Files do
			local File = Files[k]
			ZP.ExtraItem = {}
			local ExtraItem = ZP.ExtraItem
			ExtraItem.Order = 100
			function ExtraItem:CanBuy(ply)
				return ply:Alive()
			end
			function ExtraItem:ShouldBeEnabled()
				return true
			end
			include(File)

			if ExtraItem:ShouldBeEnabled() then
				if not ExtraItem.ID or not ExtraItem.Name or not ExtraItem.Price or not ExtraItem.OnBuy then
					Utils:Print(WARNING_MESSAGE, "Invalid Extra Item: '" .. File .. "'")
				else
					self:AddExtraItem(ExtraItem, ExtraItem.Type)
				end
			end
		end
	end
end
function ExtraItemsManager:AddExtraItem(ExtraItem, Type)
	if Type == ITEM_ZOMBIE then
		ExtraItemsManager.ZombiesExtraItems[#ExtraItemsManager.ZombiesExtraItems + 1] = ExtraItem
	else
		ExtraItemsManager.HumansExtraItems[#ExtraItemsManager.HumansExtraItems + 1] = ExtraItem
	end

	if ExtraItem.BuySounds then
		for k = 1, #ExtraItem.BuySounds do
			local BuySound = ExtraItem.BuySounds[k]
			resource.AddFile("sound/" .. BuySound)
		end
	end
end
function ExtraItemsManager:GetZombiesExtraItems()
	return ExtraItemsManager.ZombiesExtraItems
end
function ExtraItemsManager:GetHumansExtraItems()
	return ExtraItemsManager.HumansExtraItems
end
function ExtraItemsManager:GetAvailableExtraItems(ply)
	local ExtraItems = (ply:Team() == TEAM_HUMANS) and ExtraItemsManager.HumansExtraItems or ExtraItemsManager.ZombiesExtraItems
	local PrettyItems = {}
	for k = 1, #ExtraItems do
		local ExtraItem = ExtraItems[k]
		if ExtraItem:CanBuy(ply) then
			PrettyItems[ExtraItem.ID] = {
				Description = ExtraItem.Name .. " - " .. ExtraItem.Price,
				PhraseKeys = {ExtraItem.Name},
				Order = ExtraItem.Order
			}
		end
	end
	return PrettyItems
end
function ExtraItemsManager:OpenExtraItemMenu(ply)
	ExtraItemsManager:EnsureItems()
	net.Start("OpenBackMenu")
		net.WriteString("BuyExtraItem")
		net.WriteTable(ExtraItemsManager:GetAvailableExtraItems(ply))
		net.WriteBool(false)
	net.Send(ply)
end
function ExtraItemsManager:AddRemoveFunction(RemoveFunction)
	ExtraItemsManager.PostRoundEvents[#ExtraItemsManager.PostRoundEvents + 1] = RemoveFunction
end
function ExtraItemsManager:GetItemById(Team, ID)
	local ExtraItems = (Team == TEAM_HUMANS) and ExtraItemsManager.HumansExtraItems or ExtraItemsManager.ZombiesExtraItems
	for k = 1, #ExtraItems do
		local ExtraItem = ExtraItems[k]
		if ExtraItem.ID == ID then
			return ExtraItem
		end
	end

	return nil
end
function ExtraItemsManager:BuyItem(ply, ExtraItem)
	if ExtraItem then
		if ExtraItem:CanBuy(ply) then
			if ply:GetAmmoPacks() >= ExtraItem.Price then
				ExtraItem:OnBuy(ply)
				if ExtraItem.RemoveFunction then
					ExtraItemsManager.PostRoundEvents[#ExtraItemsManager.PostRoundEvents + 1] = ExtraItem.RemoveFunction
				end
				ply:EmitSound("items/gift_pickup.wav",75,100,1,CHAN_AUTO)
				ply:TakeAmmoPacks(ExtraItem.Price)
				--SendPopupMessage(ply, "ExtraItemBought", ZPPhraseArg(ExtraItem.Name)) dont need this too
				if RoundManager:GetRoundState() == ROUND_PLAYING then
					local curtimer = RoundManager:GetTime()
					RoundManager:SetTimer(curtimer + ExtraItem.Price / 2, function() RoundManager:EndRound(HUMANWIN_TIMEOUT) end) -- for everyInfected
					net.Start("ZPTimerEvent")
					net.WriteUInt(1, 2)
					net.Broadcast()
				end
			else
				--SendPopupMessage(ply, "ExtraItemEnought")
			end
		else
			--SendPopupMessage(ply, "ExtraItemCantBuy")
		end
	else
		--SendPopupMessage(ply, "ExtraItemChoose")
	end
end
net.Receive("BuyExtraItem", function(len, ply)
	local itemID = net.ReadString()
	if not IsValid(ply) or not ply:Alive() then return end
	if ply:Team() == TEAM_SPECTATOR then return end
	if not (ply:IsNemesis() or ply:IsSurvivor()) then
		ExtraItemsManager:BuyItem(ply, ExtraItemsManager:GetItemById(ply:Team(), itemID))
	end
end)
hook.Add("ZPEndRound", "ZPExtraItemsRemove", function()
	while(table.Count(ExtraItemsManager.PostRoundEvents) > 0) do
		table.Remove(ExtraItemsManager.PostRoundEvents)()
	end
end)
Commands:AddCommand("extraitem", "Open extra item menu.", function(ply, args)
	if not (ply:IsNemesis() or ply:IsSurvivor()) then
		ExtraItemsManager:OpenExtraItemMenu(ply)
	end
end)
net.Receive("RequestExtraItemMenu", function(len, ply)
	if not (ply:IsNemesis() or ply:IsSurvivor()) and ply:Alive() then
		ExtraItemsManager:OpenExtraItemMenu(ply)
	end
end)

util.AddNetworkString("BuyExtraItem")
util.AddNetworkString("OpenExtraItemMenu")
util.AddNetworkString("RequestExtraItemMenu")