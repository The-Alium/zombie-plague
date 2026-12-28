local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES
local ZOMBIES_WIN = ZP.ZOMBIES_WIN
local HUMANS_WIN = ZP.HUMANS_WIN
local ROUND_DRAW = ZP.ROUND_DRAW
local HUMANWIN_TIMEOUT = ZP.HUMANWIN_TIMEOUT
local ROUND_WAITING_PLAYERS = ZP.ROUND_WAITING_PLAYERS
local ROUND_STARTING_NEW_ROUND = ZP.ROUND_STARTING_NEW_ROUND
local ROUND_PLAYING = ZP.ROUND_PLAYING
local ROUND_ENDINGGAME = ZP.ROUND_ENDINGGAME
local ROUND_RESTARTING = ZP.ROUND_RESTARTING
local ROUND_CHOOSING_ZOMBIES = ZP.ROUND_CHOOSING_ZOMBIES
local ROUND_ENDINGROUND = ZP.ROUND_ENDINGROUND
local SURVIVOR_COLOR = ZP.SURVIVOR_COLOR
local HUMANS_COLOR = ZP.HUMANS_COLOR
local ZOMBIES_COLOR = ZP.ZOMBIES_COLOR
local WEAPON_PRIMARY = ZP.WEAPON_PRIMARY
local WEAPON_SECONDARY = ZP.WEAPON_SECONDARY
local WEAPON_MELEE = ZP.WEAPON_MELEE
local WARNING_MESSAGE = ZP.WARNING_MESSAGE
local HumanWinSounds = ZP.HumanWinSounds
local ZombieWinSounds = ZP.ZombieWinSounds
local DrawSounds = ZP.DrawSounds
local CountDownSound = ZP.CountDownSound
local UnfreezeSounds = ZP.UnfreezeSounds
local RoundManager = ZP.RoundManager
local PlayerManager = ZP.PlayerManager
local WeaponManager = ZP.WeaponManager
local Utils = ZP.Utils
local ConvarManager = ZP.ConvarManager

ConvarManager:CreateConVar("zp_min_players", 2, 8, "cvar used to define minimun players to start the round.")
ConvarManager:CreateConVar("zp_newround_delay", 10, 8, "cvar used to define new round time delay.")
ConvarManager:CreateConVar("zp_infection_delay", 15, 8, "cvar used to define infection time delay.")
ConvarManager:CreateConVar("zp_freeze_time_delay", 5, 8, "cvar used to define freeze time delay.")
ConvarManager:CreateConVar("zp_max_rounds", 10, 8, "cvar used to define the total of rounds.")
ConvarManager:CreateConVar("zp_round_time", 1, 8, "cvar used to define round time")
ConvarManager:CreateConVar("zp_should_winning_reward", 1, 8, "cvar used to define if ZP will reward the round winners")
ConvarManager:CreateConVar("zp_winning_reward_prize", 5, 8, "cvar used to define the winning reward prize")
ConvarManager:CreateConVar("zp_allow_late_weapon_choice", 1, 8, "Allow players who did not take weapon from menu to take it once during the round (dropping current weapon).")

RoundManager.Rounds = {}
RoundManager.PlayersToPlay = {}
RoundManager.ExtraRounds = 0
RoundManager.PlayersToReward = {}
RoundManager.PlayersToReward[TEAM_HUMANS] = {}
RoundManager.PlayersToReward[TEAM_ZOMBIES] = {}
function RoundManager:SearchRounds()
	RoundManager:AddDefaultRounds() -- Cleanest way to do this

	local Files = Utils:RecursiveFileSearch("zombieplague/gamemode/rounds", ".lua")
	if Files then
		for k = 1, #Files do
			local File = Files[k]
			local RoundToAdd = {}
			RoundToAdd.MinPlayers = cvars.Number("zp_min_players", 2)
			RoundToAdd.Chance = 100
			RoundToAdd.SpecialRound = false
			RoundToAdd.Respawn = false
			RoundToAdd.AllowLateWeaponChoice = nil
			RoundToAdd.ShouldBeEnabled = function()return true end
			RoundToAdd.Order = 100
			ZP.RoundToAdd = RoundToAdd
			include(File)

			if RoundToAdd:ShouldBeEnabled() then
				if not RoundToAdd.StartFunction or not RoundToAdd.Name then
					Utils:Print(WARNING_MESSAGE, "Invalid round format: '" .. File .. "'!")
				else
					RoundManager:AddRoundType(RoundToAdd)
				end
			end
		end
	end
end
function RoundManager:AddExtraRounds(ExtraRounds)
	self.ExtraRounds = self.ExtraRounds + ExtraRounds
