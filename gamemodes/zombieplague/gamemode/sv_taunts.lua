util.AddNetworkString("GetTaunts")

function GM:PlayerShouldTaunt(ply, act)
    return true
end

function GM:PlayerStartTaunt(ply, act, len)
    net.Start("GetTaunts")
        net.WriteUInt(act, 16)
    net.Send(ply)
end