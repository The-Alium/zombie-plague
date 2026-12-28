local ZP = ZombiePlague

AddCSLuaFile("cl_message.lua")
local function WritePhrasePayload(PhraseID, Args)
	net.WriteString(PhraseID or "")
	net.WriteTable(Args or {})
end

function ZP.ZPPhraseArg(PhraseID)
	return {__phrase = PhraseID}
end

function ZP.BroadcastMessage(PhraseID, ...)
	for i, ply in player.Iterator() do
		ZP.SendColorMessage(ply, PhraseID, Color(255, 255, 255), ...)
	end
end
function ZP.BroadcastColorMessage(PhraseID, Clr, Exclude, ...)
	for i, ply in player.Iterator() do
		if not Exclude or not table.HasValue(Exclude, ply) then
			ZP.SendColorMessage(ply, PhraseID, Clr, ...)
		end
	end
end
function ZP.BroadcastSound(SoundPath, Exclude)
	for i, ply in player.Iterator() do
		if not Exclude or not table.HasValue(Exclude, ply) then
			ZP.SendSound(ply, SoundPath)
		end
	end
end
function ZP.BroadcastNotifyMessage(PhraseID, time, Clr, ...)
	for i, ply in player.Iterator() do
		ZP.SendNotifyMessage(ply, PhraseID, time, Clr, ...)
	end
end
function ZP.SendMessage(ply, PhraseID, ...)
	ZP.SendColorMessage(ply, PhraseID, Color(255, 255, 255), ...)
end
function ZP.SendColorMessage(ply, PhraseID, Clr, ...)
	net.Start("SendMessage")
		net.WriteColor(Clr)
		WritePhrasePayload(PhraseID, {...})
	net.Send(ply)
end
function ZP.SendConsoleMessage(ply, text)
	net.Start("SendConsoleMessage")
		net.WriteString(text)
	net.Send(ply)
end
function ZP.SendPopupMessage(ply, PhraseID, ...)
	net.Start("SendPopupMessage")
		WritePhrasePayload(PhraseID, {...})
	net.Send(ply)
end
function ZP.SendSound(ply, SoundPath)
	net.Start("SendSound")
		net.WriteString(SoundPath)
	net.Send(ply)
end
function ZP.SendNotifyMessage(ply, PhraseID, time, color, ...)
	net.Start("SendNotifyMessage")
		net.WriteInt(time or 5, 8)
		net.WriteColor(color)
		WritePhrasePayload(PhraseID, {...})
	net.Send(ply)
end
function ZP.SendInfectionEvent(ply, Infected, Attacker, isFirstZombie)
	net.Start("SendInfectionEvent")
		net.WriteEntity(Infected)
		net.WriteEntity(Attacker)
		net.WriteBool(isFirstZombie or false)
	net.Send(ply)
end
function ZP.SendCureEvent(ply, Cured, Attacker)
	net.Start("SendCureEvent")
		net.WriteEntity(Cured)
		net.WriteEntity(Attacker)
	net.Send(ply)
end
util.AddNetworkString("SendMessage")
util.AddNetworkString("SendConsoleMessage")
util.AddNetworkString("SendPopupMessage")
util.AddNetworkString("SendSound")
util.AddNetworkString("SendNotifyMessage")
util.AddNetworkString("SendInfectionEvent")
util.AddNetworkString("SendCureEvent")
util.AddNetworkString("ZPTimerEvent")