end
function RoundManager:AddRoundType(RoundID, RoundType)
	if istable(RoundID) and RoundType == nil then
		RoundType = RoundID
		RoundID = RoundType.Name or ("CustomRound" .. table.Count(RoundManager.Rounds) + 1)
	end
	if not RoundID or not RoundType then return end

	RoundManager.Rounds[RoundID] = RoundType
	if RoundType.StartSound then
		for k = 1, #RoundType.StartSound do
			local SoundPath = RoundType.StartSound[k]
			resource.AddFile("sound/" .. SoundPath)
		end
	end
end
function RoundManager:GetServerStatus(Requester)
	local ServerStatus = {
		Timer = RoundManager:GetTime(),
		RoundState = RoundManager:GetRoundState(),
		Round = RoundManager:GetRound(),
		Players = {}
	}

	local StatusPlayers = RoundManager:GetPlayersToPlay()
	for i = 1, #StatusPlayers do
		local ply = StatusPlayers[i]
		ServerStatus.Players[#ServerStatus.Players + 1] = {ID = PlayerManager:GetPlayerID(ply),
			AmmoPacks = ply:GetAmmoPacks(),
			Battery = ply:GetMaxBatteryCharge(),
			ZombieClass = ply:GetZombieClass().Name,
			HumanClass = ply:GetHumanClass().Name,
			Light = ply:GetLight(),
			Footstep = ply:GetFootstep(),
			AbilityPower = ply:GetAbilityPower(),
			MaxAbilityPower = ply:GetMaxAbilityPower()
		}
	end

	return ServerStatus
end
function RoundManager:SetTimer(Time, TimeFunction)
	local curmap = game.GetMap()
	if not string.StartsWith(curmap, "ze_") and Time > 300 then return end

	timer.Destroy("ZombiePlagueTimer")
	timer.Create("ZombiePlagueTimer", Time, 1, TimeFunction)
	net.Start("SyncTimer")
		net.WriteInt(Time, 16)
	net.Broadcast()
	
end
function RoundManager:GetTime()
	return timer.TimeLeft("ZombiePlagueTimer") or 0
end
function RoundManager:CheckRoundEnd()
	local CurrentRoundPlaying = RoundManager:GetCurrentRoundPlaying()

	if CurrentRoundPlaying and CurrentRoundPlaying.Respawn and CurrentRoundPlaying.RoundEndFunction then
		CurrentRoundPlaying:RoundEndFunction()
	else
		local HumansAlive = RoundManager:CountHumansAlive()
		local ZombiesAlive = RoundManager:CountZombiesAlive()
		if HumansAlive == 0 and ZombiesAlive == 0 then
			RoundManager:EndRound(ROUND_DRAW)
		elseif HumansAlive == 0 then
			RoundManager:EndRound(ZOMBIES_WIN)
		elseif ZombiesAlive == 0 then
			RoundManager:EndRound(HUMANS_WIN)
		end
	end
end
function RoundManager:WaitPlayers()
	timer.Destroy("ZombiePlagueTimer")
	RoundManager:SetRoundState(ROUND_WAITING_PLAYERS)
end
function RoundManager:Prepare()
	if RoundManager:CountPlayersToPlay() >= cvars.Number("zp_min_players",  2) then
		hook.Run("ZPPrePreparingRound")
		game.CleanUpMap()
		RoundManager:SetRoundState(ROUND_STARTING_NEW_ROUND)
		local PreparePlayers = RoundManager:GetPlayersToPlay()
		for i = 1, #PreparePlayers do
			local ply = PreparePlayers[i]
			if ply:Team() ~= TEAM_ZOMBIES and ply:Alive() then ply:SaveInventory() end
			ply:SetNemesis(false)
			ply:SetSurvivor(false)
			ply:SetLight(nil)
			ply:ResetZombieAllowedWeapons()
			ply:SetTeam(TEAM_HUMANS)
			ply.BoughtArmor = false
			ply:Spawn()
		end
	hook.Call("ZPPostPreparingRound")
		return true
	end
	return false
end

