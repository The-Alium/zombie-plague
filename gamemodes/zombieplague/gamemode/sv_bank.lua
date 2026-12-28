local ZP = ZombiePlague
local Bank = ZP.Bank

do
	local init = {BankStorageType = "text", AmmoPacksStorage = {}, Time = 5, ShouldSaveAmmoPacks = true}
	local _zp_dst = ZombiePlague.Bank
	for _zp_k, _zp_v in pairs(init) do
		_zp_dst[_zp_k] = _zp_v
	end
end

function Bank:SetPlayerAmmoPacks(ply, Amount)
	Bank.AmmoPacksStorage[ply:SteamID64()] = Amount
end
function Bank:Save()
	for SteamID64, Amount in pairs(Bank.AmmoPacksStorage) do
		local Success, Error = pcall(Bank.BankStorageSource.Save, SteamID64, Amount)
		if Success then
			Bank.AmmoPacksStorage[SteamID64] = nil
		elseif Error then
			print("Error on ammo pack saving:")
			print(Error)
		end
	end
end

function Bank:GiveTakeAmmoPacks(Requester, Target, GiveTake, Amount)
	if Requester:IsSuperAdmin() then
		if Target then
			if Amount and Amount > 0 then
				if GiveTake then
					Target:GiveAmmoPacks(Amount)
					ZP.SendPopupMessage(Target, "AmmoPackGiveName", Requester:Name(), Amount)
				else
					Target:TakeAmmoPacks(Amount)
					ZP.SendPopupMessage(Target, "AmmoPackTakeName", Requester:Name(), Amount)
				end
			else
				ZP.SendPopupMessage(Requester, "AmmoPackGiveInvalidAmount")
			end
		else
			ZP.SendPopupMessage(Requester, "AmmoPackGivePlyNotFound")
		end
	else
		ZP.SendPopupMessage(Requester, "CommandNotAccess")
	end
end

if Bank.ShouldSaveAmmoPacks then
	include("zombieplague/gamemode/bankstorage/" .. Bank.BankStorageType .. ".lua")
	Bank.BankStorageSource:Init()

	hook.Add("PlayerAuthed", "ZPBankWithdraw", function(ply)
		ply:SetAmmoPacks(Bank.BankStorageSource:GetPlayerAmmopacks(ply), true)
	end)
	hook.Add("ShutDown", "ZPBankDepositAll", Bank.Save)
	
	timer.Create("ZPBankSaver", Bank.Time, 0, Bank.Save)
end