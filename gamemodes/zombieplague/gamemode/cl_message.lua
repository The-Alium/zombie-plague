local ZP = ZombiePlague
local TEAM_HUMANS = ZP.TEAM_HUMANS
local TEAM_ZOMBIES = ZP.TEAM_ZOMBIES
local Dictionary = ZP.Dictionary
local RNDX = ZP.RNDX

local function ResolvePhraseArgs(Args)
	for i = 1, #Args do
		local Arg = Args[i]
		if istable(Arg) and Arg.__phrase then
			Args[i] = Dictionary:GetPhrase(Arg.__phrase)
		end
	end
	return Args
end

net.Receive("SendMessage", function()
	local MessageColor = net.ReadColor()
	local PhraseID = net.ReadString()
	local PhraseArgs = ResolvePhraseArgs(net.ReadTable())
	chat.AddText(MessageColor, "[ZP] ", Color(255, 255, 255), Dictionary:GetPhrase(PhraseID, unpack(PhraseArgs)))
end)
net.Receive("SendConsoleMessage", function()
	print(net.ReadString())
end)
net.Receive("SendPopupMessage", function()
	local PhraseID = net.ReadString()
	local PhraseArgs = ResolvePhraseArgs(net.ReadTable())
	print(PhraseArgs, PhraseID)
	--notification.AddLegacy(Dictionary:GetPhrase(PhraseID, unpack(PhraseArgs)), NOTIFY_GENERIC, 5)
end)
net.Receive("SendSound", function()
	surface.PlaySound(net.ReadString())
end)
net.Receive("SendNotifyMessage", function()

	local time = net.ReadInt(8)
	local hudcolor = net.ReadColor()
	local PhraseID = net.ReadString()
	local PhraseArgs = ResolvePhraseArgs(net.ReadTable())
	local ZPNotice = vgui.Create("DNotify")


	ZPNotice:SetLife(time)
	ZPNotice:SetSize(800, 40)
	ZPNotice:SetPos(ScrW() / 2 - 400, 30)

	local bg = vgui.Create("DPanel", ZPNotice)
	bg:Dock(FILL)
	bg.Paint = function(_, w, h)
		if RNDX then
			RNDX.Draw(8, 0, 0, w, h, Color(10, 12, 10, 214))
			RNDX.DrawOutlined(8, 0, 0, w, h, Color(230, 226, 214, 32), 1)
		end
	end

	local lbl = vgui.Create("DLabel", ZPNotice)
	lbl:Dock(FILL)
	lbl:SetFont("GModNotify")
	lbl:SetContentAlignment(5)

	--local hudcolor = (LocalPlayer():Team() == TEAM_ZOMBIES) and (ZOMBIES_COLOR or Color(255, 0, 0)) or (HUMANS_COLOR or Color(0, 200, 255))

	lbl:SetColor(hudcolor)
	lbl:SetText(Dictionary:GetPhrase(PhraseID, unpack(PhraseArgs)))

	ZPNotice:AddItem(lbl)
	ZPNotice:AddItem(bg)
end)

net.Receive("SendInfectionEvent", function()
	local Infected = net.ReadEntity()
	local Attacker = net.ReadEntity()
	local isFirstZombie = net.ReadBool()

	if not IsValid(Infected) then return end


	local TrFirstInfected = Dictionary:GetPhrase("FirstInfected")
	local AttackerPrint = Dictionary:GetPhrase("T-Virus")
	local AttackerTeam = TEAM_ZOMBIES
	if IsValid(Attacker) then 
		AttackerPrint = Attacker:GetName() 
		AttackerTeam = Attacker:Team()
	end
	local InfectedPrint = Infected:GetName()

	if AttackerPrint == InfectedPrint then 
		AttackerPrint = Dictionary:GetPhrase("T-Virus")
		AttackerTeam = TEAM_ZOMBIES
	end
	if isFirstZombie then
		hook.Run( "AddDeathNotice", TrFirstInfected, nil, "infection", InfectedPrint, Infected:Team() )
	else
		hook.Run( "AddDeathNotice", AttackerPrint, AttackerTeam, "infection", InfectedPrint, Infected:Team() )
	end
end)

net.Receive("SendCureEvent", function()
	local Cured = net.ReadEntity()
	local Attacker = net.ReadEntity()

	if not IsValid(Cured) then return end

	local AttackerPrint = Dictionary:GetPhrase("Antidote")
	local AttackerTeam = TEAM_HUMANS
	if IsValid(Attacker) then
		AttackerPrint = Attacker:GetName()
		AttackerTeam = Attacker:Team()
	end
	local CuredPrint = Cured:GetName()

	if AttackerPrint == CuredPrint then 
		AttackerPrint = Dictionary:GetPhrase("Antidote") 
		AttackerTeam = TEAM_HUMANS
	end
	hook.Run("AddDeathNotice", AttackerPrint, AttackerTeam, "cure", CuredPrint, Cured:Team() )
end)