function RoundManager:FreezeTime()
	local AlivePlayers = RoundManager:GetAlivePlayers()
	for Key = 1, #AlivePlayers do
		local Ply = AlivePlayers[Key]
		RoundManager:FreezePlayer(Ply)
	end

	local FreezeDelayTime = cvars.Number("zp_freeze_time_delay", 5)

	RoundManager:SetTimer(FreezeDelayTime, function()
		for Key, Ply in player.Iterator() do
			RoundManager:UnfreezePlayer(Ply)
		end

		local InfectionDelayTime = cvars.Number("zp_infection_delay", 15)
		if InfectionDelayTime > 0 then
			local TimerSoundIdentifier = "TimerSound"
			local Count = InfectionDelayTime

			if Count > #CountDownSound then
				Count = #CountDownSound
			end

			local TimeToWait = (InfectionDelayTime - #CountDownSound)
			if TimeToWait < 0 then
				TimeToWait = 0
			end

			ZP.BroadcastSound(UnfreezeSounds[math.random(#UnfreezeSounds)])

			timer.Create("NoSoundInfectionDelayTimer", TimeToWait, 1, function()
				ZP.BroadcastSound(CountDownSound[Count])

				timer.Create(TimerSoundIdentifier, 1, Count, function()
					local RepsLeft = timer.RepsLeft(TimerSoundIdentifier)

					if RepsLeft > 0 then
						ZP.BroadcastSound(CountDownSound[RepsLeft])
					end
				end)
			end)
		end

		RoundManager:SetTimer(cvars.Number("zp_infection_delay",  15), RoundManager.NewRound)
	end)
end
function RoundManager:FreezePlayer(ply)
	ply:Freeze(false)
	ply:SetWalkSpeed(1)
	ply:SetRunSpeed(1)
	ply:SetSlowWalkSpeed(1)
	ply:SetCrouchedWalkSpeed(1)
	ply:SetJumpPower(0)
end
function RoundManager:UnfreezePlayer(ply)
	local ZPClass = ply:IsHuman() and ply:GetHumanClass() or ply:GetZombieClass()
	local wpn = nil
	if IsValid(ply:GetActiveWeapon()) then
		wpn = ply:GetActiveWeapon():GetClass() or nil
	end

	local wpnJumpPower = WeaponManager:GetWeaponJumpPowerBonus(wpn) + ZPClass.JumpPower
	local wpnSpeed = WeaponManager:GetWeaponSpeedBonus(wpn) + ZPClass.Speed

	ply:Freeze(false)
	ply:SetWalkSpeed(wpnSpeed or ZPClass.Speed)
	ply:SetRunSpeed(ZPClass.RunSpeed)
	ply:SetCrouchedWalkSpeed(ZPClass.CrouchSpeed)
	ply:SetSlowWalkSpeed(ZPClass.RunSpeed)
	ply:SetJumpPower(wpnJumpPower or ZPClass.JumpPower)
	RoundManager:SetRoundState(ROUND_CHOOSING_ZOMBIES)
end
function RoundManager:TryNewRound()
	if RoundManager:Prepare() then
		RoundManager:FreezeTime()
	else
		RoundManager:WaitPlayers()
	end

	for i, ply in player.Iterator() do
		hook.Call("ZPResetAbilityEvent" .. ply:SteamID64(), GAMEMODE)
	end
end
function RoundManager:NewRound()
	local TotalChance = 0
	local ValidRounds = {}
	local TotalPlayers = RoundManager:CountPlayersToPlayAlive()
	for k, Round in pairs(RoundManager:GetRounds()) do
		if TotalPlayers >= Round.MinPlayers then
			TotalChance = TotalChance + Round.Chance
			ValidRounds[#ValidRounds + 1] = Round
		end
	end
	if TotalChance > 0 then
		local Floor = 1
		local Dice = math.random(Floor, TotalChance)

		for k = 1, #ValidRounds do
			local Round = ValidRounds[k]
			Floor = Floor + Round.Chance
			if Dice < Floor then
				RoundManager:StartRound(Round)
				break
			end
		end
	else
		RoundManager:TryNewRound()
	end
end
function RoundManager:RestartRound()
	RoundManager:SetTimer(cvars.Number("zp_newround_delay",  10), RoundManager.TryNewRound)
	RoundManager:SetRoundState(ROUND_RESTARTING)

	hook.Call("ZPRestartRound")
end
local isitEndGame = false
function RoundManager:EndRound(Reason)
	net.Start("SendRoundEnd")
		net.WriteInt(Reason, 4)
	net.Broadcast()

	RoundManager:SetRoundState(ROUND_ENDINGROUND)

	if Reason == ZOMBIES_WIN then
		for i, ply in player.Iterator() do
			ZP.SendNotifyMessage(ply, "ZombiesWin", 5, ZOMBIES_COLOR)
		end
		ZP.BroadcastSound(ZombieWinSounds[math.random(#ZombieWinSounds)])
	elseif Reason == HUMANS_WIN then
		for i, ply in player.Iterator() do
			ZP.SendNotifyMessage(ply, "HumansWin", 5, HUMANS_COLOR)
		end
		ZP.BroadcastSound(HumanWinSounds[math.random(#HumanWinSounds)])
	elseif Reason == HUMANWIN_TIMEOUT then
		for i, ply in player.Iterator() do
			ZP.SendNotifyMessage(ply, "HumansWinTimeout", 5, HUMANS_COLOR)
		end
		ZP.BroadcastSound(DrawSounds[math.random(#DrawSounds)])
	else
		for i, ply in player.Iterator() do
			ZP.SendNotifyMessage(ply, "RoundDraw", 5, Color(255, 238, 0, 150))
		end
		ZP.BroadcastSound(DrawSounds[math.random(#DrawSounds)])
	end

	if RoundManager:GetRound() < (cvars.Number("zp_max_rounds", 10) + self.ExtraRounds) then
		RoundManager:SetRoundState(ROUND_ENDINGGAME)
		RoundManager:SetTimer(cvars.Number("zp_newround_delay",  10), RoundManager.TryNewRound)
	else
		if isitEndGame then return end

		isitEndGame = true
		
		for _, ply in player.Iterator() do
			ply:Freeze(true)
		end

		local camera = ents.FindByClass("point_camera")[1]
		local hasCam = IsValid(camera)
		net.Start("EndGameScoreboard")
			net.WriteBool(hasCam)
			if hasCam then
				net.WriteVector(camera:GetPos())
				net.WriteAngle(camera:GetAngles())
			end
		net.Broadcast()

		timer.Simple(cvars.Number("zp_newround_delay",  10), function()
			if MapVote then
				local maps = {"zm_", "ze_", "zp_"}
				MapVote.Start(30, false, 12, maps)
			else
				game.LoadNextMap()
			end
		end)
	end
	hook.Call("ZPEndRound", GAMEMODE, Reason)
end
function RoundManager:RoundsLeft()
	return (cvars.Number("zp_max_rounds", 10) + self.ExtraRounds) - RoundManager:GetRound()
end
function RoundManager:StartRound(RoundToStart, ply)
	hook.Call("ZPPreNewRound", GAMEMODE, RoundToStart)
	self:SetTimer(cvars.Number("zp_round_time", 1), function()
		self:EndRound(ROUND_DRAW)
	end)

	RoundToStart.StartFunction(ply)
	self:SetSpecialRound(RoundToStart.SpecialRound)
	self:SetRespawn(RoundToStart.Respawn)
	local allowLate = RoundToStart.AllowLateWeaponChoice
	if allowLate == nil then allowLate = cvars.Bool("zp_allow_late_weapon_choice", true) end
	self:SetAllowLateWeaponChoice(allowLate)
	if RoundToStart.StartSound then
		ZP.BroadcastSound(RoundToStart.StartSound[math.random(#RoundToStart.StartSound)])

--[[ 		net.Start("SendRoundsLeft")
			net.WriteInt(self:RoundsLeft(), 8)
		net.Broadcast() ]]

	end
	--print(RoundToStart.Name)

	self:SetRound(self:GetRound() + 1)
	self:SetRoundState(ROUND_PLAYING)
	self.RoundPlaying = RoundToStart
	self:SetRoundType(RoundToStart.Name or "")

	hook.Call("ZPNewRound", GAMEMODE, RoundToStart, self:GetRound())
end
function RoundManager:GetCurrentRoundPlaying()
	return self.RoundPlaying
end

function RoundManager:GetGoodRounds()
	local GoodRounds = {}
	local TotalPlayers = RoundManager:CountPlayersToPlayAlive()
	for k, Round in pairs(RoundManager:GetRounds()) do
		if TotalPlayers >= Round.MinPlayers then
			GoodRounds[k] = Round
		end
	end

	return GoodRounds
end
function RoundManager:IsRealisticMod()
	return cvars.Bool("zp_realistic_mode", false)
end
function RoundManager:GetRounds()
	return RoundManager.Rounds
end
function RoundManager:ShouldRoundEnd()
	return RoundManager:CountHumansAlive() == 0 or RoundManager:CountZombiesAlive() == 0
end
function RoundManager:OpenRoundsMenu(ply)
	local Pretty = {}
	local GoodRounds = RoundManager:GetGoodRounds()

	for RoundID, Round in pairs(GoodRounds) do
		Pretty[RoundID] = {
			Description = Round.Name,
			PhraseKeys = {Round.Name},
			Order = Round.Order
		}
	end

	net.Start("OpenBackMenu")
		net.WriteString("SendRounds")
		net.WriteTable(Pretty)
		net.WriteBool(false)
	net.Send(ply)
end
function RoundManager:AddPlayerToPlay(ply)
	RoundManager.PlayersToPlay[#RoundManager.PlayersToPlay + 1] = ply
	if RoundManager:GetRoundState() == ROUND_PLAYING then
		ply:SetTeam(TEAM_ZOMBIES)
	else
		ply:SetTeam(TEAM_HUMANS)
	end

	if RoundManager:GetRoundState() == ROUND_WAITING_PLAYERS and RoundManager:CountPlayersToPlay() >= cvars.Number("zp_min_players", 2) then
		RoundManager:RestartRound()
	end
end
function RoundManager:RemovePlayerToPlay(ply)
	local wasZombie = ply:IsZombie()
	local wasHuman = ply:IsHuman()

	ply:SetTeam(TEAM_SPECTATOR)
	table.RemoveByValue(RoundManager.PlayersToPlay, ply)

	if wasZombie and RoundManager:CountZombiesAlive() == 0 and RoundManager:CountHumansAlive() > 1 then
		local AliveHumans = RoundManager:GetAliveHumans()
		local NewZombie = AliveHumans[math.random(#AliveHumans)]
		if IsValid(NewZombie) then
			NewZombie:Infect()

			for i, other in player.Iterator() do
				ZP.SendPopupMessage(other, "LastZombieLeft", NewZombie:Name())
			end
		end
	elseif wasHuman and RoundManager:CountHumansAlive() == 0 and RoundManager:CountZombiesAlive() > 1 then
		local AliveZombies = RoundManager:GetAliveZombies()
		local NewHuman = AliveZombies[math.random(#AliveZombies)]
		if IsValid(NewHuman) then
			NewHuman:Cure()

			for i, other in player.Iterator() do
				ZP.SendPopupMessage(other, "LastHumanLeft", NewHuman:Name())
			end
		end
	end
	if RoundManager:GetRoundState() == ROUND_PLAYING then
		RoundManager:CheckRoundEnd()
	end

	hook.Call("ZPResetAbilityEvent" .. ply:SteamID64(), GAMEMODE)
end
function RoundManager:CountPlayersToPlay()
	local PlayersToPlay = 0
	for i = 1, #self.PlayersToPlay do
		local ply = self.PlayersToPlay[i]
		if IsValid(ply) then
			PlayersToPlay = PlayersToPlay + 1
		end
	end

	return PlayersToPlay
end
function RoundManager:CountPlayersToPlayAlive()
	local Alive = 0
	for i = 1, #self.PlayersToPlay do
		local ply = self.PlayersToPlay[i]
		if IsValid(ply) and ply:Alive() then
			Alive = Alive + 1
		end
	end

	return Alive
end
function RoundManager:GetPlayersToPlay(Alive)
	local PlayersToPlay = {}

	local write = 0
	for i = 1, #self.PlayersToPlay do
		local ply = self.PlayersToPlay[i]
		if IsValid(ply) then
			write = write + 1
			self.PlayersToPlay[write] = ply
			if not Alive or ply:Alive() then
				PlayersToPlay[#PlayersToPlay + 1] = ply
			end
		end
	end
	for i = write + 1, #self.PlayersToPlay do
		self.PlayersToPlay[i] = nil
	end

	return PlayersToPlay
end
function RoundManager:AddPlayerToBeRewarded(ply)
	self.PlayersToReward[ply:Team()][#self.PlayersToReward[ply:Team()] + 1] = ply:SteamID64()
end
function RoundManager:ReturnValidPlayerToBeRewardedOrNil(SteamID64, Team)
	local ply = player.GetBySteamID64(SteamID64)

	return (ply and ply:Team() == Team) and ply or nil
end
function RoundManager:AddDefaultRounds()
	local ROUND = {}
	ROUND.Name = "RoundSimpleName"
	ROUND.MinPlayers = cvars.Number("zp_min_players", 2)
	ROUND.Chance = 100
	ROUND.SpecialRound = false
	ROUND.Respawn = false
	ROUND.AllowLateWeaponChoice = true
	ROUND.Order = 1
	ROUND.StartFunction = function(ply)
		local AllPlayers = RoundManager:GetPlayersToPlay(true)
		local AvailablePlayers = {}
		for i = 1, #AllPlayers do
			local v = AllPlayers[i]
			AvailablePlayers[#AvailablePlayers + 1] = v
		end

		local numToInfect = math.max(1, math.ceil(#AllPlayers * 0.10))
		local Zombies = {}

		if ply then
			Zombies[#Zombies + 1] = ply
			table.RemoveByValue(AvailablePlayers, ply)
			numToInfect = numToInfect - 1
		end

		for i = 1, numToInfect do
			if #AvailablePlayers > 0 then
				local z = table.Random(AvailablePlayers)
				Zombies[#Zombies + 1] = z
				table.RemoveByValue(AvailablePlayers, z)
			end
		end

		local firstZombieName = Zombies[1] and Zombies[1]:Name() or "Zombie"

		for i = 1, #AllPlayers do
			local p = AllPlayers[i]
			self:AddPlayerToBeRewarded(p)
			p.FirstZombie = false
			timer.Simple(0,function()
				local clr = (p:Team() == TEAM_ZOMBIES) and (ZOMBIES_COLOR or Color(255, 0, 0)) or (HUMANS_COLOR or Color(0, 200, 255))
				ZP.SendNotifyMessage(p, "RoundSimple", 5, clr)
			end)
			--SendPopupMessage(p, "NoticeFirstZombie", firstZombieName) nah, we dont need this
			for i = 1, #Zombies do
				local z = Zombies[i]
				ZP.SendInfectionEvent(p, z, nil, true)
			end
		end

		for i = 1, #Zombies do
			local z = Zombies[i]
			z.FirstZombie = true
			z:Infect()
			local curtimer = RoundManager:GetTime()
			RoundManager:SetTimer(curtimer + 60, function() self:EndRound(HUMANWIN_TIMEOUT) end) -- timer firsts infections
		end

	end
	ROUND.RespawnFunction = function(ply)
		return RoundManager:CountHumansAlive() > 1
	end

	RoundManager:AddRoundType("SimpleRound", ROUND)

--[[ 	ROUND = {} -- useless, because regular infection is multiinfection under certant conditions
	ROUND.Name = "RoundMultiInfectionName"
	ROUND.Chance = 15
	ROUND.MinPlayers = 4
	ROUND.Order = 2
	ROUND.Respawn = false
	ROUND.StartFunction = function()
		local ValidPlayers = RoundManager:GetPlayersToPlay(true)
		local numToInfect = math.max(1, math.Round(#ValidPlayers * 0.4))

		for i = 1, numToInfect do
			if #ValidPlayers > 0 then
				table.remove(ValidPlayers, math.random(1, #ValidPlayers)):Infect()
				local curtimer = RoundManager:GetTime()
				RoundManager:SetTimer(curtimer + 60, function() self:EndRound(ROUND_DRAW) end) -- timer firsts infections, applying same logic
			end
		end

		for i = 1, #ValidPlayers do
			local ply = ValidPlayers[i]
			self:AddPlayerToBeRewarded(ply)
			SendNotifyMessage(ply, "NoticeMultiInfection", 5, Color(0, 255, 0))
		end
	end
	ROUND.RespawnFunction = function(ply)
		return RoundManager:CountHumansAlive() > 1
	end

	RoundManager:AddRoundType("MultiInfectionRound", ROUND) ]]

	ROUND = {}
	ROUND.Name = "RoundNemesisName"
	ROUND.Chance = 1
	ROUND.MinPlayers = 5
	ROUND.SpecialRound = true
	ROUND.Respawn = false
	ROUND.StartSound = {"zombieplague/nemesis1.mp3", "zombieplague/nemesis2.mp3"}
	ROUND.Order = 3
	ROUND.StartFunction = function()
		local PlayersToPlay = RoundManager:GetPlayersToPlay(true)
		local Nemesis = PlayersToPlay[math.random(#PlayersToPlay)]

		Nemesis:MakeNemesis()
		local curtimer = RoundManager:GetTime()
		RoundManager:SetTimer(curtimer + 20 * #PlayersToPlay, function() self:EndRound(HUMANWIN_TIMEOUT) end) -- i think for NEMESIS 20 * everyhuman its enough

		for i = 1, #PlayersToPlay do
			local ply = PlayersToPlay[i]
			self:AddPlayerToBeRewarded(ply)
			--SendPopupMessage(ply, "NoticeNemesis", Nemesis:Name())
			local clr = (ply:Team() == TEAM_ZOMBIES) and (ZOMBIES_COLOR or Color(255, 0, 0)) or (HUMANS_COLOR or Color(0, 200, 255))
			ZP.SendNotifyMessage(ply, "NoticeNemesis", 5, clr, Nemesis:Name())

			if ROUND.Respawn and ply:IsHuman() then
				ply.Lifes = 5
			end
		end
	end
	if ROUND.Respawn then
		ROUND.OnDeathFunction = function(ply)
			ply.Lifes = (ply.Lifes or 0) - 1
		end
		ROUND.RespawnFunction = function(ply)
			return ply.Lifes > 0
		end
	end
	RoundManager:AddRoundType("NemesisRound", ROUND)

	ROUND = {}
	ROUND.Name = "RoundSurvivorName"
	ROUND.Chance = 1
	ROUND.MinPlayers = 3
	ROUND.SpecialRound = true
	ROUND.StartSound = {"zombieplague/survivor1.mp3", "zombieplague/survivor2.mp3"}
	ROUND.Order = 4
	ROUND.StartFunction = function()
		local Players = RoundManager:GetPlayersToPlay(true)
		local Survivor = table.Random(Players)
		table.RemoveByValue(Players, Survivor)
		for i = 1, #Players do
			local ply = Players[i]
			if ROUND.Respawn then
				ply.Lifes = 5
			end
			ply:Infect()
			self:AddPlayerToBeRewarded(ply)
			ZP.SendNotifyMessage(ply, "NoticeSurvivor", 5, SURVIVOR_COLOR, Survivor:Name())
		end
		Survivor:MakeSurvivor()
		local curtimer = RoundManager:GetTime()
		RoundManager:SetTimer(curtimer + 20 * #Players, function() self:EndRound(HUMANWIN_TIMEOUT) end) -- i think for NEMESIS 20 * everyhuman its enough

		self:AddPlayerToBeRewarded(Survivor)
	end
	if ROUND.Respawn then
		ROUND.OnDeathFunction = function(ply)
			ply.Lifes = (ply.Lifes or 0) - 1
		end
		ROUND.RespawnFunction = function(ply)
			return ply.Lifes > 0
		end
	end
	RoundManager:AddRoundType("SurvivalRound", ROUND)

	ROUND = {}
	ROUND.Name = "RoundSwarmName"
	ROUND.Chance = 1
	ROUND.MinPlayers = 4
	ROUND.SpecialRound = true
	ROUND.StartSound = {"ambient/creatures/town_moan1.wav"}
	ROUND.Order = 5
	ROUND.StartFunction = function()
		local Players = RoundManager:GetPlayersToPlay(true)
		local i = 1
		while(table.Count(Players) > 0) do
			local v = table.Random(Players)
			table.RemoveByValue(Players, v)
			if i % 2 == 0 then
				v:Infect()
				local curtimer = RoundManager:GetTime()
				RoundManager:SetTimer(curtimer + 60, function() self:EndRound(HUMANWIN_TIMEOUT) end) -- timer firsts infections
			end
			i = i + 1

			self:AddPlayerToBeRewarded(v)
			local clr = (v:Team() == TEAM_ZOMBIES) and (ZOMBIES_COLOR or Color(255, 0, 0)) or (HUMANS_COLOR or Color(0, 200, 255))
			ZP.SendNotifyMessage(v, "NoticeSwarm", 5, clr)
		end
	end
	RoundManager:AddRoundType("SwarmRound", ROUND)

	ROUND = {}
	ROUND.Name = "RoundPlagueName"
	ROUND.Chance = 1
	ROUND.MinPlayers = 4
	ROUND.SpecialRound = true
	ROUND.StartSound = {"ambient/creatures/town_child_scream1.wav"}
	ROUND.Order = 6
	ROUND.StartFunction = function()
		local Players = RoundManager:GetPlayersToPlay(true)
		local i = 1
		while(table.Count(Players) > 0) do
			local v = table.Random(Players)
			table.RemoveByValue(Players, v)
			if i % 2 == 0 then
				v:Infect()
				local curtimer = RoundManager:GetTime()
				RoundManager:SetTimer(curtimer + 60, function() self:EndRound(HUMANWIN_TIMEOUT) end) -- timer firsts infections
			end
			i = i + 1

			self:AddPlayerToBeRewarded(v)
			local clr = (v:Team() == TEAM_ZOMBIES) and (ZOMBIES_COLOR or Color(255, 0, 0)) or (HUMANS_COLOR or Color(0, 200, 255))
			ZP.SendNotifyMessage(v, "NoticePlague", 5, clr)
		end
		local AliveZombies = RoundManager:GetAliveZombies()
		local AliveHumans = RoundManager:GetAliveHumans()
		AliveZombies[math.random(#AliveZombies)]:MakeNemesis()
		AliveHumans[math.random(#AliveHumans)]:MakeSurvivor()
	end
	RoundManager:AddRoundType("PlagueRound", ROUND)
end
hook.Add("PostPlayerDeath", "RoundEndCheck", function(ply)
	if RoundManager:GetRoundState() == ROUND_PLAYING then
		local OnDeathFunction = RoundManager:GetCurrentRoundPlaying().OnDeathFunction
		if OnDeathFunction then
			OnDeathFunction(ply)
		end
		timer.Create("ZPEndRound" .. CurTime(), 0.1, 1, RoundManager.CheckRoundEnd)
	end
end)
net.Receive("SendRounds", function(len, ply)
	if (ply:IsAdmin() or ply:IsSuperAdmin()) and RoundManager:GetRoundState() == ROUND_STARTING_NEW_ROUND then
		local Round = RoundManager:GetGoodRounds()[net.ReadString()]
		if Round then
			RoundManager:StartRound(Round)
			for k, Play in player.Iterator() do
				ZP.SendPopupMessage(Play, "NoticeForceRound", ply:Name(), ZP.ZPPhraseArg(Round.Name))
			end
		else
			ZP.SendPopupMessage(ply, "NoticeNotAllowed")
		end
	else
		ZP.SendPopupMessage(ply, "NoticeNotAllowed")
	end
end)
net.Receive("RequestRoundsMenu", function(len, ply)
	if ply:IsAdmin() or ply:IsSuperAdmin() then
		RoundManager:OpenRoundsMenu(ply)
	else
		ZP.SendPopupMessage(ply, "NoticeNotAllowed")
	end
end)

hook.Add("PlayerSpawn", "RestoreInventory", function(ply)

	if not ply.SavedInventory then return end

	local inv = ply.SavedInventory
	local ammo = ply.SavedAmmo
	local activeWep = ply.SavedActiveWeapon
	local armor = ply.SavedArmor

	ply.SavedInventory = nil
	ply.SavedAmmo = nil
	ply.SavedActiveWeapon = nil
	ply.SavedArmor = 0

	timer.Simple(0, function()
		if not IsValid(ply) then return end

		ply:StripWeapons()
		ply:StripAmmo()

		for i = 1, #inv do
			local item = inv[i]
			local bNoAmmo = (item.class == "weapon_rpg")
			local wep = ply:Give(item.class, bNoAmmo)
			if IsValid(wep) then
				wep:SetClip1(item.clip1)
				wep:SetClip2(item.clip2)
			end
		end

		timer.Simple(0, function()
			if not IsValid(ply) then return end

			local hasPrimary, hasSecondary, hasMelee = false, false, false

			for i = 1, #inv do
				local item = inv[i]
				local wepType = WeaponManager:GetTypeOfWeapon(item.class)
				if wepType == WEAPON_PRIMARY   then hasPrimary   = true
				elseif wepType == WEAPON_SECONDARY then hasSecondary = true
				elseif wepType == WEAPON_MELEE     then hasMelee     = true
				end
			end

			if ply:GetPrimaryWeapon() and not hasPrimary then
				ply:GiveWeapon(ply:GetPrimaryWeapon())
				hasPrimary = true
			end
			if ply:GetSecondaryWeapon() and not hasSecondary then
				ply:GiveWeapon(ply:GetSecondaryWeapon())
				hasSecondary = true
			end
			if ply:GetMeleeWeapon() and not hasMelee then
				ply:GiveWeapon(ply:GetMeleeWeapon())
				hasMelee = true
			end

			ply:SetPrimaryWeaponGiven(hasPrimary)
			ply:SetSecondaryWeaponGiven(hasSecondary)
			ply:SetMeleeWeaponGiven(hasMelee)

			local frag = ply:GetWeapon("weapon_frag")
			if not IsValid(frag) then
				ply:Give("weapon_frag")
				if ply:GetAmmoPacks() >= 75 then
					ply:GiveAmmo(2, "Grenade", true)
				elseif ply:GetAmmoPacks() >= 50 then
					ply:GiveAmmo(1, "Grenade", true)
				end
			else
				local currentGrenades = ply:GetAmmoCount("Grenade")
				local targetGrenades = 1
				if ply:GetAmmoPacks() >= 75 then
					targetGrenades = 3
				elseif ply:GetAmmoPacks() >= 50 then
					targetGrenades = 2
				end
				if currentGrenades < targetGrenades then
					ply:GiveAmmo(targetGrenades - currentGrenades, "Grenade", true)
				end
			end

			-- Weapon choice now lives on the TAB scoreboard.

			timer.Simple(0.1, function()
				if not IsValid(ply) then return end

				for ammoType, amount in pairs(ammo) do
					ply:SetAmmo(amount, ammoType)
				end

				if activeWep then
					ply:SelectWeapon(activeWep)
				end

			end)
		end)

		ply:SetArmor(armor)

	end)

end)

hook.Add("ZPPrePreparingRound", "ZPPrePreparingRoundWinnerClean", function()
	for _, p in player.Iterator() do
		p:SetChosenPrimaryInRound(false)
		p:SetChosenSecondaryInRound(false)
		p:SetChosenMeleeInRound(false)
	end
	RoundManager.PlayersToReward = {}
	RoundManager.PlayersToReward[TEAM_HUMANS] = {}
	RoundManager.PlayersToReward[TEAM_ZOMBIES] = {}
end)
hook.Add("ZPEndRound", "ZPEndRoundWinnerReward", function(Reason)
	if cvars.Bool("zp_should_winning_reward", true) then
		if Reason == ZOMBIES_WIN then
			for k = 1, #RoundManager.PlayersToReward[TEAM_ZOMBIES] do
				local SteamID64 = RoundManager.PlayersToReward[TEAM_ZOMBIES][k]
				local ply = RoundManager:ReturnValidPlayerToBeRewardedOrNil(SteamID64, TEAM_ZOMBIES)
				if ply then
					ply:GiveAmmoPacks(cvars.Number("zp_winning_reward_prize", 5))
				end
			end
		elseif Reason == HUMANS_WIN then
			for k = 1, #RoundManager.PlayersToReward[TEAM_HUMANS] do
				local SteamID64 = RoundManager.PlayersToReward[TEAM_HUMANS][k]
				local ply = RoundManager:ReturnValidPlayerToBeRewardedOrNil(SteamID64, TEAM_HUMANS)
				if ply then
					ply:GiveAmmoPacks(cvars.Number("zp_winning_reward_prize", 5))
				end
			end
		end
	end
end)

util.AddNetworkString("SyncTimer")
util.AddNetworkString("SendRounds")
util.AddNetworkString("SendRoundEnd")
util.AddNetworkString("RequestRoundsMenu")
util.AddNetworkString("EndGameScoreboard")
