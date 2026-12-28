local ZP = ZombiePlague
local ExtraItem = ZP.ExtraItem
local ROUND_STARTING_NEW_ROUND = ZP.ROUND_STARTING_NEW_ROUND
local ROUND_PLAYING = ZP.ROUND_PLAYING
local RoundManager = ZP.RoundManager
local InfectionManager = ZP.InfectionManager

ExtraItem.ID = "ZPTVirus"
ExtraItem.Name = "ExtraItemTVirusName"
ExtraItem.Price = 15
ExtraItem.Order = 10
function ExtraItem:OnBuy(ply)
	if RoundManager:GetRoundState() == ROUND_PLAYING then
		InfectionManager:Infect(ply, ply)
	elseif RoundManager:GetRoundState() == ROUND_STARTING_NEW_ROUND then
		RoundManager:StartRound(RoundManager:GetRounds().SimpleRound, ply) -- Simple Infection Round
	end
end
function ExtraItem:CanBuy(ply)
	return (RoundManager:GetRoundState() == ROUND_PLAYING or RoundManager:GetRoundState() == ROUND_STARTING_NEW_ROUND) and not RoundManager:IsSpecialRound() and not RoundManager:LastHuman() and ply:Alive()
end