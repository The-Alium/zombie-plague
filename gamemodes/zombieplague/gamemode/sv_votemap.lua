local ZP = ZombiePlague
local ROUND_VOTEMAP = ZP.ROUND_VOTEMAP
local ROUND_CHANGING_MAP = ZP.ROUND_CHANGING_MAP
local RoundManager = ZP.RoundManager
local Commands = ZP.Commands
local ConvarManager = ZP.ConvarManager
local ZPVoteMap = ZP.ZPVoteMap

ConvarManager:CreateConVar("zp_can_repeat_map", 1, 8, "cvar used to set if it's possible to prolong the current map (0 = false, 1 = true)")
ConvarManager:CreateConVar("zp_rounds_to_extend", 10, 8, "cvar used to set how many rounds will be increased to the current map")
ConvarManager:CreateConVar("zp_notify_rounds_left", 1, 8, "cvar used to set if players should be notified about how many rounds are left")
do
	local init = {MapsToVote = {}, Voting = false}
	local _zp_dst = ZombiePlague.ZPVoteMap
	for _zp_k, _zp_v in pairs(init) do
		_zp_dst[_zp_k] = _zp_v
	end
end

function ZPVoteMap:StartVotemap(Prefixes)
	local MapsToVote = {}
	local Maps = file.Find("maps/*.bsp", "GAME")
	local CurrentMap = game.GetMap()
	local i = 0

	table.RemoveByValue(Maps, CurrentMap .. ".bsp")
	if cvars.Bool("zp_can_repeat_map", true) then
		MapsToVote[CurrentMap] = 0
		i = 1
	end

	while(#Maps > 0 and i < cvars.Number("zp_maps_to_vote", 7)) do
		local Map = string.Replace(table.remove(Maps, math.random(1, #Maps)), ".bsp", "")
		for k = 1, #Prefixes do
			local Prefix = Prefixes[k]
			if string.StartWith(Map, Prefix) then
				MapsToVote[Map] = 0
				i = i + 1
				break
			end
		end
	end
	local AuxVotemap = {}
	for MapName, Votes in pairs(MapsToVote) do
		AuxVotemap[MapName] = {}
		if MapName == CurrentMap then
			AuxVotemap[MapName].Description = "NoticeVotemapProlong"
			AuxVotemap[MapName].PhraseKeys = {"NoticeVotemapProlong"}
			AuxVotemap[MapName].PhraseValues = {
				RoundsToExtend = cvars.String("zp_rounds_to_extend", "5")
			}
			AuxVotemap[MapName].Order = 0
		else
			AuxVotemap[MapName].Description = MapName
			AuxVotemap[MapName].Order = 100
		end
	end
	net.Start("OpenBackMenu")
		net.WriteString("SendVotemap")
		net.WriteTable(AuxVotemap)
		net.WriteBool(false)
	net.Broadcast()

	ZPVoteMap.MapsToVote = MapsToVote
	ZPVoteMap.Voting = true
	RoundManager:SetRoundState(ROUND_VOTEMAP)
	RoundManager:SetTimer(10, ZPVoteMap.EndVotemap)
end
function ZPVoteMap:EndVotemap()
	ZPVoteMap.Voting = false

	local MapsToVote = {}
	for Map, Votes in pairs(ZPVoteMap.MapsToVote) do
		MapsToVote[#MapsToVote + 1] = {Map = Map, Votes = Votes}
	end
	table.sort(MapsToVote, function(a, b) return a.Votes > b.Votes end)
	if not MapsToVote[1] then
		RoundManager:TryNewRound()
		return
	end
	local WinningMap = MapsToVote[1].Map
	local Phrase = "NoticeVotemapEnded"
	local Replace = "" .. WinningMap -- Copy the winning map
	local EndVoteFunction = function()
		RunConsoleCommand("changelevel", WinningMap)
	end

	if WinningMap == game.GetMap() then
		Phrase = "NoticeVotemapProlong"
		Replace = cvars.String("zp_rounds_to_extend", "5")
		EndVoteFunction = RoundManager.TryNewRound

		RoundManager:AddExtraRounds(cvars.Number("zp_rounds_to_extend", 5))
	else
		RoundManager:SetRoundState(ROUND_CHANGING_MAP)
	end

	RoundManager:SetTimer(5, EndVoteFunction)

	for i, ply in player.Iterator() do
		ZP.SendColorMessage(ply, Phrase, Color(0, 255, 0), Replace)
	end
end
Commands:AddCommand("rounds_left", "Check how many rounds are left.", function(ply)
	local RoundsLeft = RoundManager:RoundsLeft()
	if RoundsLeft > 0 then
		ZP.SendColorMessage(ply, "RoundsLeft", Color(0, 255, 0), RoundsLeft)
	else
		ZP.SendColorMessage(ply, "FinalRound", Color(255, 0, 0))
	end
end)
hook.Add("ZPNewRound", "zp_round_start_notify_rounds_left", function()
	if cvars.Bool("zp_notify_rounds_left", true) then
		local RoundsLeft = RoundManager:RoundsLeft()

		net.Start("SendRoundsLeft")
			net.WriteInt(RoundsLeft, 8)
		net.Broadcast()
	end
end)
net.Receive("SendVotemap", function(len, ply)
	if ZPVoteMap.Voting then
		local Vote = net.ReadString()
		if ZPVoteMap.MapsToVote[Vote] ~= nil then
			ZPVoteMap.MapsToVote[Vote] = ZPVoteMap.MapsToVote[Vote] + 1
		end
	end
end)

util.AddNetworkString("SendRoundsLeft")
util.AddNetworkString("SendVotemap")